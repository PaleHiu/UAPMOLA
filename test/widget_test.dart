import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:uap_mobile/data/product_data.dart';
import 'package:uap_mobile/main.dart';
import 'package:uap_mobile/models/product.dart';
import 'package:uap_mobile/pages/product_detail_page.dart';
import 'package:uap_mobile/pages/product_form_page.dart';
import 'package:uap_mobile/services/dummy_json_service.dart';
import 'package:uap_mobile/widgets/product_card.dart';

/// 1x1 transparent PNG bytes untuk respons mock gambar jaringan pada testWidgets.
final Uint8List _transparentPngBytes = Uint8List.fromList(<int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x06,
  0x62,
  0x4B,
  0x47,
  0x44,
  0x00,
  0xFF,
  0x00,
  0xFF,
  0x00,
  0xFF,
  0xA0,
  0xBD,
  0xA7,
  0x93,
  0x00,
  0x00,
  0x00,
  0x09,
  0x70,
  0x48,
  0x59,
  0x73,
  0x00,
  0x00,
  0x0B,
  0x13,
  0x00,
  0x00,
  0x0B,
  0x13,
  0x01,
  0x00,
  0x9A,
  0x9C,
  0x18,
  0x00,
  0x00,
  0x00,
  0x07,
  0x74,
  0x49,
  0x4D,
  0x45,
  0x07,
  0xE6,
  0x03,
  0x10,
  0x17,
  0x07,
  0x1D,
  0x2E,
  0x5E,
  0x30,
  0x9B,
  0x00,
  0x00,
  0x00,
  0x0B,
  0x49,
  0x44,
  0x41,
  0x54,
  0x08,
  0xD7,
  0x63,
  0x60,
  0x00,
  0x02,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0xE2,
  0x26,
  0x05,
  0x9B,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

/// HttpOverrides test agar `Image.network` ke `cdn.dummyjson.com` merender PNG 1x1 tanpa error jaringan.
class TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _TestHttpClient();
  }
}

class _TestHttpClient extends Fake implements HttpClient {
  @override
  bool autoUncompress = false;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    return _TestHttpClientRequest(url);
  }

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    return _TestHttpClientRequest(url);
  }
}

class _TestHttpClientRequest extends Fake implements HttpClientRequest {
  _TestHttpClientRequest(this.url);

  final Uri url;

  @override
  final HttpHeaders headers = _TestHttpHeaders();

  @override
  Future<HttpClientResponse> close() async {
    return _TestHttpClientResponse(url);
  }
}

class _TestHttpHeaders extends Fake implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}
}

class _TestHttpClientResponse extends Fake implements HttpClientResponse {
  _TestHttpClientResponse(this.url);

  final Uri url;

  bool get _isAllowedImageHost => url.host == 'cdn.dummyjson.com';

  @override
  int get statusCode =>
      _isAllowedImageHost ? HttpStatus.ok : HttpStatus.badRequest;

  @override
  int get contentLength =>
      _isAllowedImageHost ? _transparentPngBytes.length : 0;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    final stream = _isAllowedImageHost
        ? Stream<List<int>>.value(_transparentPngBytes)
        : const Stream<List<int>>.empty();
    return stream.listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  Future<E> drain<E>([E? futureValue]) async {
    return futureValue as E;
  }
}

