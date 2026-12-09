
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileService {
  ProfileService();

  static final ProfileService instance = ProfileService();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Récupération du profil de l'utilisateur connecté
  Stream<DocumentSnapshot<Map<String, dynamic>>> getProfile() {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Aucun utilisateur connecté.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots();
  }

  // Modification des champs autorisés du profil
  Future<void> updateProfile({
    required String nom,
    required String prenom,
    required String telephone,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Aucun utilisateur connecté.');
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .update({
      'nom': nom.trim(),
      'prenom': prenom.trim(),
      'telephone': telephone.trim(),
    });
  }
}
