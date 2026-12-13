import 'package:flutter/material.dart';
import '../Models/categories_model.dart';

class CategorySelectorWidget extends StatelessWidget {
  final List<Categoria> categories;
  final Set<int> selectedIds;
  final bool isLoading;
  final bool hasError;
  final bool canCreate;
  final ValueChanged<int> onToggle;
  final VoidCallback onRetry;
  final VoidCallback? onCreatePressed;

  const CategorySelectorWidget({
    super.key,
    required this.categories,
    required this.selectedIds,
    required this.isLoading,
    required this.hasError,
    required this.canCreate,
    required this.onToggle,
    required this.onRetry,
    this.onCreatePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              selectedIds.isEmpty
                  ? 'Categorias (opcional)'
                  : 'Categorias (${selectedIds.length})',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F382C),
              ),
            ),
            if (canCreate && onCreatePressed != null)
              TextButton.icon(
                onPressed: onCreatePressed,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF0F382C),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.add, size: 16),
                label: const Text(
                  'Nova',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (isLoading)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8E4)),
            ),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF0F382C),
                ),
              ),
            ),
          )
        else if (hasError)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8E4)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Erro ao carregar categorias.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF5C6B64)),
                ),
                TextButton(
                  onPressed: onRetry,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF0F382C),
                  ),
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          )
        else if (categories.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8E4)),
            ),
            child: const Text(
              'Nenhuma categoria disponível.',
              style: TextStyle(fontSize: 13, color: Color(0xFF5C6B64)),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((cat) {
              final isSelected = selectedIds.contains(cat.id);
              return FilterChip(
                label: Text(cat.nome),
                selected: isSelected,
                selectedColor: const Color(0xFF0F382C),
                checkmarkColor: Colors.white,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: isSelected
                      ? const Color(0xFF0F382C)
                      : const Color(0xFFE2E8E4),
                ),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF0F382C),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                onSelected: (_) => onToggle(cat.id),
              );
            }).toList(),
          ),
      ],
    );
  }
}