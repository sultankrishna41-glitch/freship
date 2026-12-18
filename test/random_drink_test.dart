import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uts_app/service/drink_api_service.dart';
import 'package:uts_app/view/home_page.dart';
import 'package:uts_app/widgets/drink_card.dart';

Map<String, dynamic> drink(String id, {String status = 'Non alcoholic'}) => {
  'idDrink': id,
  'strDrink': 'Drink $id',
  'strAlcoholic': status,
  'strDrinkThumb': '',
};

void main() {
  testWidgets('Acak lagi mengganti kartu dan pulih setelah jaringan gagal', (
    tester,
  ) async {
    var failLookup = false;
    var lookupCount = 0;
    final service = DrinkApiService(
      client: MockClient((request) async {
        if (request.url.path.endsWith('list.php')) {
          return http.Response('{"drinks":[]}', 200);
        }
        if (request.url.path.endsWith('filter.php')) {
          return http.Response(
            jsonEncode({
              'drinks': [drink('1'), drink('2')],
            }),
            200,
          );
        }
        if (request.url.path.endsWith('lookup.php')) {
          lookupCount++;
          if (failLookup) {
            await Future<void>.delayed(const Duration(milliseconds: 10));
            return http.Response('unavailable', 503);
          }
          return http.Response(
            jsonEncode({
              'drinks': [drink(request.url.queryParameters['i']!)],
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'drinks': [drink('1')],
          }),
          200,
        );
      }),
    );
    addTearDown(service.dispose);
    await tester.pumpWidget(MaterialApp(home: HomePage(apiService: service)));
    await tester.pumpAndSettle();
    String selected() =>
        tester.widget<DrinkCard>(find.byType(DrinkCard).first).drink.id;
    final first = selected();
    failLookup = true;
    await tester.ensureVisible(find.text('Acak lagi'));
    await tester.tap(find.text('Acak lagi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('kode 503'), findsOneWidget);
    expect(lookupCount, 2);
    failLookup = false;
    await tester.ensureVisible(find.text('Coba Lagi'));
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(selected(), isNot(first));
    for (var i = 0; i < 12; i++) {
      final previous = selected();
      await tester.ensureVisible(find.text('Acak lagi'));
      await tester.tap(find.text('Acak lagi'));
      await tester.pumpAndSettle();
      expect(selected(), isNot(previous));
    }
  });
  test('Acak memilih katalog tanpa mencoba endpoint acak umum', () async {
    final endpoints = <String>[];
    final service = DrinkApiService(
      client: MockClient((request) async {
        endpoints.add(request.url.path.split('/').last);
        if (request.url.path.endsWith('filter.php')) {
          return http.Response(
            jsonEncode({
              'drinks': [drink('1')],
            }),
            200,
          );
        }
        if (request.url.path.endsWith('lookup.php')) {
          return http.Response(
            jsonEncode({
              'drinks': [drink('1')],
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'drinks': [drink('9', status: 'Alcoholic')],
          }),
          200,
        );
      }),
    );
    addTearDown(service.dispose);

    expect((await service.getRandomNonAlcoholicDrink()).id, '1');
    expect(endpoints, ['filter.php', 'lookup.php']);
  });
}
