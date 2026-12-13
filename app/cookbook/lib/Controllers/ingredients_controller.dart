import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../auth.dart';
import '../Models/ingredients_model.dart';

class IngredientsController {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  Future<List<Ingrediente>> fetchAllIngredients() async {
    final url = Uri.parse('$baseUrl/ingredients');
    try {
      final response = await http.get(
        url,
        headers: await AuthService.getAuthHeaders(),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data
            .map((item) => Ingrediente.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        debugPrint('Error fetching ingredients: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Failed to fetch ingredients: $e');
    }
    return [];
  }

  Future<Ingrediente?> createIngredient(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;

    final url = Uri.parse('$baseUrl/ingredients');
    try {
      final response = await http.post(
        url,
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode({'name': trimmed}),
      );
      if (response.statusCode == 201) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return Ingrediente.fromJson(data);
      }
      debugPrint('Error creating ingredient: ${response.statusCode}');
    } catch (e) {
      debugPrint('Failed to create ingredient: $e');
    }
    return null;
  }
}