import 'package:flutter/material.dart';
import 'package:cookbook/widgets/recipecard.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => ProfileState();
}

class ProfileState extends State<ProfilePage> {
  Color verde = const Color.fromARGB(255, 27, 79, 64);

  //Depois meter com as cenas do server somehow
  String username = 'Leorio';
  String bio = 'Yurr listen man';
  int criadas = 1000;
  int guardadas = -7;

  List<Map<String, String>> receitas = [
    {'titulo': 'Morena Cremosa', 'tempo': '25 min', 'categoria': 'Morena','foto': 'https://dragonball.guru/wp-content/uploads/2021/03/goku-profile-e1616173641804-400x400.png'},
    {'titulo': 'Bife da Vazia', 'tempo': '50 min', 'categoria': 'Carnes','foto':'https://dragonball.guru/wp-content/uploads/2021/03/goku-profile-e1616173641804-400x400.png'},
    {'titulo': 'Petit Gateau', 'tempo': '25 min', 'categoria': 'Sobremesas','foto':'https://dragonball.guru/wp-content/uploads/2021/03/goku-profile-e1616173641804-400x400.png'},
    {'titulo': 'Pizza da morte', 'tempo': '45 min', 'categoria': 'Pizzas','foto':'https://dragonball.guru/wp-content/uploads/2021/03/goku-profile-e1616173641804-400x400.png'},
    {'titulo': 'Picha na brasa', 'tempo': '3 h', 'categoria': 'Carnes','foto':'https://dragonball.guru/wp-content/uploads/2021/03/goku-profile-e1616173641804-400x400.png'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cookbook'), centerTitle: true,actions: [IconButton(icon:Icon(Icons.arrow_back),onPressed: () => Navigator.pushNamed(context, '/'))],),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: verde,
                    child: Text(
                      username[0].toUpperCase(),
                      style: const TextStyle(fontSize: 40, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    username,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  Text('@$username'),
                  const SizedBox(height: 12),
                  Text(bio, textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text('$criadas criadas'),
                      Text('$guardadas guardadas'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: verde,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {},
                    child: const Text('Editar perfil'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          const Text(
            'Receitas criadas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Lista de receitas
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: receitas.length,
            itemBuilder: (context, index) {
              final r = receitas[index];
              return RecipeCard(
                titulo: r['titulo']!,
                tempo: r['tempo']!,
                categoria: r['categoria']!,
                foto: r['foto']!,
              );
            },
          ),
        ],
      ),
    );
  }
}
void main() => runApp(const MaterialApp(home: ProfilePage()));