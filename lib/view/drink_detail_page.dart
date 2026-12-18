import 'package:flutter/material.dart';

import '../model/drink_model.dart';
import '../service/cart_service.dart';
import '../service/favorite_service.dart';
import '../service/drink_api_service.dart';
import '../theme/freshsip_theme.dart';
import '../widgets/state_widgets.dart';
import 'cart_page.dart';

/// Halaman detail minuman yang menampilkan foto besar, bahan-bahan,
/// instruksi pembuatan, harga simulasi, dan tombol tambah ke keranjang.
class DrinkDetailPage extends StatefulWidget {
  final String drinkId;
  final DrinkSummary? initialSummary;

  const DrinkDetailPage({
    super.key,
    required this.drinkId,
    this.initialSummary,
  });

  @override
  State<DrinkDetailPage> createState() => _DrinkDetailPageState();
}

class _DrinkDetailPageState extends State<DrinkDetailPage> {
  final DrinkApiService _apiService = DrinkApiService();
  late Future<DrinkDetail> _detailFuture;
  int _quantity = 1;
  bool _adding = false;
  bool _favoriting = false;

  Future<DrinkDetail> _loadDetail() async {
    final drink = await _apiService.getDrinkDetail(widget.drinkId);
    if (!drink.isNonAlcoholic || drink.id != widget.drinkId) {
      throw const ApiException(
        'Minuman ini tidak termasuk katalog nonalkohol FreshSip.',
      );
    }
    return drink;
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _favorite(DrinkSummary drink) async {
    if (_favoriting) return;
    setState(() => _favoriting = true);
    try {
      await FavoriteService().toggle(drink);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan favorit: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _favoriting = false);
    }
  }

