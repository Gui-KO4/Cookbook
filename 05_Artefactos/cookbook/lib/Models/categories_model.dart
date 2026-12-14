class Categoria {
  final int id;
  final String nome;

  const Categoria({
    required this.id,
    required this.nome,
  });

  factory Categoria.fromJson(Map<String, dynamic> json) {
    return Categoria(
      id: (json['cat_id_categoria'] ?? json['id']) as int,
      nome: (json['cat_nome'] ?? json['nome'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cat_id_categoria': id,
      'cat_nome': nome,
    };
  }
}