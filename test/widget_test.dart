import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uts_app/main.dart';
import 'package:uts_app/service/cart_service.dart';
import 'package:uts_app/view/cart_page.dart';
import 'package:uts_app/widgets/state_widgets.dart';

void main() {
  setUp(() {
    CartService().clear();
  });

  group('Pengujian Widget Antarmuka FreshSip', () {
    testWidgets('FreshSipApp memuat layar utama dengan benar', (WidgetTester tester) async {
      await tester.pumpWidget(const FreshSipApp());

      // Verifikasi identitas aplikasi pada AppBar dan banner
      expect(find.text('FreshSip'), findsOneWidget);
      expect(find.text('Katalog Minuman Non-Alkohol'), findsOneWidget);
      expect(find.text('Rekomendasi Segar'), findsOneWidget);
      expect(find.text('Buka Katalog Minuman'), findsOneWidget);
      expect(find.text('Kategori Populer'), findsOneWidget);
    });

    testWidgets('CartPage menampilkan EmptyStateView saat keranjang kosong', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: CartPage(),
        ),
      );

      expect(find.text('Keranjang Masih Kosong'), findsOneWidget);
      expect(find.text('Mulai Pilih Minuman'), findsOneWidget);
      expect(find.byIcon(Icons.remove_shopping_cart_outlined), findsOneWidget);
    });

    testWidgets('ErrorRetryView menampilkan pesan kesalahan dan merespons tombol Coba Lagi',
        (WidgetTester tester) async {
      bool retryClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorRetryView(
              message: 'Gagal terhubung ke TheCocktailDB',
              onRetry: () {
                retryClicked = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Gagal Memuat Data'), findsOneWidget);
      expect(find.text('Gagal terhubung ke TheCocktailDB'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pump();

      expect(retryClicked, isTrue);
    });
  });
}

