import 'package:flutter/material.dart';
import 'package:cookbook/widgets/searchfilters.dart';
import 'package:cookbook/controllers/categories_controller.dart';

const _verde = Color(0xFF1B4D3E);
const _fundo = Color(0xFFFAF8F3);
const _cinza = Color(0xFF8A8F87);
const _borda = Color(0xFFE3E1DA);
const _laranja = Color(0xFFE5694A);

class FiltrosPainel extends StatefulWidget {
  final Filtros filtros;
  final void Function(Filtros) onAplicar;

  const FiltrosPainel({
    super.key,
    required this.filtros,
    required this.onAplicar,
  });

  @override
  State<FiltrosPainel> createState() => _FiltrosPainelState();
}

class _FiltrosPainelState extends State<FiltrosPainel> {
  late TextEditingController pesquisaController;
  String? dificuldade;
  int? tempoMax;
  List<Categoria> categorias = [];
  Set<int> categoriasEscolhidas = {};

  @override
  void initState() {
    super.initState();
    pesquisaController = TextEditingController(text: widget.filtros.pesquisa);
    dificuldade = widget.filtros.dificuldade;
    tempoMax = widget.filtros.tempoMax;
    categoriasEscolhidas = {...widget.filtros.categorias};
    carregarCategorias();
  }

  Future<void> carregarCategorias() async {
    final lista = await CategoriesController.fetchCategorias();
    if (!mounted) return;
    setState(() {
      categorias = lista;
    });
  }

  @override
  void dispose() {
    pesquisaController.dispose();
    super.dispose();
  }

  Widget _titulo(String texto) {
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: _cinza,
        ),
      ),
    );
  }

  Widget _botao(String texto, bool selecionada, VoidCallback aoTocar) {
    return GestureDetector(
      onTap: aoTocar,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selecionada ? _verde : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selecionada ? _verde : _borda),
        ),
        child: Text(
          texto,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: selecionada ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  // Cartão da dificuldade, com a bolinha colorida em cima
  Widget _cartaoDificuldade(String texto, String valor, Color cor) {
    final selecionada = dificuldade == valor;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            dificuldade = selecionada ? null : valor;
          });
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: selecionada ? const Color(0xFFE6F0EA) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selecionada ? _verde : _borda,
              width: selecionada ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
              ),
              const SizedBox(height: 8),
              Text(
                texto,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selecionada ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _fundo,
      child: SafeArea(
        child: Column(
          children: [
            // Cabeçalho: bolinha laranja, título e botão de fechar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: _laranja,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Pesquisa e filtros',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _verde,
                      ),
                    ),
                  ),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.black.withValues(alpha: 0.05),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),

            // Zona com scroll: pesquisa + filtros
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    TextField(
                      controller: pesquisaController,
                      decoration: InputDecoration(
                        hintText: 'Pesquisar receitas',
                        hintStyle: const TextStyle(color: _cinza),
                        prefixIcon: const Icon(Icons.search, color: _cinza),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 14),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: const BorderSide(color: _borda),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: const BorderSide(color: _verde),
                        ),
                      ),
                    ),

                    // Categorias (só aparece se o servidor devolveu alguma)
                    if (categorias.isNotEmpty) ...[
                      _titulo('CATEGORIAS'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: categorias.map((c) {
                          return _botao(
                            c.nome,
                            categoriasEscolhidas.contains(c.id),
                            () {
                              setState(() {
                                if (categoriasEscolhidas.contains(c.id)) {
                                  categoriasEscolhidas.remove(c.id);
                                } else {
                                  categoriasEscolhidas.add(c.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],

                    _titulo('DIFICULDADE'),
                    Row(
                      children: [
                        _cartaoDificuldade(
                            'Fácil', 'Facil', const Color(0xFF2DBE8D)),
                        _cartaoDificuldade('Médio', 'Medio', _laranja),
                        _cartaoDificuldade(
                            'Difícil', 'Dificil', const Color(0xFFD9534F)),
                      ],
                    ),
                    _titulo('TEMPO TOTAL (MÁX.)'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [15, 30, 45, 60].map((t) {
                        return _botao('≤ $t min', tempoMax == t, () {
                          setState(() {
                            tempoMax = tempoMax == t ? null : t;
                          });
                        });
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Rodapé fixo: botão verde e "Repor"
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              decoration: const BoxDecoration(
                color: _fundo,
                border: Border(top: BorderSide(color: _borda)),
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _verde,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () {
                        widget.onAplicar(Filtros(
                          pesquisa: pesquisaController.text,
                          dificuldade: dificuldade,
                          tempoMax: tempoMax,
                          categorias: categoriasEscolhidas,
                        ));
                        Navigator.pop(context);
                      },
                      child: const Text('Aplicar filtros'),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      widget.onAplicar(const Filtros());
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Repor',
                      style: TextStyle(color: _cinza),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}