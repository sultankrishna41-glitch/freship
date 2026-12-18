import 'package:flutter_test/flutter_test.dart';
import 'package:uts_app/model/drink_model.dart';
import 'package:uts_app/service/cart_service.dart';

void main() {
  group('Pengujian CartService (Keranjang Simulasi)', () {
    late CartService cart;

    setUp(() {
      cart = CartService();
      cart.clear();
    });

    test('Keranjang awalnya kosong', () {
      expect(cart.items, isEmpty);
      expect(cart.totalItemCount, equals(0));
      expect(cart.subtotal, equals(0));
    });

    test('Menambahkan item ke keranjang meningkatkan jumlah dan subtotal', () {
      const drink1 = DrinkSummary(
        id: '1',
        name: 'Lemon Squash',
        thumbnailUrl: '',
        price: 20000,
      );

      cart.addItem(drink1, quantity: 2);

      expect(cart.items.length, equals(1));
      expect(cart.totalItemCount, equals(2));
      expect(cart.subtotal, equals(40000));
      expect(cart.isInCart('1'), isTrue);
      expect(cart.getQuantity('1'), equals(2));

      // Tambahkan item yang sama, quantity harus diakumulasi
      cart.addItem(drink1, quantity: 1);
      expect(cart.items.length, equals(1));
      expect(cart.totalItemCount, equals(3));
      expect(cart.subtotal, equals(60000));
    });

    test('Menambahkan item berbeda dan menghitung subtotal total', () {
      const drink1 = DrinkSummary(
        id: '1',
        name: 'Lemon Squash',
        thumbnailUrl: '',
        price: 20000,
      );
      const drink2 = DrinkSummary(
        id: '2',
        name: 'Berry Punch',
        thumbnailUrl: '',
        price: 25000,
      );

      cart.addItem(drink1, quantity: 2); // 40.000
      cart.addItem(drink2, quantity: 1); // 25.000

      expect(cart.items.length, equals(2));
      expect(cart.totalItemCount, equals(3));
      expect(cart.subtotal, equals(65000));
    });

    test('Update quantity dan hapus item ketika quantity bernilai 0', () {
      const drink = DrinkSummary(
        id: '1',
        name: 'Fresh Mint Tea',
        thumbnailUrl: '',
        price: 18000,
      );

      cart.addItem(drink, quantity: 3);
      expect(cart.getQuantity('1'), equals(3));

      cart.updateQuantity('1', 5);
      expect(cart.getQuantity('1'), equals(5));
      expect(cart.subtotal, equals(90000));

      // Set quantity ke 0 harus menghapus item
      cart.updateQuantity('1', 0);
      expect(cart.isInCart('1'), isFalse);
      expect(cart.items, isEmpty);
      expect(cart.subtotal, equals(0));
    });

    test('Metode clear mengosongkan seluruh isi keranjang', () {
      const drink = DrinkSummary(
        id: '1',
        name: 'Apple Cooler',
        thumbnailUrl: '',
        price: 22000,
      );

      cart.addItem(drink, quantity: 4);
      expect(cart.items, isNotEmpty);

      cart.clear();
      expect(cart.items, isEmpty);
      expect(cart.subtotal, equals(0));
    });
  });
}
