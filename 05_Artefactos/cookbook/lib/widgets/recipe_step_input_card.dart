import 'package:flutter/material.dart';
import '../Models/create_recipe_draft.dart';

class RecipeStepInputCard extends StatelessWidget {
  final int stepNumber;
  final RecipeStepDraft step;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const RecipeStepInputCard({
    super.key,
    required this.stepNumber,
    required this.step,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8E4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: const Color(0xFF0F382C),
            child: Text(
              '$stepNumber',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.instrucoes,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF1A2521),
                    height: 1.35,
                  ),
                ),
                if (step.duracaoMin != null && step.duracaoMin! > 0) ...[
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        size: 14,
                        color: Color(0xFF5C6B64),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${step.duracaoMin} min',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF5C6B64),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: canMoveUp ? onMoveUp : null,
                    visualDensity: VisualDensity.compact,
                    iconSize: 18,
                    icon: const Icon(Icons.arrow_upward),
                    tooltip: 'Mover para cima',
                  ),
                  IconButton(
                    onPressed: canMoveDown ? onMoveDown : null,
                    visualDensity: VisualDensity.compact,
                    iconSize: 18,
                    icon: const Icon(Icons.arrow_downward),
                    tooltip: 'Mover para baixo',
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: onEdit,
                    visualDensity: VisualDensity.compact,
                    iconSize: 18,
                    color: const Color(0xFF0F382C),
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Editar passo',
                  ),
                  IconButton(
                    onPressed: onDelete,
                    visualDensity: VisualDensity.compact,
                    iconSize: 18,
                    color: const Color(0xFFD34E36),
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Remover passo',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}