import 'package:flutter/material.dart';
import '../Models/recipe_ingredients_model.dart';

class RecipeIngredientWidget extends StatelessWidget {
  final RecipeIngredient ingredient;
  final Widget? trailing;

  const RecipeIngredientWidget({
    super.key,
    required this.ingredient,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final hasNote =
        ingredient.nota != null && ingredient.nota!.trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 8.0),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: const Color(0xFFE2E8E4)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ingredient.nome,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A2521),
                  ),
                ),
                if (hasNote) ...[
                  const SizedBox(height: 2),
                  Text(
                    ingredient.nota!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF5C6B64),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F2EC),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              ingredient.formattedAmount,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F382C),
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}