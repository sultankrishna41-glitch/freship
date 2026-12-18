import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One acknowledged snapshot keeps checkout history and cart updates together.
class LocalStorageService extends ChangeNotifier {
  static final LocalStorageService _instance = LocalStorageService._();
  factory LocalStorageService() => _instance;
  LocalStorageService._();
  static const _key = 'freshsip_state_v1';
  Map<String, dynamic> _state = {'favorites': [], 'cart': [], 'orders': []};
  SharedPreferences? _preferences;
  Future<void>? _initializing;
  Future<void> _queue = Future.value();
  bool _ready = false;
  bool get ready => _ready;

  Future<void> initialize() => _initializing ??= _load();
  Future<void> _load() async {
    try {
      _preferences = await SharedPreferences.getInstance();
      await _preferences!.reload();
      final raw = _preferences!.getString(_key);
      if (raw != null) {
        final value = jsonDecode(raw);
        if (value is! Map<String, dynamic> ||
            ![
              'favorites',
              'cart',
              'orders',
            ].every((key) => value[key] is List)) {
          throw const FormatException('Penyimpanan FreshSip tidak valid.');
        }
        for (final key in ['favorites', 'cart', 'orders']) {
          if (!(value[key] as List).every(
            (item) => item is Map<String, dynamic>,
          )) {
            throw const FormatException(
              'Entri penyimpanan FreshSip tidak valid.',
            );
          }
        }
        for (final row in value['favorites'] as List) {
          if (row['idDrink'] is! String ||
              (row['idDrink'] as String).trim().isEmpty) {
            throw const FormatException('ID favorit FreshSip tidak valid.');
          }
        }
        for (final row in value['cart'] as List) {
          if (row['drink'] is! Map<String, dynamic> ||
              row['quantity'] is! int ||
              row['quantity'] < 1 ||
              row['quantity'] > 99) {
            throw const FormatException('Data keranjang FreshSip tidak valid.');
          }
        }
        _state = value;
      }
      _ready = true;
    } catch (_) {
      _initializing = null;
      rethrow; // Never overwrite unreadable saved data with an empty state.
    }
  }

  List<Map<String, dynamic>> read(String key) =>
      (jsonDecode(jsonEncode(_state[key])) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

  Future<void> transaction(void Function(Map<String, dynamic>) change) {
    final operation = _queue.then((_) async {
      await initialize();
      final next = jsonDecode(jsonEncode(_state)) as Map<String, dynamic>;
      change(next);
      final encoded = jsonEncode(next);
      try {
        final saved = await _preferences!.setString(_key, encoded);
        if (!saved) {
          throw StateError('Gagal menyimpan data. Silakan coba lagi.');
        }
      } catch (_) {
        try {
          await _preferences!.reload();
        } catch (_) {
          /* Preserve the write error. */
        }
        rethrow;
      }
      _state = jsonDecode(encoded) as Map<String, dynamic>;
      notifyListeners();
    });
    _queue = operation.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return operation;
  }
}
