import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import 'register_screen.dart';
// Два можливі режими
enum AppMode { recipes, nutrition }
//клас описує екран
class StyleSelectionScreen extends StatefulWidget {
  const StyleSelectionScreen({super.key});

  @override
  State<StyleSelectionScreen> createState() => _StyleSelectionScreenState();
}
//клас зберігає дані і будує вигляд
class _StyleSelectionScreenState extends State<StyleSelectionScreen> {
  AppMode _selected = AppMode.recipes;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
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
              const SizedBox(height: 56),
              Text(
                'Оберіть ваш стиль',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBrown,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Готуйте у своєму ритмі.\nВи зможете змінити режим у профілі.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: AppColors.subtitleBrown,
                ),
              ),
              const SizedBox(height: 32),
              _ModeCard(
                title: 'Режим рецептів',
                description: 'Насолоджуйтесь готуванням та випічкою без підрахунку калорій',
                isSelected: _selected == AppMode.recipes,
                onTap: () => setState(() => _selected = AppMode.recipes),
              ),
              const SizedBox(height: 16),
              _ModeCard(
                title: 'Контроль КБЖВ',
                description: 'Плануйте раціон та відстежуйте калорії, білки, жири й вуглеводи',
                isSelected: _selected == AppMode.nutrition,
                onTap: () => setState(() => _selected = AppMode.nutrition),
              ),
              const Spacer(),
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
                  child: const Text('Продовжити'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}


class _ModeCard extends StatelessWidget {
  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeCard({
    required this.title,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.selectedCard : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBrown,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: AppColors.subtitleBrown,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.button : AppColors.cardBorder,
            ),
          ],
        ),
      ),
    );
  }
}