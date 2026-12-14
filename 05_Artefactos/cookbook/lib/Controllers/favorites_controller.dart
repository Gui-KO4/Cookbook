import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../auth.dart';
import '../Models/favorites_model.dart';
import '../Models/recipes_model.dart';

class FavoritesController {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api/favorites';
    }
    return 'http://localhost:3000/api/favorites';
  }

  static Future<List<Favorite>> fetchFavoritesByUser(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$userId'),
        headers: await AuthService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body
            .map((item) =>
                Favorite.fromJson(item as Map<String, dynamic>, userId: userId))
            .toList();
      } else {
        throw Exception('Erro ao carregar favoritos: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha ao ligar ao servidor: $e');
    }
  }

  static Future<List<Favorite>> fetchFavoritesByUserWithRating(
    int userId,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/with-rating/$userId'),
        headers: await AuthService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body
            .map(
              (item) => Favorite.fromJson(
                item as Map<String, dynamic>,
                userId: userId,
              ),
            )
            .toList();
      } else {
        throw Exception('Erro ao carregar favoritos: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha ao ligar ao servidor: $e');
    }
  }

  static Future<List<Receita>> fetchSavedRecipes(int userId) async {
    final favorites = await fetchFavoritesByUserWithRating(userId);
    final List<Receita> recipes = [];
    for (final fav in favorites) {
      if (fav.receita != null) {
        recipes.add(fav.receita!);
      }
    }
    return recipes;
  }

  static Future<bool> isFavorite(int userId, int recipeId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$userId/$recipeId'),
        headers: await AuthService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return body['isFavorite'] == true;
      }
      return false;
    } catch (e) {
      debugPrint('Erro ao verificar favorito: $e');
      return false;
    }
  }

  static Future<bool> addFavorite(int userId, int recipeId) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode({'fav_id_receita': recipeId}),
      );
      return response.statusCode == 201 || response.statusCode == 409;
    } catch (e) {
      debugPrint('Erro ao adicionar favorito: $e');
      return false;
    }
  }

  static Future<bool> removeFavorite(int userId, int recipeId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$userId/$recipeId'),
        headers: await AuthService.getAuthHeaders(),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Erro ao remover favorito: $e');
      return false;
    }
  }

  static Future<bool> toggleFavorite({
    required int userId,
    required int recipeId,
    required bool isCurrentlyFavorite,
  }) async {
    return isCurrentlyFavorite
        ? removeFavorite(userId, recipeId)
        : addFavorite(userId, recipeId);
  }
}