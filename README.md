# UAP Mobile — Katalog & Detail Produk

Aplikasi Flutter untuk menampilkan daftar katalog produk dan halaman detail produk dengan struktur kode terpisah berdasarkan fungsi dan halaman.

## Fitur Utama

- **Product List Page (`ProductListPage`)**:
  - Menampilkan 5 produk gadget dari data manual (`manualProducts`) menggunakan `ListView.builder`.
  - Setiap kartu produk (`ProductCard`) menampilkan gambar aset lokal, kategori, rating, nama produk, harga terformat Rupiah, dan tombol favorit.
  - Pencarian produk secara real-time berdasarkan nama atau kategori.
  - Navigasi ke halaman detail dengan membawa objek `Product` yang dipilih.
- **Product Detail Page (`ProductDetailPage`)**:
  - Menampilkan gambar produk, kategori, rating, stok, nama, harga, deskripsi, dan daftar spesifikasi.
  - Toggle favorit yang tersinkron dengan halaman katalog.
  - Pemilih jumlah pembelian dan tombol **Tambah ke Keranjang** dengan notifikasi `SnackBar`.

## Struktur Proyek

```text
lib/
├── data/
│   └── product_data.dart
├── models/
│   └── product.dart
├── pages/
│   ├── product_detail_page.dart
│   └── product_list_page.dart
├── widgets/
│   └── product_card.dart
└── main.dart
```

## Cara Menjalankan & Menguji

```bash
flutter pub get
flutter run
```

Untuk analisis statis dan pengujian widget:

```bash
flutter analyze
flutter test
```
