import 'package:flutter/foundation.dart';

import '../model/drink_model.dart';
import 'local_storage_service.dart';

class FavoriteService extends ChangeNotifier {
  static final FavoriteService _instance = FavoriteService._();
  factory FavoriteService() => _instance;
  FavoriteService._() {
    _store.addListener(notifyListeners);
  }
  final _store = LocalStorageService();
  List<DrinkSummary> get items =>
      _store.read('favorites').map(DrinkSummary.fromJson).toList();
  bool contains(String id) => items.any((drink) => drink.id == id);
  Future<void> toggle(DrinkSummary drink) => _store.transaction((state) {
    if (drink.id.trim().isEmpty) {
      throw ArgumentError('ID minuman tidak valid.');
    }
    final values = state['favorites'] as List;
    final exists = values.any((e) => e['idDrink'] == drink.id);
    values.removeWhere((e) => e['idDrink'] == drink.id);
    if (!exists) values.add(drink.toJson());
  });
}
