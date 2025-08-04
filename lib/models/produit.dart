class Produit {
  final int? id;
  final String nom;
  final double prixUnitaire;
  int stock;
  final String description;
  final String imagePath;
  final String categorie;

  Produit({
    this.id,
    required this.nom,
    required this.prixUnitaire,
    required this.stock,
    required this.description,
    required this.imagePath,
    required this.categorie,
  });

  factory Produit.fromJson(Map<String, dynamic> json) {
    return Produit(
      id: json['id'] as int?,
      nom: json['nom'] as String? ?? '',
      prixUnitaire: (json['prixUnitaire'] as num?)?.toDouble() ?? 0.0,
      stock: json['stock'] as int? ?? 0,
      description: json['description'] as String? ?? '',
      imagePath: json['imagePath'] as String? ?? '',
      categorie: json['categorie']?['nomCategorie'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prixUnitaire': prixUnitaire,
      'stock': stock,
      'description': description,
      'imagePath': imagePath,
    };
  }

  @override
  String toString() {
    return 'Produit(id: $id, nom: $nom, prixUnitaire: $prixUnitaire, stock: $stock)';
  }
}
