import 'dart:async';

import 'package:flutter/material.dart';

import '../model/drink_model.dart';
import '../service/drink_api_service.dart';
import '../widgets/drink_card.dart';
import '../widgets/state_widgets.dart';
import 'drink_detail_page.dart';
import 'cart_page.dart';

class DrinkListPage extends StatefulWidget {
  final String? initialSearchKeyword;
  final String? initialCategory;
  final DrinkApiService? apiService;
  const DrinkListPage({
    super.key,
    this.initialSearchKeyword = '',
    this.initialCategory,
    this.apiService,
  });
  @override
  State<DrinkListPage> createState() => _DrinkListPageState();
}

class _DrinkListPageState extends State<DrinkListPage> {
  late final DrinkApiService _api;
  late final TextEditingController _search;
  late Future<List<String>> _categories;
  String? _category;
  Timer? _debounce;
  int _generation = 0;
  bool _loading = true;
  Object? _error;
  List<DrinkSummary> _drinks = [];
  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? DrinkApiService();
    _search = TextEditingController(text: widget.initialSearchKeyword ?? '');
    _category = widget.initialCategory;
    _categories = _api.getCategories();
    _load();
  }

  @override
  void didUpdateWidget(covariant DrinkListPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSearchKeyword != oldWidget.initialSearchKeyword ||
        widget.initialCategory != oldWidget.initialCategory) {
      _search.text = widget.initialSearchKeyword ?? '';
      _category = widget.initialCategory;
      _load();
    }
  }

  Future<void> _load() async {
    _debounce?.cancel();
    final generation = ++_generation;
    final query = _search.text.trim();
    final category = _category;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      List<DrinkSummary> result;
      if (query.isNotEmpty && category != null) {
        final lists = await Future.wait([
          _api.searchDrinks(query),
          _api.getDrinksByCategory(category),
        ]);
        final ids = lists[1].map((drink) => drink.id).toSet();
        result = lists[0].where((drink) => ids.contains(drink.id)).toList();
      } else if (category != null) {
        result = await _api.getDrinksByCategory(category);
      } else if (query.isNotEmpty) {
        result = await _api.searchDrinks(query);
      } else {
        result = await _api.getNonAlcoholicDrinks();
      }
      if (!mounted || generation != _generation) return;
      setState(() {
        _drinks = result;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  void _changed(String _) {
    _debounce?.cancel();
    ++_generation; // Invalidate in-flight requests before the debounce fires.
    setState(() {
      _loading = true;
      _error = null;
    });
    _debounce = Timer(const Duration(milliseconds: 400), _load);
  }

  void _open(DrinkSummary drink) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => DrinkDetailPage(drinkId: drink.id, initialSummary: drink),
    ),
  );
  @override
  void dispose() {
    ++_generation;
    _debounce?.cancel();
    _search.dispose();
    if (widget.apiService == null) _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Jelajahi minuman'),
      actions: [
        IconButton(
          tooltip: 'Keranjang simulasi',
          onPressed: () =>
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const CartPage())),
          icon: const Icon(Icons.shopping_bag_outlined),
        ),
      ],
    ),
    body: RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _search,
              onChanged: _changed,
              onSubmitted: (_) => _load(),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari nama minuman…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        onPressed: () {
                          _search.clear();
                          _load();
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
            const SizedBox(height: 14),
            FutureBuilder<List<String>>(
              future: _categories,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return ErrorRetryView(
                    message: 'Kategori gagal dimuat. ${snapshot.error}',
                    onRetry: () =>
                        setState(() => _categories = _api.getCategories()),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LinearProgressIndicator();
                }
                final categories = snapshot.data ?? [];
                return Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      label: const Text('Semua kategori'),
                      selected: _category == null,
                      onSelected: (_) {
                        setState(() => _category = null);
                        _load();
                      },
                    ),
                    ...categories.map(
                      (category) => ChoiceChip(
                        label: Text(category),
                        selected: _category == category,
                        onSelected: (_) {
                          setState(() => _category = category);
                          _load();
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            if (_loading)
              const LoadingView(message: 'Memuat katalog non-alkohol…')
            else if (_error != null)
              ErrorRetryView(message: _error.toString(), onRetry: _load)
            else if (_drinks.isEmpty)
              EmptyStateView(
                icon: Icons.search_off,
                title: 'Minuman tidak ditemukan',
                description: 'Coba kata kunci atau kategori lain.',
                buttonText: 'Reset pencarian',
                onButtonPressed: () {
                  _search.clear();
                  _category = null;
                  _load();
                },
              )
            else ...[
              Text(
                '${_drinks.length} minuman non-alkohol',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 12),
              DrinkCardGrid(drinks: _drinks, onTap: _open),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    ),
  );
}
