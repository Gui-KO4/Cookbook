class RecipeStep {
  final int id;
  final int idReceita;
  final int ordem;
  final String instrucoes;
  final int? duracaoMin;

  const RecipeStep({
    this.id = 0,
    required this.idReceita,
    required this.ordem,
    required this.instrucoes,
    this.duracaoMin,
  });

  factory RecipeStep.fromJson(Map<String, dynamic> json) {
    final rawDuration = json['pso_duracao_min'];
    return RecipeStep(
      id: (json['pso_id_passo'] ?? 0) as int,
      idReceita: (json['pso_id_receita'] ?? 0) as int,
      ordem: (json['pso_ordem'] ?? 0) as int,
      instrucoes: (json['pso_instrucoes'] ?? '') as String,
      duracaoMin: rawDuration != null ? int.tryParse('$rawDuration') : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'pso_id_receita': idReceita,
        'pso_ordem': ordem,
        'pso_instrucoes': instrucoes,
        if (duracaoMin != null) 'pso_duracao_min': duracaoMin,
      };

  String? get formattedDuration =>
      (duracaoMin != null && duracaoMin! > 0) ? '$duracaoMin min' : null;
}