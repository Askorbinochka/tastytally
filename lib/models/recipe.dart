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
  final int? userId; 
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
   this.userId,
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
    baseServings: 6,
    ingredients: [
      Ingredient(200, 'г', 'готового пісочного тіста'),
      Ingredient(150, 'г', 'цукру'),
      Ingredient(100, 'мл', 'вершків 33%'),
      Ingredient(60, 'г', 'вершкового масла'),
      Ingredient(150, 'г', 'макадамії'),
      Ingredient(1, 'щіпка', 'солі'),
    ],
    steps: [
      'Викладіть тісто у форму й випікайте основу при 180°C до легкого золотистого кольору.',
      'Розтопіть цукор на сухій сковороді до янтарного кольору, обережно додайте масло та вершки.',
      'Змішайте карамель з горіхами й викладіть на основу.',
      'Дайте тарту охолонути перед нарізанням.',
    ],
    stepTimers: {0: 15, 3: 20},
  ),
  Recipe(
    title: 'Класичний французький круасан',
    category: 'Випічка',
    minutes: 90,
    imagePath: 'assets/images/croissant.jpg',
    baseServings: 4,
    ingredients: [
      Ingredient(250, 'г', 'листкового тіста'),
      Ingredient(1, '', 'яйце для змащування'),
      Ingredient(30, 'г', 'вершкового масла'),
      Ingredient(20, 'г', 'цукру'),
    ],
    steps: [
      'Розігрійте духовку до 200°C.',
      'Розкачайте тісто, наріжте трикутниками й скрутіть у круасани.',
      'Залиште заготовки відпочити.',
      'Змастіть круасани збитим яйцем.',
      'Випікайте до золотистої скоринки.',
    ],
    stepTimers: {2: 30, 4: 20},
  ),
  Recipe(
    title: 'Вівсянка з ягодами',
    category: 'Сніданки',
    minutes: 15,
    imagePath: 'assets/images/oatmeal.jpg',
    baseServings: 1,
    ingredients: [
      Ingredient(50, 'г', 'вівсяних пластівців'),
      Ingredient(150, 'мл', 'молока'),
      Ingredient(80, 'г', 'ягід'),
      Ingredient(1, 'ч. л.', 'меду'),
    ],
    steps: [
      'Залийте пластівці молоком.',
      'Варіть на невеликому вогні, помішуючи.',
      'Додайте ягоди й мед, перемішайте.',
    ],
    stepTimers: {1: 5},
  ),
  Recipe(
    title: 'Курка з рисом та овочами',
    category: 'Обіди',
    minutes: 35,
    imagePath: 'assets/images/chicken.jpg',
    baseServings: 2,
    ingredients: [
      Ingredient(300, 'г', 'курячого філе'),
      Ingredient(150, 'г', 'рису'),
      Ingredient(1, '', 'морква'),
      Ingredient(1, '', 'болгарський перець'),
      Ingredient(1, '', 'цибулина'),
      Ingredient(2, 'ст. л.', 'олії'),
      Ingredient(300, 'мл', 'води'),
    ],
    steps: [
      'Наріжте курку й овочі невеликими шматочками.',
      'Обсмажте курку на олії до золотистого кольору.',
      'Додайте овочі та промитий рис, залийте водою, посоліть.',
      'Тушкуйте під кришкою до готовності рису.',
    ],
    stepTimers: {1: 7, 3: 18},
  ),
  Recipe(
    title: 'Овочевий салат із сиром',
    category: 'Вечері',
    minutes: 15,
    imagePath: 'assets/images/salad.jpg',
    baseServings: 2,
    ingredients: [
      Ingredient(2, '', 'помідори'),
      Ingredient(1, '', 'огірок'),
      Ingredient(100, 'г', 'сиру фета'),
      Ingredient(1, 'ст. л.', 'оливкової олії'),
    ],
    steps: [
      'Наріжте помідори й огірок.',
      'Додайте сир, полийте олією та обережно перемішайте.',
    ],
  ),
];