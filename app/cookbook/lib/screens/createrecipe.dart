import 'package:flutter/material.dart';
import '../Controllers/ingredients_controller.dart';
import '../Models/create_recipe_draft.dart';
import '../Models/ingredients_model.dart';
import '../widgets/addingrediente.dart';
import '../widgets/create_recipe_step_header.dart';
import 'createrecipestep2.dart';
import 'recipescreen.dart';

class CreateRecipeScreen extends StatefulWidget {
  const CreateRecipeScreen({super.key});

  @override
  State<CreateRecipeScreen> createState() => _CreateRecipeScreenState();
}

class _CreateRecipeScreenState extends State<CreateRecipeScreen> {
  final IngredientsController _ingredientsController = IngredientsController();
  final TextEditingController _searchController = TextEditingController();

  List<Ingrediente> _allIngredients = [];
  final Map<int, SelectedIngredientDraft> _selectedById = {};

  bool _isLoading = true;
  bool _showOnlySelected = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadIngredients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadIngredients() async {
    setState(() => _isLoading = true);
    final list = await _ingredientsController.fetchAllIngredients();
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    if (!mounted) return;
    setState(() {
      _allIngredients = list;
      _isLoading = false;
    });
  }

  Future<void> _openCreateIngredientDialog() async {
    final nameController = TextEditingController(text: _searchQuery.trim());
    final createdName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Novo ingrediente',
          style: TextStyle(
            color: Color(0xFF0F382C),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: nameController,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'Ex: Tomate cherry',
            filled: true,
            fillColor: const Color(0xFFF6F8F6),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2E8E4)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF5C6B64),
            ),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, nameController.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F382C),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );

    WidgetsBinding.instance
        .addPostFrameCallback((_) => nameController.dispose());

    if (createdName == null || createdName.isEmpty) return;

    final created = await _ingredientsController.createIngredient(createdName);
    if (!mounted) return;

    if (created == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível criar (pode já existir).'),
        ),
      );
      return;
    }

    setState(() {
      _allIngredients.add(created);
      _allIngredients.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      _selectedById[created.id] = SelectedIngredientDraft(ingredient: created);
      _searchController.clear();
      _searchQuery = '';
    });
  }

  List<Ingrediente> get _filteredIngredients {
    final query = _searchQuery.trim().toLowerCase();
    return _allIngredients.where((ing) {
      if (_showOnlySelected && !_selectedById.containsKey(ing.id)) {
        return false;
      }
      if (query.isNotEmpty && !ing.name.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> _goToStep2() async {
    if (_selectedById.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seleciona pelo menos 1 ingrediente.'),
        ),
      );
      return;
    }

    final result = await Navigator.push<Object?>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateRecipestep2Screen(
          selectedIngredients: _selectedById.values.toList(),
        ),
      ),
    );

    if (!mounted) return;

    if (result == 'cancel') {
      Navigator.pop(context);
    } else if (result is int) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => Recipescreen(idReceita: result),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredIngredients;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8F6),
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F382C)),
        centerTitle: true,
        title: const Text(
          'Criar Receita',
          style: TextStyle(
            color: Color(0xFF0F382C),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Cancelar',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: Column(
          children: [
            const CreateRecipeStepHeader(
              currentStep: 1,
              subtitle: 'Selecionar ingredientes',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Procurar ingrediente...',
                      hintStyle: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF9AA8A1),
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF5C6B64),
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFFE2E8E4)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFFE2E8E4)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: Color(0xFF0F382C),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _openCreateIngredientDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE8F2EC),
                    foregroundColor: const Color(0xFF0F382C),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text(
                    'Novo',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                ChoiceChip(
                  label: Text('Todos (${_allIngredients.length})'),
                  selected: !_showOnlySelected,
                  selectedColor: const Color(0xFF0F382C),
                  labelStyle: TextStyle(
                    color: !_showOnlySelected
                        ? Colors.white
                        : const Color(0xFF0F382C),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFE2E8E4)),
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _showOnlySelected = false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text('Selecionados (${_selectedById.length})'),
                  selected: _showOnlySelected,
                  selectedColor: const Color(0xFF0F382C),
                  labelStyle: TextStyle(
                    color: _showOnlySelected
                        ? Colors.white
                        : const Color(0xFF0F382C),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFE2E8E4)),
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _showOnlySelected = true),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF0F382C),
                      ),
                    )
                  : filtered.isEmpty
                      ? Center(
                          child: Text(
                            _showOnlySelected
                                ? 'Nenhum ingrediente selecionado.'
                                : 'Nenhum ingrediente encontrado.',
                            style: const TextStyle(color: Color(0xFF5C6B64)),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final ing = filtered[index];
                            final draft = _selectedById[ing.id];
                            final isSelected = draft != null;

                            return AddIngredientCard(
                              key: ValueKey(ing.id),
                              name: ing.name,
                              isSelected: isSelected,
                              quantity: draft?.quantity ?? 1,
                              unit: draft?.unit ?? 'un',
                              note: draft?.note ?? '',
                              onToggle: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedById[ing.id] =
                                        SelectedIngredientDraft(
                                      ingredient: ing,
                                    );
                                  } else {
                                    _selectedById.remove(ing.id);
                                  }
                                });
                              },
                              onQuantityChanged: (qty) {
                                setState(() {
                                  _selectedById[ing.id]?.quantity = qty;
                                });
                              },
                              onUnitChanged: (unit) {
                                setState(() {
                                  _selectedById[ing.id]?.unit = unit;
                                });
                              },
                              onNoteChanged: (note) {
                                _selectedById[ing.id]?.note = note;
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFE2E8E4))),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_selectedById.length} selecionado(s)',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF0F382C),
                      ),
                    ),
                    const Text(
                      'Adiciona os ingredientes da receita',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF5C6B64),
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _selectedById.isEmpty ? null : _goToStep2,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F382C),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFCBD5D0),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text(
                  'Seguinte',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}