import 'package:flutter/material.dart';

import '../model/drink_model.dart';
import '../service/cart_service.dart';
import '../service/favorite_service.dart';
import 'drink_image.dart';

class DrinkCard extends StatefulWidget {
  final DrinkSummary drink;
  final VoidCallback onTap;
  const DrinkCard({super.key, required this.drink, required this.onTap});
  @override
  State<DrinkCard> createState() => _DrinkCardState();
}

class _DrinkCardState extends State<DrinkCard> {
  bool _adding = false;
  bool _saving = false;
  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _add() async {
    setState(() => _adding = true);
    try {
      await CartService().addItem(widget.drink, quantity: 1);
      _message('${widget.drink.name} ditambahkan ke keranjang simulasi.');
    } catch (_) {
      _message('Gagal menyimpan keranjang. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _favorite() async {
    setState(() => _saving = true);
    try {
      await FavoriteService().toggle(widget.drink);
    } catch (_) {
      _message('Gagal menyimpan favorit. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.15,
                  child: DrinkImage(
                    imageUrl: widget.drink.thumbnailUrl,
                    semanticLabel: widget.drink.name,
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: ListenableBuilder(
                    listenable: FavoriteService(),
                    builder: (context, _) {
                      final saved = FavoriteService().contains(widget.drink.id);
                      return IconButton.filledTonal(
                        tooltip: saved
                            ? 'Hapus dari favorit'
                            : 'Simpan favorit',
                        onPressed: _saving ? null : _favorite,
                        icon: Icon(
                          saved ? Icons.favorite : Icons.favorite_border,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Non-alkohol',
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.drink.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatRupiah(widget.drink.price),
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Harga simulasi',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonal(
                      onPressed: _adding ? null : _add,
                      child: Text(_adding ? 'Menyimpan…' : '+ Keranjang'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Intrinsic-height cards adapt to narrow screens and enlarged text.
class DrinkCardGrid extends StatelessWidget {
  final List<DrinkSummary> drinks;
  final ValueChanged<DrinkSummary> onTap;
  const DrinkCardGrid({super.key, required this.drinks, required this.onTap});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final minWidth = MediaQuery.textScalerOf(context).scale(1) > 1.3
          ? 230.0
          : 155.0;
      final columns = ((constraints.maxWidth + 12) / (minWidth + 12))
          .floor()
          .clamp(1, 4);
      final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: drinks
            .map(
              (drink) => SizedBox(
                width: width,
                child: DrinkCard(
                  key: ValueKey(drink.id),
                  drink: drink,
                  onTap: () => onTap(drink),
                ),
              ),
            )
            .toList(),
      );
    },
  );
}
