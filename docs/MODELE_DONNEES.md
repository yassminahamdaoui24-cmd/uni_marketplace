# Modèle de données – Uni Marketplace

Documentation technique de la partie backend (Firebase).
Dernière mise à jour : 9 décembre 2026.

## 1. Vue d'ensemble

| Service Firebase | Usage                                                          |
| ---------------- | -------------------------------------------------------------- |
| Authentication   | Connexion par email `@ump.ac.ma`, avec vérification de l'email |
| Cloud Firestore  | Profils, annonces et favoris                                   |
| Cloud Storage    | **Non utilisé** (voir le chapitre 5, « Photos »)               |

Le projet est sur le plan gratuit **Spark**.

Structure des données :

```
users/{uid}
  └── favoris/{annonceId}
annonces/{annonceId}
```

## 2. Collections

### 2.1 `users/{uid}` – profil utilisateur

L'identifiant du document est l'`uid` de Firebase Authentication.

| Champ             | Type      | Description                                                 |
| ----------------- | --------- | ----------------------------------------------------------- |
| `uid`             | string    | Identifiant de l'utilisateur (identique à l'id du document) |
| `nom`             | string    | Nom                                                         |
| `prenom`          | string    | Prénom                                                      |
| `email`           | string    | Email universitaire `@ump.ac.ma`                            |
| `telephone`       | string    | Numéro au format local, par exemple `07XXXXXXXX`            |
| `role`            | string    | `etudiant`                                                  |
| `estSuspendu`     | boolean   | `false` à la création                                       |
| `dateInscription` | timestamp | Date d'inscription (heure du serveur)                       |

### 2.2 `annonces/{annonceId}` – annonces

L'identifiant du document est généré par Firestore et recopié dans le champ `id`.

| Champ              | Type    | Description                                                                   |
| ------------------ | ------- | ----------------------------------------------------------------------------- |
| `id`               | string  | Identifiant de l'annonce (identique à l'id du document)                       |
| `titre`            | string  | Titre                                                                         |
| `description`      | string  | Description                                                                   |
| `prix`             | number  | Prix en DH                                                                    |
| `categorie`        | string  | `Matériel informatique`, `Livres et documents`, `Polycopiés` ou `Fournitures` |
| `imageUrl`         | string  | Vide, lien web (`https://...`) ou photo encodée (`data:image/...;base64,...`) |
| `vendeurId`        | string  | `uid` du vendeur                                                              |
| `datePublication`  | string  | Date au format ISO 8601                                                       |
| `statut`           | string  | `disponible` ou `vendue`                                                      |
| `telephoneVendeur` | string  | Copie du `telephone` du vendeur s'il a donné son accord, sinon vide           |
| `contactAutorise`  | boolean | Accord du vendeur pour afficher son numéro (`false` par défaut)               |

Les annonces créées avant l'ajout des deux champs de contact n'ont pas ces champs :
elles sont lues avec `contactAutorise = false` et sans numéro.

### 2.3 `users/{uid}/favoris/{annonceId}` – favoris

L'identifiant du document est l'identifiant de l'annonce mise en favori.

| Champ       | Type   | Description                                             |
| ----------- | ------ | ------------------------------------------------------- |
| `annonceId` | string | Identifiant de l'annonce (identique à l'id du document) |
| `uid`       | string | Identifiant du propriétaire du favori                   |
| `dateAjout` | string | Date d'ajout au format ISO 8601                         |

## 3. Règles de sécurité (`firestore.rules`)

Deux fonctions sont utilisées :

- `isUmpEmail()` : l'utilisateur est connecté avec une adresse `@ump.ac.ma`.
- `isVerifiedUser()` : `isUmpEmail()` et email vérifié.

| Collection | Lecture                        | Création                                                                                                 | Modification                                                                      | Suppression     |
| ---------- | ------------------------------ | -------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- | --------------- |
| `users`    | Le propriétaire, email vérifié | Le propriétaire (même avant la vérification de l'email), avec exactement les 8 champs du profil          | Le propriétaire, uniquement `nom`, `prenom` et `telephone`                        | Interdite       |
| `annonces` | Tout utilisateur vérifié       | Un utilisateur vérifié, avec `vendeurId` égal à son `uid` et les règles de contact (chapitre 4)          | Le vendeur ; `vendeurId`, `telephoneVendeur` et `contactAutorise` ne changent pas | Le vendeur      |
| `favoris`  | Le propriétaire, email vérifié | Le propriétaire, avec exactement `annonceId`, `uid`, `dateAjout`, et `annonceId` égal à l'id du document | Interdite                                                                         | Le propriétaire |

Toute autre collection est refusée (lecture et écriture).

Le fichier `firestore.rules` du dépôt doit rester identique aux règles publiées
dans la console Firebase : un déploiement avec Firebase CLI remplace celles de la console.

## 4. Choix de conception

### Favoris

Les favoris sont une sous-collection de l'utilisateur, avec l'identifiant de l'annonce comme
identifiant de document. Résultat : un même favori ne peut exister qu'une seule fois (pas de
doublon), et chaque utilisateur ne voit que les siens. Lister les favoris ne demande aucun index.

