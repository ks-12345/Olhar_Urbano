import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/helpers.dart';

class OccurrenceReport {
  const OccurrenceReport({
    required this.id,
    required this.occurrenceId,
    required this.reporterId,
    required this.motivo,
    required this.status,
    required this.criadoEm,
  });

  final String id;
  final String occurrenceId;
  final String reporterId;
  final String motivo;
  final String status;
  final DateTime? criadoEm;

  factory OccurrenceReport.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? const <String, dynamic>{};
    return OccurrenceReport(
      id: document.id,
      occurrenceId: data['occurrenceId'] as String? ?? '',
      reporterId: data['reporterId'] as String? ?? '',
      motivo: data['motivo'] as String? ?? '',
      status: data['status'] as String? ?? 'pendente',
      criadoEm: lerData(data['criadoEm']),
    );
  }
}
