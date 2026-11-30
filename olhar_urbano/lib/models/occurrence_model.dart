import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/helpers.dart';

/// Contrato da coleção `occurrences` definido em
/// doc/documentacao-consolidada.md.
class Occurrence {
  final String id;
  final String userId;
  final String categoryId;
  final String descricao;
  final String? photoUrl;
  final String? impacto;
  final double lat;
  final double lng;
  final String bairro;
  final String status;
  final bool visivel;
  final DateTime? previsaoResolucao;
  final DateTime? criadoEm;
  final DateTime? atualizadoEm;
  final int apoiosCount;
  final String moderationStatus;
  final String? lastAuditLogId;
  final String? lastNotificationId;

  const Occurrence({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.descricao,
    required this.photoUrl,
    required this.impacto,
    required this.lat,
    required this.lng,
    required this.bairro,
    required this.status,
    required this.visivel,
    required this.previsaoResolucao,
    required this.criadoEm,
    required this.atualizadoEm,
    required this.apoiosCount,
    this.moderationStatus = 'normal',
    this.lastAuditLogId,
    this.lastNotificationId,
  });

  String get categoryName => rotuloCategoria(categoryId);
  bool get isPositive => categoryId == 'pontos_positivos';
  bool get temLocalizacao => lat != 0 || lng != 0;

  factory Occurrence.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Occurrence(
      id: doc.id,
      userId: (data['userId'] as String?) ?? '',
      categoryId: (data['categoryId'] as String?) ?? '',
      descricao: (data['descricao'] as String?) ?? '',
      photoUrl: data['photoUrl'] as String?,
      impacto: data['impacto'] as String?,
      lat: lerDouble(data['lat']) ?? 0,
      lng: lerDouble(data['lng']) ?? 0,
      bairro: (data['bairro'] as String?) ?? '',
      status: (data['status'] as String?) ?? 'registrada',
      visivel: (data['visivel'] as bool?) ?? true,
      previsaoResolucao: lerData(data['previsaoResolucao']),
      criadoEm: lerData(data['criadoEm']),
      atualizadoEm: lerData(data['atualizadoEm']),
      apoiosCount: (data['apoiosCount'] as num?)?.toInt() ?? 0,
      moderationStatus: data['moderationStatus'] as String? ?? 'normal',
      lastAuditLogId: data['lastAuditLogId'] as String?,
      lastNotificationId: data['lastNotificationId'] as String?,
    );
  }
}
