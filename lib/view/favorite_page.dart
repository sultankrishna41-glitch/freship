import 'package:flutter/material.dart';

import '../service/favorite_service.dart';
import '../widgets/drink_card.dart';
import '../widgets/state_widgets.dart';
import 'drink_detail_page.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Favorit saya')),
    body: ListenableBuilder(
      listenable: FavoriteService(),
      builder: (context, _) {
        final drinks = FavoriteService().items;
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: drinks.isEmpty
              ? const EmptyStateView(
                  icon: Icons.favorite_border,
                  title: 'Belum ada favorit',
                  description: 'Ketuk ikon hati pada minuman di katalog untuk menyimpannya di sini.',
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${drinks.length} minuman tersimpan',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    DrinkCardGrid(
                      drinks: drinks,
                      onTap: (drink) => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DrinkDetailPage(
                            drinkId: drink.id,
                            initialSummary: drink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    ),
  );
}
