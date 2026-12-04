import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uni_marketplace/data/datasources/favori_firestore_service.dart';

void main() {
  late FakeFirebaseFirestore db;
  late FavoriFirestoreService service;

  setUp(() {
    db = FakeFirebaseFirestore();
    service = FavoriFirestoreService(firestore: db);
  });

  test('ajouter enregistre un favori lié à l\'uid', () async {
    await service.ajouter('u1', 'a1');

    final liste = await service.recuperer('u1');
    expect(liste.length, 1);
    expect(liste.first.annonceId, 'a1');
    expect(liste.first.uid, 'u1');
  });

  test('ajouter deux fois la même annonce ne crée pas de doublon', () async {
    await service.ajouter('u1', 'a1');
    await service.ajouter('u1', 'a1');

    final liste = await service.recuperer('u1');
    expect(liste.length, 1);
  });

  test('retirer supprime le favori', () async {
    await service.ajouter('u1', 'a1');
    await service.retirer('u1', 'a1');

    expect(await service.recuperer('u1'), isEmpty);
    expect(await service.estFavori('u1', 'a1'), false);
  });

  test('retirer un favori absent ne lève pas d\'erreur', () async {
    await service.retirer('u1', 'inconnu');

    expect(await service.recuperer('u1'), isEmpty);
  });

  test('estFavori reflète l\'état réel', () async {
    expect(await service.estFavori('u1', 'a1'), false);

    await service.ajouter('u1', 'a1');
    expect(await service.estFavori('u1', 'a1'), true);
  });

  test('les favoris sont séparés par utilisateur', () async {
    await service.ajouter('u1', 'a1');
    await service.ajouter('u2', 'a2');

    final liste1 = await service.recuperer('u1');
    final liste2 = await service.recuperer('u2');
    expect(liste1.map((f) => f.annonceId), ['a1']);
    expect(liste2.map((f) => f.annonceId), ['a2']);
  });

  test('recuperer retourne le plus récent d\'abord', () async {
    await service.ajouter('u1', 'a1');
    await Future.delayed(const Duration(milliseconds: 10));
    await service.ajouter('u1', 'a2');

    final liste = await service.recuperer('u1');
    expect(liste.map((f) => f.annonceId), ['a2', 'a1']);
  });

  test('recuperer retourne une liste vide sans favori', () async {
    expect(await service.recuperer('u1'), isEmpty);
  });

  test('uid ou annonceId vide lève une FavoriException', () async {
    expect(
      () => service.ajouter('', 'a1'),
      throwsA(isA<FavoriException>()),
    );
    expect(
      () => service.ajouter('u1', ''),
      throwsA(isA<FavoriException>()),
    );
    expect(
      () => service.recuperer(''),
      throwsA(isA<FavoriException>()),
    );
  });
}