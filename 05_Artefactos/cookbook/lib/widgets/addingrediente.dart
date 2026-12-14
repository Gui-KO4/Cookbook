import 'package:flutter/material.dart';

class AddIngredientCard extends StatefulWidget {
  static const List<String> commonUnits = [
    'un',
    'g',
    'kg',
    'ml',
    'L',
    'colher sopa',
    'colher chá',
    'chávena',
    'q.b.',
  ];

  final String name;
  final bool isSelected;
  final double quantity;
  final String unit;
  final String note;
  final ValueChanged<bool> onToggle;
  final ValueChanged<double> onQuantityChanged;
  final ValueChanged<String> onUnitChanged;
  final ValueChanged<String> onNoteChanged;

  const AddIngredientCard({
    super.key,
    required this.name,
    required this.isSelected,
    required this.quantity,
    required this.unit,
    required this.note,
    required this.onToggle,
    required this.onQuantityChanged,
    required this.onUnitChanged,
    required this.onNoteChanged,
  });

  @override
  State<AddIngredientCard> createState() => _AddIngredientCardState();
}

class _AddIngredientCardState extends State<AddIngredientCard> {
  late final TextEditingController _qtyController;
  late final TextEditingController _noteController;

  String _formatQty(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  @override
  void initState() {
    super.initState();
    _qtyController = TextEditingController(text: _formatQty(widget.quantity));
    _noteController = TextEditingController(text: widget.note);
  }

  @override
  void didUpdateWidget(covariant AddIngredientCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final currentParsed =
        double.tryParse(_qtyController.text.replaceAll(',', '.'));
    if (oldWidget.quantity != widget.quantity &&
        currentParsed != widget.quantity) {
      _qtyController.text = _formatQty(widget.quantity);
    }
    if (oldWidget.note != widget.note && _noteController.text != widget.note) {
      _noteController.text = widget.note;
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _stepQuantity(double delta) {
    final next = (widget.quantity + delta).clamp(0.5, 9999.0);
    widget.onQuantityChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final selectedUnit = AddIngredientCard.commonUnits.contains(widget.unit)
        ? widget.unit
        : AddIngredientCard.commonUnits.first;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.isSelected
              ? const Color(0xFF0F382C)
              : const Color(0xFFE2E8E4),
          width: widget.isSelected ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => widget.onToggle(!widget.isSelected),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Checkbox(
                    value: widget.isSelected,
                    activeColor: const Color(0xFF0F382C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                    onChanged: (val) => widget.onToggle(val ?? false),
                  ),
                  Expanded(
                    child: Text(
                      widget.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: widget.isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: const Color(0xFF0F382C),
                      ),
                    ),
                  ),
                  if (widget.isSelected)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F2EC),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_formatQty(widget.quantity)} $selectedUnit',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0F382C),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (widget.isSelected) ...[
            const Divider(height: 1, color: Color(0xFFE2E8E4)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text(
                        'Qtd:',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF5C6B64),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _StepButton(
                        icon: Icons.remove,
                        onPressed: () => _stepQuantity(-1),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 60,
                        child: TextField(
                          controller: _qtyController,
                          textAlign: TextAlign.center,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F382C),
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 6,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF6F8F6),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE2E8E4)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE2E8E4)),
                            ),
                          ),
                          onChanged: (text) {
                            final parsed =
                                double.tryParse(text.replaceAll(',', '.'));
                            if (parsed != null && parsed > 0) {
                              widget.onQuantityChanged(parsed);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      _StepButton(
                        icon: Icons.add,
                        onPressed: () => _stepQuantity(1),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: selectedUnit,
                          isExpanded: true,
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF6F8F6),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE2E8E4)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE2E8E4)),
                            ),
                          ),
                          items: AddIngredientCard.commonUnits
                              .map(
                                (u) => DropdownMenuItem(
                                  value: u,
                                  child: Text(
                                    u,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) widget.onUnitChanged(val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _noteController,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Nota opcional (ex: picado, bem maduro)',
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9AA8A1),
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF6F8F6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFE2E8E4)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFE2E8E4)),
                      ),
                    ),
                    onChanged: widget.onNoteChanged,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _StepButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      height: 30,
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xFFE8F2EC),
          foregroundColor: const Color(0xFF0F382C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        icon: Icon(icon, size: 16),
      ),
    );
  }
}