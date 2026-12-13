import 'dart:typed_data';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uni_marketplace/core/utils/image_utils.dart';
import 'package:uni_marketplace/data/datasources/annonce_firestore_service.dart';
import 'package:uni_marketplace/data/models/annonce_model.dart';

// Faux JPEG : seuls les premiers octets comptent pour la détection.
Uint8List _jpeg([int taille = 200]) {
  final b = Uint8List(taille);
  b[0] = 0xFF;
  b[1] = 0xD8;
  b[2] = 0xFF;
  return b;
}

AnnonceModel _annonce(String imageUrl) => AnnonceModel(
  id: '',
  titre: 'Calculatrice',
  description: 'Test image',
  prix: 50,
  categorie: 'Fournitures',
  imageUrl: imageUrl,
  vendeurId: 'u1',
  datePublication: DateTime.now(),
);

void main() {
  late FakeFirebaseFirestore db;
  late AnnonceFirestoreService service;

  setUp(() {
    db = FakeFirebaseFirestore();
    service = AnnonceFirestoreService(firestore: db);
  });

  test('une annonce sans image est acceptée', () async {
    final id = await service.ajouter(_annonce(''));

    expect((await service.recupererParId(id)).imageUrl, '');
  });

  test('un lien web est accepté', () async {
    final id = await service.ajouter(_annonce('https://exemple.com/a.jpg'));

    expect(
      (await service.recupererParId(id)).imageUrl,
      'https://exemple.com/a.jpg',
    );
  });

  test('une photo encodée est acceptée et retrouvée à l\'identique', () async {
    final original = _jpeg();
    final texte = ImageUtils.encoder(original);

    final id = await service.ajouter(_annonce(texte));

    final relue = await service.recupererParId(id);
    expect(relue.imageUrl, texte);
    expect(ImageUtils.decoder(relue.imageUrl), original);
  });

  test('un chemin de fichier local est refusé', () async {
    expect(
      () => service.ajouter(_annonce('/storage/emulated/0/photo.jpg')),
      throwsA(isA<AnnonceException>()),
    );
    expect(
      () => service.ajouter(_annonce('C:/Users/aya/photo.jpg')),
      throwsA(isA<AnnonceException>()),
    );
  });

  test('une image encodée trop lourde est refusée', () async {
    final trop = 'data:image/jpeg;base64,${'A' * ImageUtils.tailleMaxTexte}';

    expect(
      () => service.ajouter(_annonce(trop)),
      throwsA(isA<AnnonceException>()),
    );
  });

  test('modifier refuse une image invalide et accepte un lien web', () async {
    final id = await service.ajouter(_annonce(''));

    expect(
      () => service.modifier(id, {'imageUrl': 'C:/photo.jpg'}),
      throwsA(isA<AnnonceException>()),
    );

    await service.modifier(id, {'imageUrl': 'https://exemple.com/b.jpg'});
    expect(
      (await service.recupererParId(id)).imageUrl,
      'https://exemple.com/b.jpg',
    );
  });
}