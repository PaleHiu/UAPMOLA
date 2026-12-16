# UAP Mobile — Katalog & Manajemen Produk

Aplikasi Flutter berbasis Material 3 (`MyApp`) untuk mengelola katalog produk dengan sumber data awal dari **DummyJSON REST API** (`https://dummyjson.com/products`), operasi CRUD manual penuh yang disimpan secara **lokal** menggunakan `LocalJsonStorage`, serta pengambilan gambar produk acak langsung dari DummyJSON API.

## Fitur Utama

- **Integrasi DummyJSON REST API & Konversi Harga Rupiah**:
  - Ketika berkas penyimpanan lokal belum tersedia (`readJson()` bernilai `null`), `ProductStorageService.loadProducts()` otomatis mengambil 30 produk awal dari **DummyJSON REST API** (`https://dummyjson.com/products?limit=30`) melalui `DummyJsonService` (`package:http`).
  - Setiap produk API dipetakan lewat `Product.fromDummyJson` dengan konversi harga otomatis `1 USD = Rp 16.000` (`Product.usdToIdrRate = 16000`), penggabungan spesifikasi (`brand`, `warrantyInformation`, `shippingInformation`, `tags`), dan format Rupiah (`Product.formattedPrice`, mis. `Rp 1.299.000`).
  - Saat perangkat offline atau pengambilan data awal dari API gagal sebelum ada data lokal, halaman katalog menampilkan *state error* beserta tombol **Coba Lagi** untuk memuat ulang data dari DummyJSON API.
  - Proyek Android telah mengaktifkan izin akses jaringan `<uses-permission android:name="android.permission.INTERNET" />` di `android/app/src/main/AndroidManifest.xml`.
- **Operasi CRUD Lokal (`LocalJsonStorage`) & Reset ke Data Default**:
  - Seluruh operasi **Create**, **Read**, **Update**, dan **Delete** produk langsung dari halaman katalog (`ProductListPage`) maupun halaman detail (`ProductDetailPage`)—lengkap dengan dialog konfirmasi hapus—disimpan secara **lokal** melalui `ProductStorageService.saveProducts()` ke `LocalJsonStorage`.
  - Pada platform `dart:io` (`storage_backend_io.dart`), daftar produk disimpan persisten ke berkas `<basePath>/uap_mobile/products_v1.json` (`%LOCALAPPDATA%` pada Windows, atau `Directory.systemTemp.path` / `storageDirectory` kustom).
  - Pada platform tanpa `dart:io` seperti Web (`storage_backend_stub.dart`), penyimpanan otomatis menggunakan *fallback* in-memory (`_cachedJson`).
  - Jika seluruh produk dihapus hingga daftar tersimpan kosong, aplikasi mempertahankan state kosong (`Belum ada produk`) alih-alih menimpa data secara otomatis.
  - Tombol **Reset ke Data Default** (dan **Muat Data Default** pada state kosong) memanggil `ProductStorageService.resetToDefaults()` untuk mengambil ulang 30 produk default dari DummyJSON API lalu menyimpannya kembali ke penyimpanan lokal.
- **Form Produk & Gambar Acak DummyJSON API (`ProductFormPage`)**:
  - Halaman **Tambah Produk** / **Ubah Produk** menyediakan pratinjau gambar produk langsung, tombol **Acak Gambar**, serta kolom **Nama Produk**, **Harga** (dalam Rupiah), **Stok**, **Deskripsi**, dan **Spesifikasi (Pisahkan dengan koma)** tanpa kolom **Kategori** maupun **Rating**.
  - Gambar produk pada form Tambah/Ubah diambil secara acak dari DummyJSON API melalui `ProductStorageService.pickRandomApiImage()` -> `DummyJsonService.fetchRandomProductImage()`, yang memanggil endpoint `https://dummyjson.com/products/<id>?select=id,thumbnail,images`.
  - Tombol **Acak Gambar** mengacak ulang URL gambar dari kandidat `images` dan `thumbnail` produk API dengan menghindari duplikat berurutan (mengecualikan URL gambar aktif melalui `excludePath` / `excludeUrl`).
  - Widget `ProductImage` merender gambar produk dari URL jaringan `http://`/`https://` (`Image.network` dengan indikator loading) maupun path aset (`Image.asset`), serta menampilkan placeholder *fallback* aman ketika URL kosong atau gagal dimuat.
- **Halaman Katalog (`ProductListPage`) & Detail Produk (`ProductDetailPage`)**:
  - `ProductListPage` menampilkan daftar produk dengan `ListView.builder` menggunakan kartu `ProductCard` (thumbnail gambar, nama, stok, harga terformat Rupiah, tombol favorit, dan menu Ubah/Hapus).
  - Pencarian real-time berdasarkan nama produk (`Cari nama produk...`), informasi jumlah produk yang ditampilkan, dan penghitung jumlah favorit pada `AppBar`.
  - `ProductDetailPage` menampilkan gambar utama, badge stok (`Stok: <jumlah>`), nama, harga, deskripsi, chip spesifikasi, tombol favorit, tombol Ubah/Hapus di `AppBar`, serta pemilih jumlah pembelian (`1` hingga stok maksimal) dan tombol **Tambah ke Keranjang** dengan notifikasi `SnackBar`.

## Arsitektur Kode

Aplikasi memisahkan tanggung jawab per lapisan (dengan *conditional imports* pada lapisan penyimpanan agar tetap kompatibel di platform `dart:io` maupun non-IO/Web):

- `lib/services/dummy_json_service.dart`: `DummyJsonService` (`package:http`) mengelola komunikasi REST API ke `https://dummyjson.com` untuk mengambil 30 produk awal (`fetchDefaultProducts`) serta memilih URL gambar produk acak (`fetchRandomProductImage`).
- `lib/models/product.dart`: model data `Product` (`toJson`, `fromJson`, `fromDummyJson` dengan kurs `usdToIdrRate = 16000`, `copyWith`, dan `formattedPrice`).
- `lib/data/`: `ProductStorageService` mengelola pemuatan data awal dari DummyJSON API, pengambilan gambar acak API (`pickRandomApiImage`), serialisasi JSON, reset ke data default API (`resetToDefaults`), serta sinkronisasi CRUD lokal ke `LocalJsonStorage` (`storage_backend_io.dart` vs `storage_backend_stub.dart`).
- `lib/pages/`: halaman katalog (`ProductListPage`), detail (`ProductDetailPage`), dan form CRUD (`ProductFormPage`).
- `lib/widgets/`: komponen kartu produk (`ProductCard`) dan renderer gambar (`ProductImage` untuk URL jaringan, aset, serta *fallback* aman).
- `lib/main.dart`: titik masuk aplikasi (`MyApp`) dengan tema Material 3.

## Struktur Proyek

```text
lib/
├── data/
│   ├── product_data.dart
│   ├── storage_backend_io.dart
│   └── storage_backend_stub.dart
├── models/
│   └── product.dart
├── pages/
│   ├── product_detail_page.dart
│   ├── product_form_page.dart
│   └── product_list_page.dart
├── services/
│   └── dummy_json_service.dart
├── widgets/
│   ├── product_card.dart
│   └── product_image.dart
└── main.dart
```

## Cara Menjalankan & Menguji

Unduh dependensi (termasuk `http: ^1.7.0` pada `pubspec.yaml`) dan jalankan aplikasi dengan koneksi internet aktif untuk pemuatan awal dari DummyJSON API:

```bash
flutter pub get
flutter run
```

Untuk analisis statis dan pengujian widget:

```bash
flutter analyze
flutter test
```
