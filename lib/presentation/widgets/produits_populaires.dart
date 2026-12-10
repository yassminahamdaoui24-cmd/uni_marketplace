import 'package:flutter/material.dart';

import '../../data/datasources/annonce_firestore_service.dart';
import '../../data/models/annonce_model.dart';
import '../pages/detail_annonce_screen.dart';
import 'annonce_card.dart';

/// Grille des annonces disponibles, chargées depuis Firestore.
/// Gère le chargement, l'erreur (avec "Réessayer") et l'absence d'annonce.
class ProduitsPopulaires extends StatefulWidget {
  const ProduitsPopulaires({super.key});

  @override
  State<ProduitsPopulaires> createState() => _ProduitsPopulairesState();
}

class _ProduitsPopulairesState extends State<ProduitsPopulaires> {
  static const Color brun = Color(0xFF3E2922);
  static const Color terracotta = Color(0xFF824C35);

  final AnnonceFirestoreService _service = AnnonceFirestoreService();
  late Future<List<AnnonceModel>> _annonces;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  void _charger() {
    _annonces = _service.recupererTout(seulementDisponibles: true);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<AnnonceModel>>(
      future: _annonces,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: CircularProgressIndicator(color: terracotta),
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                children: [
                  const Icon(Icons.error_outline, size: 55, color: terracotta),
                  const SizedBox(height: 10),
                  Text(
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: brun, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => setState(_charger),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            ),
          );
        }

        final annonces = snapshot.data ?? [];

        if (annonces.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Column(
                children: [
                  Icon(Icons.inbox_outlined, size: 55, color: terracotta),
                  SizedBox(height: 10),
                  Text(
                    'Aucune annonce pour le moment',
                    style: TextStyle(fontSize: 16, color: brun),
                  ),
                ],
              ),
            ),
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: annonces.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.65,
          ),
          itemBuilder: (context, index) {
            final annonce = annonces[index];
            return AnnonceCard(
              annonce: annonce,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailAnnonceScreen(annonce: annonce),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}