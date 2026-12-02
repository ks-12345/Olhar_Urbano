import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/models/occurrence_model.dart';
import 'package:olhar_urbano/models/work_model.dart';

void main() {
  test('Occurrence.fromDoc aplica valores padrão e reconhece ponto positivo',
      () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('occurrences').doc('positive').set({
      'categoryId': 'pontos_positivos',
      'lat': -22.5,
      'lng': -47.4,
      'apoiosCount': 3.8,
    });

    final occurrence = Occurrence.fromDoc(
      await firestore.collection('occurrences').doc('positive').get(),
    );

    expect(occurrence.id, 'positive');
    expect(occurrence.categoryId, 'pontos_positivos');
    expect(occurrence.isPositive, isTrue);
    expect(occurrence.status, 'registrada');
    expect(occurrence.visivel, isTrue);
    expect(occurrence.apoiosCount, 3);
    expect(occurrence.impacto, isNull);
    expect(occurrence.temLocalizacao, isTrue);
  });

  test('Work.fromDoc converte coordenadas e período do contrato', () async {
    final firestore = FakeFirebaseFirestore();
    final start = DateTime.utc(2026, 12, 1);
    final end = DateTime.utc(2026, 12, 10);
    await firestore.collection('works').doc('work').set({
      'titulo': 'Calçada',
      'lat': -22.5,
      'lng': -47.4,
      'periodo': {'inicio': start, 'fim': end},
    });

    final work = Work.fromDoc(
      await firestore.collection('works').doc('work').get(),
    );

    expect(work.id, 'work');
    expect(work.titulo, 'Calçada');
    expect(work.temLocalizacao, isTrue);
    expect(work.periodoInicio!.isAtSameMomentAs(start), isTrue);
    expect(work.periodoFim!.isAtSameMomentAs(end), isTrue);
  });
}
