import 'package:flutter_test/flutter_test.dart';
import 'package:uts_app/model/drink_model.dart';

void main() {
  group('Pengujian Model Minuman (DrinkModel)', () {
    test('calculateSimulatedPrice menghasilkan harga deterministik dan konsisten', () {
      final price1 = calculateSimulatedPrice('12560');
      final price2 = calculateSimulatedPrice('12560');
      expect(price1, equals(price2));
      expect(price1, greaterThanOrEqualTo(18000));
      expect(price1, lessThanOrEqualTo(34000));
    });

    test('formatRupiah memformat bilangan ribuan dengan benar', () {
      expect(formatRupiah(18000), equals('Rp 18.000'));
      expect(formatRupiah(24500), equals('Rp 24.500'));
      expect(formatRupiah(100000), equals('Rp 100.000'));
    });

    test('DrinkSummary.fromJson mengurai JSON TheCocktailDB dengan tepat', () {
      final json = {
        'idDrink': '12560',
        'strDrink': 'Afterglow',
        'strDrinkThumb': 'https://www.thecocktaildb.com/images/media/drink/vuquyv1468876052.jpg',
      };

      final summary = DrinkSummary.fromJson(json);

      expect(summary.id, equals('12560'));
      expect(summary.name, equals('Afterglow'));
      expect(summary.thumbnailUrl, contains('vuquyv1468876052.jpg'));
      expect(summary.price, equals(calculateSimulatedPrice('12560')));
    });

    test('DrinkDetail.fromJson mengurai bahan-bahan dan takaran secara lengkap', () {
      final json = {
        'idDrink': '12560',
        'strDrink': 'Afterglow',
        'strDrinkThumb': 'https://www.thecocktaildb.com/images/media/drink/vuquyv1468876052.jpg',
        'strCategory': 'Cocktail',
        'strAlcoholic': 'Non alcoholic',
        'strGlass': 'Highball Glass',
        'strInstructions': 'Mix. Serve over ice.',
        'strIngredient1': 'Grenadine',
        'strMeasure1': '1 part ',
        'strIngredient2': 'Orange juice',
        'strMeasure2': '4 parts ',
        'strIngredient3': 'Pineapple juice',
        'strMeasure3': '4 parts ',
        'strIngredient4': null,
        'strMeasure4': null,
      };

      final detail = DrinkDetail.fromJson(json);

      expect(detail.id, equals('12560'));
      expect(detail.name, equals('Afterglow'));
      expect(detail.category, equals('Cocktail'));
      expect(detail.alcoholic, equals('Non alcoholic'));
      expect(detail.glass, equals('Highball Glass'));
      expect(detail.instructions, equals('Mix. Serve over ice.'));
      expect(detail.ingredients.length, equals(3));
      expect(detail.ingredients[0].name, equals('Grenadine'));
      expect(detail.ingredients[0].measure, equals('1 part'));
      expect(detail.ingredients[1].name, equals('Orange juice'));
      expect(detail.ingredients[1].measure, equals('4 parts'));
      expect(detail.ingredients[2].name, equals('Pineapple juice'));
      expect(detail.ingredients[2].measure, equals('4 parts'));

      final summary = detail.toSummary();
      expect(summary.id, equals('12560'));
      expect(summary.name, equals('Afterglow'));
    });

    test('CartItem menghitung subtotal pesanan dengan benar', () {
      const drink = DrinkSummary(
        id: '12560',
        name: 'Afterglow',
        thumbnailUrl: 'http://example.com/drink.jpg',
        price: 24000,
      );

      final item = CartItem(drink: drink, quantity: 3);
      expect(item.subtotal, equals(72000));

      item.quantity = 5;
      expect(item.subtotal, equals(120000));
    });
  });
}
