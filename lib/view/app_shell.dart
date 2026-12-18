import 'package:flutter/material.dart';

import '../service/local_storage_service.dart';
import '../service/cart_service.dart';
import '../widgets/state_widgets.dart';
import 'home_page.dart';
import 'drink_list_page.dart';
import 'favorite_page.dart';
import 'cart_page.dart';
import 'order_history_page.dart';

class StorageGate extends StatefulWidget {
  const StorageGate({super.key});
  @override
  State<StorageGate> createState() => _StorageGateState();
}

class _StorageGateState extends State<StorageGate> {
  late Future<void> _loading;
  @override
  void initState() {
    super.initState();
    _loading = LocalStorageService().initialize();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _loading,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Scaffold(
          body: SingleChildScrollView(
            child: SafeArea(
              child: ErrorRetryView(
                message:
                    'Data lokal belum bisa dibuka. Data lama tidak dihapus. ${snapshot.error}',
                onRetry: () => setState(() {
                  _loading = LocalStorageService().initialize();
                }),
              ),
            ),
          ),
        );
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(
          body: LoadingView(message: 'Membuka FreshSip...'),
        );
      }
      return const AppShell();
    },
  );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  int _exploreVersion = 0;
  String _query = '';
  void _explore(String? query) => setState(() {
    _query = query ?? '';
    _exploreVersion++;
    _index = 1;
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _index,
      children: [
        HomePage(
          onExplore: _explore,
          onCart: () => setState(() {
            _index = 3;
          }),
        ),
        DrinkListPage(
          key: ValueKey(_exploreVersion),
          initialSearchKeyword: _query,
        ),
        const FavoritePage(),
        CartPage(onExplore: () => _explore(null)),
      ],
    ),
    floatingActionButton: _index == 0
        ? FloatingActionButton.small(
            tooltip: 'Riwayat pesanan simulasi',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const OrderHistoryPage()),
            ),
            child: const Icon(Icons.receipt_long_outlined),
          )
        : null,
    bottomNavigationBar: ListenableBuilder(
      listenable: CartService(),
      builder: (context, _) => NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() {
          _index = value;
        }),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Jelajahi',
          ),
          const NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: CartService().totalItemCount > 0,
              label: Text('${CartService().totalItemCount}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            label: 'Keranjang',
          ),
        ],
      ),
    ),
  );
}
