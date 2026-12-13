import 'package:flutter/material.dart';
import '/Models/recipes_model.dart';
import '/widgets/recipe.dart';
import '/controllers/recipes_controller.dart';
import 'package:cookbook/widgets/searchfilters.dart';
import 'package:cookbook/controllers/categories_controller.dart';

class FeedScreen extends StatefulWidget {
  final Filtros filtros;
  const FeedScreen({super.key, this.filtros = const Filtros()});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late Future<List<Receita>> _receitasFuture;
  late Future<int> _newRecipesCountFuture;
  Map<int, Set<int>> ligacoes = {};

  @override
  void initState() {
    super.initState();
    _receitasFuture = ReceitaService.fetchReceitas();
    _newRecipesCountFuture = ReceitaService.fetchNewRecipesCount();
    carregarLigacoes();
  }
  Future<void> carregarLigacoes() async {
    final dados = await CategoriesController.fetchLigacoes();
    if (!mounted) return;
    setState(() {
      ligacoes = dados;
    });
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
                        color: Color(0xFF0F382C),
                        letterSpacing: -0.5,
                      ),
                      softWrap: true,
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Fresh Artisanal Recipes Tailored for you",
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF5C6B64),
                      ),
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
                          color: Color(0xFF0F382C),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$count Novas',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F382C),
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
                  child: CircularProgressIndicator(
                    color: Color(0xFF0F382C),
                  ),
                );
              } else if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Erro: ${snapshot.error}',
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Text(
                    'Nenhuma receita encontrada.',
                    style: TextStyle(color: Color(0xFF5C6B64)),
                  ),
                );
              }

              final receitas = snapshot.data!;

              final f = widget.filtros;

              final filtradas = receitas.where((r) {
                final tempoTotal = r.tempoPreparacao + r.tempoForno;

                final combinaTitulo =
                    r.titulo.toLowerCase().contains(f.pesquisa.toLowerCase());
                final combinaDificuldade =
                    f.dificuldade == null || r.dificuldade == f.dificuldade;
                final combinaTempo =
                    f.tempoMax == null || tempoTotal <= f.tempoMax!;
                final combinaCategoria = f.categorias.isEmpty ||
                    (ligacoes[r.id] ?? <int>{})
                        .any((c) => f.categorias.contains(c));

                return combinaTitulo &&
                    combinaDificuldade &&
                    combinaTempo &&
                    combinaCategoria;
              }).toList();

              if (filtradas.isEmpty) {
                return const Center(
                  child: Text(
                    'Nenhuma receita encontrada.',
                    style: TextStyle(color: Color(0xFF5C6B64)),
                  ),
                );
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