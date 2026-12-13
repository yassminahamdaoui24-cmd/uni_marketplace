import 'dart:convert';
import 'dart:typed_data';

class ImageException implements Exception {
  final String message;
  ImageException(this.message);

  @override
  String toString() => message;
}

/// Photos stockées directement dans Firestore (sans Firebase Storage).
/// L'image est enregistrée sous forme de texte dans le champ imageUrl :
///   data:image/jpeg;base64,....
/// Les liens web (https://...) restent acceptés tels quels.
class ImageUtils {
  /// Taille maximale d'une image, en octets, avant encodage.
  /// Firestore limite un document à 1 Mio : on garde une grande marge
  /// (le base64 ajoute environ un tiers).
  static const int tailleMaxOctets = 500 * 1024;

  /// Longueur maximale du texte imageUrl (500 Ko encodés en base64 + préfixe).
  static const int tailleMaxTexte = 700000;

  /// Détecte le type de l'image avec ses premiers octets.
  static String? _typeMime(Uint8List b) {
    if (b.length > 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (b.length > 8 &&
        b[0] == 0x89 &&
        b[1] == 0x50 &&
        b[2] == 0x4E &&
        b[3] == 0x47) {
      return 'image/png';
    }
    if (b.length > 12 &&
        b[0] == 0x52 &&
        b[1] == 0x49 &&
        b[2] == 0x46 &&
        b[3] == 0x46 &&
        b[8] == 0x57 &&
        b[9] == 0x45 &&
        b[10] == 0x42 &&
        b[11] == 0x50) {
      return 'image/webp';
    }
    return null;
  }

  /// Transforme les octets d'une image en texte prêt pour imageUrl.
  /// Lève une [ImageException] si l'image est vide, trop lourde
  /// ou dans un format non pris en charge (JPEG, PNG, WebP).
  static String encoder(Uint8List octets) {
    if (octets.isEmpty) {
      throw ImageException("L'image est vide.");
    }
    final type = _typeMime(octets);
    if (type == null) {
      throw ImageException(
        "Format d'image non pris en charge (JPEG, PNG ou WebP).",
      );
    }
    if (octets.length > tailleMaxOctets) {
      final ko = (octets.length / 1024).round();
      throw ImageException(
        "Image trop lourde ($ko Ko, maximum ${tailleMaxOctets ~/ 1024} Ko). "
        "Choisis une image plus petite.",
      );
    }
    return 'data:$type;base64,${base64Encode(octets)}';
  }

  /// Vrai si la valeur est une image encodée dans le texte.
  static bool estDataUri(String valeur) => valeur.startsWith('data:image/');

  /// Retrouve les octets d'une image encodée, ou null si ce n'en est pas une.
  static Uint8List? decoder(String valeur) {
    if (!estDataUri(valeur)) return null;
    final virgule = valeur.indexOf(',');
    if (virgule < 0) return null;
    try {
      return base64Decode(valeur.substring(virgule + 1));
    } on FormatException {
      return null;
    }
  }
}
