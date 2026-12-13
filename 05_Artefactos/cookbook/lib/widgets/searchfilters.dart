class Filtros {
  final String pesquisa;
  final String? dificuldade; // null = qualquer
  final int? tempoMax;       // null = qualquer

  const Filtros({this.pesquisa = '', this.dificuldade, this.tempoMax});
}