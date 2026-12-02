import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/services/occurrence_service.dart';

void main() {
  test('persiste o impacto selecionado no contrato da ocorrência', () async {
    final firestore = FakeFirebaseFirestore();
    final service = OccurrenceService(firestore: firestore);

    final reference = await service.registrar(
      userId: 'citizen-1',
      categoryId: 'infraestrutura',
      descricao: 'Buraco dificulta a passagem de pedestres.',
      lat: -22.5,
      lng: -47.4,
      bairro: 'Centro',
      impacto: 'alto',
    );

    final saved = await reference.get();
    expect(saved.data(), containsPair('impacto', 'alto'));
  });

  test('rejeita impacto ausente ou fora da escala documentada', () async {
    final service = OccurrenceService(firestore: FakeFirebaseFirestore());

    for (final invalidImpact in ['', 'urgente']) {
      expect(
        () => service.registrar(
          userId: 'citizen-1',
          categoryId: 'infraestrutura',
          descricao: 'Buraco dificulta a passagem de pedestres.',
          lat: -22.5,
          lng: -47.4,
          bairro: 'Centro',
          impacto: invalidImpact,
        ),
        throwsArgumentError,
      );
    }
  });
}
