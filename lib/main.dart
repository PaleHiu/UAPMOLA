import 'package:flutter/material.dart';

import 'data/product_data.dart';
import 'pages/product_list_page.dart';

void main() {
  runApp(const MyApp());
}

/// Root widget aplikasi katalog dan detail produk.
class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    this.storageService,
    this.onPickLocalImage,
  });

  final ProductStorageService? storageService;
  final Future<String?> Function()? onPickLocalImage;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1E3A8A),
      brightness: Brightness.light,
    );

    return MaterialApp(
      title: 'Katalog Produk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.surface,
          foregroundColor: colorScheme.onSurface,
          elevation: 0,
          scrolledUnderElevation: 1,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
      ),
      home: ProductListPage(
        storageService: storageService,
        onPickLocalImage: onPickLocalImage,
      ),
    );
  }
}
