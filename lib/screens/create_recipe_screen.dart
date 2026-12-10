import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../database/recipe_repository.dart';
import '../models/recipe.dart';
import '../models/user.dart';
import '../theme/app_colors.dart';
import '../widgets/app_text_field.dart';

// Один рядок інгредієнта у формі: три поля, а отже три контролери.
class _IngredientRow {
  final amount = TextEditingController();
  final unit = TextEditingController();
  final name = TextEditingController();

  void dispose() {
    amount.dispose();
    unit.dispose();
    name.dispose();
  }
}

// Один рядок кроку: текст і необов'язковий таймер у хвилинах.
class _StepRow {
  final text = TextEditingController();
  final timer = TextEditingController();

  void dispose() {
    text.dispose();
    timer.dispose();
  }
}

class CreateRecipeScreen extends StatefulWidget {
  final User user;
  final VoidCallback onSaved; // що робити після збереження

  const CreateRecipeScreen({
    super.key,
    required this.user,
    required this.onSaved,
  });

  @override
  State<CreateRecipeScreen> createState() => _CreateRecipeScreenState();
}

class _CreateRecipeScreenState extends State<CreateRecipeScreen> {
  static const _categories = ['Сніданки', 'Обіди', 'Вечері', 'Десерти', 'Випічка'];
  static const _difficulties = ['Легко', 'Середня складність', 'Складно'];

  final _titleController = TextEditingController();
  final _minutesController = TextEditingController();
  final _servingsController = TextEditingController(text: '2');
  final List<_IngredientRow> _ingredients = [_IngredientRow()];
  final List<_StepRow> _steps = [_StepRow()];

