import 'package:flutter/material.dart';
import 'package:cookbook/widgets/searchfilters.dart';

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

  @override
  void initState() {
    super.initState();
    pesquisaController = TextEditingController(text: widget.filtros.pesquisa);
    dificuldade = widget.filtros.dificuldade;
    tempoMax = widget.filtros.tempoMax;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pesquisa e filtros',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: pesquisaController,
              decoration: const InputDecoration(
                hintText: 'Pesquisar receitas',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Dificuldade'),
            DropdownButton<String?>(
              isExpanded: true,
              value: dificuldade,
              items: const [
                DropdownMenuItem(value: null, child: Text('Qualquer')),
                DropdownMenuItem(value: 'Facil', child: Text('Fácil')),
                DropdownMenuItem(value: 'Medio', child: Text('Médio')),
                DropdownMenuItem(value: 'Dificil', child: Text('Difícil')),
              ],
              onChanged: (valor) {
                setState(() {
                  dificuldade = valor;
                });
              },
            ),
            const SizedBox(height: 20),
            const Text('Tempo total (máx.)'),
            DropdownButton<int?>(
              isExpanded: true,
              value: tempoMax,
              items: const [
                DropdownMenuItem(value: null, child: Text('Qualquer')),
                DropdownMenuItem(value: 15, child: Text('Até 15 min')),
                DropdownMenuItem(value: 30, child: Text('Até 30 min')),
                DropdownMenuItem(value: 45, child: Text('Até 45 min')),
                DropdownMenuItem(value: 60, child: Text('Até 60 min')),
              ],
              onChanged: (valor) {
                setState(() {
                  tempoMax = valor;
                });
              },
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  widget.onAplicar(Filtros(
                    pesquisa: pesquisaController.text,
                    dificuldade: dificuldade,
                    tempoMax: tempoMax,
                  ));
                  Navigator.pop(context); // fecha o painel
                },
                child: const Text('Aplicar filtros'),
              ),
            ),
            TextButton(
              onPressed: () {
                widget.onAplicar(const Filtros());
                Navigator.pop(context);
              },
              child: const Text('Repor'),
            ),
          ],
        ),
      ),
    );
  }
}