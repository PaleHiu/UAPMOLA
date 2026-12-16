import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/product.dart';
import 'storage_backend_stub.dart'
    if (dart.library.io) 'storage_backend_io.dart';

/// Layanan penyimpanan lokal produk dengan data default dari dummy JSON.
class ProductStorageService {
  ProductStorageService({
    String? storageDirectory,
    this.defaultAssetPath = 'assets/data/default_products.json',
  }) : _storage = LocalJsonStorage(storageDirectory: storageDirectory);

  final LocalJsonStorage _storage;
  final String defaultAssetPath;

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

  /// Memuat daftar produk default dari file dummy JSON di aset aplikasi.
  Future<List<Product>> loadDefaultProducts() async {
    try {
      final rawJson = await rootBundle.loadString(defaultAssetPath);
      if (rawJson.trim().isEmpty) {
        return <Product>[];
      }
      return _decodeProductList(rawJson);
    } catch (_) {
      return <Product>[];
    }
  }

  /// Memuat data produk dari storage lokal, atau dummy JSON bila storage lokal belum ada.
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

  Future<void> saveProducts(List<Product> products) async {
    final encoded = jsonEncode(products.map((p) => p.toJson()).toList());
    await _storage.writeJson(encoded);
  }

  /// Mengembalikan data produk ke isi dummy JSON default dan menyimpannya ke storage lokal.
  Future<List<Product>> resetToDefaults() async {
    final defaults = await loadDefaultProducts();
    await saveProducts(defaults);
    return defaults;
  }
}
