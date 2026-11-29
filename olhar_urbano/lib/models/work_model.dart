import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/helpers.dart';

/// Contrato da coleção `works` definido em
/// doc/documentacao-consolidada.md.
class Work {
  final String id;
  final String titulo;
  final String descricao;
  final String endereco;
  final String status;
  final double lat;
  final double lng;
  final DateTime? periodoInicio;
  final DateTime? periodoFim;
  final String criadoPor;
  final DateTime? criadoEm;

  const Work({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.endereco,
    required this.status,
    required this.lat,
    required this.lng,
    required this.periodoInicio,
    required this.periodoFim,
    required this.criadoPor,
    required this.criadoEm,
  });

  bool get temLocalizacao => lat != 0 || lng != 0;

  factory Work.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final periodo = data['periodo'] as Map<String, dynamic>? ?? {};
    return Work(
      id: doc.id,
      titulo: (data['titulo'] as String?) ?? 'Obra',
      descricao: (data['descricao'] as String?) ?? '',
      endereco: (data['endereco'] as String?) ?? '',
      status: (data['status'] as String?) ?? '',
      lat: lerDouble(data['lat']) ?? 0,
      lng: lerDouble(data['lng']) ?? 0,
      periodoInicio: lerData(periodo['inicio']),
      periodoFim: lerData(periodo['fim']),
      criadoPor: (data['criadoPor'] as String?) ?? '',
      criadoEm: lerData(data['criadoEm']),
    );
  }
}