  String _category = 'Десерти';
  String _difficulty = 'Середня складність';
  String? _imagePath;
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _minutesController.dispose();
        _servingsController.dispose();
    for (final row in _ingredients) {
      row.dispose();
    }
    for (final row in _steps) {
      row.dispose();
    }
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Обрати фото й скопіювати його у власну папку програми.
  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return; // користувач закрив вікно вибору

    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(dir.path, 'recipe_images'));
    await folder.create(recursive: true);

    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}${p.extension(picked.path)}';
    final saved = await File(picked.path).copy(p.join(folder.path, fileName));

    if (!mounted) return;
    setState(() => _imagePath = saved.path);
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final minutes = int.tryParse(_minutesController.text.trim());

    if (title.isEmpty) {
      _showMessage('Введіть назву рецепта');
      return;
    }
    if (minutes == null || minutes <= 0) {
      _showMessage('Вкажіть час приготування числом (хвилини)');
      return;
    }
    final servings = int.tryParse(_servingsController.text.trim());
    if (servings == null || servings <= 0) {
      _showMessage('Вкажіть кількість порцій числом');
      return;
    }
    // Збираємо інгредієнти, пропускаючи порожні рядки.
    final ingredients = <Ingredient>[];
    for (final row in _ingredients) {
      final name = row.name.text.trim();
      if (name.isEmpty) continue;
      final amount = double.tryParse(row.amount.text.trim().replaceAll(',', '.'));
      if (amount == null) {
        _showMessage('Кількість у «$name» має бути числом');
        return;
      }
      ingredients.add(Ingredient(amount, row.unit.text.trim(), name));
    }
    if (ingredients.isEmpty) {
      _showMessage('Додайте хоча б один інгредієнт');
      return;
    }

    // Збираємо кроки. Номер у словнику таймерів рахуємо вже після відсіву порожніх.
    final steps = <String>[];
    final timers = <int, int>{};
    for (final row in _steps) {
      final text = row.text.text.trim();
      if (text.isEmpty) continue;
      final t = int.tryParse(row.timer.text.trim());
      if (t != null && t > 0) timers[steps.length] = t;
      steps.add(text);
    }
    if (steps.isEmpty) {
      _showMessage('Додайте хоча б один крок');
      return;
    }

    setState(() => _saving = true);
    await RecipeRepository.instance.insert(
      Recipe(
        title: title,
        category: _category,
        minutes: minutes,
        difficulty: _difficulty,
        baseServings: servings,
        imagePath: _imagePath,
        ingredients: ingredients,
        steps: steps,
        stepTimers: timers,
      ),
      userId: widget.user.id,
    );
    if (!mounted) return;
    setState(() => _saving = false);

    _showMessage('Рецепт збережено');
    widget.onSaved();
  }

  InputDecoration _decoration(String hint) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.cardBorder),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AppColors.hint, fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: AppColors.button),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
          color: AppColors.primaryBrown,
        ),
      ),
    );
  }

    Widget _choiceChips(
    List<String> options,
    String selected,
    void Function(String) onSelected,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          GestureDetector(
            onTap: () => setState(() => onSelected(option)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: option == selected ? AppColors.button : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 13,
                  color: option == selected
                      ? Colors.white
                      : AppColors.primaryBrown,
                ),
              ),
            ),
          ),
      ],
    );
  }

    @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: _buildForm(context),
    );
  }
  Widget _buildForm(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Text(
                    'Додати новий рецепт',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBrown,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Фото
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 170,
                      width: double.infinity,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: _imagePath == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.photo_camera_outlined,
                                    size: 32, color: AppColors.subtitleBrown),
                                const SizedBox(height: 8),
                                Text(
                                  'Завантажити фото',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryBrown,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Підтримує JPG або PNG',
                                  style: TextStyle(
                                      fontSize: 12, color: AppColors.hint),
                                ),
                              ],
                            )
                          : Image.file(File(_imagePath!), fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: 20),

                  AppTextField(
                    label: 'Назва рецепту',
                    hint: 'Ніжне ванільне суфле',
                    controller: _titleController,
                  ),
                  const SizedBox(height: 20),

                  _label('КАТЕГОРІЯ'),
                  _choiceChips(_categories, _category, (v) => _category = v),
                  const SizedBox(height: 20),

                  _label('СКЛАДНІСТЬ'),
                  _choiceChips(_difficulties, _difficulty, (v) => _difficulty = v),
                  const SizedBox(height: 20),

                  AppTextField(
                    label: 'Час приготування (хв)',
                    hint: '40',
                    controller: _minutesController,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    label: 'Кількість порцій',
                    hint: '2',
                    controller: _servingsController,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 24),
                  

                  // Інгредієнти
                  _label('ІНГРЕДІЄНТИ'),
                  for (var i = 0; i < _ingredients.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: _ingredients[i].amount,
                              keyboardType: TextInputType.number,
                              decoration: _decoration('150'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: _ingredients[i].unit,
                              decoration: _decoration('г'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 5,
                            child: TextField(
                              controller: _ingredients[i].name,
                              decoration: _decoration('шоколаду'),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.remove_circle_outline,
                                color: AppColors.subtitleBrown),
                            onPressed: _ingredients.length > 1
                                ? () => setState(() {
                                      _ingredients[i].dispose();
                                      _ingredients.removeAt(i);
                                    })
                                : null,
                          ),
                        ],
                      ),
                    ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryBrown,
                      side: BorderSide(color: AppColors.button),
                      minimumSize: const Size.fromHeight(44),
                    ),
                    onPressed: () =>
                        setState(() => _ingredients.add(_IngredientRow())),
                    icon: const Icon(Icons.add),
                    label: const Text('Додати інгредієнт'),
                  ),
                  const SizedBox(height: 24),

                  // Кроки
                  _label('КРОКИ ПРИГОТУВАННЯ'),
                  for (var i = 0; i < _steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 6, right: 10),
                            child: CircleAvatar(
                              radius: 13,
                              backgroundColor: AppColors.button,
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.white),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                TextField(
                                  controller: _steps[i].text,
                                  minLines: 2,
                                  maxLines: 5,
                                  decoration: _decoration('Опишіть крок'),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _steps[i].timer,
                                  keyboardType: TextInputType.number,
                                  decoration:
                                      _decoration('Таймер, хв (необовʼязково)'),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.remove_circle_outline,
                                color: AppColors.subtitleBrown),
                            onPressed: _steps.length > 1
                                ? () => setState(() {
                                      _steps[i].dispose();
                                      _steps.removeAt(i);
                                    })
                                : null,
                          ),
                        ],
                      ),
                    ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryBrown,
                      side: BorderSide(color: AppColors.button),
                      minimumSize: const Size.fromHeight(44),
                    ),
                    onPressed: () => setState(() => _steps.add(_StepRow())),
                    icon: const Icon(Icons.add),
                    label: const Text('Додати крок'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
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
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.check),
                label: const Text('Зберегти рецепт'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}