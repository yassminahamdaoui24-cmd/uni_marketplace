class FavoriteModel {
  final String annonceId;
  final String uid;
  final DateTime dateAjout;

  FavoriteModel({
    required this.annonceId,
    required this.uid,
    required this.dateAjout,
  });

  Map<String, dynamic> toMap() {
    return {
      'annonceId': annonceId,
      'uid': uid,
      'dateAjout': dateAjout.toIso8601String(),
    };
  }

  factory FavoriteModel.fromMap(Map<String, dynamic> map) {
    return FavoriteModel(
      annonceId: map['annonceId'] ?? '',
      uid: map['uid'] ?? '',
      dateAjout:
          DateTime.tryParse(map['dateAjout'] ?? '') ?? DateTime.now(),
    );
  }
}
