import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/firestore_collections.dart';

class OccurrenceService {
  OccurrenceService({required this._firestore});

  final FirebaseFirestore _firestore;

  Future<DocumentReference<Map<String, dynamic>>> registrar({
    required String userId,
    required String categoryId,
    required String descricao,
    required double lat,
    required double lng,
    required String bairro,
    required String impacto,
    String? photoUrl,
  }) {
    final normalizedDescription = descricao.trim();
    final normalizedBairro = bairro.trim();
    if (userId.isEmpty) {
      throw ArgumentError('Faça login para registrar uma ocorrência.');
    }
    if (categoryId.isEmpty) {
      throw ArgumentError('Selecione uma categoria.');
    }
    if (normalizedDescription.length < 10 ||
        normalizedDescription.length > 2000) {
      throw ArgumentError('A descrição deve ter entre 10 e 2000 caracteres.');
    }
    if (!lat.isFinite || lat < -90 || lat > 90) {
      throw ArgumentError('Não foi possível obter uma latitude válida.');
    }
    if (!lng.isFinite || lng < -180 || lng > 180) {
      throw ArgumentError('Não foi possível obter uma longitude válida.');
    }
    if (normalizedBairro.length < 2 || normalizedBairro.length > 120) {
      throw ArgumentError('Informe um bairro com até 120 caracteres.');
    }
    if (!const {'baixo', 'medio', 'alto'}.contains(impacto)) {
      throw ArgumentError('Selecione o impacto percebido.');
    }

    return _firestore.collection(FirestoreCollections.occurrences).add({
      'categoryId': categoryId,
      'descricao': normalizedDescription,
      'lat': lat,
      'lng': lng,
      'bairro': normalizedBairro,
      'userId': userId,
      'status': 'registrada',
      'visivel': true,
      'impacto': impacto,
      'apoiosCount': 0,
      'photoUrl': ?photoUrl,
      'criadoEm': FieldValue.serverTimestamp(),
      'atualizadoEm': FieldValue.serverTimestamp(),
    });
  }
}
