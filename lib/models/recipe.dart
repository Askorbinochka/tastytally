class Ingredient {
  final double amount;
  final String unit;
  final String name;

  const Ingredient(this.amount, this.unit, this.name);

  // Текст для показу, помножений на коефіцієнт порцій
  String describe(double factor) {
    final value = amount * factor;
    final text = value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
    return unit.isEmpty ? '$text $name' : '$text $unit $name';
  }
}

class Recipe {
  final int? id; 
  final String title;
  final String category;
  final int minutes;
  final String? imagePath;
  final String difficulty;
  final int baseServings; // на скільки порцій розраховані кількості
  final List<Ingredient> ingredients;
  final List<String> steps;
  final Map<int, int> stepTimers; // номер кроку (з 0) -> хвилини

  const Recipe({
    this.id,
    required this.title,
    required this.category,
    required this.minutes,
    this.imagePath,
    this.difficulty = 'Середня складність',
    this.baseServings = 2,
    this.ingredients = const [],
    this.steps = const [],
    this.stepTimers = const {},
  });
}

// Тимчасові дані. 
const List<Recipe> sampleRecipes = [
  Recipe(
    title: 'Шоколадний фондан',
    category: 'Десерти',
    minutes: 25,
    imagePath: 'assets/images/fondant.jpg',
    ingredients: [
      Ingredient(150, 'г', 'темного шоколаду (70%)'),
      Ingredient(110, 'г', 'вершкового масла'),
      Ingredient(3, '', 'великі яйця'),
      Ingredient(50, 'г', 'цукру'),
    ],
    steps: [
      'Розігрійте духовку до 200°C. Змастіть формочки маслом і злегка присипте какао-порошком.',
      'Розтопіть темний шоколад та вершкове масло на водяній бані до однорідності.',
      'Збийте яйця з цукром, влийте шоколадну масу й перемішайте.',
      'Розлийте тісто по формочках і випікайте 10-12 хвилин.',
    ],
        stepTimers: {3: 12}, 
  ),
 Recipe(
    title: 'Макадамієвий карамельний тарт',
    category: 'Десерти',
    minutes: 45,
    imagePath: 'assets/images/tart.jpg',
  ),
  Recipe(
    title: 'Класичний французький круасан',
    category: 'Випічка',
    minutes: 90,
    imagePath: 'assets/images/croissant.jpg',
  ),
  Recipe(title: 'Вівсянка з ягодами', category: 'Сніданки', minutes: 15,imagePath: 'assets/images/oatmeal.jpg'),
  Recipe(title: 'Курка з рисом та овочами', category: 'Обіди', minutes: 35,imagePath: 'assets/images/chicken.jpg'),
  Recipe(title: 'Овочевий салат із сиром', category: 'Вечері', minutes: 15,imagePath: 'assets/images/salad.jpg'),
];