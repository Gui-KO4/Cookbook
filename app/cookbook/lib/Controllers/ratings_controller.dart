import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../Models/ratings_model.dart';

class RatingsController {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api/ratings';
    }
    return 'http://localhost:3000/api/ratings';
  }

  static Future<RecipeRatingsSummary> fetchByRecipe(int recipeId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$recipeId'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return RecipeRatingsSummary.fromJson(body);
      } else {
        throw Exception(
            'Erro ao carregar classificações: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha ao ligar ao servidor: $e');
    }
  }

  static Future<Rating?> fetchUserRating(int recipeId, int userId) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/$recipeId/user/$userId'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        final rawRating = body['avaliacao'];
        if (rawRating is Map<String, dynamic>) {
          return Rating.fromJson(rawRating);
        }
      }
      return null;
    } catch (e) {
      debugPrint('Erro ao carregar classificação do utilizador: $e');
      return null;
    }
  }

  static Future<Rating?> saveRating({
    required int userId,
    required int recipeId,
    required int classificacao,
  }) async {
    if (classificacao < 1 || classificacao > 5) return null;

    try {
      final rating = Rating(
        idUtilizador: userId,
        idReceita: recipeId,
        classificacao: classificacao,
      );
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(rating.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return Rating.fromJson(body);
      }
      return null;
    } catch (e) {
      debugPrint('Erro ao guardar classificação: $e');
      return null;
    }
  }

  static Future<bool> removeRating(int recipeId, int userId) async {
    try {
      final response =
          await http.delete(Uri.parse('$baseUrl/$recipeId/user/$userId'));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Erro ao remover classificação: $e');
      return false;
    }
  }
}