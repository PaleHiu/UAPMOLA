import 'dart:convert';
import 'dart:math';

import '../models/product.dart';
import '../services/dummy_json_service.dart';
import 'storage_backend_stub.dart'
    if (dart.library.io) 'storage_backend_io.dart';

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

  Future<List<Product>> loadDefaultProducts({int limit = 30}) {
    return _apiService.fetchDefaultProducts(limit: limit);
  }

  Future<String> pickRandomApiImage({
    String? excludePath,
    Random? random,
  }) {
    return _apiService.fetchRandomProductImage(
      excludeUrl: excludePath,
      random: random,
    );
  }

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

  Future<List<Product>> resetToDefaults() async {
    final defaults = await loadDefaultProducts();
    await saveProducts(defaults);
    return defaults;
  }
}
