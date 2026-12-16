/// Model data produk untuk halaman katalog dan detail produk.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imagePath,
    required this.description,
    required this.rating,
    required this.stock,
    required this.specs,
  });

  final String id;
  final String name;
  final String category;
  final int price;
  final String imagePath;
  final String description;
  final double rating;
  final int stock;
  final List<String> specs;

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
