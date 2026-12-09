import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/services/support_service.dart';

void main() {
  test('cria apoio determinístico e incrementa contador uma única vez', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('occurrences').doc('occ-1').set({
      'apoiosCount': 0,
    });
    final service = SupportService(firestore: firestore);

    await service.apoiar(occurrenceId: 'occ-1', userId: 'user-1');

    final occurrence = await firestore.collection('occurrences').doc('occ-1').get();
    final support = await firestore
        .collection('supports')
        .doc('occ-1_user-1')
        .get();
    expect(occurrence.data()?['apoiosCount'], 1);
    expect(support.data()?['occurrenceId'], 'occ-1');
    expect(support.data()?['userId'], 'user-1');
    expect(support.data()?.keys.toSet(), {'occurrenceId', 'userId', 'criadoEm'});

    await expectLater(
      service.apoiar(occurrenceId: 'occ-1', userId: 'user-1'),
      throwsA(isA<StateError>()),
    );
    expect((await firestore.collection('occurrences').doc('occ-1').get())
        .data()?['apoiosCount'], 1);
  });

  test('não apoia ocorrência inexistente', () async {
    final service = SupportService(firestore: FakeFirebaseFirestore());
    await expectLater(
      service.apoiar(occurrenceId: 'missing', userId: 'user-1'),
      throwsA(isA<StateError>()),
    );
  });
}
