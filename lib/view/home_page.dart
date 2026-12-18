import 'package:flutter/material.dart';

import '../model/drink_model.dart';
import '../service/cart_service.dart';
import '../service/drink_api_service.dart';
import '../theme/freshsip_theme.dart';
import '../widgets/drink_card.dart';
import '../widgets/state_widgets.dart';
import 'cart_page.dart';
import 'drink_detail_page.dart';
import 'drink_list_page.dart';

class HomePage extends StatefulWidget {
  final ValueChanged<String?>? onExplore;
  final VoidCallback? onCart;
  final DrinkApiService? apiService;
  const HomePage({super.key, this.onExplore, this.onCart, this.apiService});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final DrinkApiService _api;
  late Future<List<String>> _categories;
  late Future<List<DrinkSummary>> _recommendations;
  late Future<DrinkDetail> _random;
  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? DrinkApiService();
    _categories = _api.getCategories();
    _recommendations = _api.getNonAlcoholicDrinks();
    _random = _api.getRandomNonAlcoholicDrink();
  }

  @override
  void dispose() {
    if (widget.apiService == null) _api.dispose();
    super.dispose();
  }

  void _shuffleDrink() {
    final random = _api.getRandomNonAlcoholicDrink();
    // FutureBuilder baru berlangganan saat frame berikutnya. Tangani error
    // awal juga agar kegagalan cepat tidak menjadi error async tak tertangani.
    // Future aslinya tetap diberikan ke builder untuk menampilkan tombol retry.
    random.ignore();
    setState(() {
      _random = random;
    });
  }

  void _explore([String? query]) {
    if (widget.onExplore != null) {
      widget.onExplore!(query);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DrinkListPage(initialSearchKeyword: query ?? ''),
      ),
    );
  }

  void _open(DrinkSummary drink) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => DrinkDetailPage(drinkId: drink.id, initialSummary: drink),
    ),
  );
  Future<void> _refresh() async {
    final categories = _api.getCategories();
    final recommendations = _api.getNonAlcoholicDrinks();
    final random = _api.getRandomNonAlcoholicDrink();
    setState(() {
      _categories = categories;
      _recommendations = recommendations;
      _random = random;
    });
    // FutureBuilders display the individual errors independently.
    await Future.wait<void>([
      categories.then<void>((_) {}, onError: (Object _, StackTrace stack) {}),
      recommendations.then<void>(
        (_) {},
        onError: (Object _, StackTrace stack) {},
      ),
      random.then<void>((_) {}, onError: (Object _, StackTrace stack) {}),
    ]);
  }

  Widget _heading(String title) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 12),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(fontWeight: FontWeight.w800),
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      centerTitle: false,
      title: const Text(
        'FreshSip',
        style: TextStyle(
          color: FreshSipTheme.primaryMintDark,
          fontWeight: FontWeight.w800,
        ),
      ),
      actions: [
        ListenableBuilder(
          listenable: CartService(),
          builder: (context, _) => IconButton(
            tooltip: 'Keranjang simulasi (${CartService().totalItemCount})',
            onPressed:
                widget.onCart ??
                () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const CartPage())),
            icon: Badge(
              isLabelVisible: CartService().totalItemCount > 0,
              label: Text('${CartService().totalItemCount}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
        ),
      ],
    ),
    body: RefreshIndicator(
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: FreshSipTheme.primaryMintLight,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.eco_outlined,
                    color: FreshSipTheme.primaryMintDark,
                    size: 36,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Segarkan harimu,\nsatu teguk lagi.',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: FreshSipTheme.primaryMintDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Jelajahi resep minuman non-alkohol dari TheCocktailDB. Simpan favorit dan susun pesanan simulasimu.',
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => _explore(),
                    child: const Text('Jelajahi katalog →'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              readOnly: true,
              onTap: () => _explore(),
              decoration: const InputDecoration(
                hintText: 'Cari minuman segar…',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            _heading('Jelajahi kategori'),
            FutureBuilder<List<String>>(
              future: _categories,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingView(message: 'Memuat kategori…');
                }
                if (snapshot.hasError) {
                  return ErrorRetryView(
                    message: snapshot.error.toString(),
                    onRetry: () =>
                        setState(() => _categories = _api.getCategories()),
                  );
                }
                final categories = snapshot.data ?? [];
                if (categories.isEmpty) {
                  return const Text('Belum ada kategori dari server.');
                }
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categories
                      .map(
                        (category) => ActionChip(
                          avatar: const Icon(
                            Icons.local_drink_outlined,
                            size: 18,
                          ),
                          label: Text(category),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  DrinkListPage(initialCategory: category),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
            _heading('Coba sesuatu yang baru'),
            const Text('Pilihan acak non-alkohol dari katalog.'),
            const SizedBox(height: 12),
            FutureBuilder<DrinkDetail>(
              future: _random,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingView(
                    message: 'Mencari inspirasi minuman…',
                  );
                }
                if (snapshot.hasError) {
                  return ErrorRetryView(
                    message: snapshot.error.toString(),
                    onRetry: _shuffleDrink,
                  );
                }
                final drink = snapshot.data;
                if (drink == null) {
                  return const Text('Minuman acak belum tersedia.');
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: DrinkCard(
                        drink: drink.toSummary(),
                        onTap: () => _open(drink.toSummary()),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      drink.category.isEmpty
                          ? 'Kategori tidak tersedia'
                          : drink.category,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      drink.instructions.isEmpty
                          ? 'Buka detail untuk melihat informasi resep yang tersedia.'
                          : drink.instructions,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _shuffleDrink,
                      icon: const Icon(Icons.shuffle),
                      label: const Text('Acak lagi'),
                    ),
                  ],
                );
              },
            ),
            _heading('Pilihan dari katalog'),
            const Text(
              'Kenali beberapa resep yang tersedia. Bukan peringkat popularitas.',
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<DrinkSummary>>(
              future: _recommendations,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingView();
                }
                if (snapshot.hasError) {
                  return ErrorRetryView(
                    message: snapshot.error.toString(),
                    onRetry: () => setState(
                      () => _recommendations = _api.getNonAlcoholicDrinks(),
                    ),
                  );
                }
                final drinks = snapshot.data ?? [];
                if (drinks.isEmpty) {
                  return const EmptyStateView(
                    title: 'Katalog masih kosong',
                    description: 'Belum ada data minuman dari server.',
                  );
                }
                return DrinkCardGrid(
                  drinks: drinks.take(6).toList(),
                  onTap: _open,
                );
              },
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => _explore(),
              child: const Text('Lihat seluruh katalog →'),
            ),
            const SizedBox(height: 20),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'UTS Mobile Programming C\nData resep: TheCocktailDB API. Harga dan pemesanan hanya simulasi praktikum, bukan transaksi nyata.',
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    ),
  );
}
