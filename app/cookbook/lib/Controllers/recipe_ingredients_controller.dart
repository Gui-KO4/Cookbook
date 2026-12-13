import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../auth.dart';
import '../Models/recipe_ingredients_model.dart';

class RecipeIngredientsController {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api/recipe-ingredients';
    }
    return 'http://localhost:3000/api/recipe-ingredients';
  }

  static Future<List<RecipeIngredient>> fetchByRecipe(int recipeId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$recipeId'),
        headers: await AuthService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body
            .map((item) =>
                RecipeIngredient.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
            'Erro ao carregar ingredientes da receita: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha ao ligar ao servidor: $e');
    }
  }

  static Future<bool> addIngredient(RecipeIngredient ingredient) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode(ingredient.toJson()),
      );
      return response.statusCode == 201;
    } catch (e) {
      debugPrint('Erro ao adicionar ingrediente à receita: $e');
      return false;
    }
  }

  static Future<bool> addIngredientData({
    required int recipeId,
    required int ingredientId,
    required double quantidade,
    required String unidade,
    String? nota,
  }) async {
    final cleanNota = nota?.trim();
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode({
          'lst_id_receita': recipeId,
          'lst_id_ingrediente': ingredientId,
          'lst_quantidade': quantidade,
          'lst_unidade': unidade.trim(),
          'lst_nota':
              (cleanNota != null && cleanNota.isNotEmpty) ? cleanNota : null,
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      debugPrint('Erro ao adicionar ingrediente à receita: $e');
      return false;
    }
  }

  static Future<bool> updateIngredient({
    required int recipeId,
    required int ingredientId,
    double? quantidade,
    String? unidade,
    String? nota,
  }) async {
    final Map<String, dynamic> values = {
      if (quantidade != null) 'lst_quantidade': quantidade,
      if (unidade != null) 'lst_unidade': unidade,
      if (nota != null) 'lst_nota': nota,
    };

    if (values.isEmpty) return false;

    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/$recipeId/$ingredientId'),
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode(values),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Erro ao atualizar ingrediente da receita: $e');
      return false;
    }
  }

  static Future<bool> removeIngredient(int recipeId, int ingredientId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$recipeId/$ingredientId'),
        headers: await AuthService.getAuthHeaders(),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Erro ao remover ingrediente da receita: $e');
      return false;
    }
  }
}