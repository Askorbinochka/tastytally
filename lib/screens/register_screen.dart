import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../widgets/app_text_field.dart';
import 'login_screen.dart';
import 'main_shell.dart';
import '../database/user_repository.dart';
import '../database/session.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Контролери "прив'язуються" до полів і дають доступ до введеного тексту.
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _hidePassword = true;
  bool _loading = false;

  // Викликається, коли екран закривається. Звільняємо ресурси.
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
    _confirmController.dispose();
  }

   Future<void> _onRegisterPressed() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty || email.isEmpty) {
      _showMessage('Заповніть імʼя та email');
      return;
    }
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailPattern.hasMatch(email)) {
      _showMessage('Введіть коректний email');
      return;
    }
    if (password.length < 8) {
      _showMessage('Пароль має містити щонайменше 8 символів');
      return;
    }
    if (password != _confirmController.text) {
      _showMessage('Паролі не збігаються');
      return;
    }

    setState(() => _loading = true);
    final user = await UserRepository.instance.register(
      name: name,
      email: email,
      password: password,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (user == null) {
      _showMessage('Акаунт з таким email уже існує');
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
        // Прокручування потрібне, щоб клавіатура не перекривала поля.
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
              const SizedBox(height: 40),
              Center(
                child: Text(
                  'Створити акаунт',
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
                  'Збережіть свої улюблені смаки в одному місці.',
                  style: TextStyle(fontSize: 13, color: AppColors.subtitleBrown),
                ),
              ),
              const SizedBox(height: 28),
              AppTextField(
                label: 'Імʼя',
                hint: 'Ваше імʼя',
                controller: _nameController,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Email',
                hint: 'email@domain.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Пароль',
                hint: 'Щонайменше 8 символів',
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
              const SizedBox(height: 16),
              AppTextField(
                label: 'Повторіть пароль',
                hint: 'Введіть пароль ще раз',
                controller: _confirmController,
                obscureText: _hidePassword,
              ),
              const SizedBox(height: 24),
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
                  onPressed: _loading ? null : _onRegisterPressed,
                  child: const Text('Створити акаунт'),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  },
                  child: Text(
                    'Вже є акаунт? Увійти',
                    style: TextStyle(color: AppColors.subtitleBrown),
                  ),
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const MainShell(isGuest: true)),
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
