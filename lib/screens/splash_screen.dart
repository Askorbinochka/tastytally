import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../database/session.dart';
import '../models/user.dart';
import 'main_shell.dart';
import 'style_selection_screen.dart';

// Екран завантаження
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _goNext();
  }

  Future<void> _goNext() async {
    // Паралельно: чекаємо, поки програє смужка, і перевіряємо збережений вхід.
    final results = await Future.wait([
      Future.delayed(const Duration(milliseconds: 2300)),
      Session.restore(),
    ]);
    if (!mounted) return;

    final user = results[1] as User?;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => user == null
            ? const StyleSelectionScreen()
            : MainShell(user: user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48.0),
          child: Column(
            children: [
              const Spacer(flex: 3),

              Image.asset(
                'assets/images/cat_logo.png',
                width: 140,
                height: 140,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 16),

              // Головна назва застосунку
              const Text(
                'TastyTally',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBrown,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),

              const Text(
                'Твій затишний планувальник\nраціону та випічки',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: AppColors.subtitleBrown,
                ),
              ),

              const Spacer(flex: 3),

              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(seconds: 2),
                  curve: Curves.easeInOut,
                  builder: (context, value, child) {
                    return LinearProgressIndicator(
                      value: value,
                      minHeight: 3.5,
                      backgroundColor: AppColors.track,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.primaryBrown),
                    );
                  },
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}