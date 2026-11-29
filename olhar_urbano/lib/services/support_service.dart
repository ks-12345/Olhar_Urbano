import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/firestore_collections.dart';

class SupportService {
  SupportService({required FirebaseFirestore firestore})
      : _firestore = firestore;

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

    await _firestore.runTransaction((transaction) async {
      final occurrence = await transaction.get(occurrenceRef);
      if (!occurrence.exists) {
        throw StateError('Esta ocorrência não está mais disponível.');
      }
      final support = await transaction.get(supportRef);
      if (support.exists) {
        throw StateError('Você já apoiou esta ocorrência.');
      }

      final currentCount =
          (occurrence.data()?['apoiosCount'] as num?)?.toInt() ?? 0;
      transaction.set(supportRef, {
        'occurrenceId': occurrenceId,
        'userId': userId,
        'criadoEm': FieldValue.serverTimestamp(),
      });
      transaction.update(occurrenceRef, {'apoiosCount': currentCount + 1});
    });
  }
}