  Future<void> _add(DrinkDetail drink) async {
    if (_adding) return;
    final quantity = _quantity;
    setState(() => _adding = true);
    try {
      await CartService().addItem(drink.toSummary(), quantity: quantity);
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$quantity × ${drink.name} ditambahkan ke keranjang!'),
          action: SnackBarAction(
            label: 'Lihat Keranjang',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartPage()),
              );
            },
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menambah minuman: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _detailFuture = _loadDetail();
  }

  void _retry() {
    setState(() {
      _detailFuture = _loadDetail();
    });
  }

  void _increment() {
    setState(() {
      if (_quantity < 99) _quantity++;
    });
  }

  void _decrement() {
    if (_quantity > 1) {
      setState(() {
        _quantity--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<DrinkDetail>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              appBar: AppBar(
                title: Text(widget.initialSummary?.name ?? 'Detail Minuman'),
              ),
              body: const LoadingView(
                message: 'Mengambil informasi bahan dan instruksi dari API...',
              ),
            );
          }

          if (snapshot.hasError) {
            return Scaffold(
              appBar: AppBar(title: const Text('Detail Minuman')),
              body: ErrorRetryView(
                message: snapshot.error.toString(),
                onRetry: _retry,
              ),
            );
          }

          if (!snapshot.hasData) {
            return Scaffold(
              appBar: AppBar(title: const Text('Detail Minuman')),
              body: EmptyStateView(
                title: 'Data Tidak Ditemukan',
                description:
                    'Informasi minuman ini tidak tersedia pada server API.',
                buttonText: 'Kembali',
                onButtonPressed: () => Navigator.of(context).pop(),
              ),
            );
          }

          final drink = snapshot.data!;
          return _buildContent(drink);
        },
      ),
    );
  }

  Widget _buildContent(DrinkDetail drink) {
    final totalPrice = drink.price * _quantity;

    return Scaffold(
      backgroundColor: FreshSipTheme.backgroundLight,
      body: CustomScrollView(
        slivers: [
          // Sliver AppBar dengan Foto Minuman Besar
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            elevation: 0,
            backgroundColor: FreshSipTheme.primaryMint,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.white.withAlpha(220),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: FreshSipTheme.textDark,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            actions: [
              ListenableBuilder(
                listenable: FavoriteService(),
                builder: (context, _) => IconButton(
                  tooltip: FavoriteService().contains(drink.id)
                      ? 'Hapus dari Favorit'
                      : 'Tambah ke Favorit',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withAlpha(220),
                  ),
                  onPressed: _favoriting
                      ? null
                      : () => _favorite(drink.toSummary()),
                  icon: Icon(
                    FavoriteService().contains(drink.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: FreshSipTheme.accentOrange,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ListenableBuilder(
                  listenable: CartService(),
                  builder: (context, _) {
                    final count = CartService().totalItemCount;
                    return Stack(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.white.withAlpha(220),
                          child: IconButton(
                            icon: const Icon(
                              Icons.shopping_bag_outlined,
                              color: FreshSipTheme.textDark,
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const CartPage(),
                                ),
                              );
                            },
                          ),
                        ),
                        if (count > 0)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: FreshSipTheme.accentOrange,
                                shape: BoxShape.circle,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 18,
                                minHeight: 18,
                              ),
                              child: Text(
                                count > 99 ? '99+' : '$count',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  drink.thumbnailUrl.isNotEmpty
                      ? Image.network(
                          drink.thumbnailUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              color: FreshSipTheme.primaryMintLight,
                              child: const Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    FreshSipTheme.primaryMint,
                                  ),
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: FreshSipTheme.primaryMintLight,
                              child: const Center(
                                child: Icon(
                                  Icons.local_cafe_rounded,
                                  size: 64,
                                  color: FreshSipTheme.primaryMint,
                                ),
                              ),
                            );
                          },
                        )
                      : Container(
                          color: FreshSipTheme.primaryMintLight,
                          child: const Center(
                            child: Icon(
                              Icons.local_cafe_rounded,
                              size: 64,
                              color: FreshSipTheme.primaryMint,
                            ),
                          ),
                        ),
                  // Gradient bayangan agar AppBar terbaca
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withAlpha(90),
                            Colors.transparent,
                            Colors.black.withAlpha(80),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Konten Informasi Minuman
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge Kategori & Non-Alcoholic
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: FreshSipTheme.primaryMintLight,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: FreshSipTheme.primaryMint.withAlpha(60),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: FreshSipTheme.primaryMint,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              drink.alcoholic,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: FreshSipTheme.primaryMintDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: FreshSipTheme.cardBorder),
                        ),
                        child: Text(
                          drink.category,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: FreshSipTheme.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Nama Minuman
                  Text(
                    drink.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: FreshSipTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Jenis Gelas
                  Row(
                    children: [
                      const Icon(
                        Icons.wine_bar_rounded,
                        size: 16,
                        color: FreshSipTheme.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Penyajian: ${drink.glass.isEmpty ? 'Tidak tersedia' : drink.glass}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: FreshSipTheme.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Kotak Harga Simulasi
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: FreshSipTheme.cardBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Harga Satuan',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: FreshSipTheme.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formatRupiah(drink.price),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: FreshSipTheme.accentWarm,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: FreshSipTheme.accentWarm.withAlpha(25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            '*Data Harga Simulasi',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: FreshSipTheme.accentWarm,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Bagian Bahan-bahan (Ingredients)
                  const Text(
                    'Bahan-bahan (Ingredients)',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: FreshSipTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (drink.ingredients.isEmpty)
                    const Text(
                      'Bahan tidak dirinci pada respons API.',
                      style: TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: FreshSipTheme.textMuted,
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: drink.ingredients.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final ing = drink.ingredients[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: FreshSipTheme.cardBorder),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: FreshSipTheme.primaryMintLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: FreshSipTheme.primaryMintDark,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  ing.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: FreshSipTheme.textDark,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: FreshSipTheme.backgroundLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  ing.measure,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: FreshSipTheme.textMuted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 24),

                  // Bagian Cara Pembuatan / Instruksi
                  const Text(
                    'Instruksi Penyajian',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: FreshSipTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: FreshSipTheme.cardBorder),
                    ),
                    child: Text(
                      drink.instructions,
                      style: const TextStyle(
                        fontSize: 14,
                        color: FreshSipTheme.textDark,
                        height: 1.5,
                      ),
                    ),
                  ),

                  // Jarak ekstra di bawah agar tidak tertutup Bottom Bar
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom Bar Pemesanan
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Pengatur Jumlah (Quantity)
              Container(
                decoration: BoxDecoration(
                  color: FreshSipTheme.backgroundLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: FreshSipTheme.cardBorder),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 18),
                      color: _quantity > 1
                          ? FreshSipTheme.textDark
                          : FreshSipTheme.textHint,
                      onPressed: !_adding && _quantity > 1 ? _decrement : null,
                    ),
                    Text(
                      '$_quantity',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: FreshSipTheme.textDark,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 18),
                      color: FreshSipTheme.textDark,
                      onPressed: !_adding && _quantity < 99 ? _increment : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),

              // Tombol Tambah ke Keranjang
              Expanded(
                child: ElevatedButton(
                  onPressed: _adding ? null : () => _add(drink),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_shopping_cart_rounded, size: 20),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _adding
                              ? 'Menyimpan…'
                              : 'Tambah • ${formatRupiah(totalPrice)}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
