import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:uap_mobile/data/product_data.dart';
import 'package:uap_mobile/main.dart';
import 'package:uap_mobile/models/product.dart';
import 'package:uap_mobile/pages/product_detail_page.dart';
import 'package:uap_mobile/pages/product_form_page.dart';
import 'package:uap_mobile/services/local_image_service.dart';
import 'package:uap_mobile/widgets/product_card.dart';

void main() {
  late Directory tempDir;
  late ProductStorageService storageService;
  late LocalImageService imageService;
  late File sampleImageFile;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('uap_mobile_crud_test_');
    storageService = ProductStorageService(storageDirectory: tempDir.path);
    imageService = LocalImageService(storageDirectory: tempDir.path);
    sampleImageFile = File(
      '${tempDir.path}${Platform.pathSeparator}sample_product.jpg',
    );
    File('assets/images/headphones.jpg').copySync(sampleImageFile.path);
  });

  tearDown(() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    rootBundle.clear();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  void configurePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  Future<void> settleWithAsyncAssetLoad(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpCatalogApp(WidgetTester tester) async {
    await tester.pumpWidget(
      MyApp(
        storageService: storageService,
        onPickLocalImage: () =>
            imageService.saveLocalImageFromPath(sampleImageFile.path),
      ),
    );
    await settleWithAsyncAssetLoad(tester);
  }

  Future<void> enterFormField(
    WidgetTester tester,
    String label,
    String value,
  ) async {
    final field = find.widgetWithText(TextFormField, label);
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    await tester.enterText(field, value);
  }

  Future<void> fillProductForm(
    WidgetTester tester, {
    required String name,
    required String price,
    required String stock,
    required String description,
    String specs = 'USB-C, Garansi 1 Tahun',
  }) async {
    await enterFormField(tester, 'Nama Produk', name);
    await enterFormField(tester, 'Harga', price);
    await enterFormField(tester, 'Stok', stock);
    await enterFormField(tester, 'Deskripsi', description);
    await enterFormField(tester, 'Spesifikasi (Pisahkan dengan koma)', specs);
  }

  testWidgets('Memuat data default dummy JSON dan form tanpa Kategori atau Rating',
      (tester) async {
    await pumpCatalogApp(tester);

    expect(find.text('Katalog Produk'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(ProductCard), findsWidgets);
    expect(find.text('AeroSound ANC Headphones'), findsOneWidget);
    expect(find.text('Rp 1.499.000'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);

    await tester.tap(find.widgetWithIcon(FloatingActionButton, Icons.add));
    await tester.pumpAndSettle();

    expect(find.byType(ProductFormPage), findsOneWidget);
    expect(find.text('Upload Gambar Lokal'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Kategori'), findsNothing);
    expect(find.textContaining('Rating'), findsNothing);
  });

  testWidgets('CRUD manual ke storage lokal dan upload gambar lokal tanpa overflow',
      (tester) async {
    configurePhoneViewport(tester);
    await pumpCatalogApp(tester);

    // CREATE + Upload Gambar Lokal
    await tester.tap(find.widgetWithIcon(FloatingActionButton, Icons.add));
    await tester.pumpAndSettle();

    final uploadButton = find.text('Upload Gambar Lokal');
    await tester.ensureVisible(uploadButton);
    await tester.pumpAndSettle();
    await tester.tap(uploadButton);
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);

    // Uji Hapus Gambar lalu Upload ulang
    final deleteImageButton = find.text('Hapus Gambar');
    await tester.ensureVisible(deleteImageButton);
    await tester.pumpAndSettle();
    await tester.tap(deleteImageButton);
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsNothing);

    await tester.ensureVisible(uploadButton);
    await tester.pumpAndSettle();
    await tester.tap(uploadButton);
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);

    await fillProductForm(
      tester,
      name: 'Headset Studio Pro',
      price: '850000',
      stock: '7',
      description: 'Headset monitoring kabel dan nirkabel.',
    );

    final saveButton = find.widgetWithText(FilledButton, 'Simpan Produk');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.byType(ListView), findsOneWidget);
    final newProductCard = find.ancestor(
      of: find.text('Headset Studio Pro'),
      matching: find.byType(ProductCard),
    );
    expect(newProductCard, findsOneWidget);
    expect(find.text('Rp 850.000'), findsOneWidget);
    expect(
      find.descendant(of: newProductCard, matching: find.byType(Image)),
      findsOneWidget,
    );

    final persisted = await storageService.loadProducts();
    expect(persisted.length, 6);
    final createdProduct = persisted.firstWhere(
      (item) => item.name == 'Headset Studio Pro',
    );
    expect(createdProduct.imagePath, isNotEmpty);
    expect(File(createdProduct.imagePath).existsSync(), isTrue);

    // READ (Detail)
    await tester.tap(find.text('Headset Studio Pro'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailPage), findsOneWidget);
    expect(find.text('Headset monitoring kabel dan nirkabel.'), findsOneWidget);
    expect(find.text('Stok: 7'), findsOneWidget);

    // UPDATE dari Detail
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(ProductFormPage), findsOneWidget);

    await enterFormField(tester, 'Nama Produk', 'Headset Studio V2');
    await enterFormField(tester, 'Harga', '920000');

    final updateButton = find.widgetWithText(FilledButton, 'Simpan Perubahan');
    await tester.ensureVisible(updateButton);
    await tester.pumpAndSettle();
    await tester.tap(updateButton);
    await tester.pumpAndSettle();

    expect(find.byType(ProductDetailPage), findsOneWidget);
    expect(find.text('Headset Studio V2'), findsOneWidget);
    expect(find.text('Rp 920.000'), findsOneWidget);

    final updatedPersisted = await storageService.loadProducts();
    expect(updatedPersisted.length, 6);
    expect(
      updatedPersisted.any(
        (item) => item.name == 'Headset Studio V2' && item.price == 920000,
      ),
      isTrue,
    );

    // DELETE dari Detail dengan dialog konfirmasi
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Produk'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('Headset Studio V2'), findsNothing);
    expect(find.text('AeroSound ANC Headphones'), findsOneWidget);

    final afterDelete = await storageService.loadProducts();
    expect(afterDelete.length, 5);
  });

  testWidgets('Menghapus semua data tetap kosong dan Muat Data Default memulihkan dummy JSON',
      (tester) async {
    configurePhoneViewport(tester);

    await storageService.saveProducts(<Product>[]);
    expect(await storageService.loadProducts(), isEmpty);

    await pumpCatalogApp(tester);

    expect(await storageService.loadProducts(), isEmpty);
    expect(find.text('Belum ada produk'), findsOneWidget);
    expect(find.text('Muat Data Default'), findsOneWidget);
    expect(find.byType(ProductCard), findsNothing);

    final resetDefaultButton = find.text('Muat Data Default');
    await tester.ensureVisible(resetDefaultButton);
    await tester.pumpAndSettle();
    await tester.tap(resetDefaultButton);
    await settleWithAsyncAssetLoad(tester);

    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(ProductCard), findsWidgets);
    expect(find.text('AeroSound ANC Headphones'), findsOneWidget);

    final restored = await storageService.loadProducts();
    expect(restored.length, 5);
  });
}
