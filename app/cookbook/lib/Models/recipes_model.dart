class Receita {
  final int id;
  final int idAutor;
  final String autorUsername;
  final String titulo;
  final String descricao;
  final int tempoPreparacao;
  final int tempoForno;
  final String dificuldade;
  final String visibilidade;
  final String foto;
  final DateTime dataCriacao;
  final double media;

  const Receita({
    required this.id,
    required this.idAutor,
    this.autorUsername = 'User',
    required this.titulo,
    required this.descricao,
    required this.tempoPreparacao,
    required this.tempoForno,
    required this.dificuldade,
    required this.visibilidade,
    required this.foto,
    required this.dataCriacao,
    this.media = 0.0,
  });

  factory Receita.fromJson(Map<String, dynamic> json) {
    final rawDate = json['rec_data_criacao'] ?? json['data_criacao'];
    final rawAuthor =
        json['uti_username'] ?? json['username'] ?? json['uti_nome'];
    final rawMedia = json['media'];
    final parsedMedia = rawMedia is num
        ? rawMedia.toDouble()
        : double.tryParse(rawMedia?.toString() ?? '') ?? 0.0;

    return Receita(
      id: json['rec_id_receita'] ?? json['id_receita'] ?? json['id'] ?? 0,
      idAutor: json['rec_id_autor'] ?? json['id_autor'] ?? 0,
      autorUsername: (rawAuthor != null && rawAuthor.toString().trim().isNotEmpty)
          ? rawAuthor.toString()
          : 'User',
      titulo: json['rec_titulo'] ?? json['titulo'] ?? '',
      descricao: json['rec_descricao'] ?? json['descricao'] ?? '',
      tempoPreparacao:
          json['rec_tempo_preparacao'] ?? json['tempo_preparacao'] ?? 0,
      tempoForno: json['rec_tempo_forno'] ?? json['tempo_forno'] ?? 0,
      dificuldade: json['rec_dificuldade'] ?? json['dificuldade'] ?? '',
      visibilidade: json['rec_visibilidade'] ?? json['visibilidade'] ?? '',
      foto: json['rec_foto'] ?? json['foto'] ?? '',
      dataCriacao: rawDate != null
          ? DateTime.tryParse(rawDate.toString()) ?? DateTime.now()
          : DateTime.now(),
      media: parsedMedia,
    );
  }
}