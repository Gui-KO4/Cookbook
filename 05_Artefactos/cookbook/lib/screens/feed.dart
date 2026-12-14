import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '/Models/recipes_model.dart';
import '/widgets/recipe.dart';
import '/controllers/recipes_controller.dart';
import 'package:cookbook/widgets/searchfilters.dart';
import 'package:cookbook/controllers/recipe_categories_controller.dart';

const _verdeEscuro = Color(0xFF0F382C);
const _cinzaTexto = Color(0xFF5C6B64);

class FeedScreen extends StatefulWidget {
  final Filtros filtros;
  const FeedScreen({super.key, this.filtros = const Filtros()});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late Future<List<Receita>> _receitasFuture;
  late Future<int> _newRecipesCountFuture;

  Set<int> _idsReceitasCategoria = {};
  bool _aCarregarCategorias = false;

  int _pedidoAtual = 0;

  @override
  void initState() {
    super.initState();
    _receitasFuture = ReceitaService.fetchReceitas();
    _newRecipesCountFuture = ReceitaService.fetchNewRecipesCount();
    _atualizarReceitasDasCategorias();
  }

  @override
  void didUpdateWidget(covariant FeedScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!setEquals(
      oldWidget.filtros.categorias,
      widget.filtros.categorias,
    )) {
      _atualizarReceitasDasCategorias();
    }
  }

  void _atualizarReceitasDasCategorias() {
    final pedido = ++_pedidoAtual;
    final categorias = widget.filtros.categorias;

    if (categorias.isEmpty) {
      _idsReceitasCategoria = {};
      _aCarregarCategorias = false;
      return;
    }

    _aCarregarCategorias = true;
    _carregarIdsPorCategoria(categorias, pedido);
  }

  Future<void> _carregarIdsPorCategoria(
    Set<int> categorias,
    int pedido,
  ) async {
    try {
      final listas = await Future.wait(
        categorias.map(RecipeCategoriesController.fetchRecipesByCategory),
      );
      if (!mounted || pedido != _pedidoAtual) return;

      setState(() {
        _idsReceitasCategoria = listas.expand((l) => l).map((r) => r.id).toSet();
        _aCarregarCategorias = false;
      });
    } catch (e) {
      debugPrint('Erro ao filtrar por categoria: $e');
      if (!mounted || pedido != _pedidoAtual) return;

      setState(() {
        _idsReceitasCategoria = {};
        _aCarregarCategorias = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível filtrar por categoria.')),
      );
    }
  }

  List<Receita> _aplicarFiltros(List<Receita> receitas) {
    final f = widget.filtros;
    final pesquisa = _normalizar(f.pesquisa);

    return receitas.where((r) {
      final tempoTotal = r.tempoPreparacao + r.tempoForno;

      final combinaTitulo = _normalizar(r.titulo).contains(pesquisa);
      final combinaDificuldade =
          f.dificuldade == null || r.dificuldade == f.dificuldade;
      final combinaTempo = f.tempoMax == null || tempoTotal <= f.tempoMax!;
      final combinaCategoria =
          f.categorias.isEmpty || _idsReceitasCategoria.contains(r.id);

      return combinaTitulo &&
          combinaDificuldade &&
          combinaTempo &&
          combinaCategoria;
    }).toList();
  }

  Widget _mensagemCentrada(String texto, {Color cor = _cinzaTexto}) {
    return Center(child: Text(texto, style: TextStyle(color: cor)));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's Kitchen Feed",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                        color: _verdeEscuro,
                        letterSpacing: -0.5,
                      ),
                      softWrap: true,
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Fresh Artisanal Recipes Tailored for you",
                      style: TextStyle(fontSize: 13, color: _cinzaTexto),
                      softWrap: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FutureBuilder<int>(
                future: _newRecipesCountFuture,
                builder: (context, snapshot) {
                  final count = snapshot.data ?? 0;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFBAEED9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          size: 16,
                          color: _verdeEscuro,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$count Novas',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _verdeEscuro,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Receita>>(
            future: _receitasFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: _verdeEscuro),
                );
              }
              if (snapshot.hasError) {
                return _mensagemCentrada(
                  'Erro: ${snapshot.error}',
                  cor: Colors.redAccent,
                );
              }
              final receitas = snapshot.data;
              if (receitas == null || receitas.isEmpty) {
                return _mensagemCentrada('Nenhuma receita encontrada.');
              }

              if (_aCarregarCategorias) {
                return const Center(
                  child: CircularProgressIndicator(color: _verdeEscuro),
                );
              }

              final filtradas = _aplicarFiltros(receitas);
              if (filtradas.isEmpty) {
                return _mensagemCentrada('Nenhuma receita encontrada.');
              }

              return ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  16.0,
                  0,
                  16.0,
                  10.0 + MediaQuery.paddingOf(context).bottom,
                ),
                itemCount: filtradas.length,
                itemBuilder: (context, index) {
                  final receita = filtradas[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: RecipeCard(
                      idReceita: receita.id,
                      name: receita.titulo,
                      details: receita.descricao,
                      imgurl: receita.foto,
                      time: receita.tempoPreparacao,
                      dificuldade: receita.dificuldade,
                      autorUsername: receita.autorUsername,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

const _comAcento = 'àáâãäçèéêëìíîïñòóôõöùúûüýÿ';
const _semAcento = 'aaaaaceeeeiiiinooooouuuuyy';

String _normalizar(String texto) {
  var resultado = texto.toLowerCase().trim();
  for (var i = 0; i < _comAcento.length; i++) {
    resultado = resultado.replaceAll(_comAcento[i], _semAcento[i]);
  }
  return resultado;
}
