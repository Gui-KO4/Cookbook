class RecipeIngredient {
  final int idReceita;
  final int idIngrediente;
  final String nome;
  final double quantidade;
  final String unidade;
  final String? nota;

  const RecipeIngredient({
    required this.idReceita,
    required this.idIngrediente,
    this.nome = '',
    required this.quantidade,
    required this.unidade,
    this.nota,
  });

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    final rawNota = json['lst_nota']?.toString().trim();
    return RecipeIngredient(
      idReceita: (json['lst_id_receita'] ?? 0) as int,
      idIngrediente: (json['lst_id_ingrediente'] ?? 0) as int,
      nome: (json['ing_nome'] ?? json['nome'] ?? '') as String,
      quantidade:
          double.tryParse((json['lst_quantidade'] ?? 0).toString()) ?? 0.0,
      unidade: (json['lst_unidade'] ?? '') as String,
      nota: (rawNota != null && rawNota.isNotEmpty) ? rawNota : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'lst_id_receita': idReceita,
        'lst_id_ingrediente': idIngrediente,
        'lst_quantidade': quantidade,
        'lst_unidade': unidade,
        if (nota != null) 'lst_nota': nota,
      };

  String get formattedQuantity =>
      quantidade % 1 == 0 ? quantidade.toInt().toString() : quantidade.toString();

  String get formattedAmount => '$formattedQuantity $unidade'.trim();
}