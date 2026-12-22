import 'dart:io';


import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/utils/image_utils.dart';
import '../../core/utils/telephone_utils.dart';
import '../../data/datasources/annonce_firestore_service.dart';
import '../../data/models/annonce_model.dart';
import '../../services/profile_service.dart';

class PublicationScreen extends StatefulWidget {
  const PublicationScreen({super.key});

  @override
  State<PublicationScreen> createState() => _PublicationScreenState();
}

class _PublicationScreenState extends State<PublicationScreen> {
  final ImagePicker picker = ImagePicker();
  File? imageSelectionnee;

  static const Color brun = Color(0xFF3E2922);
  static const Color terracotta = Color(0xFF824C35);
  static const Color caramel = Color(0xFFC98249);
  static const Color creme = Color(0xFFEFE2CB);
  static const Color beige = Color(0xFFF5EBDD);

  final _formKey = GlobalKey<FormState>();
  final titreController = TextEditingController();
  final descriptionController = TextEditingController();
  final prixController = TextEditingController();

  final AnnonceFirestoreService _annonceService =
      AnnonceFirestoreService();

  String? categorieSelectionnee;
  bool contactAutorise = false;
  bool publicationEnCours = false;

  final List<String> categories = [
    'Matériel informatique',
    'Livres et documents',
    'Polycopiés',
    'Fournitures',
  ];

  Future<void> choisirImage() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1280,
      );

      if (image != null && mounted) {
        setState(() {
          imageSelectionnee = File(image.path);
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible de choisir la photo : $e')),
      );
    }
  }

  void afficherMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> publierAnnonce() async {
    if (publicationEnCours) return;
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      afficherMessage('Connectez-vous pour publier une annonce.');
      return;
    }

    try {
      await user.reload();
      final utilisateur = FirebaseAuth.instance.currentUser;

      if (utilisateur == null || !utilisateur.emailVerified) {
        afficherMessage('Vérifiez votre adresse e-mail avant de publier.');
        return;
      }

      final email = utilisateur.email?.toLowerCase() ?? '';

if (!email.endsWith('@ump.ac.ma')) {
  afficherMessage('Seuls les comptes UMP sont autorisés.');
  return;
}

      setState(() => publicationEnCours = true);

      String telephone = '';

      if (contactAutorise) {
        final profil = await ProfileService.instance.getProfile().first;
        final donnees = profil.data();

        if (donnees == null) {
          throw Exception('Profil utilisateur introuvable.');
        }

        telephone = TelephoneUtils.nettoyer(
          (donnees['telephone'] ?? '').toString(),
        );

        if (!TelephoneUtils.estValide(telephone)) {
          throw Exception(
            'Ajoutez un numéro marocain valide dans votre profil.',
          );
        }
      }

      String imageUrl = '';

      if (imageSelectionnee != null) {
        final octets = await imageSelectionnee!.readAsBytes();
        imageUrl = ImageUtils.encoder(octets);
      }

      final nouvelleAnnonce = AnnonceModel(
        id: '',
        titre: titreController.text.trim(),
        description: descriptionController.text.trim(),
        prix: double.parse(prixController.text.trim().replaceAll(',', '.')),
        categorie: categorieSelectionnee!,
        imageUrl: imageUrl,
        vendeurId: utilisateur.uid,
        datePublication: DateTime.now(),
        statut: AnnonceModel.statutDisponible,
        telephoneVendeur: contactAutorise ? telephone : '',
        contactAutorise: contactAutorise,
      );

      await _annonceService.ajouter(nouvelleAnnonce);

      if (!mounted) return;

      titreController.clear();
      descriptionController.clear();
      prixController.clear();

      setState(() {
        categorieSelectionnee = null;
        imageSelectionnee = null;
        contactAutorise = false;
      });

      afficherMessage('Annonce publiée avec succès !');
    } on ImageException catch (e) {
      if (mounted) afficherMessage(e.message);
    } on AnnonceException catch (e) {
      if (mounted) afficherMessage(e.message);
    } on FirebaseException catch (e) {
      if (mounted) {
        afficherMessage('Erreur Firebase : ${e.message ?? e.code}');
      }
    } catch (e) {
      if (mounted) {
        afficherMessage(e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) {
        setState(() => publicationEnCours = false);
      }
    }
  }

  InputDecoration decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: terracotta),
      filled: true,
      fillColor: creme,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: terracotta, width: 1.5),
      ),
    );
  }

  @override
  void dispose() {
    titreController.dispose();
    descriptionController.dispose();
    prixController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: brun,
        foregroundColor: Colors.white,
        title: const Text(
          'PUBLIER UNE ANNONCE',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ajouter un produit',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: brun,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Remplissez les informations de votre annonce.',
                style: TextStyle(color: brun),
              ),
              const SizedBox(height: 22),
              GestureDetector(
                onTap: choisirImage,
                child: Container(
                  width: double.infinity,
                  height: 180,
                  decoration: BoxDecoration(
                    color: creme,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: caramel),
                  ),
                  child: imageSelectionnee != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Image.file(
                            imageSelectionnee!,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo_outlined,
                              size: 38,
                              color: terracotta,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Ajouter une photo',
                              style: TextStyle(color: brun),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Choisir depuis la galerie',
                              style: TextStyle(
                                color: terracotta,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: titreController,
                decoration: decoration(
                  'Nom du produit',
                  Icons.shopping_bag_outlined,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Entrez le nom du produit'
                    : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: descriptionController,
                maxLines: 4,
                decoration: decoration(
                  'Description',
                  Icons.description_outlined,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Entrez une description'
                    : null,
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
               initialValue: categorieSelectionnee,
                decoration: decoration('Catégorie', Icons.category_outlined),
                items: categories.map((categorie) {
                  return DropdownMenuItem(
                    value: categorie,
                    child: Text(categorie),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => categorieSelectionnee = value);
                },
                validator: (value) =>
                    value == null ? 'Choisissez une catégorie' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: prixController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: decoration('Prix en DH', Icons.payments_outlined),
                validator: (value) {
                  final prix = double.tryParse(
                    (value ?? '').trim().replaceAll(',', '.'),
                  );
                  if (prix == null || prix <= 0) {
                    return 'Entrez un prix valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: creme,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: terracotta,
                  value: contactAutorise,
                  onChanged: publicationEnCours
                      ? null
                      : (value) {
                          setState(() {
                            contactAutorise = value ?? false;
                          });
                        },
                  title: const Text(
                    'Autoriser les acheteurs à voir mon numéro de téléphone',
                    style: TextStyle(color: brun, fontSize: 14),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: creme,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 10),
                    Text(
                      'Statut : Disponible',
                      style: TextStyle(
                        color: brun,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: publicationEnCours ? null : publierAnnonce,
                  icon: publicationEnCours
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.add),
                  label: Text(
                    publicationEnCours
                        ? 'Publication en cours...'
                        : "Publier l'annonce",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: terracotta,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 1,
        backgroundColor: creme,
        selectedItemColor: terracotta,
        unselectedItemColor: brun,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/catalogue');
          } else if (index == 2) {
            Navigator.pushNamed(context, '/favoris');
          } else if (index == 3) {
            Navigator.pushNamed(context, '/profil');
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box_outlined),
            label: 'Ajouter',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Favoris',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}