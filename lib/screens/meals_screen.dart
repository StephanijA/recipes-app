
import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';
import 'recipe_details_screen.dart';

class MealsScreen extends StatefulWidget {
  final String categoryName;

  const MealsScreen({
    super.key,
    required this.categoryName,
  });

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final ApiService apiService = ApiService();

  late Future<List<Meal>> meals;

  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    meals = apiService.getMealsByCategory(widget.categoryName);
  }

  Future<void> toggleFavorite(String mealId) async {
    bool favorite = await FavoritesService.isFavorite(mealId);

    if (favorite) {
      await FavoritesService.removeFavorite(mealId);
    } else {
      await FavoritesService.addFavorite(mealId);
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
        backgroundColor: const Color(0xFF356B50),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search recipes...',
                hintStyle: const TextStyle(
                  color: Color(0xFF8A998F),
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFF356B50),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFFDCE6DD),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFF356B50),
                    width: 1.5,
                  ),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: meals,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Error loading recipes'),
                  );
                }

                final allMeals = snapshot.data ?? [];

                final filteredMeals = allMeals.where((meal) {
                  return meal.name.toLowerCase().contains(searchQuery);
                }).toList();

                if (filteredMeals.isEmpty) {
                  return const Center(
                    child: Text('No recipes found'),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: filteredMeals.length,
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 165,
                  ),
                  itemBuilder: (context, index) {
                    final meal = filteredMeals[index];

                    return Card(
                      margin: EdgeInsets.zero,
                      elevation: 4,
                      shadowColor: const Color(0x30356B50),
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Stack(
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      RecipeDetailsScreen(
                                        mealId: meal.id,
                                      ),
                                ),
                              );
                            },
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: Image.network(
                                    meal.image,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    errorBuilder:
                                        (context, error, stackTrace) {
                                      return const Center(
                                        child: Icon(
                                          Icons.restaurant,
                                          size: 35,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                Container(
                                  height: 43,
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                  ),
                                  color: Colors.white,
                                  child: Text(
                                    meal.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF356B50),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Positioned(
                            top: 5,
                            right: 5,
                            child: FutureBuilder<bool>(
                              future: FavoritesService.isFavorite(meal.id),
                              builder: (context, snapshot) {
                                bool isFavorite = snapshot.data ?? false;

                                return Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 34,
                                      minHeight: 34,
                                    ),
                                    iconSize: 21,
                                    icon: Icon(
                                      isFavorite
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      toggleFavorite(meal.id);
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
