import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/firestore_collections.dart';

class SupportService {
  SupportService({required this._firestore});

  final FirebaseFirestore _firestore;

  Future<void> apoiar({
    required String occurrenceId,
    required String userId,
  }) async {
    final occurrenceRef =
        _firestore.collection(FirestoreCollections.occurrences).doc(occurrenceId);
    final supportRef =
        _firestore.collection(FirestoreCollections.supports)
            .doc('${occurrenceId}_$userId');

    final support = await supportRef.get();
    if (support.exists) {
      throw StateError('Você já apoiou esta ocorrência.');
    }
    final occurrence = await occurrenceRef.get();
    if (!occurrence.exists) {
      throw StateError('Esta ocorrência não está mais disponível.');
    }

    final currentCount =
        (occurrence.data()?['apoiosCount'] as num?)?.toInt() ?? 0;
    final batch = _firestore.batch();
    batch.set(supportRef, {
      'occurrenceId': occurrenceId,
      'userId': userId,
      'criadoEm': FieldValue.serverTimestamp(),
    });
    batch.update(occurrenceRef, {'apoiosCount': currentCount + 1});
    await batch.commit();
  }
}
