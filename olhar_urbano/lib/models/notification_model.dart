import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/helpers.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.occurrenceId,
    required this.mensagem,
    required this.lida,
    required this.criadoEm,
  });

  final String id;
  final String userId;
  final String occurrenceId;
  final String mensagem;
  final bool lida;
  final DateTime? criadoEm;

  factory AppNotification.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return AppNotification(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      occurrenceId: data['occurrenceId'] as String? ?? '',
      mensagem: data['mensagem'] as String? ?? '',
      lida: data['lida'] as bool? ?? false,
      criadoEm: lerData(data['criadoEm']),
    );
  }
}
