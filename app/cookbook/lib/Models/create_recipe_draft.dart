import 'ingredients_model.dart';

class SelectedIngredientDraft {
  final Ingrediente ingredient;
  double quantity;
  String unit;
  String note;

  SelectedIngredientDraft({
    required this.ingredient,
    this.quantity = 1,
    this.unit = 'un',
    this.note = '',
  });
}

class RecipeStepDraft {
  String instrucoes;
  int? duracaoMin;

  RecipeStepDraft({
    required this.instrucoes,
    this.duracaoMin,
  });
}