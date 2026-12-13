import 'package:flutter/material.dart';

class RecipeCard extends StatelessWidget {
  final String titulo;
  final String tempo;
  final String categoria;
  final String? foto;

  const RecipeCard({
    super.key,
    required this.titulo,
    required this.tempo,
    required this.categoria,
    required this.foto,
  });

 @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (foto != null)
            Image.network(
              foto!,
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 150,
                  width: double.infinity,
                  color: const Color(0xFFEEF1EA),
                  child: const Icon(Icons.broken_image, size: 50),
                );
              },
            )
          else
            Container(
              height: 150,
              width: double.infinity,
              color: const Color(0xFFEEF1EA),
              child: const Icon(Icons.restaurant, size: 50),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('$tempo · $categoria'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}