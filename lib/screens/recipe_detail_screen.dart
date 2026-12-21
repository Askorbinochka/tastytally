import 'package:material_ui/material_ui.dart';
import '../database/recipe_repository.dart';
import '../models/recipe.dart';
import '../theme/app_colors.dart';
import '../widgets/recipe_image.dart';
import 'cooking_mode_screen.dart';
import 'create_recipe_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;
  final int? userId;

  const RecipeDetailScreen({super.key, required this.recipe, this.userId});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late int _servings;
  final Set<int> _checked = {};
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _servings = widget.recipe.baseServings;
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final userId = widget.userId;
    final id = widget.recipe.id;
    if (userId == null || id == null) return;
    final ids = await RecipeRepository.instance.savedIds(userId);
    if (!mounted) return;
    setState(() => _saved = ids.contains(id));
  }

  Future<void> _toggleSaved() async {
    final userId = widget.userId;
    final id = widget.recipe.id;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Увійдіть, щоб зберігати рецепти')),
      );
      return;
    }
    if (id == null) return;
    final nowSaved = await RecipeRepository.instance.toggleSaved(userId, id);
    if (!mounted) return;
    setState(() => _saved = nowSaved);
  }
    static const _danger = Color(0xFFA64B3C);

  
  bool get _isOwner =>
      widget.userId != null && widget.recipe.userId == widget.userId;

    Future<void> _edit() async {
    final userId = widget.userId;
    if (userId == null) return;

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CreateRecipeScreen(userId: userId, recipe: widget.recipe),
      ),
    );
  
    if (saved == true && mounted) Navigator.pop(context);
  }
  void _showActions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Дії з рецептом',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBrown,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: AppColors.primaryBrown),
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () {
                  Navigator.pop(sheetContext);
                  _confirmDelete();
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E0DC),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: _danger),
                      const SizedBox(width: 12),
                      Text(
                        'Видалити рецепт',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _danger,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
                            InkWell(
                onTap: () {
                  Navigator.pop(sheetContext);
                  _edit();
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, color: AppColors.primaryBrown),
                      const SizedBox(width: 12),
                      Text(
                        'Редагувати рецепт',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBrown,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Видалити рецепт?'),
        content: const Text('Цю дію неможливо скасувати'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Видалити', style: TextStyle(color: _danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final id = widget.recipe.id;
    final userId = widget.userId;
    if (id == null || userId == null) return;

    final messenger = ScaffoldMessenger.of(context);
    await RecipeRepository.instance.delete(id, userId);
    if (!mounted) return;
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('Рецепт видалено')));
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final factor = _servings / recipe.baseServings;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Фото з кнопками "назад" і "серце"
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
                                  icon: Icon(Icons.arrow_back,
                                      color: AppColors.primaryBrown),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SafeArea(
                          child: Align(
                            alignment: Alignment.topRight,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: CircleAvatar(
                                backgroundColor: Colors.white70,
                                  child: IconButton(
                                  icon: Icon(
                                    _isOwner
                                        ? Icons.more_horiz
                                        : (_saved
                                            ? Icons.favorite
                                            : Icons.favorite_border),
                                    color: (!_isOwner && _saved)
                                        ? Colors.red
                                        : AppColors.primaryBrown,
                                  ),
                                  onPressed: _isOwner ? _showActions : _toggleSaved,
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
                            Icon(Icons.access_time,
                                size: 16, color: AppColors.subtitleBrown),
                            const SizedBox(width: 4),
                            Text('${recipe.minutes} хв',
                                style: TextStyle(color: AppColors.subtitleBrown)),
                            const SizedBox(width: 16),
                            Icon(Icons.restaurant,
                                size: 16, color: AppColors.subtitleBrown),
                            const SizedBox(width: 4),
                            Text(recipe.difficulty,
                                style: TextStyle(color: AppColors.subtitleBrown)),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Лічильник порцій
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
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
                                              recipe.ingredients[i].describe(factor),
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

          // Кнопка внизу залишається на місці під час прокручування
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