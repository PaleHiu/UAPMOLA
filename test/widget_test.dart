import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:uap_mobile/data/product_data.dart';
import 'package:uap_mobile/main.dart';
import 'package:uap_mobile/pages/product_detail_page.dart';
import 'package:uap_mobile/widgets/product_card.dart';

void main() {
  testWidgets('Menampilkan minimal 3 produk pada ProductListPage dengan ListView.builder',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Katalog Produk'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
    expect(manualProducts.length, greaterThanOrEqualTo(3));
    expect(find.byType(ProductCard), findsWidgets);

    // Pastikan produk pertama menampilkan gambar, nama, dan harga.
    expect(find.text(manualProducts.first.name), findsOneWidget);
    expect(find.text(manualProducts.first.formattedPrice), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
  });

  testWidgets('Menekan produk berpindah ke ProductDetailPage membawa data produk',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    final selected = manualProducts.first;
    await tester.tap(find.text(selected.name));
    await tester.pumpAndSettle();

    expect(find.byType(ProductDetailPage), findsOneWidget);
    expect(find.text('Detail Produk'), findsOneWidget);
    expect(find.text(selected.name), findsOneWidget);
    expect(find.text(selected.formattedPrice), findsOneWidget);
    expect(find.text(selected.description), findsOneWidget);
    expect(find.text('Tambah ke Keranjang'), findsOneWidget);
  });

  testWidgets('Pencarian produk dan pemilih jumlah bekerja tanpa overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byType(TextField), 'Smartwatch');
    await tester.pump();

    expect(find.text('PulseFit AMOLED Smartwatch'), findsOneWidget);
    expect(find.text('AeroSound ANC Headphones'), findsNothing);

    await tester.tap(find.text('PulseFit AMOLED Smartwatch'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('Tambah ke Keranjang'));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
