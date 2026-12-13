import 'package:cookbook/Controllers/favorites_controller.dart';
import 'package:cookbook/Controllers/recipes_controller.dart';
import 'package:cookbook/Models/recipes_model.dart';
import 'package:cookbook/widgets/mcb_listwidget.dart';
import 'package:flutter/material.dart';

class MyCookbookScreen extends StatefulWidget {
  const MyCookbookScreen({super.key});

  @override
  State<MyCookbookScreen> createState() => _MyCookbookScreenState();
}

class _MyCookbookScreenState extends State<MyCookbookScreen> {
  int indiceAtual = 0;
  static const int userId = 1;

  late Future<List<Receita>> _criadasFuture;
  late Future<List<Receita>> _guardadasFuture;

  @override
  void initState() {
    super.initState();
    _criadasFuture = ReceitaService.fetchReceitasPorUserComRating(userId);
    _guardadasFuture = FavoritesController.fetchSavedRecipes(userId);
  }

  void recarregar() {
    setState(() {
      _criadasFuture = ReceitaService.fetchReceitasPorUserComRating(userId);
    });
  }

  Future<void> alterarVisibilidade(Receita receita) async {
    final novo = receita.visibilidade == 'Privado' ? 'Publico' : 'Privado';
    final ok = await ReceitaService.updateVisibility(receita.id, novo);
    if (!mounted) return;

    if (ok) {
      recarregar();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível alterar a visibilidade'),
        ),
      );
    }
  }

  Future<void> apagarReceita(Receita receita) async {
    final ok = await ReceitaService.deleteRecipe(receita.id);
    if (!mounted) return;

    if (ok) {
      recarregar();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível apagar a receita')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Meu CookBook',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A3828),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () {
                  if (indiceAtual == 0) {
                    Navigator.pushNamed(context, '/createRecipeIng');
                  }
                },
                child: Icon(
                  indiceAtual == 0
                      ? Icons.add_outlined
                      : Icons.explore_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            indiceAtual == 0
                ? 'Gere as tuas receitas..'
                : 'Gere as receitas que guardaste de outros utilizadores..',
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: indiceAtual == 0
                        ? const Color(0xFF0A3828)
                        : Colors.grey[200],
                    foregroundColor: indiceAtual == 0
                        ? Colors.white
                        : Colors.black,
                  ),
                  onPressed: () {
                    setState(() => indiceAtual = 0);
                  },
                  child: const Text('Criadas por mim'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: indiceAtual == 1
                        ? const Color(0xFF0A3828)
                        : const Color.fromARGB(255, 255, 255, 255),
                    foregroundColor: indiceAtual == 1
                        ? Colors.white
                        : Colors.black,
                  ),
                  onPressed: () {
                    setState(() => indiceAtual = 1);
                  },
                  child: const Text('Receitas guardadas'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: McbListwidget(
              future: indiceAtual == 0 ? _criadasFuture : _guardadasFuture,
              mostrarMenu: indiceAtual == 0,
              onToggleVisibilidade: alterarVisibilidade,
              onApagar: apagarReceita,
            ),
          ),
        ],
      ),
    );
  }
}
