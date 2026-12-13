import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart';
import 'package:cookbook/auth.dart';
import 'package:cookbook/widgets/recipecardprofilewidget.dart';
import 'package:cookbook/Models/recipes_model.dart';
import 'package:cookbook/Controllers/recipes_controller.dart';

class ProfilePage extends StatefulWidget {
  final int? userId;
  const ProfilePage({super.key, this.userId});

  @override
  State<ProfilePage> createState() => ProfileState();
}

class ProfileState extends State<ProfilePage> {
  String username = '...';
  String bio = '';
  int criadas = 0;
  int guardadas = 0;
  List<Receita> receitas = [];
  List<Receita> favoritas = [];

  bool get meu => widget.userId == null;

  @override
  void initState() {
    super.initState();
    loadUser();
    loadRecipes();
    if (meu) loadFavorites();
  }

  Future<void> loadUser() async {
    Response response;

    if (meu) {
      final token = await AuthService.getToken();
      if (token == null) return;
      response = await get(
        Uri.parse('http://localhost:3000/api/users/me'),
        headers: {'Authorization': 'Bearer $token'},
      );
    } else {
      response = await get(
        Uri.parse('http://localhost:3000/api/users/${widget.userId}'),
      );
    }

    if (response.statusCode == 200) {
      final dados = jsonDecode(response.body);
      setState(() {
        username = dados['uti_username'];
        bio = dados['uti_bio'] ?? 'Sem bio';
      });
    }
  }

  Future<void> loadRecipes() async {
    List<Receita> lista;

    if (meu) {
      final id = await AuthService.getUserId();
      if (id == null) return;
      lista = await ReceitaService.fetchReceitasPorUser(id);
    } else {
      final response = await get(
        Uri.parse('http://localhost:3000/api/users/${widget.userId}/recipes'),
      );
      if (response.statusCode != 200) return;
      final List<dynamic> dados = jsonDecode(response.body);
      lista = dados.map((item) => Receita.fromJson(item)).toList();
    }

    setState(() {
      receitas = lista;
      criadas = lista.length;
    });
  }

  Future<void> loadFavorites() async {
    final token = await AuthService.getToken();
    if (token == null) return;

    final response = await get(
      Uri.parse('http://localhost:3000/api/users/me/favorites'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> dados = jsonDecode(response.body);
      final lista = dados.map((item) => Receita.fromJson(item)).toList();
      setState(() {
        favoritas = lista;
        guardadas = lista.length;
      });
    }
  }

  Future<void> editarPerfil() async {
    final controller = TextEditingController(
      text: bio == 'Sem bio' ? '' : bio,
    );

    final guardar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar perfil'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          maxLength: 200,
          decoration: const InputDecoration(hintText: 'Escreve a tua bio'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (guardar != true) return;

    final token = await AuthService.getToken();
    final response = await put(
      Uri.parse('http://localhost:3000/api/users/me'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'bio': controller.text}),
    );

    if (!mounted) return;

    if (response.statusCode == 200) {
      final novaBio = controller.text.trim();
      setState(() {
        bio = novaBio.isEmpty ? 'Sem bio' : novaBio;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível guardar')),
      );
    }
  }

  Future<void> partilhar() async {
    await Clipboard.setData(ClipboardData(text: '@$username no CookBook'));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copiado para partilhar')),
    );
  }
  Widget listaDeReceitas(List<Receita> lista) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: lista.length,
      itemBuilder: (context, index) {
        final r = lista[index];
        return RecipeCard(
          titulo: r.titulo,
          tempo: '${r.tempoPreparacao + r.tempoForno} min',
          categoria: r.dificuldade,
          foto: r.foto.isEmpty ? null : r.foto,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF1EA),
      appBar: AppBar(
        title: const Text('Perfil'),
        backgroundColor: const Color(0xFFEEF1EA),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color.fromRGBO(27, 79, 64, 1),
                    child: Text(
                      username.isEmpty ? '?' : username[0].toUpperCase(),
                      style: const TextStyle(fontSize: 32, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '@$username',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(bio, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(children: [
                        Text('$criadas',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        const Text('Criadas'),
                      ]),
                      if (meu)
                        Column(children: [
                          Text('$guardadas',
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold)),
                          const Text('Guardadas'),
                        ]),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (meu)
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: editarPerfil,
                            child: const Text('Editar perfil'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              await AuthService.logout();
                              if (!mounted) return;
                              Navigator.pushNamedAndRemoveUntil(
                                  context, '/login', (route) => false);
                            },
                            child: const Text('Terminar sessão'),
                          ),
                        ),
                      ],
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: partilhar,
                        icon: const Icon(Icons.share),
                        label: const Text('Partilhar'),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            meu ? 'Receitas criadas' : 'Receitas',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          listaDeReceitas(receitas),
          if (meu) ...[
            const SizedBox(height: 20),
            const Text(
              'Receitas guardadas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            listaDeReceitas(favoritas),
          ],
        ],
      ),
    );
  }
}