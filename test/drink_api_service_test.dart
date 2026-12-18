import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:uts_app/service/drink_api_service.dart';

/// Client HTTP tiruan (mock) untuk menguji skenario sukses, error status, dan filter
class MockHttpClient extends http.BaseClient {
  final Future<http.Response> Function(http.BaseRequest request) handler;

  MockHttpClient(this.handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await handler(request);
    return http.StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
      request: request,
    );
  }
}

void main() {
  group('Pengujian DrinkApiService', () {
    test('getNonAlcoholicDrinks sukses mengembalikan daftar minuman', () async {
      final mockClient = MockHttpClient((request) async {
        expect(request.url.path, contains('filter.php'));
        expect(request.url.queryParameters['a'], equals('Non_Alcoholic'));

        final body = jsonEncode({
          'drinks': [
            {
              'idDrink': '12560',
              'strDrink': 'Afterglow',
              'strDrinkThumb': 'https://example.com/afterglow.jpg',
            },
            {
              'idDrink': '12562',
              'strDrink': 'Alice Cocktail',
              'strDrinkThumb': 'https://example.com/alice.jpg',
            },
          ]
        });

        return http.Response(body, 200, headers: {'content-type': 'application/json'});
      });

      final service = DrinkApiService(client: mockClient);
      final list = await service.getNonAlcoholicDrinks();

      expect(list.length, equals(2));
      expect(list[0].id, equals('12560'));
      expect(list[0].name, equals('Afterglow'));
      expect(list[1].id, equals('12562'));
      expect(list[1].name, equals('Alice Cocktail'));
    });

    test('getNonAlcoholicDrinks melempar ApiException saat server 500', () async {
      final mockClient = MockHttpClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      final service = DrinkApiService(client: mockClient);

      expect(
        () => service.getNonAlcoholicDrinks(),
        throwsA(isA<ApiException>().having(
          (e) => e.statusCode,
          'statusCode',
          equals(500),
        )),
      );
    });

    test('getDrinkDetail sukses mengambil detail lengkap minuman', () async {
      final mockClient = MockHttpClient((request) async {
        expect(request.url.path, contains('lookup.php'));
        expect(request.url.queryParameters['i'], equals('12560'));

        final body = jsonEncode({
          'drinks': [
            {
              'idDrink': '12560',
              'strDrink': 'Afterglow',
              'strDrinkThumb': 'https://example.com/afterglow.jpg',
              'strCategory': 'Cocktail',
              'strAlcoholic': 'Non alcoholic',
              'strGlass': 'Highball Glass',
              'strInstructions': 'Mix well with crushed ice.',
              'strIngredient1': 'Grenadine',
              'strMeasure1': '1 part',
              'strIngredient2': 'Orange juice',
              'strMeasure2': '4 parts',
            }
          ]
        });

        return http.Response(body, 200, headers: {'content-type': 'application/json'});
      });

      final service = DrinkApiService(client: mockClient);
      final detail = await service.getDrinkDetail('12560');

      expect(detail.id, equals('12560'));
      expect(detail.name, equals('Afterglow'));
      expect(detail.category, equals('Cocktail'));
      expect(detail.alcoholic, equals('Non alcoholic'));
      expect(detail.ingredients.length, equals(2));
      expect(detail.ingredients[0].name, equals('Grenadine'));
    });

    test('searchDrinks memfilter secara ketat hanya minuman non-alkohol', () async {
      final mockClient = MockHttpClient((request) async {
        expect(request.url.path, contains('search.php'));

        final body = jsonEncode({
          'drinks': [
            {
              'idDrink': '11000',
              'strDrink': 'Mojito',
              'strAlcoholic': 'Alcoholic',
              'strDrinkThumb': '',
            },
            {
              'idDrink': '13036',
              'strDrink': 'Virgin Mojito',
              'strAlcoholic': 'Non alcoholic',
              'strDrinkThumb': '',
            },
            {
              'idDrink': '17835',
              'strDrink': 'Whiskey Sour',
              'strAlcoholic': 'Alcoholic',
              'strDrinkThumb': '',
            },
          ]
        });

        return http.Response(body, 200, headers: {'content-type': 'application/json'});
      });

      final service = DrinkApiService(client: mockClient);
      final results = await service.searchDrinks('mojito');

      // Hanya Virgin Mojito yang boleh lolos filter!
      expect(results.length, equals(1));
      expect(results.first.name, equals('Virgin Mojito'));
      expect(results.first.id, equals('13036'));
    });
  });
}
