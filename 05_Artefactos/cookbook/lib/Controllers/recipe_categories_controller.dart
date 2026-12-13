import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../auth.dart';
import '../Models/recipe_categories_model.dart';
import '../Models/recipes_model.dart';

class RecipeCategoriesController {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api/recipe-categories';
    }
    return 'http://localhost:3000/api/recipe-categories';
  }

  static Future<List<RecipeCategory>> fetchByRecipe(int recipeId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/recipe/$recipeId'),
        headers: await AuthService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body
            .map((item) =>
                RecipeCategory.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
            'Erro ao carregar categorias da receita: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha ao ligar ao servidor: $e');
    }
  }

  static Future<List<Receita>> fetchRecipesByCategory(int categoryId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/category/$categoryId'),
        headers: await AuthService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body
            .map((item) => Receita.fromJson(item as Map<String, dynamic>))
            .toList();
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception(
            'Erro ao carregar receitas da categoria: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha ao ligar ao servidor: $e');
    }
  }

  static Future<bool> addCategory({
    required int recipeId,
    required int categoryId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode({
          'rca_id_receita': recipeId,
          'rca_id_categoria': categoryId,
        }),
      );
      return response.statusCode == 201 || response.statusCode == 409;
    } catch (e) {
      debugPrint('Erro ao associar categoria à receita: $e');
      return false;
    }
  }

  static Future<bool> removeCategory(int recipeId, int categoryId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$recipeId/$categoryId'),
        headers: await AuthService.getAuthHeaders(),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Erro ao remover categoria da receita: $e');
      return false;
    }
  }
}