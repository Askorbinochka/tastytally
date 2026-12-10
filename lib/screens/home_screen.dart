import 'package:material_ui/material_ui.dart';
import '../models/recipe.dart';
import '../theme/app_colors.dart';
import '../widgets/recipe_image.dart';
import 'login_screen.dart';
import 'recipe_detail_screen.dart';
import '../database/recipe_repository.dart';

class HomeScreen extends StatefulWidget {
  final bool isGuest;
  final int? userId;

  const HomeScreen({super.key, required this.isGuest, this.userId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _categories = ['Сніданки', 'Обіди', 'Вечері', 'Десерти', 'Випічка'];

  String _category = 'Десерти';
  String _query = '';

    List<Recipe> _all = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final recipes = await RecipeRepository.instance.getAll(userId: widget.userId);
    if (!mounted) return;
    setState(() {
      _all = recipes;
      _loading = false;
    });
  }

  List<Recipe> get _filtered {
    final q = _query.trim().toLowerCase();
    return _all.where((r) {
      if (q.isNotEmpty) return r.title.toLowerCase().contains(q);
      return r.category == _category;
    }).toList();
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

          // Шапка
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isGuest ? 'ГОТУЙТЕ ІЗ ЗАДОВОЛЕННЯМ' : 'З ПОВЕРНЕННЯМ',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1,
                        color: AppColors.subtitleBrown,
                      ),
                    ),
                    Text(
                      'TastyTally',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBrown,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.isGuest)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.button,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  },
                  child: const Text('Увійти'),
                )
              else
                CircleAvatar(
                  backgroundColor: AppColors.selectedCard,
                  child: Icon(Icons.person_outline, color: AppColors.primaryBrown),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Пошук
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Пошук рецептів, десертів, сніданків...',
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

          // Категорії
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: _categories
                  .map((c) => _CategoryChip(
                        label: c,
                        selected: c == _category,
                        onTap: () => setState(() => _category = c),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 24),

          if (_query.isEmpty) ...[
            const _SectionLabel('РЕЦЕПТ ДНЯ'),
            const SizedBox(height: 12),
            if (_all.isNotEmpty) _FeaturedCard(recipe: _all.first),
            const SizedBox(height: 24),
          ],

          _SectionLabel(_query.isEmpty ? 'ОСОБЛИВІ СМАКОЛИКИ' : 'РЕЗУЛЬТАТИ ПОШУКУ'),
          const SizedBox(height: 12),

          if (recipes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'Нічого не знайдено',
                  style: TextStyle(color: AppColors.subtitleBrown),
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
              children: recipes.map((r) => _RecipeCard(recipe: r)).toList(),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        letterSpacing: 1,
        color: AppColors.primaryBrown,
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.button : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: selected ? Colors.white : AppColors.primaryBrown,
          ),
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final Recipe recipe;

  const _FeaturedCard({required this.recipe});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RecipeDetailScreen(recipe: recipe),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 190,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RecipeImage(path: recipe.imagePath),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black54],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 14, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          '${recipe.minutes} хв',
                          style: const TextStyle(fontSize: 13, color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;

  const _RecipeCard({required this.recipe});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RecipeDetailScreen(recipe: recipe),
          ),
        );
      },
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
            Expanded(child: RecipeImage(path: recipe.imagePath)),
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
                      Icon(Icons.access_time, size: 13, color: AppColors.subtitleBrown),
                      const SizedBox(width: 4),
                      Text(
                        '${recipe.minutes} хв',
                        style: TextStyle(fontSize: 12, color: AppColors.subtitleBrown),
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