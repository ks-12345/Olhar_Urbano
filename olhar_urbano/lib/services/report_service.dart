import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/firestore_collections.dart';

class ReportService {
  ReportService({required this._firestore});

  final FirebaseFirestore _firestore;

  Future<String> createReport({
    required String occurrenceId,
    required String reporterId,
    required String motivo,
  }) async {
    final cleanReason = motivo.trim();
    if (occurrenceId.trim().isEmpty || reporterId.trim().isEmpty) {
      throw ArgumentError('A ocorrência e o usuário são obrigatórios.');
    }
    if (cleanReason.length < 10 || cleanReason.length > 1000) {
      throw ArgumentError('O motivo deve ter entre 10 e 1000 caracteres.');
    }

    final reportId = '${occurrenceId}_$reporterId';
    final reportReference = _firestore
        .collection(FirestoreCollections.reports)
        .doc(reportId);
    final existing = await reportReference.get();
    if (existing.exists) {
      throw StateError('Você já denunciou esta ocorrência.');
    }

    await reportReference.set({
      'occurrenceId': occurrenceId,
      'reporterId': reporterId,
      'motivo': cleanReason,
      'status': 'pendente',
      'criadoEm': FieldValue.serverTimestamp(),
    });
    return reportId;
  }
}
