class AnnonceModel {
  static const String statutDisponible = 'disponible';
  static const String statutVendue = 'vendue';

  final String id;
  final String titre;
  final String description;
  final double prix;
  final String categorie;
  final String imageUrl;
  final String vendeurId;
  final DateTime datePublication;
  final String statut;

  /// Numéro du vendeur, copié dans l'annonce à la publication.
  /// Vide si le vendeur n'a pas donné son accord.
  final String telephoneVendeur;

  /// Accord du vendeur pour afficher son numéro aux acheteurs.
  final bool contactAutorise;

  AnnonceModel({
    required this.id,
    required this.titre,
    required this.description,
    required this.prix,
    required this.categorie,
    required this.imageUrl,
    required this.vendeurId,
    required this.datePublication,
    this.statut = statutDisponible,
    this.telephoneVendeur = '',
    this.contactAutorise = false,
  });

  /// Vrai seulement si le vendeur a donné son accord ET qu'un numéro existe.
  bool get contactPossible =>
      contactAutorise && telephoneVendeur.trim().isNotEmpty;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titre': titre,
      'description': description,
      'prix': prix,
      'categorie': categorie,
      'imageUrl': imageUrl,
      'vendeurId': vendeurId,
      'datePublication': datePublication.toIso8601String(),
      'statut': statut,
      // Le numéro n'est jamais enregistré sans l'accord du vendeur.
      'telephoneVendeur': contactAutorise ? telephoneVendeur : '',
      'contactAutorise': contactAutorise,
    };
  }

  factory AnnonceModel.fromMap(Map<String, dynamic> map) {
    final autorise = map['contactAutorise'] == true;
    return AnnonceModel(
      id: map['id'] ?? '',
      titre: map['titre'] ?? '',
      description: map['description'] ?? '',
      prix: (map['prix'] ?? 0).toDouble(),
      categorie: map['categorie'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      vendeurId: map['vendeurId'] ?? '',
      datePublication:
          DateTime.tryParse(map['datePublication'] ?? '') ?? DateTime.now(),
      statut: map['statut'] ?? statutDisponible,
      // Anciennes annonces : pas de champ, donc pas de contact.
      telephoneVendeur: autorise ? (map['telephoneVendeur'] ?? '') : '',
      contactAutorise: autorise,
    );
  }
}
