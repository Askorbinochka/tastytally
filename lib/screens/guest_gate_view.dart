import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class GuestGateView extends StatelessWidget {
  final VoidCallback onBack; 

  const GuestGateView({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ВАШІ СМАКИ — В ОДНОМУ МІСЦІ',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1,
                  color: AppColors.subtitleBrown,
                ),
              ),
              const SizedBox(height: 24),
              Image.asset('assets/images/cat_logo.png', height: 120),
              const SizedBox(height: 32),
              Text(
                'Увійдіть, щоб зберегти смаколики',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBrown,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Створіть акаунт, щоб зберігати улюблені рецепти та додавати власні',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: AppColors.subtitleBrown,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.button,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RegisterScreen()),
                    );
                  },
                  child: const Text('Створити акаунт'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryBrown,
                    side: BorderSide(color: AppColors.button),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  },
                  child: const Text('Увійти'),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: onBack,
                child: Text(
                  'Повернутися до рецептів',
                  style: TextStyle(color: AppColors.subtitleBrown),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}