import 'package:flutter/material.dart';

import '../model/drink_model.dart';
import '../service/cart_service.dart';
import '../theme/freshsip_theme.dart';
import '../widgets/drink_image.dart';
import 'checkout_page.dart';
import 'order_history_page.dart';

class CartPage extends StatefulWidget {
  final VoidCallback? onExplore;
  const CartPage({super.key, this.onExplore});
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final cart = CartService();
  bool _busy = false;
  Future<void> _change(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui keranjang: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clear() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kosongkan Keranjang?'),
        content: const Text(
          'Semua minuman di keranjang simulasi akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Kosongkan'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) await _change(cart.clear);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: cart,
    builder: (context, _) {
      final items = cart.items;
      return Scaffold(
        backgroundColor: FreshSipTheme.backgroundLight,
        appBar: AppBar(
          title: const Text('Keranjang Simulasi'),
          actions: [
            IconButton(
              tooltip: 'Riwayat Pesanan',
              onPressed: _busy
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OrderHistoryPage(),
                      ),
                    ),
              icon: const Icon(Icons.receipt_long_outlined),
            ),
            IconButton(
              tooltip: 'Kosongkan Keranjang',
              onPressed: _busy || items.isEmpty ? null : _clear,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
          ],
        ),
        body: items.isEmpty
            ? Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.remove_shopping_cart_outlined,
                        size: 64,
                        color: FreshSipTheme.primaryMint,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Keranjang Masih Kosong',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Pilih minuman segar FreshSip untuk mulai memesan.',
                      ),
                      TextButton(
                        onPressed:
                            widget.onExplore ??
                            () => Navigator.maybePop(context),
                        child: const Text('Mulai Pilih Minuman'),
                      ),
                    ],
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Simulasi edukasi — harga lokal, tanpa pembayaran atau transaksi keuangan sungguhan.',
                      ),
                    ),
                  ),
                  for (final item in items)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: SizedBox(
                                    width: 70,
                                    height: 70,
                                    child: DrinkImage(
                                      imageUrl: item.drink.thumbnailUrl,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.drink.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${formatRupiah(item.drink.price)} / porsi',
                                      ),
                                      Text(
                                        'Subtotal: ${formatRupiah(item.subtotal)}',
                                        style: const TextStyle(
                                          color: FreshSipTheme.primaryMintDark,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              children: [
                                IconButton(
                                  tooltip: 'Kurangi jumlah',
                                  onPressed: _busy || item.quantity <= 1
                                      ? null
                                      : () => _change(
                                          () => cart.updateQuantity(
                                            item.drink.id,
                                            item.quantity - 1,
                                          ),
                                        ),
                                  icon: const Icon(Icons.remove),
                                ),
                                Text('${item.quantity}'),
                                IconButton(
                                  tooltip: 'Tambah jumlah (maksimal 99)',
                                  onPressed: _busy || item.quantity >= 99
                                      ? null
                                      : () => _change(
                                          () => cart.updateQuantity(
                                            item.drink.id,
                                            item.quantity + 1,
                                          ),
                                        ),
                                  icon: const Icon(Icons.add),
                                ),
                                TextButton.icon(
                                  onPressed: _busy
                                      ? null
                                      : () => _change(
                                          () => cart.removeItem(item.drink.id),
                                        ),
                                  icon: const Icon(Icons.delete_outline),
                                  label: const Text('Hapus'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    'Total ${cart.totalItemCount} porsi',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    formatRupiah(cart.subtotal),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: FreshSipTheme.accentWarm,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _busy
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CheckoutPage(),
                            ),
                          ),
                    child: Text(
                      _busy ? 'Menyimpan…' : 'Tinjau Pesanan (Simulasi)',
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
      );
    },
  );
}
