import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'database/app_database.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = await AppDatabase.instance.database;
  final tables = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type = 'table'",
  );
  debugPrint('Таблиці в базі: $tables');

  runApp(const TastyTallyApp());
}


class TastyTallyApp extends StatelessWidget {
  const TastyTallyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TastyTally',
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}
