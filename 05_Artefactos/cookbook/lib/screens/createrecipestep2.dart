import 'package:flutter/material.dart';
import '../auth.dart';
import '../Models/categories_model.dart';
import '../Models/create_recipe_draft.dart';
import '../controllers/categories_controller.dart';
import '../controllers/recipe_categories_controller.dart';
import '../controllers/recipe_ingredients_controller.dart';
import '../controllers/recipes_controller.dart';
import '../controllers/steps_controller.dart';
import '../widgets/category_selector_widget.dart';
import '../widgets/create_recipe_step_header.dart';
import '../widgets/recipe_step_input_card.dart';

class CreateRecipestep2Screen extends StatefulWidget {
  final List<SelectedIngredientDraft> selectedIngredients;

  const CreateRecipestep2Screen({
    super.key,
    required this.selectedIngredients,
  });

  @override
  State<CreateRecipestep2Screen> createState() =>
      _CreateRecipestep2ScreenState();
}

class _CreateRecipestep2ScreenState extends State<CreateRecipestep2Screen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _photoController = TextEditingController();
  final _prepTimeController = TextEditingController();
  final _ovenTimeController = TextEditingController(text: '0');

  String _dificuldade = 'Medio';
  String _visibilidade = 'Publico';
  final List<RecipeStepDraft> _steps = [];

  List<Categoria> _categories = [];
  final Set<int> _selectedCategoryIds = {};
  bool _isLoadingCategories = true;
  bool _categoriesError = false;
  bool _isAdmin = false;

  bool _isSubmitting = false;

  static const _difficulties = [
    ('Facil', 'Fácil'),
    ('Medio', 'Médio'),
    ('Dificil', 'Difícil'),
  ];

  static const _visibilities = [
    ('Publico', 'Pública'),
    ('Privado', 'Privada'),
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _photoController.dispose();
    _prepTimeController.dispose();
    _ovenTimeController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final isAdminFuture = AuthService.isAdmin();
    await _loadCategories();
    final isAdmin = await isAdminFuture;
    if (!mounted) return;
    setState(() => _isAdmin = isAdmin);
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
      _categoriesError = false;
    });

    try {
      final list = await CategoriesController.fetchAll();
      if (!mounted) return;
      setState(() {
        _categories = list;
        _isLoadingCategories = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _categoriesError = true;
        _isLoadingCategories = false;
      });
    }
  }

  void _toggleCategory(int categoryId) {
    setState(() {
      if (!_selectedCategoryIds.remove(categoryId)) {
        _selectedCategoryIds.add(categoryId);
      }
    });
  }

  Future<void> _openCreateCategoryDialog() async {
    final nameController = TextEditingController();
    final createdName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Nova categoria',
          style: TextStyle(
            color: Color(0xFF0F382C),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: nameController,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: _fieldDecoration('Ex: Sobremesas'),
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
            child: const Text('Criar'),
          ),
        ],
      ),
    );

    WidgetsBinding.instance
        .addPostFrameCallback((_) => nameController.dispose());

    if (createdName == null || createdName.isEmpty) return;

    final created = await CategoriesController.create(createdName);
    if (!mounted) return;

    if (created == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível criar a categoria (pode já existir).'),
        ),
      );
      return;
    }

    setState(() {
      _categories.add(created);
      _categories.sort(
        (a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()),
      );
      _selectedCategoryIds.add(created.id);
    });
  }

  InputDecoration _fieldDecoration(String hint, {IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9AA8A1)),
      prefixIcon: icon != null
          ? Icon(icon, size: 20, color: const Color(0xFF5C6B64))
          : null,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
        borderSide: const BorderSide(color: Color(0xFF0F382C), width: 1.5),
      ),
    );
  }

  Future<void> _openStepDialog({int? editIndex}) async {
    final existing = editIndex != null ? _steps[editIndex] : null;
    final instructionsCtrl =
        TextEditingController(text: existing?.instrucoes ?? '');
    final durationCtrl = TextEditingController(
      text: existing?.duracaoMin != null ? '${existing!.duracaoMin}' : '',
    );

    final result = await showDialog<RecipeStepDraft>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          editIndex == null ? 'Adicionar passo' : 'Editar passo ${editIndex + 1}',
          style: const TextStyle(
            color: Color(0xFF0F382C),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: instructionsCtrl,
              autofocus: true,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: _fieldDecoration('Descreve este passo...'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: durationCtrl,
              keyboardType: TextInputType.number,
              decoration: _fieldDecoration(
                'Duração em minutos (opcional)',
                icon: Icons.timer_outlined,
              ),
            ),
          ],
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
            onPressed: () {
              final text = instructionsCtrl.text.trim();
              if (text.isEmpty) return;
              final parsedDur = int.tryParse(durationCtrl.text.trim());
              Navigator.pop(
                context,
                RecipeStepDraft(
                  instrucoes: text,
                  duracaoMin:
                      (parsedDur != null && parsedDur >= 0) ? parsedDur : null,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F382C),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      instructionsCtrl.dispose();
      durationCtrl.dispose();
    });

    if (result == null) return;

    setState(() {
      if (editIndex == null) {
        _steps.add(result);
      } else {
        _steps[editIndex] = result;
      }
    });
  }

  void _moveStep(int fromIndex, int toIndex) {
    setState(() {
      final item = _steps.removeAt(fromIndex);
      _steps.insert(toIndex, item);
    });
  }

  Future<void> _publishRecipe() async {
    if (!_formKey.currentState!.validate()) return;

    if (_steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adiciona pelo menos 1 passo de preparação.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final prepTime = int.parse(_prepTimeController.text.trim());
      final ovenTime = int.tryParse(_ovenTimeController.text.trim()) ?? 0;

      final created = await ReceitaService.createReceita(
        titulo: _titleController.text,
        descricao: _descController.text,
        tempoPreparacao: prepTime,
        tempoForno: ovenTime,
        dificuldade: _dificuldade,
        visibilidade: _visibilidade,
        foto: _photoController.text,
      );

      if (!mounted) return;

      if (created == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível criar a receita.')),
        );
        return;
      }

      var hadPartialError = false;

      for (final ing in widget.selectedIngredients) {
        final ok = await RecipeIngredientsController.addIngredientData(
          recipeId: created.id,
          ingredientId: ing.ingredient.id,
          quantidade: ing.quantity,
          unidade: ing.unit,
          nota: ing.note,
        );
        if (!ok) hadPartialError = true;
      }

      for (final categoryId in _selectedCategoryIds) {
        final ok = await RecipeCategoriesController.addCategory(
          recipeId: created.id,
          categoryId: categoryId,
        );
        if (!ok) hadPartialError = true;
      }

      for (var i = 0; i < _steps.length; i++) {
        final step = _steps[i];
        final ok = await StepsController.addStep(
          recipeId: created.id,
          ordem: i + 1,
          instrucoes: step.instrucoes,
          duracaoMin: step.duracaoMin,
        );
        if (!ok) hadPartialError = true;
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            hadPartialError
                ? 'Receita criada, mas alguns itens falharam ao guardar.'
                : 'Receita publicada com sucesso!',
          ),
        ),
      );

      Navigator.pop(context, created.id);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao publicar receita.')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF0F382C),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photoUrl = _photoController.text.trim();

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
            onPressed: () => Navigator.pop(context, 'cancel'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const CreateRecipeStepHeader(
              currentStep: 2,
              subtitle: 'Detalhes e passos',
            ),
            const SizedBox(height: 16),

            _buildLabel(
              'Ingredientes selecionados (${widget.selectedIngredients.length})',
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: widget.selectedIngredients.map((item) {
                final qtyStr = item.quantity == item.quantity.roundToDouble()
                    ? item.quantity.toInt().toString()
                    : item.quantity.toString();
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F2EC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${item.ingredient.name} • $qtyStr ${item.unit}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F382C),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            _buildLabel('Título *'),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: _fieldDecoration('Ex: Bolo de Chocolate Húmido'),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Escreve um título para a receita';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            _buildLabel('Descrição'),
            TextFormField(
              controller: _descController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: _fieldDecoration(
                'Breve descrição da receita (opcional)',
              ),
            ),
            const SizedBox(height: 14),

            _buildLabel('URL da foto (opcional)'),
            TextFormField(
              controller: _photoController,
              keyboardType: TextInputType.url,
              onChanged: (_) => setState(() {}),
              decoration: _fieldDecoration(
                'https://...',
                icon: Icons.image_outlined,
              ),
            ),
            if (photoUrl.isNotEmpty) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  photoUrl,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 80,
                    color: const Color(0xFFE8F2EC),
                    alignment: Alignment.center,
                    child: const Text(
                      'Pré-visualização indisponível',
                      style: TextStyle(color: Color(0xFF5C6B64), fontSize: 12),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Preparação (min) *'),
                      TextFormField(
                        controller: _prepTimeController,
                        keyboardType: TextInputType.number,
                        decoration: _fieldDecoration(
                          'Ex: 20',
                          icon: Icons.timer_outlined,
                        ),
                        validator: (val) {
                          final n = int.tryParse(val?.trim() ?? '');
                          if (n == null || n <= 0) {
                            return 'Tempo inválido';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Forno (min)'),
                      TextFormField(
                        controller: _ovenTimeController,
                        keyboardType: TextInputType.number,
                        decoration: _fieldDecoration(
                          '0',
                          icon: Icons.local_fire_department_outlined,
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return null;
                          final n = int.tryParse(val.trim());
                          if (n == null || n < 0) {
                            return 'Valor inválido';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            _buildLabel('Dificuldade'),
            Row(
              children: _difficulties.map((entry) {
                final (value, label) = entry;
                final isSelected = _dificuldade == value;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: value == 'Dificil' ? 0 : 8,
                    ),
                    child: ChoiceChip(
                      label: SizedBox(
                        width: double.infinity,
                        child: Text(label, textAlign: TextAlign.center),
                      ),
                      selected: isSelected,
                      selectedColor: const Color(0xFF0F382C),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFE2E8E4)),
                      showCheckmark: false,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF0F382C),
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _dificuldade = value),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            _buildLabel('Visibilidade'),
            Row(
              children: _visibilities.map((entry) {
                final (value, label) = entry;
                final isSelected = _visibilidade == value;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: value == 'Privado' ? 0 : 8,
                    ),
                    child: ChoiceChip(
                      label: SizedBox(
                        width: double.infinity,
                        child: Text(label, textAlign: TextAlign.center),
                      ),
                      selected: isSelected,
                      selectedColor: const Color(0xFF0F382C),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFE2E8E4)),
                      showCheckmark: false,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF0F382C),
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _visibilidade = value),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            CategorySelectorWidget(
              categories: _categories,
              selectedIds: _selectedCategoryIds,
              isLoading: _isLoadingCategories,
              hasError: _categoriesError,
              canCreate: _isAdmin,
              onToggle: _toggleCategory,
              onRetry: _loadCategories,
              onCreatePressed: _openCreateCategoryDialog,
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Passos (${_steps.length}) *',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F382C),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _openStepDialog(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE8F2EC),
                    foregroundColor: const Color(0xFF0F382C),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text(
                    'Adicionar passo',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_steps.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8E4)),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.format_list_numbered,
                      size: 30,
                      color: Color(0xFF9AA8A1),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Ainda sem passos adicionados.',
                      style: TextStyle(color: Color(0xFF5C6B64), fontSize: 13),
                    ),
                  ],
                ),
              )
            else
              ...List.generate(_steps.length, (index) {
                return RecipeStepInputCard(
                  stepNumber: index + 1,
                  step: _steps[index],
                  canMoveUp: index > 0,
                  canMoveDown: index < _steps.length - 1,
                  onMoveUp: () => _moveStep(index, index - 1),
                  onMoveDown: () => _moveStep(index, index + 1),
                  onEdit: () => _openStepDialog(editIndex: index),
                  onDelete: () => setState(() => _steps.removeAt(index)),
                );
              }),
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
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _publishRecipe,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F382C),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0x990F382C),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_circle_outline, size: 20),
              label: Text(
                _isSubmitting ? 'A publicar...' : 'Publicar Receita',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}