import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/firestore_collections.dart';

class OccurrenceModerationService {
  OccurrenceModerationService({required this._firestore});

  final FirebaseFirestore _firestore;

  static const _validStatuses = {
    'registrada',
    'em_analise',
    'em_andamento',
    'resolvida',
  };
  static const _statusLabels = {
    'registrada': 'Registrada',
    'em_analise': 'Em análise',
    'em_andamento': 'Em andamento',
    'resolvida': 'Resolvida',
  };

  Future<void> updateStatus({
    required String occurrenceId,
    required String actorId,
    required String status,
  }) {
    if (!_validStatuses.contains(status)) {
      throw ArgumentError.value(status, 'status', 'Status de ocorrência inválido.');
    }
    return _apply(
      occurrenceId: occurrenceId,
      actorId: actorId,
      action: 'status_alterado',
      changes: {'status': status},
    );
  }

  Future<void> hide({
    required String occurrenceId,
    required String actorId,
  }) {
    return _apply(
      occurrenceId: occurrenceId,
      actorId: actorId,
      action: 'ocorrencia_ocultada',
      changes: {'visivel': false, 'moderationStatus': 'ocultada'},
    );
  }

  Future<void> restore({
    required String occurrenceId,
    required String actorId,
  }) {
    return _apply(
      occurrenceId: occurrenceId,
      actorId: actorId,
      action: 'ocorrencia_restaurada',
      changes: {'visivel': true, 'moderationStatus': 'normal'},
    );
  }

  Future<void> markSpam({
    required String occurrenceId,
    required String actorId,
  }) {
    return _apply(
      occurrenceId: occurrenceId,
      actorId: actorId,
      action: 'ocorrencia_spam',
      changes: {'visivel': false, 'moderationStatus': 'spam'},
    );
  }

  Future<void> markDuplicate({
    required String occurrenceId,
    required String actorId,
  }) {
    return _apply(
      occurrenceId: occurrenceId,
      actorId: actorId,
      action: 'ocorrencia_duplicidade',
      changes: {'visivel': false, 'moderationStatus': 'duplicidade'},
    );
  }

  Future<void> markReportReviewed({
    required String reportId,
    required String status,
  }) async {
    if (status != 'analisada' && status != 'descartada') {
      throw ArgumentError.value(status, 'status', 'Resultado inválido.');
    }
    await _firestore
        .collection(FirestoreCollections.reports)
        .doc(reportId)
        .update({'status': status});
  }

  Future<void> _apply({
    required String occurrenceId,
    required String actorId,
    required String action,
    required Map<String, Object> changes,
  }) async {
    if (occurrenceId.trim().isEmpty || actorId.trim().isEmpty) {
      throw ArgumentError('A ocorrência e o gestor são obrigatórios.');
    }

    final occurrenceReference = _firestore
        .collection(FirestoreCollections.occurrences)
        .doc(occurrenceId);
    final auditReference = _firestore
        .collection(FirestoreCollections.auditLogs)
        .doc();

    await _firestore.runTransaction((transaction) async {
      final occurrence = await transaction.get(occurrenceReference);
      final current = occurrence.data();
      if (!occurrence.exists || current == null) {
        throw StateError('A ocorrência não está mais disponível.');
      }
      if (action == 'status_alterado' &&
          current['status'] == changes['status']) {
        throw StateError('A ocorrência já está neste status.');
      }

      final before = <String, Object?>{
        'status': current['status'],
        'visivel': current['visivel'],
        'moderationStatus': current['moderationStatus'] ?? 'normal',
      };
      final after = <String, Object?>{
        ...before,
        ...changes,
      };
      final notificationReference = action == 'status_alterado'
          ? _firestore.collection(FirestoreCollections.notifications).doc()
          : null;

      transaction.update(occurrenceReference, {
        ...changes,
        'atualizadoEm': FieldValue.serverTimestamp(),
        'lastAuditLogId': auditReference.id,
        if (notificationReference != null)
          'lastNotificationId': notificationReference.id,
      });
      transaction.set(auditReference, {
        'actorId': actorId,
        'action': action,
        'targetCollection': FirestoreCollections.occurrences,
        'targetId': occurrenceId,
        'criadoEm': FieldValue.serverTimestamp(),
        'before': before,
        'after': after,
      });
      if (notificationReference != null) {
        final authorId = current['userId'];
        final nextStatus = changes['status'];
        if (authorId is! String || authorId.isEmpty) {
          throw StateError('A ocorrência não possui um autor válido.');
        }
        if (nextStatus is! String) {
          throw StateError('O novo status da ocorrência é inválido.');
        }
        transaction.set(notificationReference, {
          'userId': authorId,
          'occurrenceId': occurrenceId,
          'mensagem': 'O status da sua ocorrência foi atualizado para '
              '${_statusLabels[nextStatus] ?? nextStatus}.',
          'lida': false,
          'criadoEm': FieldValue.serverTimestamp(),
        });
      }
    });
  }
}
