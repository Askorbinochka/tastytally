import 'package:material_ui/material_ui.dart';
import 'screens/splash_screen.dart';
import 'database/app_database.dart';
import 'database/recipe_repository.dart';
import 'dart:ui' show PointerDeviceKind;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppDatabase.instance.database;
  await RecipeRepository.instance.seedIfEmpty();

  runApp(const TastyTallyApp());
}

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };
}

class TastyTallyApp extends StatelessWidget {
  const TastyTallyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
  title: 'TastyTally',
  debugShowCheckedModeBanner: false,
  scrollBehavior: AppScrollBehavior(),
  home: const SplashScreen(),
  );
  }
}
