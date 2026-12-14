import 'package:cookbook/Models/recipes_model.dart';
import 'package:cookbook/widgets/saved_recipe_card.dart';
import 'package:flutter/material.dart';

class McbListwidget extends StatelessWidget {
  final Future<List<Receita>> future;
  final bool mostrarMenu;
  final void Function(Receita)? onToggleVisibilidade;
  final void Function(Receita)? onApagar;
  final VoidCallback? onRefresh;

  const McbListwidget({
    super.key,
    required this.future,
    this.mostrarMenu = true,
    this.onToggleVisibilidade,
    this.onApagar,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Receita>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF0F382C)),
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
              'Nenhuma receita encontrada..',
              style: TextStyle(color: Color(0xFF5C6B64)),
            ),
          );
        }

        final receitas = snapshot.data!;

        return ListView.builder(
          padding: EdgeInsets.only(
            bottom: 80 + MediaQuery.paddingOf(context).bottom,
          ),
          itemCount: receitas.length,
          itemBuilder: (context, index) {
            final receita = receitas[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: SavedRecipeCard(
                idReceita: receita.id,
                nome: receita.titulo,
                descricao: receita.descricao,
                tempo: receita.tempoPreparacao,
                imgurl: receita.foto,
                isPrivate: receita.visibilidade == 'Privado',
                media: receita.media,
                mostrarMenu: mostrarMenu,
                onToggleVisibilidade: () => onToggleVisibilidade?.call(receita),
                onApagar: () => onApagar?.call(receita),
                onReturn: onRefresh,
              ),
            );
          },
        );
      },
    );
  }
}