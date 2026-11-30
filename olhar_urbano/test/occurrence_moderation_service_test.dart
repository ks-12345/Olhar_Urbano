import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/services/occurrence_moderation_service.dart';

void main() {
  test('ocultar e auditar a ocorrência na mesma transação', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore
        .collection('occurrences')
        .doc('occurrence-1')
        .set(_occurrence());

    await OccurrenceModerationService(firestore: firestore)
        .hide(occurrenceId: 'occurrence-1', actorId: 'manager-1');

    final occurrence = await firestore
        .collection('occurrences')
        .doc('occurrence-1')
        .get();
    expect(occurrence.data(), containsPair('visivel', false));
    expect(occurrence.data(), containsPair('moderationStatus', 'ocultada'));

    final auditId = occurrence.data()!['lastAuditLogId'] as String;
    final audit = await firestore.collection('audit_logs').doc(auditId).get();
    expect(audit.data(), containsPair('actorId', 'manager-1'));
    expect(audit.data(), containsPair('action', 'ocorrencia_ocultada'));
    expect(audit.data()?['before'], {
      'status': 'registrada',
      'visivel': true,
      'moderationStatus': 'normal',
    });
    expect(audit.data()?['after'], {
      'status': 'registrada',
      'visivel': false,
      'moderationStatus': 'ocultada',
    });
  });

  test('alterar status grava auditoria e notificação atomicamente', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore
        .collection('occurrences')
        .doc('occurrence-1')
        .set(_occurrence());

    await OccurrenceModerationService(firestore: firestore).updateStatus(
      occurrenceId: 'occurrence-1',
      actorId: 'manager-1',
      status: 'em_analise',
    );

    final occurrence = await firestore
        .collection('occurrences')
        .doc('occurrence-1')
        .get();
    final auditId = occurrence.data()!['lastAuditLogId'] as String;
    final audit = await firestore.collection('audit_logs').doc(auditId).get();
    final notifications = await firestore
        .collection('notifications')
        .where('userId', isEqualTo: 'citizen-1')
        .get();
    expect(audit.data()?['action'], 'status_alterado');
    expect(notifications.docs, hasLength(1));
    expect(notifications.docs.single.data()['occurrenceId'], 'occurrence-1');
    expect(
      notifications.docs.single.data()['mensagem'],
      contains('Em análise'),
    );
  });

  test('valida status do contrato antes de gravar', () async {
    final firestore = FakeFirebaseFirestore();

    expect(
      () => OccurrenceModerationService(firestore: firestore).updateStatus(
        occurrenceId: 'occurrence-1',
        actorId: 'manager-1',
        status: 'aberta',
      ),
      throwsArgumentError,
    );
  });
}

Map<String, Object> _occurrence() => {
  'userId': 'citizen-1',
  'categoryId': 'infraestrutura',
  'descricao': 'Descrição válida de teste para moderação.',
  'lat': -22.5643,
  'lng': -47.4017,
  'bairro': 'Centro',
  'status': 'registrada',
  'visivel': true,
  'impacto': 'medio',
  'apoiosCount': 0,
  'criadoEm': DateTime(2026, 11, 29),
  'atualizadoEm': DateTime(2026, 11, 29),
};
