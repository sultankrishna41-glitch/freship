import 'package:flutter/foundation.dart';

import '../model/drink_model.dart';
import 'local_storage_service.dart';

/// A read-only CartItem preserves the existing public model contract.
class _CartSnapshot extends CartItem {
  _CartSnapshot({required super.drink, required super.quantity});
  @override
  set quantity(int value) =>
      throw UnsupportedError('Snapshot keranjang hanya baca.');
}

class CartService extends ChangeNotifier {
  static final CartService _instance = CartService._();
  factory CartService() => _instance;
  CartService._() {
    _store.addListener(notifyListeners);
  }
  final _store = LocalStorageService();

  static List<CartItem> decodeRows(List<dynamic> rows) {
    final result = <CartItem>[];
    final ids = <String>{};
    for (final row in rows) {
      if (row is! Map || row['drink'] is! Map || row['quantity'] is! int) {
        throw const FormatException('Data keranjang tidak valid.');
      }
      final drink = DrinkSummary.fromJson(
        Map<String, dynamic>.from(row['drink'] as Map),
      );
      final quantity = row['quantity'] as int;
      if (drink.id.trim().isEmpty ||
          quantity < 1 ||
          quantity > 99 ||
          drink.price <= 0 ||
          !ids.add(drink.id)) {
        throw const FormatException('Item keranjang tidak valid.');
      }
      result.add(_CartSnapshot(drink: drink, quantity: quantity));
    }
    return List.unmodifiable(result);
  }

  List<CartItem> get items => decodeRows(_store.read('cart'));
  int get totalItemCount => items.fold(0, (sum, item) => sum + item.quantity);
  int get subtotal => items.fold(0, (sum, item) => sum + item.subtotal);
  bool isInCart(String id) => items.any((item) => item.drink.id == id);
  int getQuantity(String id) => items
      .where((item) => item.drink.id == id)
      .fold(0, (sum, item) => sum + item.quantity);

  void _validateId(String id) {
    if (id.trim().isEmpty || id != id.trim()) {
      throw ArgumentError('ID minuman tidak valid.');
    }
  }

  Future<void> addItem(DrinkSummary drink, {int quantity = 1}) async {
    _validateId(drink.id);
    if (quantity < 1 || quantity > 99 || drink.price <= 0) {
      throw ArgumentError('Jumlah harus 1–99 dan harga harus valid.');
    }
    await _store.transaction((state) {
      final rows = state['cart'] as List;
      decodeRows(rows);
      final index = rows.indexWhere(
        (row) => row['drink']['idDrink'] == drink.id,
      );
      final next = quantity + (index < 0 ? 0 : rows[index]['quantity'] as int);
      if (next > 99) throw StateError('Maksimal 99 porsi per minuman.');
      final row = {'drink': drink.toJson(), 'quantity': next};
      if (index < 0) {
        rows.add(row);
      } else {
        rows[index] = row;
      }
    });
  }

  Future<void> updateQuantity(String id, int quantity) async {
    _validateId(id);
    if (quantity < 0 || quantity > 99) {
      throw ArgumentError('Jumlah harus 0–99.');
    }
    await _store.transaction((state) {
      final rows = state['cart'] as List;
      decodeRows(rows);
      if (quantity == 0) {
        rows.removeWhere((row) => row['drink']['idDrink'] == id);
        return;
      }
      final index = rows.indexWhere((row) => row['drink']['idDrink'] == id);
      if (index < 0) {
        throw StateError('Minuman tidak lagi berada di keranjang.');
      }
      rows[index]['quantity'] = quantity;
    });
  }

  Future<void> removeItem(String id) async {
    _validateId(id);
    await _store.transaction((state) {
      (state['cart'] as List).removeWhere(
        (row) => row['drink']['idDrink'] == id,
      );
    });
  }

  Future<void> clear() => _store.transaction((state) {
    state['cart'] = <dynamic>[];
  });
}
