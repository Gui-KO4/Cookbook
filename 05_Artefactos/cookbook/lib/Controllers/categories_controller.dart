import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../auth.dart';
import '../Models/categories_model.dart';

class CategoriesController {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api/categories';
    }
    return 'http://localhost:3000/api/categories';
  }

  static Future<List<Categoria>> fetchAll() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: await AuthService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body
            .map((item) => Categoria.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Erro ao carregar categorias: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha ao ligar ao servidor: $e');
    }
  }

  static Future<Categoria?> fetchById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$id'),
        headers: await AuthService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return Categoria.fromJson(body);
      }
      return null;
    } catch (e) {
      debugPrint('Erro ao carregar categoria: $e');
      return null;
    }
  }

  static Future<Categoria?> create(String nome) async {
    final trimmed = nome.trim();
    if (trimmed.isEmpty) return null;

    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode({'cat_nome': trimmed}),
      );

      if (response.statusCode == 201) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return Categoria.fromJson(body);
      }
      return null;
    } catch (e) {
      debugPrint('Erro ao criar categoria: $e');
      return null;
    }
  }

  static Future<Categoria?> update(int id, String nome) async {
    final trimmed = nome.trim();
    if (trimmed.isEmpty) return null;

    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/$id'),
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode({'cat_nome': trimmed}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return Categoria.fromJson(body);
      }
      return null;
    } catch (e) {
      debugPrint('Erro ao atualizar categoria: $e');
      return null;
    }
  }

  static Future<bool> delete(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$id'),
        headers: await AuthService.getAuthHeaders(),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Erro ao eliminar categoria: $e');
      return false;
    }
  }
}