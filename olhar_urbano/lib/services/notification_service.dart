import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/firestore_collections.dart';

class NotificationService {
  NotificationService({required this._firestore});

  final FirebaseFirestore _firestore;

  void createStatusChangedInTransaction({
    required Transaction transaction,
    required DocumentReference<Map<String, dynamic>> reference,
    required String userId,
    required String occurrenceId,
    required String statusLabel,
  }) {
    transaction.set(reference, {
      'userId': userId,
      'occurrenceId': occurrenceId,
      'mensagem': 'Sua ocorrência mudou para: $statusLabel.',
      'lida': false,
      'criadoEm': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> notificationsFor(String userId) {
    return _firestore
        .collection(FirestoreCollections.notifications)
        .where('userId', isEqualTo: userId)
        .orderBy('criadoEm', descending: true)
        .snapshots();
  }

  Stream<int> unreadCountFor(String userId) {
    return _firestore
        .collection(FirestoreCollections.notifications)
        .where('userId', isEqualTo: userId)
        .where('lida', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Future<void> markAsRead(String notificationId) {
    return _firestore
        .collection(FirestoreCollections.notifications)
        .doc(notificationId)
        .update({'lida': true});
  }
}