### Contact vendeur

Les règles interdisent à un acheteur de lire le profil d'un vendeur (`users/{uid}`).
Le numéro est donc copié dans l'annonce au moment de la publication :

- sans accord (`contactAutorise = false`) : aucun numéro n'est enregistré ;
- avec accord : `telephoneVendeur` doit être égal au `telephone` du profil du vendeur
  (vérifié par les règles) ;
- ni le numéro ni l'accord ne se modifient après publication (il faut republier l'annonce).

Côté application, `AnnonceModel.contactPossible` est vrai seulement si l'accord est donné et
qu'un numéro existe : les boutons « Appeler » et « WhatsApp » ne s'affichent que dans ce cas.
`TelephoneUtils.estValide` contrôle le numéro et `TelephoneUtils.versInternational` le convertit
pour WhatsApp (`0775750635` devient `212775750635`).

### Dates

Les dates des annonces et des favoris sont enregistrées en texte ISO 8601, ce qui permet de
les trier par ordre alphabétique. Seule `dateInscription` est un timestamp Firestore.

## 5. Photos (sans Firebase Storage)

Cloud Storage for Firebase demande le plan payant Blaze, avec un compte de facturation. Le projet
est sur Spark, sans budget : Storage n'est donc pas utilisé.

Solution retenue : la photo est réduite puis enregistrée sous forme de texte dans `imageUrl`.

1. Le choix de la photo se fait avec `image_picker` (`maxWidth: 800`, `maxHeight: 800`,
   `imageQuality: 60`).
2. `ImageUtils.encoder(octets)` accepte JPEG, PNG et WebP, refuse une image vide ou de plus de
   500 Ko, et produit un texte `data:image/...;base64,...`.
3. `AnnonceFirestoreService` accepte seulement une image vide, un lien web ou une photo encodée :
   un chemin de fichier local est refusé.
4. L'affichage passe par le widget `AnnonceImage`, qui gère liens web, photos encodées et
   images absentes ou illisibles.

Une photo de téléphone pèse environ 80 à 150 Ko après réduction, bien sous la limite de 1 Mo
d'un document Firestore.

## 6. Couche d'accès aux données

| Élément                   | Rôle                                                                                                                   |
| ------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| `AnnonceModel`            | Modèle d'une annonce (`toMap` / `fromMap`, `contactPossible`)                                                          |
| `FavoriteModel`           | Modèle d'un favori (`toMap` / `fromMap`)                                                                               |
| `AnnonceFirestoreService` | `ajouter`, `recupererTout` (option `seulementDisponibles`), `recupererParId`, `modifier`, `marquerVendue`, `supprimer` |
| `FavoriFirestoreService`  | `ajouter` (sans doublon), `retirer`, `estFavori`, `recuperer` (plus récent d'abord)                                    |
| `TelephoneUtils`          | Validation et conversion des numéros marocains                                                                         |
| `ImageUtils`              | Encodage et décodage des photos                                                                                        |
| `AnnonceImage`            | Widget d'affichage des images d'annonces                                                                               |

Les services lèvent des exceptions avec un message lisible (`AnnonceException`,
`FavoriException`, `ImageException`) que les écrans peuvent afficher directement.
Ils acceptent une instance Firestore en paramètre, ce qui permet de les tester avec
`fake_cloud_firestore`.

## 7. Tests

**Tests automatiques** (`flutter test`, avec `fake_cloud_firestore`) :

| Fichier                               | Tests                                                                   |
| ------------------------------------- | ----------------------------------------------------------------------- |
| `annonce_firestore_service_test.dart` | 6 (CRUD des annonces)                                                   |
| `favori_firestore_service_test.dart`  | 9 (ajout, doublon, retrait, liste, séparation par utilisateur, erreurs) |
| `image_utils_test.dart`               | 9 (encodage, décodage, formats, taille)                                 |
| `annonce_image_test.dart`             | 6 (images acceptées et refusées par le service)                         |

**Tests manuels sur le vrai Firestore** (depuis Chrome, avec un compte `@ump.ac.ma` vérifié) :

- annonces : publication, lecture, modification du prix, marquer vendue, listes (toutes et
  disponibles seulement), suppression ;
- favoris : ajout, absence de doublon, retrait, liste, persistance après fermeture et
  relance de l'application ;
- contact : publication avec accord, sans accord, avec un faux numéro (refusé par les règles)
  et avec un numéro invalide (refusé par le service), modification du numéro refusée ;
- photos : photo choisie, réduite, publiée, relue et affichée.

## 8. Limites connues et suite

- Le catalogue charge toutes les annonces disponibles, sans pagination.
- Les photos sont limitées à 500 Ko et chargées avec les annonces.
- Frontend à brancher sur le backend : les écrans Recherche, Mes annonces et Publication
  utilisent encore des annonces fictives (`mockAnnonces`) ; l'écran Favoris et le cœur de
  l'écran de détail ne sont pas encore reliés à `FavoriFirestoreService` ; la publication doit
  enregistrer la photo encodée et la case de consentement du contact.
- Changer de numéro ou retirer l'accord oblige à republier l'annonce.
