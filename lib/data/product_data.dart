import 'dart:convert';
import 'dart:math';

import '../models/product.dart';
import '../services/dummy_json_service.dart';
import 'storage_backend_stub.dart'
    if (dart.library.io) 'storage_backend_io.dart';

/// Layanan penyimpanan CRUD lokal dengan sumber data default & gambar acak dari DummyJSON API.
class ProductStorageService {
  ProductStorageService({
    String? storageDirectory,
    DummyJsonService? apiService,
  })  : _storage = LocalJsonStorage(storageDirectory: storageDirectory),
        _apiService = apiService ?? DummyJsonService();

  final LocalJsonStorage _storage;
  final DummyJsonService _apiService;

  List<Product> _decodeProductList(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! List) {
      return <Product>[];
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();
  }

  /// Mengambil daftar produk default dari DummyJSON API (`limit=30`).
  Future<List<Product>> loadDefaultProducts({int limit = 30}) {
    return _apiService.fetchDefaultProducts(limit: limit);
  }

  /// Mengambil 1 URL gambar produk acak dari DummyJSON API.
  Future<String> pickRandomApiImage({
    String? excludePath,
    Random? random,
  }) {
    return _apiService.fetchRandomProductImage(
      excludeUrl: excludePath,
      random: random,
    );
  }

  /// Memuat produk dari storage lokal jika sudah ada CRUD, atau dari DummyJSON API bila belum ada.
  Future<List<Product>> loadProducts() async {
    final rawJson = await _storage.readJson();
    if (rawJson == null) {
      return loadDefaultProducts();
    }
    if (rawJson.trim().isEmpty) {
      return <Product>[];
    }

    try {
      return _decodeProductList(rawJson);
    } catch (_) {
      return <Product>[];
    }
  }

  /// Menyimpan seluruh hasil perubahan CRUD ke storage lokal.
  Future<void> saveProducts(List<Product> products) async {
    final encoded = jsonEncode(products.map((p) => p.toJson()).toList());
    await _storage.writeJson(encoded);
  }

  /// Mengambil ulang produk default dari DummyJSON API dan menyimpannya ke storage lokal.
  Future<List<Product>> resetToDefaults() async {
    final defaults = await loadDefaultProducts();
    await saveProducts(defaults);
    return defaults;
  }
}
