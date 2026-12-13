import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class Categoria {
  final int id;
  final String nome;

  const Categoria({required this.id, required this.nome});

  factory Categoria.fromJson(Map<String, dynamic> json) {
    return Categoria(
      id: json['cat_id_categoria'] as int,
      nome: json['cat_nome'] as String,
    );
  }
}

class CategoriesController {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api/categories';
    }
    return 'http://localhost:3000/api/categories';
  }

  static Future<List<Categoria>> fetchCategorias() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body
            .map((item) => Categoria.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('Erro ao carregar categorias: $e');
    }
    return [];
  }
  
  static Future<Map<int, Set<int>>> fetchLigacoes() async {
    final Map<int, Set<int>> resultado = {};
    try {
      final response = await http.get(Uri.parse('$baseUrl/links'));
      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        for (final item in body) {
          final idReceita = item['rca_id_receita'] as int;
          final idCategoria = item['rca_id_categoria'] as int;
          resultado.putIfAbsent(idReceita, () => {}).add(idCategoria);
        }
      }
    } catch (e) {
      debugPrint('Erro ao carregar ligações de categorias: $e');
    }
    return resultado;
  }
}