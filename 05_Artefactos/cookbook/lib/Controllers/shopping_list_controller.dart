import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../auth.dart';
import '../Models/recipe_ingredients_model.dart';
import '../Models/shopping_list_model.dart';

class ShoppingListController {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  Future<List<ShoppingItem>> fetchShoppingList(int userId) async {
    final url = Uri.parse('$baseUrl/shopping-list/$userId');
    try {
      final response = await http.get(
        url,
        headers: await AuthService.getAuthHeaders(),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data
            .map((item) => ShoppingItem.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('Failed to fetch shopping list: $e');
    }
    return [];
  }

  Future<bool> addOrUpdateItem({
    required int userId,
    required int ingredientId,
    required double quantity,
  }) async {
    final url = Uri.parse('$baseUrl/shopping-list');
    try {
      final response = await http.post(
        url,
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode({
          'id_ingrediente': ingredientId,
          'quantidade': quantity,
        }),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      debugPrint('Failed to add/update item: $e');
      return false;
    }
  }

  Future<bool> addRecipeIngredients({
    required int userId,
    required List<RecipeIngredient> ingredients,
  }) async {
    if (ingredients.isEmpty) return false;

    bool allSucceeded = true;
    for (final ingredient in ingredients) {
      if (ingredient.idIngrediente <= 0) {
        continue;
      }
      final success = await addOrUpdateItem(
        userId: userId,
        ingredientId: ingredient.idIngrediente,
        quantity: 1.0,
      );
      if (!success) {
        allSucceeded = false;
      }
    }
    return allSucceeded;
  }

  Future<bool> updateItemQuantity(int itemId, double quantity) async {
    final url = Uri.parse('$baseUrl/shopping-list/$itemId');
    try {
      final response = await http.patch(
        url,
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode({'quantidade': quantity}),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Failed to update quantity: $e');
      return false;
    }
  }

  Future<bool> toggleItem(int itemId, bool isChecked) async {
    final url = Uri.parse('$baseUrl/shopping-list/$itemId');
    try {
      final response = await http.patch(
        url,
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode({'check_comprado': isChecked}),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Failed to toggle item: $e');
      return false;
    }
  }

  Future<bool> deleteItem(int itemId) async {
    final url = Uri.parse('$baseUrl/shopping-list/$itemId');
    try {
      final response = await http.delete(
        url,
        headers: await AuthService.getAuthHeaders(),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Failed to delete item: $e');
      return false;
    }
  }

  Future<bool> clearList(int userId) async {
    final url = Uri.parse('$baseUrl/shopping-list/clear/$userId');
    try {
      final response = await http.delete(
        url,
        headers: await AuthService.getAuthHeaders(),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Failed to clear list: $e');
      return false;
    }
  }
}