import 'package:material_ui/material_ui.dart';
import 'screens/splash_screen.dart';
import 'screens/style_selection_screen.dart';
void main() {
  runApp(const TastyTallyApp());
}


class TastyTallyApp extends StatelessWidget {
  const TastyTallyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TastyTally',
      debugShowCheckedModeBanner: false,
      home: const StyleSelectionScreen(),
    );
  }
}
