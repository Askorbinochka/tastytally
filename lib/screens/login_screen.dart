import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../widgets/app_text_field.dart';
import 'register_screen.dart';
import 'main_shell.dart';
import '../database/user_repository.dart';
import '../database/session.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

    Future<void> _onLoginPressed() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Введіть email та пароль');
      return;
    }

    setState(() => _loading = true);
    final user = await UserRepository.instance.login(
      email: email,
      password: password,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (user == null) {
      _showMessage('Невірний email або пароль');
      return;
    }
    await Session.save(user);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => MainShell(user: user)),
      (route) => false,
    );
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Center(
                child: Text(
                  'TastyTally',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBrown,
                  ),
                ),
              ),
              const SizedBox(height: 48),
              Center(
                child: Text(
                  'З поверненням!',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBrown,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Увійдіть, щоб продовжити готувати з нами.',
                  style: TextStyle(fontSize: 13, color: AppColors.subtitleBrown),
                ),
              ),
              const SizedBox(height: 28),
              AppTextField(
                label: 'Email',
                hint: 'email@domain.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Пароль',
                hint: 'Введіть пароль',
                controller: _passwordController,
                obscureText: _hidePassword,
                suffix: IconButton(
                  icon: Icon(
                    _hidePassword ? Icons.visibility_off : Icons.visibility,
                    color: AppColors.hint,
                  ),
                  onPressed: () => setState(() => _hidePassword = !_hidePassword),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    _showMessage(
                      'Відновлення пароля стане доступним пізніше',
                    );
                  },
                  child: Text(
                    'Забули пароль?',
                    style: TextStyle(color: AppColors.subtitleBrown),
                  ),
                ),
              ),
              const SizedBox(height: 8),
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
                  onPressed: _loading ? null : _onLoginPressed,
                  child: const Text('Увійти'),
                ),
              ),
              const SizedBox(height: 24),
              Center(
              child: TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const RegisterScreen()),
                  );
                },
                child: Text(
                  'Продовжити як гість (без реєстрації)',
                  style: TextStyle(color: AppColors.subtitleBrown),
                ),
              ),
            ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}