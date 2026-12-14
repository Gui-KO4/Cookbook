import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../auth.dart';
import '/Models/recipes_model.dart';

class ReceitaService {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api/recipes';
    }
    return 'http://localhost:3000/api/recipes';
  }

  static Future<List<Receita>> fetchReceitas() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/public/with-username'),
        headers: await AuthService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.map((item) => Receita.fromJson(item)).toList();
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception('Erro ao carregar receitas: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha ao ligar ao servidor: $e');
    }
  }

  static Future<List<Receita>> fetchReceitasPorUser(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/$userId'),
        headers: await AuthService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.map((item) => Receita.fromJson(item)).toList();
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception(
            'Erro ao carregar receitas do utilizador: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha ao ligar ao servidor: $e');
    }
  }

  static Future<List<Receita>> fetchReceitasPorUserComRating(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/$userId/with-rating'),
        headers: await AuthService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.map((item) => Receita.fromJson(item)).toList();
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception('Erro ao carregar receitas: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha ao ligar ao servidor: $e');
    }
  }

  static Future<Receita> fetchReceitaPorId(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$id'),
        headers: await AuthService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final dynamic body = jsonDecode(response.body);
        if (body is List && body.isNotEmpty) {
          return Receita.fromJson(body[0]);
        } else if (body is Map<String, dynamic>) {
          return Receita.fromJson(body);
        } else {
          throw Exception('Receita não encontrada');
        }
      } else {
        throw Exception('Erro ao carregar receita: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha ao ligar ao servidor: $e');
    }
  }

  static Future<int> fetchNewRecipesCount() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/new/count'),
        headers: await AuthService.getAuthHeaders(),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        final rawCount = body['AmountOfNewRecipes'];
        if (rawCount is int) return rawCount;
        return int.tryParse('$rawCount') ?? 0;
      }
      return 0;
    } catch (e) {
      debugPrint('Erro ao carregar contagem de receitas novas: $e');
      return 0;
    }
  }

  static Future<Receita?> createReceita({
    required String titulo,
    String? descricao,
    required int tempoPreparacao,
    int tempoForno = 0,
    String dificuldade = 'Medio',
    String visibilidade = 'Publico',
    String? foto,
  }) async {
    try {
      final cleanDescricao = descricao?.trim();
      final cleanFoto = foto?.trim();

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode({
          'rec_titulo': titulo.trim(),
          'rec_descricao':
              (cleanDescricao != null && cleanDescricao.isNotEmpty)
                  ? cleanDescricao
                  : null,
          'rec_tempo_preparacao': tempoPreparacao,
          'rec_tempo_forno': tempoForno,
          'rec_dificuldade': dificuldade,
          'rec_visibilidade': visibilidade,
          'rec_foto':
              (cleanFoto != null && cleanFoto.isNotEmpty) ? cleanFoto : null,
        }),
      );

      if (response.statusCode == 201) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return Receita.fromJson(body);
      }
      debugPrint(
          'Erro ao criar receita: ${response.statusCode} ${response.body}');
      return null;
    } catch (e) {
      debugPrint('Falha ao criar receita: $e');
      return null;
    }
  }

  static Future<bool> updateVisibility(int id, String visibilidade) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/$id'),
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode({'rec_visibilidade': visibilidade}),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Erro ao alterar visibilidade: $e');
      return false;
    }
  }

  static Future<bool> deleteRecipe(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$id'),
        headers: await AuthService.getAuthHeaders(),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Erro ao apagar receita: $e');
      return false;
    }
  }
}