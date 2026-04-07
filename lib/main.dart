import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/sqflite_factory.dart'
    if (dart.library.html) 'services/sqflite_factory_web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureSqfliteFactory();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline Notes',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

