import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/helpers.dart';

class RoadBlock {
  const RoadBlock({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.status,
    required this.lat,
    required this.lng,
    required this.inicio,
    required this.fim,
  });

  final String id;
  final String titulo;
  final String descricao;
  final String status;
  final double? lat;
  final double? lng;
  final DateTime? inicio;
  final DateTime? fim;

  bool get temLocalizacao => lat != null && lng != null;

  factory RoadBlock.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final periodo = data['periodo'] as Map<String, dynamic>? ?? {};
    return RoadBlock(
      id: doc.id,
      titulo: data['titulo'] as String? ?? 'Interdição',
      descricao: data['descricao'] as String? ?? '',
      status: data['status'] as String? ?? 'ativa',
      lat: lerDouble(data['lat']),
      lng: lerDouble(data['lng']),
      inicio: lerData(periodo['inicio']),
      fim: lerData(periodo['fim']),
    );
  }
}
