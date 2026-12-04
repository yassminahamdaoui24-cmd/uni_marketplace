import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/favorite_model.dart';

class FavoriException implements Exception {
  final String message;
  FavoriException(this.message);

  @override
  String toString() => message;
}

/// Favoris stockés dans : users/{uid}/favoris/{annonceId}
/// L'identifiant du document est l'id de l'annonce : pas de doublon possible.
class FavoriFirestoreService {
  final FirebaseFirestore? _db;

  FavoriFirestoreService({FirebaseFirestore? firestore}) : _db = firestore;

  CollectionReference<Map<String, dynamic>> _favoris(String uid) =>
      (_db ?? FirebaseFirestore.instance)
          .collection('users')
          .doc(uid)
          .collection('favoris');

  void _verifier(String uid, String annonceId) {
    if (uid.isEmpty) {
      throw FavoriException("L'utilisateur est obligatoire.");
    }
    if (annonceId.isEmpty) {
      throw FavoriException("L'annonce est obligatoire.");
    }
  }

  /// Ajoute une annonce aux favoris (sans effet si elle y est déjà).
  Future<void> ajouter(String uid, String annonceId) async {
    _verifier(uid, annonceId);
    try {
      final ref = _favoris(uid).doc(annonceId);
      final doc = await ref.get();
      if (doc.exists) return;
      final favori = FavoriteModel(
        annonceId: annonceId,
        uid: uid,
        dateAjout: DateTime.now(),
      );
      await ref.set(favori.toMap());
    } on FirebaseException catch (e) {
      throw FavoriException("Erreur d'écriture : ${e.message}");
    }
  }

  /// Retire une annonce des favoris (sans effet si elle n'y est pas).
  Future<void> retirer(String uid, String annonceId) async {
    _verifier(uid, annonceId);
    try {
      await _favoris(uid).doc(annonceId).delete();
    } on FirebaseException catch (e) {
      throw FavoriException("Erreur d'écriture : ${e.message}");
    }
  }

  /// Indique si une annonce est dans les favoris de l'utilisateur.
  Future<bool> estFavori(String uid, String annonceId) async {
    _verifier(uid, annonceId);
    try {
      final doc = await _favoris(uid).doc(annonceId).get();
      return doc.exists;
    } on FirebaseException catch (e) {
      throw FavoriException("Erreur de lecture : ${e.message}");
    }
  }

  /// Retourne les favoris de l'utilisateur, le plus récent d'abord
  /// (liste vide s'il n'y en a aucun).
  Future<List<FavoriteModel>> recuperer(String uid) async {
    if (uid.isEmpty) {
      throw FavoriException("L'utilisateur est obligatoire.");
    }
    try {
      final snap = await _favoris(uid)
          .orderBy('dateAjout', descending: true)
          .get();
      return snap.docs.map((d) => FavoriteModel.fromMap(d.data())).toList();
    } on FirebaseException catch (e) {
      throw FavoriException("Erreur de lecture : ${e.message}");
    }
  }
}