
import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';
import 'recipe_details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final ApiService apiService = ApiService();

  Future<List<Meal>> loadFavorites() async {
    List<String> favoriteIds =
    await FavoritesService.getFavorites();

    List<Meal> favoriteMeals = [];

    for (String id in favoriteIds) {
      Meal? meal = await apiService.getMealDetails(id);

      if (meal != null) {
        favoriteMeals.add(meal);
      }
    }

    return favoriteMeals;
  }

  void removeFavorite(String id) async {
    await FavoritesService.removeFavorite(id);

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Омилени рецепти'),
        backgroundColor: const Color(0xFF496B50),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Meal>>(
        future: loadFavorites(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Грешка при преземање на омилените рецепти.'),
            );
          }

          List<Meal> meals = snapshot.data ?? [];

          if (meals.isEmpty) {
            return const Center(
              child: Text(
                'Сè уште немаш омилени рецепти ❤️',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: meals.length,
            itemBuilder: (context, index) {
              Meal meal = meals[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(8),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      meal.image,
                      width: 75,
                      height: 75,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(
                    meal.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(meal.category ?? 'Рецепт'),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.favorite,
                      color: Colors.red,
                    ),
                    onPressed: () {
                      removeFavorite(meal.id);
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            RecipeDetailsScreen(mealId: meal.id),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

