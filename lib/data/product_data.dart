import 'dart:convert';

import '../models/product.dart';
import 'storage_backend_stub.dart'
    if (dart.library.io) 'storage_backend_io.dart';

/// Pilihan preset gambar lokal bawaan untuk digunakan saat input form produk.
class PresetProductImage {
  const PresetProductImage({
    required this.label,
    required this.assetPath,
  });

  final String label;
  final String assetPath;
}

const List<PresetProductImage> presetProductImages = [
  PresetProductImage(
    label: 'Headphone',
    assetPath: 'assets/images/headphones.jpg',
  ),
  PresetProductImage(
    label: 'Smartwatch',
    assetPath: 'assets/images/smartwatch.jpg',
  ),
  PresetProductImage(
    label: 'Keyboard',
    assetPath: 'assets/images/keyboard.jpg',
  ),
  PresetProductImage(
    label: 'Stand Laptop',
    assetPath: 'assets/images/laptop_stand.jpg',
  ),
  PresetProductImage(
    label: 'SSD Portabel',
    assetPath: 'assets/images/portable_ssd.jpg',
  ),
];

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
