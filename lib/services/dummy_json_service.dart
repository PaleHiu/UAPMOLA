import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../models/product.dart';

/// Klien REST API untuk mengambil produk default dan gambar acak dari DummyJSON.
class DummyJsonService {
  DummyJsonService({
    http.Client? client,
    this.baseUrl = 'https://dummyjson.com',
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;
  int _knownTotal = 194;

  /// Mengambil daftar produk awal dari endpoint DummyJSON (`limit` default 30).
  Future<List<Product>> fetchDefaultProducts({int limit = 30}) async {
    final uri = Uri.parse('$baseUrl/products?limit=$limit');
    final response = await _client.get(uri).timeout(
      const Duration(seconds: 15),
    );
    if (response.statusCode != 200) {
      throw Exception(
        'Gagal memuat produk dari DummyJSON (HTTP ${response.statusCode})',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format respons DummyJSON tidak valid.');
    }

    final total = decoded['total'];
    if (total is int && total > 0) {
      _knownTotal = total;
    }

    final rawProducts = decoded['products'];
    if (rawProducts is! List) {
      return <Product>[];
    }

    return rawProducts
        .whereType<Map<String, dynamic>>()
        .map(Product.fromDummyJson)
        .toList();
  }

  /// Mengambil 1 URL gambar acak dari produk DummyJSON API (menghindari URL sama berturut-turut).
  Future<String> fetchRandomProductImage({
    String? excludeUrl,
    Random? random,
  }) async {
    final rng = random ?? Random();
    final excluded = excludeUrl?.trim() ?? '';
    final maxId = _knownTotal > 0 ? _knownTotal : 194;
    String? fallbackCandidate;

    final maxAttempts = maxId > 1 ? 4 : 1;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final productId = rng.nextInt(maxId) + 1;
      final uri = Uri.parse(
        '$baseUrl/products/$productId?select=id,thumbnail,images',
      );
      final response = await _client.get(uri).timeout(
        const Duration(seconds: 10),
      );
      if (response.statusCode != 200) {
        if (attempt == maxAttempts - 1) {
          throw Exception(
            'Gagal mengambil gambar acak dari DummyJSON (HTTP ${response.statusCode})',
          );
        }
        continue;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        continue;
      }

      final candidates = _extractImageCandidates(decoded);
      if (candidates.isEmpty) {
        continue;
      }

      fallbackCandidate ??= candidates.first;
      final distinct = candidates.where((url) => url != excluded).toList();
      if (distinct.isNotEmpty) {
        return distinct[rng.nextInt(distinct.length)];
      }
    }

    if (fallbackCandidate != null && fallbackCandidate.isNotEmpty) {
      return fallbackCandidate;
    }
    throw Exception('Tidak ditemukan URL gambar yang valid dari DummyJSON.');
  }

  List<String> _extractImageCandidates(Map<String, dynamic> json) {
    final urls = <String>[];
    final rawImages = json['images'];
    if (rawImages is List) {
      for (final item in rawImages) {
        final text = item.toString().trim();
        if (text.isNotEmpty && !urls.contains(text)) {
          urls.add(text);
        }
      }
    }
    final thumbnail = (json['thumbnail'] ?? '').toString().trim();
    if (thumbnail.isNotEmpty && !urls.contains(thumbnail)) {
      urls.add(thumbnail);
    }
    return urls;
  }
}
