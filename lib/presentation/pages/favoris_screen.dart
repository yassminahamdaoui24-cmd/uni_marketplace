import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../data/models/annonce_model.dart';
import '../../data/datasources/favori_firestore_service.dart';
import '../../data/datasources/annonce_firestore_service.dart';
import '../widgets/annonce_card.dart';
import 'detail_annonce_screen.dart';

class FavorisScreen extends StatefulWidget {
  const FavorisScreen({super.key});

  @override
  State<FavorisScreen> createState() => _FavorisScreenState();
}

class _FavorisScreenState extends State<FavorisScreen> {
  final FavoriFirestoreService _favoriService =
      FavoriFirestoreService();

  final AnnonceFirestoreService _annonceService =
      AnnonceFirestoreService();

  List<AnnonceModel> _favoris = [];
  bool _chargement = true;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _chargerFavoris();
  }

  Future<void> _chargerFavoris() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Veuillez vous connecter.');
      }

      final favorisIds =
          await _favoriService.recuperer(user.uid);

      final List<AnnonceModel> annonces = [];

      for (final favori in favorisIds) {
        try {
          final annonce = await _annonceService
              .recupererParId(favori.annonceId);

          annonces.add(annonce);
        } catch (_) {
          // Annonce supprimée ou introuvable.
        }
      }

      if (!mounted) return;

      setState(() {
        _favoris = annonces;
        _chargement = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _erreur = e.toString();
        _chargement = false;
      });
    }
  }

  Future<void> _supprimerFavori(AnnonceModel annonce) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      await _favoriService.retirer(user.uid, annonce.id);

      if (!mounted) return;

      setState(() {
        _favoris.removeWhere((a) => a.id == annonce.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Annonce supprimée des favoris.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Favoris'),
        backgroundColor: const Color(0xFF824C35),
        foregroundColor: Colors.white,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_chargement) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_erreur != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_erreur!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _chargerFavoris,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_favoris.isEmpty) {
      return const Center(
        child: Text(
          'Vous n’avez aucun favori pour le moment.',
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _chargerFavoris,
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.68,
        ),
        itemCount: _favoris.length,
        itemBuilder: (context, index) {
          final annonce = _favoris[index];

          return Stack(
            children: [
              Positioned.fill(
                child: AnnonceCard(
                  annonce: annonce,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            DetailAnnonceScreen(
                          annonce: annonce,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  onPressed: () =>
                      _supprimerFavori(annonce),
                  icon: const Icon(
                    Icons.favorite,
                    color: Colors.red,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}