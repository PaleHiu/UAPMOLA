/// Model data produk untuk halaman katalog, form CRUD, dan detail produk.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imagePath,
    required this.description,
    required this.stock,
    required this.specs,
  });

  final String id;
  final String name;
  final int price;
  final String imagePath;
  final String description;
  final int stock;
  final List<String> specs;

  Product copyWith({
    String? id,
    String? name,
    int? price,
    String? imagePath,
    String? description,
    int? stock,
    List<String>? specs,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      imagePath: imagePath ?? this.imagePath,
      description: description ?? this.description,
      stock: stock ?? this.stock,
      specs: specs ?? this.specs,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'price': price,
      'imagePath': imagePath,
      'description': description,
      'stock': stock,
      'specs': specs,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawSpecs = json['specs'];
    final parsedSpecs = rawSpecs is List
        ? rawSpecs.map((item) => item.toString()).toList()
        : <String>[];

    return Product(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      price: (json['price'] as num?)?.toInt() ?? 0,
      imagePath: (json['imagePath'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      specs: parsedSpecs,
    );
  }

  /// Mengembalikan harga terformat dalam Rupiah, mis. Rp 1.299.000.
  String get formattedPrice {
    final digits = price.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return 'Rp $buffer';
  }
}
