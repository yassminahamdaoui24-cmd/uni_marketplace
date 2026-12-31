# Uni Marketplace

<p align="center">
  <strong>La marketplace dédiée aux étudiants de l'Université Mohammed Premier (UMP) – Oujda.</strong>
</p>

<p align="center">
  Une application mobile qui facilite l'achat et la vente de produits utiles à la vie universitaire.
</p>

---

## Table des matières

- [Présentation du projet](#présentation-du-projet)
- [Fonctionnalités](#fonctionnalités)
- [Technologies utilisées](#technologies-utilisées)
- [Architecture du projet](#architecture-du-projet)
- [Prérequis](#prérequis)
- [Installation et configuration](#installation-et-configuration)
- [Exécution de l'application](#exécution-de-lapplication)
- [Tests](#tests)
- [Captures d'écran](#captures-décran)
- [Équipe du projet](#équipe-du-projet)
- [Dépôt GitHub](#dépôt-github)

---

## Présentation du projet

**Uni Marketplace** est une application développée avec Flutter, destinée aux étudiants de l'Université Mohammed Premier (UMP) à Oujda.

Elle permet aux étudiants de publier des annonces, de consulter les produits disponibles et de contacter directement les vendeurs.

Le projet vise à faciliter l'achat et la vente de produits entre étudiants dans un espace numérique simple, accessible et adapté à leurs besoins universitaires.

## Fonctionnalités

### Authentification et sécurité
- Inscription et connexion avec Firebase Authentication.
- Accès réservé aux adresses e-mail universitaires se terminant par `@ump.ac.ma`.
- Vérification de l'adresse e-mail avant l'accès au catalogue.
- Réinitialisation du mot de passe.
- Gestion de la session utilisateur.

### Gestion des annonces
- Publication d'annonces avec titre, description, catégorie, prix et image.
- Consultation des annonces disponibles.
- Modification du titre et du prix de ses propres annonces.
- Suppression de ses propres annonces.
- Affichage du statut de disponibilité.

### Recherche et navigation
- Recherche de produits par titre.
- Filtrage par catégorie.
- Filtrage par prix minimum et maximum.
- Tri des résultats par prix croissant ou décroissant.
- Consultation des détails d'une annonce.

### Favoris et profil
- Ajout et suppression d'annonces dans les favoris.
- Consultation des informations du profil.
- Modification du nom, du prénom et du numéro de téléphone.
- Déconnexion du compte.

### Contact entre étudiants
- Contact du vendeur via WhatsApp lorsque son numéro de téléphone est disponible et valide.
## Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Flutter | Développement de l'interface mobile |
| Dart | Langage de programmation |
| Firebase Authentication | Inscription et authentification |
| Cloud Firestore | Stockage et gestion des données |
| image_picker | Sélection des images depuis la galerie |
| url_launcher | Ouverture de WhatsApp |
| fake_cloud_firestore | Tests des opérations Firestore |
| Git et GitHub | Gestion du code source et collaboration |

### Gestion des images

Les images des annonces sont traitées avant leur enregistrement. Les formats JPEG, PNG et WebP sont acceptés, avec une taille maximale de 500 Ko avant encodage.

Les images peuvent être enregistrées dans Firestore sous forme de Data URI encodée en Base64. Les liens d'images externes sont également acceptés.

**Remarque :** le projet n'utilise pas Firebase Storage pour le stockage des images.

---

## Architecture du projet

Le code source est organisé en plusieurs couches afin de faciliter la maintenance et l'évolution de l'application.

- **core/** : configuration et éléments communs.
- **data/** : modèles et accès aux données.
- **domain/** : logique métier et contrats des repositories.
- **presentation/** : écrans et composants de l'interface.
- **services/** : services d'authentification et de gestion du profil.

Les fichiers principaux comprennent également `main.dart` et `firebase_options.dart`.
---

## Prérequis

Avant de lancer le projet, assurez-vous d'avoir installé :

- Flutter SDK (version utilisée pendant le développement : 3.50.0).
- Dart SDK (version utilisée : 3.14.0).
- Android Studio ou Visual Studio Code.
- Un émulateur Android ou un appareil Android physique.
- Un projet Firebase configuré.

La contrainte SDK Dart définie dans `pubspec.yaml` est `^3.13.5`.

## Installation et configuration

### 1. Cloner le dépôt

```bash
git clone https://github.com/yassminahamdaoui24-cmd/uni_marketplace.git
 ```
### 2. Accéder au répertoire du projet

```bash
cd uni_marketplace
```
### 3. Installer les dépendances

```bash
flutter pub get
```
### 4. Configuration Firebase

L'application utilise Firebase Authentication et Cloud Firestore.

La configuration Firebase est référencée dans `lib/firebase_options.dart`, `android/app/google-services.json` et `firebase.json`.

Le projet Firebase utilisé est `uni-marketplace-eb551`.
---

## Tests

Le projet contient des tests automatisés dans le répertoire `test/`.

Pour exécuter l'ensemble des tests :

```bash
flutter test
```
Pour analyser le code source :

```bash
flutter analyze
```
## Exécution de l'application

Pour lancer l'application sur un appareil ou un émulateur Android :

```bash
flutter run
```
## Captures d'écran

### Authentification
| Connexion | Inscription |
| :---: | :---: |
| <img src="assets/screenshots/login.png" alt="Écran de connexion" width="240" /> | <img src="assets/screenshots/register.png" alt="Écran d'inscription" width="240" /> |

### Navigation, recherche et détail d'un produit
| Accueil / Catalogue | Recherche et filtres | Détail du produit |
| :---: | :---: | :---: |
| <img src="assets/screenshots/home.png" alt="Accueil et catalogue" width="240" /> | <img src="assets/screenshots/search.jpg" alt="Recherche et filtres" width="240" /> | <img src="assets/screenshots/product_detail.jpg" alt="Détail du produit" width="240" /> |

### Gestion des annonces
| Publier une annonce | Mes annonces |
| :---: | :---: |
| <img src="assets/screenshots/add_listing.png" alt="Publier une annonce" width="240" /> | <img src="assets/screenshots/my_listings.png" alt="Mes annonces" width="240" /> |

### Favoris et profil
| Mes favoris | Mon profil |
| :---: | :---: |
| <img src="assets/screenshots/favorites.png" alt="Mes favoris" width="240" /> | <img src="assets/screenshots/profile.png" alt="Mon profil" width="240" /> |


## Équipe du projet

- Yassmina Hamdaoui
- Rihab El Yamani
- Douae Kifane
- Aya Karbat

## Dépôt GitHub

[Uni Marketplace – GitHub](https://github.com/yassminahamdaoui24-cmd/uni_marketplace)

---

Développé avec Flutter pour la communauté étudiante de l'Université Mohammed Premier – Oujda.