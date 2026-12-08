import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/services/admin_service.dart';

void main() {
  test('isAdmin verifica role e bloqueio no perfil Firestore', () async {
    final firestore = FakeFirebaseFirestore();
    final adminAuth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'admin-1', customClaim: const {'role': 'admin'}),
    );
    final citizenAuth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'citizen-1'),
    );
    await firestore.collection('users').doc('admin-1').set({'role': 'admin'});
    await firestore.collection('users').doc('citizen-1').set({'role': 'citizen'});

    expect(
      await AdminService(
        firebaseAuth: adminAuth,
        firestore: firestore,
      ).isAdmin(adminAuth.currentUser!),
      isTrue,
    );
    expect(
      await AdminService(
        firebaseAuth: citizenAuth,
        firestore: firestore,
      ).isAdmin(citizenAuth.currentUser!),
      isFalse,
    );
  });

  test('promove e rebaixa com auditoria atômica e bloqueia último admin', () async {
    final firestore = FakeFirebaseFirestore();
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'admin-1', email: 'admin@example.test'),
    );
    await firestore.collection('users').doc('admin-1').set({'role': 'admin'});
    await firestore.collection('users').doc('admin-2').set({'role': 'admin'});
    await firestore.collection('users').doc('citizen-1').set({
      'role': 'citizen', 'criadoEm': DateTime(2026),
    });
    final service = AdminService(firebaseAuth: auth, firestore: firestore);
    await service.setUserRole(userId: 'citizen-1', role: 'admin');
    final promoted = (await firestore.collection('users').doc('citizen-1').get()).data()!;
    expect(promoted['role'], 'admin');
    final audit = (await firestore.collection('auditoria').doc(promoted['lastAdminAuditId'] as String).get()).data()!;
    expect(audit['acao'], 'usuario_papel_alterado');
    expect(audit['antes'], {'role': 'citizen'});
    expect(audit['depois'], {'role': 'admin'});
    await service.setUserRole(userId: 'admin-2', role: 'citizen');
    expect(
      () => AdminService.validateAdminDemotion(adminCount: 1),
      throwsStateError,
    );
    expect(
      () => AdminService.validateAdminDemotion(adminCount: 2),
      returnsNormally,
    );
  });

  test('status permitido grava histórico, auditoria e notificação', () async {
    final firestore = FakeFirebaseFirestore();
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(
        uid: 'admin-1',
        email: 'admin@example.test',
        customClaim: const {'role': 'admin'},
      ),
    );
    await firestore.collection('occurrences').doc('occurrence-1').set({
      'userId': 'citizen-1',
      'categoryId': 'infraestrutura',
      'descricao': 'Descrição válida para teste administrativo.',
      'lat': -22.5,
      'lng': -47.4,
      'bairro': 'Centro',
      'status': 'registrada',
      'visivel': true,
      'impacto': 'medio',
      'apoiosCount': 0,
      'criadoEm': DateTime(2026, 12, 1),
      'atualizadoEm': DateTime(2026, 12, 1),
    });

    await AdminService(
      firebaseAuth: auth,
      firestore: firestore,
    ).updateOccurrenceStatus(
      occurrenceId: 'occurrence-1',
      status: 'em_andamento',
    );

    final occurrence = await firestore
        .collection('occurrences')
        .doc('occurrence-1')
        .get();
    final history = occurrence.data()!['statusHistorico'] as List<dynamic>;
    expect(history, hasLength(1));
    expect(history.single['statusAnterior'], 'registrada');
    expect(history.single['statusNovo'], 'em_andamento');
    expect(history.single['adminUid'], 'admin-1');
    expect(occurrence.data(), containsPair('lastAdminAuditId', isA<String>()));
    expect(
      occurrence.data(),
      containsPair('lastNotificationId', isA<String>()),
    );

    final audit = await firestore
        .collection('auditoria')
        .doc(occurrence.data()!['lastAdminAuditId'] as String)
        .get();
    expect(audit.data()?['acao'], 'status_alterado');
    expect(audit.data()?['adminUid'], 'admin-1');

    final notifications = await firestore
        .collection('notifications')
        .where('userId', isEqualTo: 'citizen-1')
        .get();
    expect(notifications.docs, hasLength(1));
    expect(
      notifications.docs.single.data()['mensagem'],
      'Sua ocorrência mudou para: Em andamento.',
    );
  });

  test('status de rejeição e duplicidade exigem justificativa', () {
    expect(
      () => AdminService.validateStatusChange(status: 'rejeitada'),
      throwsArgumentError,
    );
    expect(
      () => AdminService.validateStatusChange(status: 'duplicada'),
      throwsArgumentError,
    );
    expect(
      () => AdminService.validateStatusChange(
        status: 'duplicada',
        justification: 'Já existe um relato neste local.',
      ),
      returnsNormally,
    );
    expect(
      () => AdminService.validateStatusChange(status: 'status-inválido'),
      throwsArgumentError,
    );
  });
}
