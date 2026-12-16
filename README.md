# UAP Mobile — Katalog & Manajemen Produk

Aplikasi Flutter berbasis Material 3 (`MyApp`) untuk mengelola katalog produk secara lokal, dimulai dari data bawaan *dummy JSON*, dilengkapi operasi CRUD manual penuh, penyimpanan persisten JSON lokal, serta dukungan pemilihan gambar dari penyimpanan perangkat.

## Fitur Utama

- **Data Default Dummy JSON & Reset Katalog**:
  - Ketika berkas penyimpanan lokal belum tersedia (`readJson()` bernilai `null`), `ProductStorageService.loadProducts()` otomatis memuat 5 produk gadget bawaan dari `assets/data/default_products.json` beserta aset gambarnya di `assets/images/`:
    1. `AeroSound ANC Headphones` (`assets/images/headphones.jpg`)
    2. `PulseFit AMOLED Smartwatch` (`assets/images/smartwatch.jpg`)
    3. `KeyCraft 75% Mechanical Keyboard` (`assets/images/keyboard.jpg`)
    4. `ErgoLift Aluminum Laptop Stand` (`assets/images/laptop_stand.jpg`)
    5. `SwiftVault Portable SSD 1TB` (`assets/images/portable_ssd.jpg`)
  - Jika seluruh produk dihapus sehingga daftar tersimpan kosong, aplikasi mempertahankan state kosong (`Belum ada produk`) alih-alih menimpa data secara otomatis.
  - Tersedia tombol **Reset ke Data Default** yang memanggil `ProductStorageService.resetToDefaults()` untuk memulihkan dan menyimpan ulang katalog sesuai isi `assets/data/default_products.json`.
- **Operasi CRUD Manual & Penyimpanan JSON Lokal (`LocalJsonStorage`)**:
  - Mendukung **Create**, **Read**, **Update**, dan **Delete** produk langsung dari halaman katalog (`ProductListPage`) maupun halaman detail (`ProductDetailPage`), lengkap dengan dialog konfirmasi hapus.
  - Pada platform `dart:io` (`storage_backend_io.dart`), daftar produk disimpan persisten ke berkas `<basePath>/uap_mobile/products_v1.json` (`%LOCALAPPDATA%` pada Windows, atau `Directory.systemTemp.path` / `storageDirectory` kustom).
  - Pada platform tanpa `dart:io` seperti Web (`storage_backend_stub.dart`), penyimpanan otomatis menggunakan *fallback* in-memory (`_cachedJson`).
- **Form Produk & Upload Gambar Lokal (`ProductFormPage`)**:
  - Halaman **Tambah Produk** / **Ubah Produk** menyediakan pratinjau gambar langsung, **URL / Path Gambar (Opsional)**, **Nama Produk**, **Harga** (dalam Rupiah), **Stok**, **Deskripsi**, dan **Spesifikasi (Pisahkan dengan koma)** tanpa kolom **Kategori** maupun **Rating**.
  - Tombol **Upload Gambar Lokal** memanggil `LocalImageService.pickAndSaveLocalImage()` (`lib/services/local_image_service_io.dart`):
    - **Android**: berkomunikasi melalui `MethodChannel('com.example.uap_mobile/image_picker')` (`pickImage`) pada `android/app/src/main/kotlin/com/example/uap_mobile/MainActivity.kt` untuk membuka pemilih dokumen sistem (`Intent.ACTION_OPEN_DOCUMENT`, `image/*`) dan menyalin berkas terpilih ke direktori internal aplikasi (`filesDir/uap_mobile_images/img_<timestamp>.<ext>`).
    - **Windows**: membuka `System.Windows.Forms.OpenFileDialog` via PowerShell (`-NoProfile -STA`) untuk format gambar (`png`, `jpg`, `jpeg`, `webp`, `bmp`) lalu menyalinnya ke `<basePath>/uap_mobile/images/img_<microseconds>.<ext>`.
    - **Platform non-IO (mis. Web)**: `local_image_service_stub.dart` menonaktifkan upload berkas lokal dan menampilkan pesan agar pengguna mengisi URL/path manual.
  - Tombol **Hapus Gambar** mengosongkan path gambar pada form, sedangkan kolom **URL / Path Gambar (Opsional)** menerima URL `http://`/`https://`, path aset `assets/...`, maupun path file lokal secara manual.
  - Widget `ProductImage` merender sumber gambar secara adaptif (URL jaringan, aset lokal, berkas lokal melalui `product_image_builder_io.dart`, atau placeholder aman ketika path kosong/gagal dimuat/di platform non-IO).
- **Halaman Katalog (`ProductListPage`) & Detail Produk (`ProductDetailPage`)**:
  - `ProductListPage` menampilkan daftar produk dengan `ListView.builder` menggunakan kartu `ProductCard` (thumbnail gambar, nama, stok, harga terformat Rupiah, tombol favorit, dan menu Ubah/Hapus).
  - Pencarian real-time berdasarkan nama produk (`Cari nama produk...`), informasi jumlah produk yang ditampilkan, dan penghitung jumlah favorit pada `AppBar`.
  - `ProductDetailPage` menampilkan gambar utama, badge stok (`Stok: <jumlah>`), nama, harga, deskripsi, chip spesifikasi, tombol favorit, tombol Ubah/Hapus di `AppBar`, serta pemilih jumlah pembelian (`1` hingga stok maksimal) dan tombol **Tambah ke Keranjang** dengan notifikasi `SnackBar`.

## Arsitektur Kode

Aplikasi memisahkan tanggung jawab per lapisan menggunakan *conditional imports* agar tetap kompatibel di platform `dart:io` maupun non-IO (Web):

- `lib/models/product.dart`: model data `Product` (`toJson`, `fromJson`, `copyWith`, dan `formattedPrice`).
- `lib/data/`: `ProductStorageService` mengelola pemuatan aset dummy JSON, serialisasi, dan sinkronisasi ke `LocalJsonStorage` (`storage_backend_io.dart` vs `storage_backend_stub.dart`).
- `lib/services/`: `LocalImageService` menangani pemilihan serta penyalinan file gambar lokal (`local_image_service_io.dart` vs `local_image_service_stub.dart`), terhubung dengan `MainActivity.kt` di Android.
- `lib/pages/`: halaman katalog (`ProductListPage`), detail (`ProductDetailPage`), dan form CRUD (`ProductFormPage`).
- `lib/widgets/`: komponen kartu produk (`ProductCard`) dan renderer gambar adaptif (`ProductImage` dengan `product_image_builder_io.dart` vs `product_image_builder_stub.dart`).

## Struktur Proyek

```text
assets/
├── data/
│   └── default_products.json
└── images/
    ├── headphones.jpg
    ├── keyboard.jpg
    ├── laptop_stand.jpg
    ├── portable_ssd.jpg
    └── smartwatch.jpg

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
│   ├── local_image_service.dart
│   ├── local_image_service_io.dart
│   └── local_image_service_stub.dart
├── widgets/
│   ├── product_card.dart
│   ├── product_image.dart
│   ├── product_image_builder_io.dart
│   └── product_image_builder_stub.dart
└── main.dart
```

## Cara Menjalankan & Menguji

Unduh dependensi dan jalankan aplikasi:

```bash
flutter pub get
flutter run
```

Untuk analisis statis dan pengujian widget:

```bash
flutter analyze
flutter test
```
