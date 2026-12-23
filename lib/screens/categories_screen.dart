
import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';
import 'recipe_details_screen.dart';
import 'favorites_screen.dart';
import '../services/notification_service.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ApiService apiService = ApiService();

  late Future<List<Category>> categories;

  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    categories = apiService.getCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: const Text('Recipe App'),
        centerTitle: true,
        backgroundColor: const Color(0xFF356B50),

        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Favorites',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FavoritesScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            tooltip: 'Recipe of the Day',
            onPressed: () async {
              final randomMeal = await apiService.getRandomMeal();

              if (!mounted) return;

              if (randomMeal != null) {
                await NotificationService.scheduleDailyReminder(randomMeal.name);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Today\'s recipe: ${randomMeal.name}',
                    ),
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Random Recipe',
            onPressed: () async {
              final randomMeal = await apiService.getRandomMeal();

              if (!mounted) return;

              if (randomMeal != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RecipeDetailsScreen(
                      mealId: randomMeal.id,
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search categories...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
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
            child: FutureBuilder<List<Category>>(
              future: categories,
              builder: (context, snapshot) {

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Error loading categories'),
                  );
                }

                final allCategories = snapshot.data ?? [];

                final filteredCategories = allCategories
                    .where((category) => category.name
                    .toLowerCase()
                    .contains(searchQuery))
                    .toList();

                if (filteredCategories.isEmpty) {
                  return const Center(
                    child: Text('No categories found'),
                  );
                }


                return GridView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: filteredCategories.length,

                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 225,
                  ),

                  itemBuilder: (context, index) {
                    final category = filteredCategories[index];

                    return CategoryCard(category: category);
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

