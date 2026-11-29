import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
// Екран завантаження 
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          // Відступи зліва і справа, щоб індикатор не торкався країв екрана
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