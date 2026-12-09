import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:uni_marketplace/core/utils/image_utils.dart';

// Faux fichiers : seuls les premiers octets comptent pour la détection.
Uint8List _jpeg([int taille = 100]) {
  final b = Uint8List(taille);
  b[0] = 0xFF;
  b[1] = 0xD8;
  b[2] = 0xFF;
  return b;
}

Uint8List _png([int taille = 100]) {
  final b = Uint8List(taille);
  b[0] = 0x89;
  b[1] = 0x50;
  b[2] = 0x4E;
  b[3] = 0x47;
  return b;
}

void main() {
  test('encoder un JPEG donne un texte data:image/jpeg', () {
    final texte = ImageUtils.encoder(_jpeg());

    expect(texte.startsWith('data:image/jpeg;base64,'), true);
    expect(ImageUtils.estDataUri(texte), true);
  });

  test('encoder un PNG donne un texte data:image/png', () {
    final texte = ImageUtils.encoder(_png());

    expect(texte.startsWith('data:image/png;base64,'), true);
  });

  test('decoder retrouve exactement les octets encodés', () {
    final original = _jpeg(500);

    final texte = ImageUtils.encoder(original);
    final retrouve = ImageUtils.decoder(texte);

    expect(retrouve, original);
  });

  test('un fichier qui n\'est pas une image est refusé', () {
    final texte = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);

    expect(() => ImageUtils.encoder(texte), throwsA(isA<ImageException>()));
  });

  test('une image vide est refusée', () {
    expect(
      () => ImageUtils.encoder(Uint8List(0)),
      throwsA(isA<ImageException>()),
    );
  });

  test('une image trop lourde est refusée', () {
    final trop = _jpeg(ImageUtils.tailleMaxOctets + 1);

    expect(() => ImageUtils.encoder(trop), throwsA(isA<ImageException>()));
  });

  test('une image à la taille maximale est acceptée', () {
    final limite = _jpeg(ImageUtils.tailleMaxOctets);

    expect(ImageUtils.encoder(limite).isNotEmpty, true);
  });

  test('decoder renvoie null pour un lien web ou un texte invalide', () {
    expect(ImageUtils.decoder('https://exemple.com/photo.jpg'), isNull);
    expect(ImageUtils.decoder(''), isNull);
    expect(ImageUtils.decoder('data:image/jpeg;base64,@@@@'), isNull);
    expect(ImageUtils.decoder('data:image/jpeg'), isNull);
  });

  test('estDataUri distingue les liens web des images encodées', () {
    expect(ImageUtils.estDataUri('https://exemple.com/a.jpg'), false);
    expect(ImageUtils.estDataUri('data:image/png;base64,AAAA'), true);
  });
}