class Rating {
  final int id;
  final int idUtilizador;
  final int idReceita;
  final int classificacao;
  final String? username;
  final DateTime? data;

  const Rating({
    this.id = 0,
    required this.idUtilizador,
    required this.idReceita,
    required this.classificacao,
    this.username,
    this.data,
  });

  factory Rating.fromJson(Map<String, dynamic> json) {
    final rawDate = json['ava_data'];
    return Rating(
      id: (json['ava_id_avaliacao'] ?? 0) as int,
      idUtilizador: (json['ava_id_utilizador'] ?? 0) as int,
      idReceita: (json['ava_id_receita'] ?? 0) as int,
      classificacao:
          int.tryParse((json['ava_classificacao'] ?? 0).toString()) ?? 0,
      username: json['uti_username'] as String?,
      data: rawDate != null ? DateTime.tryParse(rawDate.toString()) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'ava_id_utilizador': idUtilizador,
        'ava_id_receita': idReceita,
        'ava_classificacao': classificacao,
      };
}

class RecipeRatingsSummary {
  final double media;
  final int total;
  final List<Rating> avaliacoes;

  const RecipeRatingsSummary({
    this.media = 0.0,
    this.total = 0,
    this.avaliacoes = const [],
  });

  factory RecipeRatingsSummary.fromJson(Map<String, dynamic> json) {
    final rawList = json['avaliacoes'] as List<dynamic>? ?? [];
    return RecipeRatingsSummary(
      media: double.tryParse((json['media'] ?? 0).toString()) ?? 0.0,
      total: int.tryParse((json['total'] ?? 0).toString()) ?? 0,
      avaliacoes: rawList
          .map((item) => Rating.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  String get formattedMedia => media.toStringAsFixed(1);
}