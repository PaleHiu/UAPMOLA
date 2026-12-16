import 'dart:convert';

import '../models/product.dart';
import 'storage_backend_stub.dart'
    if (dart.library.io) 'storage_backend_io.dart';

/// Layanan penyimpanan lokal produk (tanpa data dummy awal).
class ProductStorageService {
  ProductStorageService({String? storageDirectory})
      : _storage = LocalJsonStorage(storageDirectory: storageDirectory);

  final LocalJsonStorage _storage;

  Future<List<Product>> loadProducts() async {
    final rawJson = await _storage.readJson();
    if (rawJson == null || rawJson.trim().isEmpty) {
      return <Product>[];
    }

    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) {
        return <Product>[];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList();
    } catch (_) {
      return <Product>[];
    }
  }

  Future<void> saveProducts(List<Product> products) async {
    final encoded = jsonEncode(products.map((p) => p.toJson()).toList());
    await _storage.writeJson(encoded);
  }
}
