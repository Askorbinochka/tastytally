import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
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
    // Через 2 секунди переходимо на вибір стилю.
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const StyleSelectionScreen()),
      );
    });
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
                child: const LinearProgressIndicator(
                  value: 0.6, 
                  minHeight: 3.5,
                  backgroundColor: AppColors.track,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryBrown),
                ),
              ),
              const SizedBox(height: 36), 
            ],
          ),
        ),
      ),
    );
  }
}