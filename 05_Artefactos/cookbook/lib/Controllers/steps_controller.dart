import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../auth.dart';
import '../Models/steps_model.dart';

class StepsController {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api/steps';
    }
    return 'http://localhost:3000/api/steps';
  }

  static Future<List<RecipeStep>> fetchByRecipe(int recipeId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$recipeId'),
        headers: await AuthService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body
            .map((item) => RecipeStep.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
            'Erro ao carregar passos da receita: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha ao ligar ao servidor: $e');
    }
  }

  static Future<RecipeStep?> createStep(RecipeStep step) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode(step.toJson()),
      );

      if (response.statusCode == 201) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return RecipeStep.fromJson(body);
      }
      return null;
    } catch (e) {
      debugPrint('Erro ao criar passo: $e');
      return null;
    }
  }

  static Future<bool> addStep({
    required int recipeId,
    required int ordem,
    required String instrucoes,
    int? duracaoMin,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode({
          'pso_id_receita': recipeId,
          'pso_ordem': ordem,
          'pso_instrucoes': instrucoes.trim(),
          'pso_duracao_min': duracaoMin,
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      debugPrint('Erro ao criar passo: $e');
      return false;
    }
  }

  static Future<bool> updateStep({
    required int stepId,
    int? ordem,
    String? instrucoes,
    int? duracaoMin,
  }) async {
    final Map<String, dynamic> payload = {
      if (ordem != null) 'pso_ordem': ordem,
      if (instrucoes != null) 'pso_instrucoes': instrucoes,
      if (duracaoMin != null) 'pso_duracao_min': duracaoMin,
    };

    if (payload.isEmpty) return false;

    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/$stepId'),
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode(payload),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Erro ao atualizar passo: $e');
      return false;
    }
  }

  static Future<bool> deleteStep(int stepId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$stepId'),
        headers: await AuthService.getAuthHeaders(),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Erro ao remover passo: $e');
      return false;
    }
  }
}