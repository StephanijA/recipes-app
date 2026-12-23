
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const String favoritesKey = 'favorite_meals';

  static Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(favoritesKey) ?? [];
  }

  static Future<void> addFavorite(String mealId) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> favorites = prefs.getStringList(favoritesKey) ?? [];

    if (!favorites.contains(mealId)) {
      favorites.add(mealId);
      await prefs.setStringList(favoritesKey, favorites);
    }
  }

  static Future<void> removeFavorite(String mealId) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> favorites = prefs.getStringList(favoritesKey) ?? [];

    favorites.remove(mealId);
    await prefs.setStringList(favoritesKey, favorites);
  }

  static Future<bool> isFavorite(String mealId) async {
    final favorites = await getFavorites();
    return favorites.contains(mealId);
  }
}

