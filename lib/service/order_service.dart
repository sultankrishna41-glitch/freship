import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../model/drink_model.dart';
import '../model/order_model.dart';
import 'cart_service.dart';
import 'local_storage_service.dart';

class CartChangedException implements Exception {
  @override
  String toString() =>
      'Keranjang berubah. Tinjau ulang pesanan sebelum mengonfirmasi.';
}

class OrderService extends ChangeNotifier {
  static final OrderService _instance = OrderService._();
  factory OrderService() => _instance;
  OrderService._() {
    _store.addListener(notifyListeners);
  }
  final _store = LocalStorageService();
  bool _busy = false;
  bool get busy => _busy;
  List<OrderModel> get items {
    final orders = _store.read('orders').map(OrderModel.fromJson).toList();
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(orders);
  }

  List<OrderModel> get orders => items;
  static String fingerprint(List<CartItem> items) {
    final rows = items
        .map(
          (item) => {
            'id': item.drink.id,
            'name': item.drink.name,
            'image': item.drink.thumbnailUrl,
            'price': item.drink.price,
            'quantity': item.quantity,
          },
        )
        .toList();
    rows.sort((a, b) => (a['id'] as String).compareTo(b['id'] as String));
    return jsonEncode(rows);
  }

  Future<OrderModel> checkout({required String reviewedFingerprint}) async {
    if (_busy) throw StateError('Pesanan sedang disimpan.');
    _busy = true;
    notifyListeners();
    try {
      late OrderModel order;
      await _store.transaction((state) {
        final cart = CartService.decodeRows(state['cart'] as List);
        if (fingerprint(cart) != reviewedFingerprint) {
          throw CartChangedException();
        }
        if (cart.isEmpty) throw StateError('Keranjang masih kosong.');
        final now = DateTime.now().toUtc();
        final orders = state['orders'] as List;
        var id = 'FS-${now.microsecondsSinceEpoch}';
        while (orders.any((row) => row['id'] == id)) {
          id = '${id}1';
        }
        order = OrderModel(
          id: id,
          createdAt: now,
          items: cart
              .map(
                (item) => OrderItem(
                  drink: item.drink,
                  quantity: item.quantity,
                  unitPrice: item.drink.price,
                ),
              )
              .toList(),
        );
        orders.add(order.toJson());
        state['cart'] = <dynamic>[];
      });
      return order;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
