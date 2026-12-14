import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cookbook/auth.dart';
import 'package:cookbook/screens/recipescreen.dart';
import 'package:cookbook/widgets/recipecard_profile_widget.dart';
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
  List<Receita> receitas = [];
  List<Receita> favoritas = [];

  bool get meu => widget.userId == null;

  String get _avatarInitial {
    final trimmed = username.trim();
    if (trimmed.isEmpty || trimmed == '...') return '?';
    return trimmed[0].toUpperCase();
  }

  static String get _apiBaseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  @override
  void initState() {
    super.initState();
    loadUser();
    loadRecipes();
    if (meu) loadFavorites();
  }

  Future<void> loadUser() async {
    try {
      final url = meu
          ? '$_apiBaseUrl/users/me'
          : '$_apiBaseUrl/users/${widget.userId}';

      final response = await http.get(
        Uri.parse(url),
        headers: await AuthService.getAuthHeaders(),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final dados = jsonDecode(response.body) as Map<String, dynamic>;
        final rawBio = (dados['uti_bio'] as String?)?.trim() ?? '';
        setState(() {
          username = (dados['uti_username'] ?? 'User') as String;
          bio = rawBio.isEmpty ? 'Sem bio' : rawBio;
        });
      }
    } catch (e) {
      debugPrint('Erro ao carregar utilizador: $e');
    }
  }

  Future<void> loadRecipes() async {
    try {
      List<Receita> lista = [];

      if (meu) {
        final id = await AuthService.getUserId();
        if (id == null) return;
        lista = await ReceitaService.fetchReceitasPorUser(id);
      } else {
        final response = await http.get(
          Uri.parse('$_apiBaseUrl/recipes/user/${widget.userId}'),
          headers: await AuthService.getAuthHeaders(),
        );
        if (response.statusCode == 200) {
          final List<dynamic> dados = jsonDecode(response.body);
          lista = dados
              .where((item) => item['rec_visibilidade'] == 'Publico')
              .map((item) => Receita.fromJson(item as Map<String, dynamic>))
              .toList();
        }
      }

      if (!mounted) return;
      setState(() => receitas = lista);
    } catch (e) {
      debugPrint('Erro ao carregar receitas: $e');
      if (!mounted) return;
      setState(() => receitas = []);
    }
  }

  Future<void> loadFavorites() async {
    try {
      final id = await AuthService.getUserId();
      if (id == null) return;

      final response = await http.get(
        Uri.parse('$_apiBaseUrl/favorites/$id'),
        headers: await AuthService.getAuthHeaders(),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> dados = jsonDecode(response.body);
        final lista = dados
            .map((item) => Receita.fromJson(item as Map<String, dynamic>))
            .toList();
        setState(() => favoritas = lista);
      }
    } catch (e) {
      debugPrint('Erro ao carregar favoritos: $e');
    }
  }

  Future<void> editarPerfil() async {
    final controller = TextEditingController(
      text: bio == 'Sem bio' ? '' : bio,
    );

    final guardar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Editar perfil',
          style: TextStyle(
            color: Color(0xFF0F382C),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          maxLength: 200,
          decoration: InputDecoration(
            hintText: 'Escreve a tua bio',
            filled: true,
            fillColor: const Color(0xFFF6F8F6),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2E8E4)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2E8E4)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Color(0xFF0F382C),
                width: 1.5,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF5C6B64),
            ),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F382C),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    final novoTexto = controller.text;
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());

    if (guardar != true) return;

    try {
      final response = await http.patch(
        Uri.parse('$_apiBaseUrl/users/me'),
        headers: await AuthService.getAuthHeaders(),
        body: jsonEncode({'bio': novoTexto}),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final novaBio = novoTexto.trim();
        setState(() {
          bio = novaBio.isEmpty ? 'Sem bio' : novaBio;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível guardar')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível ligar ao servidor')),
      );
    }
  }

  Widget _buildStatItem(String value, String label) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F382C),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF5C6B64),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F382C),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F2EC),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F382C),
            ),
          ),
        ),
      ],
    );
  }

  Widget listaDeReceitas(
    List<Receita> lista,
    String emptyText,
    IconData emptyIcon,
  ) {
    if (lista.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8E4)),
        ),
        child: Column(
          children: [
            Icon(emptyIcon, size: 32, color: const Color(0xFF9AA8A1)),
            const SizedBox(height: 8),
            Text(
              emptyText,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF5C6B64),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: lista.length,
      itemBuilder: (context, index) {
        final r = lista[index];
        return RecipeCardProfile(
          titulo: r.titulo,
          tempo: '${r.tempoPreparacao + r.tempoForno} min',
          categoria: r.dificuldade,
          foto: r.foto.isEmpty ? null : r.foto,
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => Recipescreen(idReceita: r.id),
              ),
            );
            if (!mounted) return;
            loadRecipes();
            if (meu) loadFavorites();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        title: const Text(
          'Perfil',
          style: TextStyle(
            color: Color(0xFF0F382C),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFF6F8F6),
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F382C)),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE2E8E4)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFE8F2EC),
                  ),
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color(0xFF0F382C),
                    child: Text(
                      _avatarInitial,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '@$username',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F382C),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  bio,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF5C6B64),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F8F6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8E4)),
                  ),
                  child: Row(
                    children: [
                      _buildStatItem('${receitas.length}', 'Criadas'),
                      if (meu) ...[
                        Container(
                          width: 1,
                          height: 30,
                          color: const Color(0xFFE2E8E4),
                        ),
                        _buildStatItem('${favoritas.length}', 'Guardadas'),
                      ],
                    ],
                  ),
                ),
                if (meu) ...[
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: editarPerfil,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F382C),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text(
                            'Editar perfil',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await AuthService.logout();
                            if (!mounted) return;
                            Navigator.pushNamedAndRemoveUntil(
                                context, '/login', (route) => false);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFD34E36),
                            backgroundColor: const Color(0xFFFFF5F3),
                            side: const BorderSide(color: Color(0xFFF2C6BC)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.logout_rounded, size: 18),
                          label: const Text(
                            'Sair',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(
            meu ? 'Receitas criadas' : 'Receitas',
            receitas.length,
          ),
          const SizedBox(height: 10),
          listaDeReceitas(
            receitas,
            'Ainda sem receitas criadas.',
            Icons.menu_book_outlined,
          ),
          if (meu) ...[
            const SizedBox(height: 20),
            _buildSectionHeader('Receitas guardadas', favoritas.length),
            const SizedBox(height: 10),
            listaDeReceitas(
              favoritas,
              'Ainda sem receitas guardadas.',
              Icons.favorite_border_rounded,
            ),
          ],
        ],
      ),
    );
  }
}