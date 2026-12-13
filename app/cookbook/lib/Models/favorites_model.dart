import 'recipes_model.dart';

class Favorite {
  final int idUtilizador;
  final int idReceita;
  final DateTime? dataAdded;
  final Receita? receita;

  const Favorite({
    required this.idUtilizador,
    required this.idReceita,
    this.dataAdded,
    this.receita,
  });

  factory Favorite.fromJson(Map<String, dynamic> json, {int? userId}) {
    final rawDate = json['fav_data_added'];
    final hasRecipeData = json['rec_id_receita'] != null;

    return Favorite(
      idUtilizador: (json['fav_id_utilizador'] ?? userId ?? 0) as int,
      idReceita: (json['fav_id_receita'] ?? json['rec_id_receita'] ?? 0) as int,
      dataAdded:
          rawDate != null ? DateTime.tryParse(rawDate.toString()) : null,
      receita: hasRecipeData ? Receita.fromJson(json) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'fav_id_utilizador': idUtilizador,
        'fav_id_receita': idReceita,
      };
}