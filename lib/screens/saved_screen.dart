import 'package:material_ui/material_ui.dart';
import '../database/recipe_repository.dart';
import '../models/recipe.dart';
import '../models/user.dart';
import '../theme/app_colors.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class SavedScreen extends StatefulWidget {
  final User user;

  const SavedScreen({super.key, required this.user});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  static const _filters = ['Усі', 'Сніданки', 'Обіди', 'Вечері', 'Десерти', 'Випічка'];

  List<Recipe> _saved = [];
  bool _loading = true;
  String _query = '';
  String _filter = 'Усі';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final recipes = await RecipeRepository.instance.getSaved(widget.user.id);
    if (!mounted) return;
    setState(() {
      _saved = recipes;
      _loading = false;
    });
  }

  Future<void> _remove(Recipe recipe) async {
    final id = recipe.id;
    if (id == null) return;
    await RecipeRepository.instance.toggleSaved(widget.user.id, id);
    _load();
  }

  Future<void> _open(Recipe recipe) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            RecipeDetailScreen(recipe: recipe, userId: widget.user.id),
      ),
    );
    _load(); // на екрані рецепта серце могли зняти
  }

  List<Recipe> get _filtered {
    final q = _query.trim().toLowerCase();
    return _saved.where((r) {
      final okCategory = _filter == 'Усі' || r.category == _filter;
      final okQuery = q.isEmpty || r.title.toLowerCase().contains(q);
      return okCategory && okQuery;
    }).toList();
  }

  String _countText(int n) {
    final last = n % 10;
    final lastTwo = n % 100;
    if (last == 1 && lastTwo != 11) return '$n улюблений рецепт';
    if (last >= 2 && last <= 4 && (lastTwo < 12 || lastTwo > 14)) {
      return '$n улюблені рецепти';
    }
    return '$n улюблених рецептів';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final recipes = _filtered;
    final searchBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: AppColors.cardBorder),
    );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          const SizedBox(height: 16),
          Text(
            'Збережене',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryBrown,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _countText(_saved.length),
            style: TextStyle(fontSize: 13, color: AppColors.subtitleBrown),
          ),
          const SizedBox(height: 16),

          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Пошук у збереженому...',
              hintStyle: TextStyle(color: AppColors.hint, fontSize: 14),
              prefixIcon: Icon(Icons.search, color: AppColors.subtitleBrown),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: searchBorder,
              focusedBorder: searchBorder.copyWith(
                borderSide: BorderSide(color: AppColors.button),
              ),
            ),
          ),
          const SizedBox(height: 16),

          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final f in _filters)
                  GestureDetector(
                    onTap: () => setState(() => _filter = f),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: f == _filter ? AppColors.button : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Text(
                        f,
                        style: TextStyle(
                          fontSize: 13,
                          color: f == _filter
                              ? Colors.white
                              : AppColors.primaryBrown,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          if (recipes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Text(
                  _saved.isEmpty
                      ? 'Поки що нічого не збережено.\nНатисніть сердечко на рецепті.'
                      : 'Нічого не знайдено',
                  textAlign: TextAlign.center,
                  style: TextStyle(height: 1.4, color: AppColors.subtitleBrown),
                ),
              ),
            )
          else
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.85,
              children: recipes
                  .map((r) => RecipeCard(
                        recipe: r,
                        saved: true,
                        onTap: () => _open(r),
                        onHeart: () => _remove(r),
                      ))
                  .toList(),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}