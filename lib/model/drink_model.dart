// Model untuk data minuman FreshSip
// Sumber data: TheCocktailDB API
//
// Catatan: TheCocktailDB tidak menyediakan data harga atau transaksi.
// Nilai harga merupakan data simulasi lokal untuk keperluan praktikum.

int calculateSimulatedPrice(String id) {
  final num = int.tryParse(id) ?? 0;
  return 18000 + ((num % 9) * 2000);
}

String formatRupiah(int amount) {
  final str = amount.toString();
  final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
  final formatted = str.replaceAllMapped(reg, (m) => '${m[1]}.');
  return 'Rp $formatted';
}

String _text(dynamic value) {
  if (value is! String && value is! num) return '';
  final text = value.toString().trim();
  return text.toLowerCase() == 'null' ? '' : text;
}

/// Status kosong atau tidak dikenal tidak pernah dianggap nonalkohol.
bool isNonAlcoholicStatus(String status) =>
    status.trim().toLowerCase().replaceAll(RegExp(r'[_\-\s]+'), ' ') ==
    'non alcoholic';

/// Ringkasan minuman untuk daftar katalog dan rekomendasi
class DrinkSummary {
  final String id;
  final String name;
  final String thumbnailUrl;
  final int price;

  const DrinkSummary({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    required this.price,
  });

  factory DrinkSummary.fromJson(Map<String, dynamic> json) {
    final id = _text(json['idDrink']);
    final rawName = _text(json['strDrink']);
    final name = rawName.isEmpty ? 'Minuman Tanpa Nama' : rawName;
    final thumb = _text(json['strDrinkThumb']);

    return DrinkSummary(
      id: id,
      name: name,
      thumbnailUrl: thumb,
      price: calculateSimulatedPrice(id),
    );
  }

  Map<String, dynamic> toJson() {
    return {'idDrink': id, 'strDrink': name, 'strDrinkThumb': thumbnailUrl};
  }
}

/// Model pasangan bahan dan takaran minuman
class DrinkIngredient {
  final String name;
  final String measure;

  const DrinkIngredient({required this.name, required this.measure});
}

/// Detail lengkap minuman berdasarkan endpoint lookup TheCocktailDB
class DrinkDetail {
  final String id;
  final String name;
  final String thumbnailUrl;
  final String category;
  final String alcoholic;
  final String glass;
  final String instructions;
  final List<DrinkIngredient> ingredients;
  final int price;

  const DrinkDetail({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    required this.category,
    required this.alcoholic,
    required this.glass,
    required this.instructions,
    required this.ingredients,
    required this.price,
  });

  factory DrinkDetail.fromJson(Map<String, dynamic> json) {
    final id = _text(json['idDrink']);
    final rawName = _text(json['strDrink']);
    final name = rawName.isEmpty ? 'Minuman Tanpa Nama' : rawName;
    final thumb = _text(json['strDrinkThumb']);
    final cat = _text(json['strCategory']);
    final alc = _text(json['strAlcoholic']);
    final glass = _text(json['strGlass']);
    final instructions = _text(json['strInstructions']);

    final ingredientsList = <DrinkIngredient>[];
    for (int i = 1; i <= 15; i++) {
      final ing = _text(json['strIngredient$i']);
      final mea = _text(json['strMeasure$i']);
      if (ing.isNotEmpty) {
        ingredientsList.add(DrinkIngredient(name: ing.trim(), measure: mea));
      }
    }

    return DrinkDetail(
      id: id,
      name: name,
      thumbnailUrl: thumb,
      category: cat,
      alcoholic: alc,
      glass: glass,
      instructions: instructions,
      ingredients: List.unmodifiable(ingredientsList),
      price: calculateSimulatedPrice(id),
    );
  }

  bool get isNonAlcoholic => isNonAlcoholicStatus(alcoholic);

  Map<String, dynamic> toJson() => {
    ...toSummary().toJson(),
    'strCategory': category,
    'strAlcoholic': alcoholic,
    'strGlass': glass,
    'strInstructions': instructions,
    for (var i = 0; i < ingredients.length; i++)
      'strIngredient${i + 1}': ingredients[i].name,
    for (var i = 0; i < ingredients.length; i++)
      'strMeasure${i + 1}': ingredients[i].measure,
  };

  DrinkSummary toSummary() {
    return DrinkSummary(
      id: id,
      name: name,
      thumbnailUrl: thumbnailUrl,
      price: price,
    );
  }
}

/// Model item di dalam keranjang belanja simulasi
class CartItem {
  final DrinkSummary drink;
  int quantity;

  CartItem({required this.drink, this.quantity = 1});

  int get subtotal => drink.price * quantity;
}
