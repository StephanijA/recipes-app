
class Meal {
  String id;
  String name;
  String image;
  String? category;
  String? instructions;
  String? youtube;
  List<String> ingredients;

  Meal({
    required this.id,
    required this.name,
    required this.image,
    this.instructions,
    this.category,
    this.youtube,
    this.ingredients = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    List<String> ingredientsList = [];

    for (int i = 1; i <= 20; i++) {
      String? ingredient = json['strIngredient$i'];
      String? measure = json['strMeasure$i'];

      if (ingredient != null && ingredient.trim().isNotEmpty) {
        String value = ingredient;

        if (measure != null && measure.trim().isNotEmpty) {
          value = '$measure $ingredient';
        }

        ingredientsList.add(value);
      }
    }

    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      image: json['strMealThumb'] ?? '',
      category: json['strCategory'],
      instructions: json['strInstructions'],
      youtube: json['strYoutube'],
      ingredients: ingredientsList,
    );
  }
}

