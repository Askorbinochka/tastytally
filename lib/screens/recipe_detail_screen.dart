import 'package:material_ui/material_ui.dart';
import '../models/recipe.dart';
import '../theme/app_colors.dart';
import '../widgets/recipe_image.dart';
import 'cooking_mode_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late int _servings;                // поточна кількість порцій
  final Set<int> _checked = {};      // номери інгредієнтів з галочкою

  @override
  void initState() {
    super.initState();
    _servings = widget.recipe.baseServings;
  }

  // 150.0 -> "150", 1.5 -> "1.5"
  String _format(double v) {
    return v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
  }

  String _ingredientText(Ingredient ing) {
    final scaled = ing.amount * _servings / widget.recipe.baseServings;
    final amount = _format(scaled);
    return ing.unit.isEmpty
        ? '$amount ${ing.name}'
        : '$amount ${ing.unit} ${ing.name}';
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Фото з кнопкою "назад"
                  SizedBox(
                    height: 260,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        RecipeImage(path: recipe.imagePath),
                        SafeArea(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: CircleAvatar(
                                backgroundColor: Colors.white70,
                                child: IconButton(
                                  icon: Icon(Icons.arrow_back, color: AppColors.primaryBrown),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.title,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryBrown,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.access_time, size: 16, color: AppColors.subtitleBrown),
                            const SizedBox(width: 4),
                            Text('${recipe.minutes} хв',
                                style: TextStyle(color: AppColors.subtitleBrown)),
                            const SizedBox(width: 16),
                            Icon(Icons.restaurant, size: 16, color: AppColors.subtitleBrown),
                            const SizedBox(width: 4),
                            Text(recipe.difficulty,
                                style: TextStyle(color: AppColors.subtitleBrown)),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Лічильник порцій
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.selectedCard,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Кількість порцій',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryBrown,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.remove),
                                onPressed: _servings > 1
                                    ? () => setState(() => _servings--)
                                    : null,
                              ),
                              Text(
                                '$_servings',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryBrown,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: _servings < 20
                                    ? () => setState(() => _servings++)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Інгредієнти
                        Text(
                          'Інгредієнти',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryBrown,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (recipe.ingredients.isEmpty)
                          Text('Інгредієнти скоро зʼявляться',
                              style: TextStyle(color: AppColors.subtitleBrown))
                        else
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Column(
                              children: [
                                for (var i = 0; i < recipe.ingredients.length; i++)
                                  InkWell(
                                    onTap: () => setState(() {
                                      if (!_checked.add(i)) _checked.remove(i);
                                    }),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                      child: Row(
                                        children: [
                                          Icon(
                                            _checked.contains(i)
                                                ? Icons.check_box
                                                : Icons.check_box_outline_blank,
                                            color: AppColors.button,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              _ingredientText(recipe.ingredients[i]),
                                              style: TextStyle(
                                                color: _checked.contains(i)
                                                    ? AppColors.hint
                                                    : AppColors.primaryBrown,
                                                decoration: _checked.contains(i)
                                                    ? TextDecoration.lineThrough
                                                    : null,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 24),

                        // Кроки
                        Text(
                          'Покрокове приготування',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryBrown,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (recipe.steps.isEmpty)
                          Text('Кроки скоро зʼявляться',
                              style: TextStyle(color: AppColors.subtitleBrown)),
                        for (var i = 0; i < recipe.steps.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 13,
                                  backgroundColor: AppColors.button,
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Крок ${i + 1}: ${recipe.steps[i]}',
                                    style: TextStyle(
                                      height: 1.4,
                                      color: AppColors.primaryBrown,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.button,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: recipe.steps.isEmpty
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CookingModeScreen(
                            recipe: recipe,
                            servings: _servings,
                          ),
                          ),
                        );
                      },
                  icon: const Icon(Icons.soup_kitchen_outlined),
                  label: const Text('Почати готувати'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}