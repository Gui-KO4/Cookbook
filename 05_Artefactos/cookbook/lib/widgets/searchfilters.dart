class Filtros {
  final String pesquisa;
  final String? dificuldade;
  final int? tempoMax;
  final Set<int> categorias;

  const Filtros({
    this.pesquisa = '',
    this.dificuldade,
    this.tempoMax,
    this.categorias = const {},
  });
}