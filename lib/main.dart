import 'package:flutter/material.dart';

import 'theme/freshsip_theme.dart';
import 'view/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FreshSipApp());
}

/// Root widget aplikasi FreshSip
class FreshSipApp extends StatelessWidget {
  const FreshSipApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FreshSip',
      debugShowCheckedModeBanner: false,
      theme: FreshSipTheme.lightTheme,
      home: const StorageGate(),
    );
  }
}
