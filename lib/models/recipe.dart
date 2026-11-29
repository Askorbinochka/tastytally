class Recipe {
  final String title;
  final String category;
  final int minutes;
  final String? imagePath; // шлях до фото; поки що може бути порожнім

  const Recipe({
    required this.title,
    required this.category,
    required this.minutes,
    this.imagePath,
  });
}
// Тимчасові дані.
const List<Recipe> sampleRecipes = [
  Recipe(title: 'Шоколадний фондан', category: 'Десерти', minutes: 25),
  Recipe(title: 'Макадамієвий карамельний тарт', category: 'Десерти', minutes: 45),
  Recipe(title: 'Класичний французький круасан', category: 'Випічка', minutes: 90),
  Recipe(title: 'Вівсянка з ягодами', category: 'Сніданки', minutes: 15),
  Recipe(title: 'Курка з рисом та овочами', category: 'Обіди', minutes: 35),
  Recipe(title: 'Овочевий салат із сиром', category: 'Вечері', minutes: 15),
];