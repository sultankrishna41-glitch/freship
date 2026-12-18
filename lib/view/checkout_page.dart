import 'package:flutter/material.dart';

import '../model/drink_model.dart';
import '../service/cart_service.dart';
import '../service/order_service.dart';
import '../theme/freshsip_theme.dart';
import 'order_history_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late List<CartItem> _review;
  late String _fingerprint;
  bool _busy = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    _review = CartService().items;
    _fingerprint = OrderService.fingerprint(_review);
    _error = null;
  }

  Future<void> _confirm() async {
    if (_busy || OrderService().busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final order = await OrderService().checkout(
        reviewedFingerprint: _fingerprint,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PopScope(
          canPop: false,
          child: AlertDialog(
            scrollable: true,
            title: const Text('Pesanan Simulasi Berhasil!'),
            content: Text(
              '${order.totalItemCount} porsi senilai ${formatRupiah(order.total)} telah tersimpan. Tidak ada pembayaran sungguhan.',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Lihat Pesanan'),
              ),
            ],
          ),
        ),
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OrderDetailPage(order: order)),
      );
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([CartService(), OrderService()]),
    builder: (context, _) {
      final changed =
          _fingerprint != OrderService.fingerprint(CartService().items);
      final disabled = _busy || OrderService().busy;
      final total = _review.fold<int>(0, (sum, item) => sum + item.subtotal);
      return PopScope(
        canPop: !disabled,
        child: Scaffold(
          backgroundColor: FreshSipTheme.backgroundLight,
          appBar: AppBar(
            title: const Text('Tinjau Pesanan Simulasi'),
            automaticallyImplyLeading: !disabled,
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Periksa minuman, jumlah, dan harga sebelum mengonfirmasi.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Simulasi edukasi FreshSip — tidak ada pembayaran sungguhan.',
              ),
              const SizedBox(height: 16),
              for (final item in _review)
                Card(
                  child: ListTile(
                    title: Text(item.drink.name),
                    subtitle: Text(
                      '${item.quantity} × ${formatRupiah(item.drink.price)} = ${formatRupiah(item.subtotal)}',
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                'Total Simulasi: ${formatRupiah(total)}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: FreshSipTheme.accentWarm,
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: FreshSipTheme.errorRed),
                  ),
                ),
              if (changed)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Keranjang berubah. Tinjau ulang rincian terbaru sebelum mengonfirmasi.',
                  ),
                ),
              if (changed)
                OutlinedButton(
                  onPressed: disabled ? null : () => setState(_refresh),
                  child: const Text('Tinjau Ulang Keranjang'),
                ),
              if (_review.isEmpty) const Text('Keranjang masih kosong.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: disabled || changed || _review.isEmpty
                    ? null
                    : _confirm,
                child: Text(
                  disabled
                      ? 'Menyimpan Pesanan…'
                      : 'Konfirmasi Pesanan (Simulasi)',
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
