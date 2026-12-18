import 'drink_model.dart';

class OrderItem {
  final DrinkSummary drink;
  final int quantity;
  final int unitPrice;
  const OrderItem({
    required this.drink,
    required this.quantity,
    required this.unitPrice,
  });
  int get subtotal => unitPrice * quantity;
  Map<String, dynamic> toJson() => {
    'drink': drink.toJson(),
    'quantity': quantity,
    'unitPrice': unitPrice,
  };
  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final quantity = json['quantity'];
    final price = json['unitPrice'];
    if (quantity is! int ||
        quantity < 1 ||
        quantity > 99 ||
        price is! int ||
        price <= 0 ||
        json['drink'] is! Map) {
      throw const FormatException('Rincian pesanan tidak valid.');
    }
    final summary = DrinkSummary.fromJson(
      Map<String, dynamic>.from(json['drink'] as Map),
    );
    if (summary.id.isEmpty) {
      throw const FormatException('ID pesanan tidak valid.');
    }
    return OrderItem(
      drink: DrinkSummary(
        id: summary.id,
        name: summary.name,
        thumbnailUrl: summary.thumbnailUrl,
        price: price,
      ),
      quantity: quantity,
      unitPrice: price,
    );
  }
}

class OrderModel {
  final String id;
  final DateTime createdAt;
  final List<OrderItem> items;
  OrderModel({
    required this.id,
    required this.createdAt,
    required List<OrderItem> items,
  }) : items = List.unmodifiable(items);
  int get totalItemCount => items.fold(0, (sum, item) => sum + item.quantity);
  int get total => items.fold(0, (sum, item) => sum + item.subtotal);
  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'items': items.map((item) => item.toJson()).toList(),
  };
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final date = json['createdAt'] is String
        ? DateTime.tryParse(json['createdAt'] as String)
        : null;
    if (id is! String ||
        id.isEmpty ||
        date == null ||
        json['items'] is! List ||
        (json['items'] as List).isEmpty) {
      throw const FormatException('Data pesanan tidak valid.');
    }
    return OrderModel(
      id: id,
      createdAt: date,
      items: (json['items'] as List)
          .map(
            (row) => OrderItem.fromJson(Map<String, dynamic>.from(row as Map)),
          )
          .toList(),
    );
  }
}

String formatOrderDate(DateTime value) {
  final local = value.toLocal();
  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  String two(int n) => n.toString().padLeft(2, '0');
  return '${local.day} ${months[local.month - 1]} ${local.year}, ${two(local.hour)}:${two(local.minute)} (lokal)';
}
