import '../models/product.dart';

/// Daftar produk manual untuk halaman katalog produk.
const List<Product> manualProducts = [
  Product(
    id: 'prod-01',
    name: 'AeroSound ANC Headphones',
    category: 'Audio',
    price: 1499000,
    imagePath: 'assets/images/headphones.jpg',
    description:
        'Headphone over-ear nirkabel dengan Active Noise Cancelling adaptif, driver 40mm jernih, dan baterai hingga 40 jam untuk kerja maupun perjalanan.',
    rating: 4.8,
    stock: 14,
    specs: ['Bluetooth 5.3', 'ANC 42 dB', 'Baterai 40 Jam', 'USB-C Fast Charge'],
  ),
  Product(
    id: 'prod-02',
    name: 'PulseFit AMOLED Smartwatch',
    category: 'Wearable',
    price: 1850000,
    imagePath: 'assets/images/smartwatch.jpg',
    description:
        'Smartwatch layar AMOLED 1,43 inci tajam dengan pemantauan detak jantung 24/7, GPS bawaan, dan tahan air 5 ATM untuk olahraga harian.',
    rating: 4.7,
    stock: 9,
    specs: ['AMOLED 1.43"', 'GPS Bawaan', 'Tahan Air 5 ATM', 'Baterai 12 Hari'],
  ),
  Product(
    id: 'prod-03',
    name: 'KeyCraft 75% Mechanical Keyboard',
    category: 'Aksesori PC',
    price: 1150000,
    imagePath: 'assets/images/keyboard.jpg',
    description:
        'Keyboard mekanik layout 75% dengan switch tactile hot-swappable, keycaps PBT double-shot, serta koneksi tri-mode (USB-C, 2.4GHz, Bluetooth).',
    rating: 4.9,
    stock: 18,
    specs: ['Layout 75%', 'Hot-Swappable', 'Tri-Mode Wireless', 'Keycaps PBT'],
  ),
  Product(
    id: 'prod-04',
    name: 'ErgoLift Aluminum Laptop Stand',
    category: 'Workspace',
    price: 425000,
    imagePath: 'assets/images/laptop_stand.jpg',
    description:
        'Penyangga laptop berbahan aluminium solid dengan bantalan silikon anti-selip dan desain terbuka untuk sirkulasi udara optimal hingga laptop 16 inci.',
    rating: 4.6,
    stock: 25,
    specs: ['Aluminium Alloy', 'Hingga 16 Inci', 'Anti-Slip Pad', 'Dapat Dilipat'],
  ),
  Product(
    id: 'prod-05',
    name: 'SwiftVault Portable SSD 1TB',
    category: 'Penyimpanan',
    price: 1375000,
    imagePath: 'assets/images/portable_ssd.jpg',
    description:
        'SSD eksternal portabel kapasitas 1TB dengan kecepatan baca hingga 1.050 MB/s melalui USB 3.2 Gen 2 dan bodi aluminium tahan benturan ringan.',
    rating: 4.9,
    stock: 11,
    specs: ['Kapasitas 1 TB', '1.050 MB/s', 'USB-C 3.2 Gen 2', 'Bodi Aluminium'],
  ),
];