const Map<String, dynamic> _mockDummyJsonProductsPayload = <String, dynamic>{
  'total': 3,
  'skip': 0,
  'limit': 30,
  'products': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 1,
      'title': 'Essence Mascara Lash Princess',
      'description':
          'Maskara volumizing dengan formula tahan lama untuk bulu mata lentik.',
      'price': 9.99,
      'stock': 99,
      'brand': 'Essence',
      'warrantyInformation': '1 week warranty',
      'shippingInformation': 'Ships in 1-2 business days',
      'tags': <String>['beauty', 'mascara'],
      'thumbnail': 'https://cdn.dummyjson.com/product-images/p1/1.webp',
      'images': <String>[
        'https://cdn.dummyjson.com/product-images/p1/1.webp',
        'https://cdn.dummyjson.com/product-images/p1/2.webp',
      ],
    },
    <String, dynamic>{
      'id': 2,
      'title': 'Eyeshadow Palette',
      'description':
          'Palet perona mata dengan kombinasi warna matte dan shimmer.',
      'price': 19.99,
      'stock': 34,
      'brand': 'Glamour Beauty',
      'warrantyInformation': '1 month warranty',
      'shippingInformation': 'Ships in 2 business days',
      'tags': <String>['beauty', 'eyeshadow'],
      'thumbnail': 'https://cdn.dummyjson.com/product-images/p2/1.webp',
      'images': <String>[
        'https://cdn.dummyjson.com/product-images/p2/1.webp',
        'https://cdn.dummyjson.com/product-images/p2/2.webp',
      ],
    },
    <String, dynamic>{
      'id': 3,
      'title': 'Powder Canister',
      'description':
          'Bedak tabur ringan dengan hasil akhir halus dan bebas kilap.',
      'price': 14.99,
      'stock': 50,
      'brand': 'Velvet Touch',
      'warrantyInformation': '1 month warranty',
      'shippingInformation': 'Ships in 1-2 business days',
      'tags': <String>['beauty', 'face powder'],
      'thumbnail': 'https://cdn.dummyjson.com/product-images/p3/1.webp',
      'images': <String>[
        'https://cdn.dummyjson.com/product-images/p3/1.webp',
        'https://cdn.dummyjson.com/product-images/p3/2.webp',
      ],
    },
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final previousHttpOverrides = HttpOverrides.current;

  late Directory tempDir;
  late ProductStorageService storageService;
  late bool shouldFailApi;

  setUpAll(() {
    HttpOverrides.global = TestHttpOverrides();
  });

  tearDownAll(() {
    HttpOverrides.global = previousHttpOverrides;
  });

  setUp(() {
    HttpOverrides.global = TestHttpOverrides();
    shouldFailApi = false;
    tempDir = Directory.systemTemp.createTempSync('uap_mobile_crud_test_');

    final mockClient = MockClient((http.Request request) async {
      if (shouldFailApi) {
        return http.Response(
          jsonEncode(<String, dynamic>{'message': 'Service Unavailable'}),
          500,
          headers: <String, String>{'content-type': 'application/json'},
        );
      }

      if (request.method == 'GET' && request.url.path == '/products') {
        return http.Response(
          jsonEncode(_mockDummyJsonProductsPayload),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      }

      final detailMatch = RegExp(r'^/products/(\d+)$').firstMatch(
        request.url.path,
      );
      if (request.method == 'GET' && detailMatch != null) {
        final id = int.parse(detailMatch.group(1)!);
        return http.Response(
          jsonEncode(<String, dynamic>{
            'id': id,
            'thumbnail': 'https://cdn.dummyjson.com/product-images/p$id/1.webp',
            'images': <String>[
              'https://cdn.dummyjson.com/product-images/p$id/1.webp',
              'https://cdn.dummyjson.com/product-images/p$id/2.webp',
            ],
          }),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      }

      return http.Response(
        jsonEncode(<String, dynamic>{'message': 'Not Found'}),
        404,
        headers: <String, String>{'content-type': 'application/json'},
      );
    });

    storageService = ProductStorageService(
      storageDirectory: tempDir.path,
      apiService: DummyJsonService(client: mockClient),
    );
  });

  tearDown(() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  void configurePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  Future<void> settleWithAsyncLoad(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpCatalogApp(WidgetTester tester) async {
    await tester.pumpWidget(
      MyApp(storageService: storageService),
    );
    await settleWithAsyncLoad(tester);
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

  String readNetworkImageUrl(WidgetTester tester, [Finder? finder]) {
    final target = finder ?? find.byType(Image);
    expect(target, findsOneWidget);
    final imageWidget = tester.widget<Image>(target);
    expect(imageWidget.image, isA<NetworkImage>());
    return (imageWidget.image as NetworkImage).url;
  }

  Future<String> tapRandomizeImageButton(
    WidgetTester tester,
    Finder imageFinder,
  ) async {
    final randomizeButton = find.text('Acak Gambar');
    expect(randomizeButton, findsOneWidget);
    await tester.ensureVisible(randomizeButton);
    await tester.pumpAndSettle();
    await tester.tap(randomizeButton);
    await settleWithAsyncLoad(tester);
    return readNetworkImageUrl(tester, imageFinder);
  }

  testWidgets(
    'Memuat produk dari DummyJSON API dengan konversi harga Rupiah dan form Acak Gambar',
    (tester) async {
      await pumpCatalogApp(tester);

      expect(find.text('Katalog Produk'), findsOneWidget);
      expect(find.text('Menampilkan 3 produk'), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(ProductCard), findsWidgets);
      expect(find.text('Essence Mascara Lash Princess'), findsOneWidget);
      expect(find.text('Rp 159.840'), findsOneWidget);
      expect(find.text('Eyeshadow Palette'), findsOneWidget);
      expect(find.byType(Image), findsWidgets);

      await tester.scrollUntilVisible(
        find.text('Powder Canister'),
        200,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      await settleWithAsyncLoad(tester);
      expect(find.text('Powder Canister'), findsOneWidget);
      expect(find.text('Rp 239.840'), findsOneWidget);

      final defaultProducts = await storageService.loadProducts();
      expect(defaultProducts.length, 3);

      await tester.tap(find.widgetWithIcon(FloatingActionButton, Icons.add));
      await settleWithAsyncLoad(tester);

      expect(find.byType(ProductFormPage), findsOneWidget);
      expect(find.text('Acak Gambar'), findsOneWidget);

      final formImageFinder = find.descendant(
        of: find.byType(ProductFormPage),
        matching: find.byType(Image),
      );
      final previewUrl = readNetworkImageUrl(tester, formImageFinder);
      expect(previewUrl, startsWith('https://cdn.dummyjson.com/'));

      expect(find.text('Upload Gambar Lokal'), findsNothing);
      expect(find.text('Hapus Gambar'), findsNothing);
      expect(find.text('URL / Path Gambar'), findsNothing);
      expect(find.text('URL / Path Gambar (Opsional)'), findsNothing);
      expect(find.widgetWithText(TextFormField, 'Kategori'), findsNothing);
      expect(find.text('Kategori'), findsNothing);
      expect(find.textContaining('Rating'), findsNothing);
    },
  );

  testWidgets(
    'Menampilkan Coba Lagi saat API gagal dan memuat data setelah pulih',
    (tester) async {
      shouldFailApi = true;
      await pumpCatalogApp(tester);

      expect(find.text('Coba Lagi'), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
      expect(find.byType(ProductCard), findsNothing);

      shouldFailApi = false;
      final retryButton = find.text('Coba Lagi');
      await tester.ensureVisible(retryButton);
      await tester.pumpAndSettle();
      await tester.tap(retryButton);
      await settleWithAsyncLoad(tester);

      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(ProductCard), findsWidgets);
      expect(find.text('Essence Mascara Lash Princess'), findsOneWidget);
      expect(find.text('Rp 159.840'), findsOneWidget);
      expect(find.text('Menampilkan 3 produk'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsNothing);
    },
  );

  testWidgets(
    'Acak Gambar DummyJSON API dan siklus CRUD lokal tanpa overflow pada 360x740',
    (tester) async {
      configurePhoneViewport(tester);
      await pumpCatalogApp(tester);

      // CREATE + Acak Gambar dari DummyJSON API
      await tester.tap(find.widgetWithIcon(FloatingActionButton, Icons.add));
      await settleWithAsyncLoad(tester);
      expect(find.byType(ProductFormPage), findsOneWidget);

      final formImageFinder = find.descendant(
        of: find.byType(ProductFormPage),
        matching: find.byType(Image),
      );
      final firstUrl = readNetworkImageUrl(tester, formImageFinder);
      expect(firstUrl, startsWith('https://cdn.dummyjson.com/'));

      final secondUrl = await tapRandomizeImageButton(tester, formImageFinder);
      expect(secondUrl, startsWith('https://cdn.dummyjson.com/'));
      expect(secondUrl, isNot(firstUrl));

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
      await settleWithAsyncLoad(tester);

      expect(find.byType(ListView), findsOneWidget);
      expect(find.text('Menampilkan 4 produk'), findsOneWidget);

      final newProductCard = find.ancestor(
        of: find.text('Headset Studio Pro'),
        matching: find.byType(ProductCard),
      );
      expect(newProductCard, findsOneWidget);
      expect(find.text('Rp 850.000'), findsOneWidget);

      final cardImageFinder = find.descendant(
        of: newProductCard,
        matching: find.byType(Image),
      );
      expect(readNetworkImageUrl(tester, cardImageFinder), secondUrl);

      final persisted = await storageService.loadProducts();
      expect(persisted.length, 4);
      final createdProduct = persisted.firstWhere(
        (item) => item.name == 'Headset Studio Pro',
      );
      expect(createdProduct.imagePath, secondUrl);
      expect(
        createdProduct.imagePath,
        startsWith('https://cdn.dummyjson.com/'),
      );

      // READ (Detail)
      await tester.tap(find.text('Headset Studio Pro'));
      await settleWithAsyncLoad(tester);
      expect(find.byType(ProductDetailPage), findsOneWidget);
      expect(
        find.text('Headset monitoring kabel dan nirkabel.'),
        findsOneWidget,
      );
      expect(find.text('Stok: 7'), findsOneWidget);

      final detailImageFinder = find.descendant(
        of: find.byType(ProductDetailPage),
        matching: find.byType(Image),
      );
      expect(readNetworkImageUrl(tester, detailImageFinder), secondUrl);

      // UPDATE dari Detail + Acak Gambar ulang
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await settleWithAsyncLoad(tester);
      expect(find.byType(ProductFormPage), findsOneWidget);
      expect(readNetworkImageUrl(tester, formImageFinder), secondUrl);

      final thirdUrl = await tapRandomizeImageButton(tester, formImageFinder);
      expect(thirdUrl, startsWith('https://cdn.dummyjson.com/'));
      expect(thirdUrl, isNot(secondUrl));

      await enterFormField(tester, 'Nama Produk', 'Headset Studio V2');
      await enterFormField(tester, 'Harga', '920000');

      final updateButton = find.widgetWithText(
        FilledButton,
        'Simpan Perubahan',
      );
      await tester.ensureVisible(updateButton);
      await tester.pumpAndSettle();
      await tester.tap(updateButton);
      await settleWithAsyncLoad(tester);

      expect(find.byType(ProductDetailPage), findsOneWidget);
      expect(find.text('Headset Studio V2'), findsOneWidget);
      expect(find.text('Rp 920.000'), findsOneWidget);
      expect(readNetworkImageUrl(tester, detailImageFinder), thirdUrl);

      final updatedPersisted = await storageService.loadProducts();
      expect(updatedPersisted.length, 4);
      expect(
        updatedPersisted.any(
          (item) =>
              item.name == 'Headset Studio V2' &&
              item.price == 920000 &&
              item.imagePath == thirdUrl,
        ),
        isTrue,
      );

      // DELETE dari Detail dengan dialog konfirmasi
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      expect(find.text('Hapus Produk'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
      await settleWithAsyncLoad(tester);

      expect(find.byType(ListView), findsOneWidget);
      expect(find.text('Headset Studio V2'), findsNothing);
      expect(find.text('Essence Mascara Lash Princess'), findsOneWidget);
      expect(find.text('Menampilkan 3 produk'), findsOneWidget);

      final afterDelete = await storageService.loadProducts();
      expect(afterDelete.length, 3);
      expect(
        afterDelete.any((item) => item.name == 'Headset Studio V2'),
        isFalse,
      );
      expect(
        afterDelete.map((item) => item.name),
        containsAll(<String>[
          'Essence Mascara Lash Princess',
          'Eyeshadow Palette',
          'Powder Canister',
        ]),
      );
    },
  );

  testWidgets(
    'Menghapus semua data tetap kosong dan Muat Data Default mengambil ulang DummyJSON API',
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
      await settleWithAsyncLoad(tester);

      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(ProductCard), findsWidgets);
      expect(find.text('Essence Mascara Lash Princess'), findsOneWidget);
      expect(find.text('Rp 159.840'), findsOneWidget);
      expect(find.text('Menampilkan 3 produk'), findsOneWidget);

      final restored = await storageService.loadProducts();
      expect(restored.length, 3);
    },
  );
}
