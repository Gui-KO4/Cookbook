import 'package:cookbook/screens/recipescreen.dart';
import 'package:flutter/material.dart';

class SavedRecipeCard extends StatelessWidget {
  final int idReceita;
  final String nome;
  final String descricao;
  final int tempo;
  final String imgurl;
  final bool isPrivate;
  final double media;
  final bool mostrarMenu;
  final VoidCallback? onToggleVisibilidade;
  final VoidCallback? onApagar;

  const SavedRecipeCard({
    super.key,
    required this.idReceita,
    required this.nome,
    required this.descricao,
    required this.tempo,
    required this.imgurl,
    required this.isPrivate,
    this.media = 0,
    this.mostrarMenu = true,
    this.onToggleVisibilidade,
    this.onApagar,
  });

  Widget badge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF0EB),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF0A3828)),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Recipescreen(idReceita: idReceita),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 110,
                  height: 110,
                  child: Image.network(
                    imgurl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFFE3EFE8),
                        child: const Icon(Icons.restaurant_menu),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            nome,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        // 3-dot menu: only when mostrarMenu is true
                        if (mostrarMenu)
                          PopupMenuButton<String>(
                            padding: EdgeInsets.zero,
                            onSelected: (valor) {
                              if (valor == 'visibilidade') {
                                onToggleVisibilidade?.call();
                              }
                              if (valor == 'apagar') {
                                onApagar?.call();
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'visibilidade',
                                child: Text(
                                  isPrivate ? 'Tornar público' : 'Tornar privado',
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'apagar',
                                child: Text('Apagar receita'),
                              ),
                            ],
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.more_vert_outlined,
                                size: 20,
                                color: Color(0xFF0A3828),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    Text(
                      descricao,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    ),

                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        badge(Icons.schedule, '${tempo}m'),

                        // Public/Private badge: only on "Criadas por mim"
                        if (mostrarMenu)
                          if (isPrivate)
                            badge(Icons.lock_outline, 'Private')
                          else
                            badge(Icons.public, 'Public'),

                        // Rating badge: shows whenever there is a rating
                        if (media > 0)
                          badge(Icons.star, media.toStringAsFixed(1)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}