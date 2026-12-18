import 'package:flutter/material.dart';

import '../model/drink_model.dart';
import '../model/order_model.dart';
import '../service/order_service.dart';
import '../theme/freshsip_theme.dart';
import '../widgets/drink_image.dart';

class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FreshSipTheme.backgroundLight,
    appBar: AppBar(title: const Text('Riwayat Pesanan Simulasi')),
    body: ListenableBuilder(
      listenable: OrderService(),
      builder: (context, _) {
        final orders = OrderService().items;
        if (orders.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Belum ada pesanan simulasi. Pesanan yang dikonfirmasi akan tersimpan di perangkat ini.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            return Card(
              child: ListTile(
                isThreeLine: true,
                leading: const Icon(
                  Icons.receipt_long,
                  color: FreshSipTheme.primaryMint,
                ),
                title: Text(order.id),
                subtitle: Text(
                  '${formatOrderDate(order.createdAt)}\n${order.totalItemCount} porsi • ${formatRupiah(order.total)} • Simulasi',
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderDetailPage(order: order),
                  ),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}

class OrderDetailPage extends StatelessWidget {
  final OrderModel order;
  const OrderDetailPage({super.key, required this.order});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FreshSipTheme.backgroundLight,
    appBar: AppBar(title: const Text('Detail Pesanan Simulasi')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(Icons.task_alt, size: 64, color: FreshSipTheme.primaryMint),
        const SizedBox(height: 12),
        Text(
          order.id,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(formatOrderDate(order.createdAt)),
        const SizedBox(height: 16),
        const Text(
          'Simulasi edukasi. Tidak ada pembayaran atau pengiriman sungguhan. Harga dan minuman berikut merupakan snapshot saat pemesanan.',
        ),
        const SizedBox(height: 16),
        for (final item in order.items)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: DrinkImage(imageUrl: item.drink.thumbnailUrl),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.drink.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${item.quantity} × ${formatRupiah(item.unitPrice)}',
                        ),
                        Text(formatRupiah(item.subtotal)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        Text(
          'Total Simulasi: ${formatRupiah(order.total)}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: FreshSipTheme.accentWarm,
          ),
        ),
        Text('${order.totalItemCount} porsi minuman'),
      ],
    ),
  );
}
