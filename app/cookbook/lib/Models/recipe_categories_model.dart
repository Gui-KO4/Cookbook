class RecipeCategory {
  final int idReceita;
  final int idCategoria;
  final String nomeCategoria;

  const RecipeCategory({
    required this.idReceita,
    required this.idCategoria,
    this.nomeCategoria = '',
  });

  factory RecipeCategory.fromJson(Map<String, dynamic> json) {
    return RecipeCategory(
      idReceita: json['rca_id_receita'] as int,
      idCategoria: json['rca_id_categoria'] as int,
      nomeCategoria: (json['cat_nome'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rca_id_receita': idReceita,
      'rca_id_categoria': idCategoria,
    };
  }
}