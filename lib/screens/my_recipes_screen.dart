import 'package:material_ui/material_ui.dart';
import '../database/recipe_repository.dart';
import '../models/recipe.dart';
import '../theme/app_colors.dart';
import '../widgets/recipe_image.dart';
import 'create_recipe_screen.dart';
import 'recipe_detail_screen.dart';

class MyRecipesScreen extends StatefulWidget {
  final int userId;
  final VoidCallback onCreate; // перейти на вкладку "Створити"
  final bool embedded;

  const MyRecipesScreen({
    super.key,
    required this.userId,
    required this.onCreate,
    this.embedded = false,
  });

  @override
  State<MyRecipesScreen> createState() => _MyRecipesScreenState();
}

class _MyRecipesScreenState extends State<MyRecipesScreen> {
  static const _danger = Color(0xFFA64B3C);

  List<Recipe> _recipes = [];
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final recipes = await RecipeRepository.instance.getCreated(widget.userId);
    if (!mounted) return;
    setState(() {
      _recipes = recipes;
      _loading = false;
    });
  }

  List<Recipe> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _recipes;
    return _recipes.where((r) => r.title.toLowerCase().contains(q)).toList();
  }

  Future<void> _open(Recipe recipe) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            RecipeDetailScreen(recipe: recipe, userId: widget.userId),
      ),
    );
    _load();
  }

  Future<void> _edit(Recipe recipe) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CreateRecipeScreen(userId: widget.userId, recipe: recipe),
      ),
    );
    if (saved == true) _load();
  }

  Future<void> _confirmDelete(Recipe recipe) async {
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

    final id = recipe.id;
    if (id == null) return;

    await RecipeRepository.instance.delete(id, widget.userId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Рецепт видалено')),
    );
    _load();
  }
  
  Widget _action({
    required IconData icon,
    required String text,
    required Color color,
    required Color background,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Text(
              text,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMenu(Recipe recipe) {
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
              _action(
                icon: Icons.edit_outlined,
                text: 'Редагувати рецепт',
                color: AppColors.primaryBrown,
                background: Colors.white,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _edit(recipe);
                },
              ),
              const SizedBox(height: 10),
              _action(
                icon: Icons.delete_outline,
                text: 'Видалити рецепт',
                color: _danger,
                background: const Color(0xFFF3E0DC),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _confirmDelete(recipe);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/cat_logo.png', height: 130),
            const SizedBox(height: 24),
            Text(
              'У вас ще немає рецептів',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryBrown,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Додайте улюблену страву, щоб завжди мати її рецепт під рукою.',
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.4, color: AppColors.subtitleBrown),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.button,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                if (!widget.embedded) Navigator.pop(context);
                widget.onCreate();
              },
              child: const Text('Створити перший рецепт'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: AppColors.cardBorder),
    );
    final recipes = _filtered;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
               Row(
                children: [
                  if (!widget.embedded) ...[
                    CircleAvatar(
                      backgroundColor: AppColors.selectedCard,
                      child: IconButton(
                        icon: Icon(Icons.arrow_back,
                            color: AppColors.primaryBrown),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Text(
                    'Мої рецепти',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBrown,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (_loading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_recipes.isEmpty)
                Expanded(child: _emptyState())
              else ...[
                TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Пошук рецептів...',
                    hintStyle:
                        TextStyle(color: AppColors.hint, fontSize: 14),
                    prefixIcon:
                        Icon(Icons.search, color: AppColors.subtitleBrown),
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: searchBorder,
                    focusedBorder: searchBorder.copyWith(
                      borderSide: BorderSide(color: AppColors.button),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: recipes.isEmpty
                      ? Center(
                          child: Text(
                            'Нічого не знайдено',
                            style: TextStyle(color: AppColors.subtitleBrown),
                          ),
                        )
                      : GridView.count(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.85,
                          children: recipes
                              .map((r) => _MyRecipeCard(
                                    recipe: r,
                                    onTap: () => _open(r),
                                    onMenu: () => _showMenu(r),
                                  ))
                              .toList(),
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MyRecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback onMenu;

  const _MyRecipeCard({
    required this.recipe,
    required this.onTap,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RecipeImage(path: recipe.imagePath),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: onMenu,
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.more_horiz,
                            size: 18, color: AppColors.primaryBrown),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBrown,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.access_time,
                          size: 13, color: AppColors.subtitleBrown),
                      const SizedBox(width: 4),
                      Text(
                        '${recipe.minutes} хв',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.subtitleBrown),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}