import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/recipe.dart';
import '../theme/app_colors.dart';
import '../widgets/recipe_image.dart';

class CookingModeScreen extends StatefulWidget {
  final Recipe recipe;
  final int servings;

  const CookingModeScreen({
    super.key,
    required this.recipe,
    required this.servings,
  });

  @override
  State<CookingModeScreen> createState() => _CookingModeScreenState();
}

class _CookingModeScreenState extends State<CookingModeScreen> {
  int _step = 0;
  Timer? _timer;
  int _secondsLeft = 0;
  bool _running = false;
  final Set<int> _checked = {}; // інгредієнти з галочкою

  int? get _timerMinutes => widget.recipe.stepTimers[_step];

  @override
  void initState() {
    super.initState();
    _resetTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _resetTimer() {
    _timer?.cancel();
    _running = false;
    _secondsLeft = (_timerMinutes ?? 0) * 60;
  }

  void _startTimer() {
    if (_secondsLeft == 0) return;
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() {
          _secondsLeft = 0;
          _running = false;
        });
        return;
      }
      setState(() => _secondsLeft--);
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  String get _timeText {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _next() {
    final total = widget.recipe.steps.length;
    if (_step < total - 1) {
      setState(() {
        _step++;
        _resetTimer();
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const CookingDoneScreen()),
      );
    }
  }

  void _previous() {
    setState(() {
      _step--;
      _resetTimer();
    });
  }

  // Нижня панель зі списком інгредієнтів
  void _showIngredients() {
    final recipe = widget.recipe;
    final factor = widget.servings / recipe.baseServings;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        // StatefulBuilder дозволяє оновлювати галочки всередині панелі
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Інгредієнти',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBrown,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Порцій: ${widget.servings}',
                      style: TextStyle(color: AppColors.subtitleBrown),
                    ),
                    const SizedBox(height: 12),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            for (var i = 0; i < recipe.ingredients.length; i++)
                              InkWell(
                                onTap: () => setSheetState(() {
                                  if (!_checked.add(i)) _checked.remove(i);
                                }),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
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
                                            fontSize: 16,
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
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final total = recipe.steps.length;
    final isLast = _step == total - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // Шапка із закриттям
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Режим готування',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryBrown,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          recipe.title,
                          style: TextStyle(color: AppColors.subtitleBrown),
                        ),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: AppColors.selectedCard,
                    child: IconButton(
                      icon: Icon(Icons.close, color: AppColors.primaryBrown),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Номер кроку і кнопка "Інгредієнти"
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Крок ${_step + 1} з $total',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.subtitleBrown,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _showIngredients,
                    icon: Icon(Icons.list_alt, size: 18, color: AppColors.button),
                    label: Text(
                      'Інгредієнти',
                      style: TextStyle(color: AppColors.button),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Смужки прогресу
              Row(
                children: [
                  for (var i = 0; i < total; i++)
                    Expanded(
                      child: Container(
                        height: 4,
                        margin: EdgeInsets.only(right: i == total - 1 ? 0 : 6),
                        decoration: BoxDecoration(
                          color: i <= _step ? AppColors.button : AppColors.track,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              // Фото страви
              if (recipe.imagePath != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 150,
                    width: double.infinity,
                    child: RecipeImage(path: recipe.imagePath),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Текст кроку
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    recipe.steps[_step],
                    style: TextStyle(
                      fontSize: 24,
                      height: 1.4,
                      color: AppColors.primaryBrown,
                    ),
                  ),
                ),
              ),

              // Таймер показуємо тільки на кроках, де він є
              if (_timerMinutes != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Таймер',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.subtitleBrown,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _timeText,
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBrown,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.button,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(46),
                              ),
                              onPressed: _running ? _pauseTimer : _startTimer,
                              child: Text(_running ? 'Пауза' : 'Почати'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.selectedCard,
                                foregroundColor: AppColors.primaryBrown,
                                minimumSize: const Size.fromHeight(46),
                              ),
                              onPressed: () => setState(_resetTimer),
                              child: const Text('Скинути'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Кнопки навігації
              Row(
                children: [
                  if (_step > 0)
                    TextButton(
                      onPressed: _previous,
                      child: Text(
                        'Назад',
                        style: TextStyle(color: AppColors.subtitleBrown),
                      ),
                    ),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.button,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _next,
                        child: Text(isLast ? 'Завершити' : 'Наступний крок'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// Фінальний екран
class CookingDoneScreen extends StatelessWidget {
  const CookingDoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 32),
              Text(
                'TastyTally',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBrown,
                ),
              ),
              const Spacer(),
              Image.asset('assets/images/cat_logo.png', height: 130),
              const SizedBox(height: 40),
              Text(
                'Смачного! Страва готова',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBrown,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Ви створили маленьке диво на кухні.\nЧас насолодитися кожним шматочком!',
                textAlign: TextAlign.center,
                style: TextStyle(height: 1.4, color: AppColors.subtitleBrown),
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
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: const Text('Повернутися до рецептів'),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Трохи турботи — і все смакує краще.',
                style: TextStyle(fontSize: 12, color: AppColors.subtitleBrown),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}