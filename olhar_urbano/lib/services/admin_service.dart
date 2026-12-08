import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../utils/firestore_collections.dart';
import '../utils/helpers.dart';
import 'notification_service.dart';

class AdminService {
  AdminService({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
    FirebaseStorage? storage,
  }) : _firebaseAuth = firebaseAuth,
       _firestore = firestore,
       _storage = storage;

  static const statuses = <String>[
    'aberta',
    'registrada',
    'em_analise',
    'em_andamento',
    'resolvida',
    'rejeitada',
    'duplicada',
  ];

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final FirebaseStorage? _storage;

  Future<bool> isAdmin(User user) async {
    final profile = await _userRef(user.uid).get();
    final data = profile.data();
    return profile.exists &&
        data?['role'] == 'admin' &&
        data?['bloqueado'] != true;
  }

  Future<void> setUserRole({
    required String userId,
    required String role,
  }) async {
    if (role != 'citizen' && role != 'admin') {
      throw ArgumentError.value(role, 'role', 'Papel inválido.');
    }
    final admin = await _requireAdmin();
    if (admin.uid == userId) {
      throw StateError('Você não pode alterar o próprio papel.');
    }
    final userRef = _userRef(userId);
    final auditRef = _firestore.collection(FirestoreCollections.auditoria).doc();
    await _firestore.runTransaction((transaction) async {
      final targetSnapshot = await transaction.get(userRef);
      final target = targetSnapshot.data();
      if (!targetSnapshot.exists || target == null) {
        throw StateError('O usuário não está mais disponível.');
      }
      final oldRole = target['role'] as String? ?? 'citizen';
      if (oldRole == role) return;
      if (oldRole == 'admin' && role == 'citizen') {
        final admins = await _firestore
            .collection(FirestoreCollections.users)
            .where('role', isEqualTo: 'admin')
            .get();
        validateAdminDemotion(adminCount: admins.docs.length);
      }
      transaction.update(userRef, {
        'role': role,
        'lastAdminAuditId': auditRef.id,
      });
      transaction.set(auditRef, _auditEntry(
        admin: admin,
        action: 'usuario_papel_alterado',
        targetType: 'user',
        targetId: userId,
        before: {'role': oldRole},
        after: {'role': role},
      ));
    });
  }

  static void validateAdminDemotion({required int adminCount}) {
    if (adminCount <= 1) {
      throw StateError('O último administrador não pode ser rebaixado.');
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchOccurrences() => _firestore
      .collection(FirestoreCollections.occurrences)
      .orderBy('criadoEm', descending: true)
      .snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchUsers() => _firestore
      .collection(FirestoreCollections.users)
      .orderBy('nome')
      .snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchAuditoria() => _firestore
      .collection(FirestoreCollections.auditoria)
      .orderBy('criadoEm', descending: true)
      .snapshots();

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> occurrencesForUser(
    String userId,
  ) async {
    final result = await _firestore
        .collection(FirestoreCollections.occurrences)
        .where('userId', isEqualTo: userId)
        .orderBy('criadoEm', descending: true)
        .get();
    return result.docs;
  }

  static void validateStatusChange({
    required String status,
    String? justification,
  }) {
    if (!statuses.contains(status)) {
      throw ArgumentError.value(
        status,
        'status',
        'Status de ocorrência inválido.',
      );
    }
    if ((status == 'rejeitada' || status == 'duplicada') &&
        (justification == null || justification.trim().isEmpty)) {
      throw ArgumentError('Informe uma justificativa para este status.');
    }
  }

  Future<void> updateOccurrenceStatus({
    required String occurrenceId,
    required String status,
    String? justification,
  }) async {
    validateStatusChange(status: status, justification: justification);
    final admin = await _requireAdmin();
    final occurrenceRef = _occurrenceRef(occurrenceId);
    final auditRef = _firestore
        .collection(FirestoreCollections.auditoria)
        .doc();
    final notificationRef = _firestore
        .collection(FirestoreCollections.notifications)
        .doc();
    final notifier = NotificationService(firestore: _firestore);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(occurrenceRef);
      final current = snapshot.data();
      if (!snapshot.exists || current == null) {
        throw StateError('A ocorrência não está mais disponível.');
      }
      final oldStatus = current['status'];
      if (oldStatus == status) {
        throw StateError('A ocorrência já está neste status.');
      }

      final history = List<Map<String, dynamic>>.from(
        (current['statusHistorico'] as List<dynamic>? ?? const [])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item)),
      );
      history.add({
        'statusAnterior': oldStatus ?? 'registrada',
        'statusNovo': status,
        'justificativa': justification?.trim() ?? '',
        'adminUid': admin.uid,
        'data': Timestamp.now(),
      });

      final before = _occurrenceSummary(current);
      final after = {...before, 'status': status};
      transaction.update(occurrenceRef, {
        'status': status,
        'statusHistorico': history,
        'atualizadoEm': FieldValue.serverTimestamp(),
        'lastAdminAuditId': auditRef.id,
        'lastNotificationId': notificationRef.id,
      });
      transaction.set(
        auditRef,
        _auditEntry(
          admin: admin,
          action: 'status_alterado',
          targetType: 'occurrence',
          targetId: occurrenceId,
          before: before,
          after: after,
          justification: justification,
        ),
      );
      notifier.createStatusChangedInTransaction(
        transaction: transaction,
        reference: notificationRef,
        userId: _requiredString(current['userId'], 'autor'),
        occurrenceId: occurrenceId,
        statusLabel: rotuloStatus(status),
      );
    });
  }

  Future<void> editOccurrence({
    required String occurrenceId,
    required String descricao,
    required String categoryId,
    required String bairro,
    required String impacto,
  }) async {
    final cleanDescription = descricao.trim();
    final cleanCategory = categoryId.trim();
    final cleanNeighborhood = bairro.trim();
    if (cleanDescription.length < 10 || cleanDescription.length > 2000) {
      throw ArgumentError('A descrição deve ter entre 10 e 2000 caracteres.');
    }
    if (cleanCategory.isEmpty) {
      throw ArgumentError('Selecione uma categoria.');
    }
    if (cleanNeighborhood.length < 2 || cleanNeighborhood.length > 120) {
      throw ArgumentError('Informe um bairro com até 120 caracteres.');
    }
    if (!const {'baixo', 'medio', 'alto'}.contains(impacto)) {
      throw ArgumentError('Selecione o impacto percebido.');
    }
    final admin = await _requireAdmin();
    await _updateOccurrence(
      occurrenceId: occurrenceId,
      admin: admin,
      action: 'ocorrencia_editada',
      changes: {
        'descricao': cleanDescription,
        'categoryId': cleanCategory,
        'bairro': cleanNeighborhood,
        'impacto': impacto,
      },
    );
  }

  Future<void> setOccurrenceVisibility({
    required String occurrenceId,
    required bool visible,
  }) async {
    final admin = await _requireAdmin();
    await _updateOccurrence(
      occurrenceId: occurrenceId,
      admin: admin,
      action: visible ? 'ocorrencia_exibida' : 'ocorrencia_ocultada',
      changes: {
        'visivel': visible,
        if (visible) 'moderationStatus': 'normal',
        if (!visible) 'moderationStatus': 'ocultada',
        if (visible) 'excluidoEm': FieldValue.delete(),
        if (visible) 'excluidoPor': FieldValue.delete(),
      },
    );
  }

  Future<void> softDeleteOccurrence(String occurrenceId) async {
    final admin = await _requireAdmin();
    await _updateOccurrence(
      occurrenceId: occurrenceId,
      admin: admin,
      action: 'ocorrencia_excluida_logicamente',
      changes: {
        'visivel': false,
        'excluidoEm': FieldValue.serverTimestamp(),
        'excluidoPor': admin.uid,
        'moderationStatus': 'ocultada',
      },
    );
  }

  Future<void> permanentlyDeleteOccurrence(String occurrenceId) async {
    final admin = await _requireAdmin();
    final occurrenceRef = _occurrenceRef(occurrenceId);
    final auditRef = _firestore
        .collection(FirestoreCollections.auditoria)
        .doc('delete_occurrence_${occurrenceId}_${admin.uid}');
    String? photoUrl;

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(occurrenceRef);
      final current = snapshot.data();
      if (!snapshot.exists || current == null) {
        throw StateError('A ocorrência não está mais disponível.');
      }
      photoUrl = current['photoUrl'] as String?;
      transaction.set(
        auditRef,
        _auditEntry(
          admin: admin,
          action: 'ocorrencia_apagada_definitivamente',
          targetType: 'occurrence',
          targetId: occurrenceId,
          before: _occurrenceSummary(current),
          after: const {'apagada': true},
        ),
      );
      transaction.delete(occurrenceRef);
    });

    await _deleteFirebaseStorageObject(photoUrl);
  }

  Future<void> setUserBlocked({
    required String userId,
    required bool blocked,
  }) async {
    final admin = await _requireAdmin();
    _preventSelfAction(admin, userId);
    final userRef = _userRef(userId);
    final auditRef = _firestore
        .collection(FirestoreCollections.auditoria)
        .doc();
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(userRef);
      final current = snapshot.data();
      if (!snapshot.exists || current == null) {
        throw StateError('O usuário não está mais disponível.');
      }
      final before = _userSummary(current);
      final after = {...before, 'bloqueado': blocked};
      transaction.update(userRef, {
        'bloqueado': blocked,
        'lastAdminAuditId': auditRef.id,
      });
      transaction.set(
        auditRef,
        _auditEntry(
          admin: admin,
          action: blocked ? 'usuario_bloqueado' : 'usuario_desbloqueado',
          targetType: 'user',
          targetId: userId,
          before: before,
          after: after,
        ),
      );
    });
  }

  Future<void> renameUser({
    required String userId,
    required String name,
  }) async {
    final cleanName = name.trim();
    if (cleanName.length < 3 || cleanName.length > 120) {
      throw ArgumentError('O nome deve ter entre 3 e 120 caracteres.');
    }
    final admin = await _requireAdmin();
    final userRef = _userRef(userId);
    final auditRef = _firestore
        .collection(FirestoreCollections.auditoria)
        .doc();
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(userRef);
      final current = snapshot.data();
      if (!snapshot.exists || current == null) {
        throw StateError('O usuário não está mais disponível.');
      }
      final before = _userSummary(current);
      final after = {...before, 'nome': cleanName};
      transaction.update(userRef, {
        'nome': cleanName,
        'lastAdminAuditId': auditRef.id,
      });
      transaction.set(
        auditRef,
        _auditEntry(
          admin: admin,
          action: 'usuario_nome_editado',
          targetType: 'user',
          targetId: userId,
          before: before,
          after: after,
        ),
      );
    });
  }

  Future<void> deleteUserFirestoreData(String userId) async {
    final admin = await _requireAdmin();
    _preventSelfAction(admin, userId);
    final userRef = _userRef(userId);
    final userSnapshot = await userRef.get();
    final userData = userSnapshot.data();
    if (!userSnapshot.exists || userData == null) {
      throw StateError('O usuário não está mais disponível.');
    }

    final ownedOccurrences = await _firestore
        .collection(FirestoreCollections.occurrences)
        .where('userId', isEqualTo: userId)
        .get();
    final ownedSupports = await _firestore
        .collection(FirestoreCollections.supports)
        .where('userId', isEqualTo: userId)
        .get();
    final ownedOccurrenceIds = ownedOccurrences.docs
        .map((document) => document.id)
        .toSet();
    final supportDocs = <QueryDocumentSnapshot<Map<String, dynamic>>>[
      ...ownedSupports.docs,
    ];
    for (var start = 0; start < ownedOccurrenceIds.length; start += 30) {
      final ids = ownedOccurrenceIds.skip(start).take(30).toList();
      final related = await _firestore
          .collection(FirestoreCollections.supports)
          .where('occurrenceId', whereIn: ids)
          .get();
      for (final document in related.docs) {
        if (!supportDocs.any((support) => support.id == document.id)) {
          supportDocs.add(document);
        }
      }
    }

    final supportedOtherOccurrences = <String, int>{};
    for (final support in ownedSupports.docs) {
      final occurrenceId = support.data()['occurrenceId'];
      if (occurrenceId is String &&
          !ownedOccurrenceIds.contains(occurrenceId)) {
        supportedOtherOccurrences.update(
          occurrenceId,
          (existingCount) => existingCount + 1,
          ifAbsent: () => 1,
        );
      }
    }
    final otherOccurrenceSnapshots =
        <String, DocumentSnapshot<Map<String, dynamic>>>{};
    for (final occurrenceId in supportedOtherOccurrences.keys) {
      otherOccurrenceSnapshots[occurrenceId] = await _occurrenceRef(
        occurrenceId,
      ).get();
    }

    final writeCount =
        1 +
        1 +
        ownedOccurrences.docs.length +
        supportDocs.length +
        otherOccurrenceSnapshots.values
            .where((snapshot) => snapshot.exists)
            .length;
    if (writeCount > 500) {
      throw StateError(
        'A exclusão excede o limite seguro de gravações do Firestore. '
        'Solicite a limpeza por uma função administrativa.',
      );
    }

    final auditId = 'delete_user_${userId}_${admin.uid}';
    final batch = _firestore.batch();
    batch.set(
      _firestore.collection(FirestoreCollections.auditoria).doc(auditId),
      _auditEntry(
        admin: admin,
        action: 'usuario_dados_apagados',
        targetType: 'user',
        targetId: userId,
        before: {
          ..._userSummary(userData),
          'ocorrencias': ownedOccurrences.docs.length,
          'apoios': ownedSupports.docs.length,
        },
        after: const {'apagado': true},
      ),
    );
    batch.delete(userRef);
    for (final occurrence in ownedOccurrences.docs) {
      batch.delete(occurrence.reference);
    }
    for (final support in supportDocs) {
      batch.delete(support.reference);
    }
    for (final entry in supportedOtherOccurrences.entries) {
      final snapshot = otherOccurrenceSnapshots[entry.key];
      if (snapshot != null && snapshot.exists) {
        batch.update(snapshot.reference, {
          'apoiosCount': FieldValue.increment(-entry.value),
        });
      }
    }
    await batch.commit();

    for (final occurrence in ownedOccurrences.docs) {
      await _deleteFirebaseStorageObject(
        occurrence.data()['photoUrl'] as String?,
      );
    }
  }

  Future<void> _updateOccurrence({
    required String occurrenceId,
    required User admin,
    required String action,
    required Map<String, Object> changes,
  }) async {
    final occurrenceRef = _occurrenceRef(occurrenceId);
    final auditRef = _firestore
        .collection(FirestoreCollections.auditoria)
        .doc();
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(occurrenceRef);
      final current = snapshot.data();
      if (!snapshot.exists || current == null) {
        throw StateError('A ocorrência não está mais disponível.');
      }
      final before = _occurrenceSummary(current);
      final after = {...before, ..._summaryChanges(changes)};
      transaction.update(occurrenceRef, {
        ...changes,
        'atualizadoEm': FieldValue.serverTimestamp(),
        'lastAdminAuditId': auditRef.id,
      });
      transaction.set(
        auditRef,
        _auditEntry(
          admin: admin,
          action: action,
          targetType: 'occurrence',
          targetId: occurrenceId,
          before: before,
          after: after,
        ),
      );
    });
  }

  Future<User> _requireAdmin() async {
    final user = _firebaseAuth.currentUser;
    if (user == null || !await isAdmin(user)) {
      throw StateError('Esta ação exige uma conta administradora.');
    }
    return user;
  }

  void _preventSelfAction(User admin, String userId) {
    if (admin.uid == userId) {
      throw StateError('Não é permitido bloquear ou apagar a própria conta.');
    }
  }

  DocumentReference<Map<String, dynamic>> _occurrenceRef(String id) =>
      _firestore.collection(FirestoreCollections.occurrences).doc(id);

  DocumentReference<Map<String, dynamic>> _userRef(String id) =>
      _firestore.collection(FirestoreCollections.users).doc(id);

  Map<String, Object?> _auditEntry({
    required User admin,
    required String action,
    required String targetType,
    required String targetId,
    required Map<String, Object?> before,
    required Map<String, Object?> after,
    String? justification,
  }) => {
    'acao': action,
    'alvoTipo': targetType,
    'alvoId': targetId,
    'adminUid': admin.uid,
    'adminEmail': admin.email ?? '',
    'antes': before,
    'depois': after,
    'criadoEm': FieldValue.serverTimestamp(),
    if (justification?.trim().isNotEmpty ?? false)
      'justificativa': justification!.trim(),
  };

  Map<String, Object?> _occurrenceSummary(Map<String, dynamic> data) => {
    'status': data['status'] ?? 'registrada',
    'visivel': data['visivel'] ?? true,
    'moderationStatus': data['moderationStatus'] ?? 'normal',
    'descricao': data['descricao'] ?? '',
    'categoryId': data['categoryId'] ?? '',
    'bairro': data['bairro'] ?? '',
    'impacto': data['impacto'] ?? '',
  };

  Map<String, Object?> _userSummary(Map<String, dynamic> data) => {
    'nome': data['nome'] ?? '',
    'email': data['email'] ?? '',
    'role': data['role'] ?? 'citizen',
    'bloqueado': data['bloqueado'] ?? false,
  };

  Map<String, Object?> _summaryChanges(Map<String, Object> changes) => {
    for (final key in changes.keys)
      if (changes[key] is! FieldValue) key: changes[key],
    if (changes.containsKey('excluidoEm') &&
        changes['excluidoEm'] is! FieldValue)
      'excluido': true,
  };

  String _requiredString(Object? value, String label) {
    if (value is! String || value.isEmpty) {
      throw StateError('A ocorrência não possui $label válido.');
    }
    return value;
  }

  Future<void> _deleteFirebaseStorageObject(String? url) async {
    if (url == null ||
        !(url.startsWith('gs://') ||
            url.startsWith('https://firebasestorage.googleapis.com/'))) {
      return;
    }
    try {
      await (_storage ?? FirebaseStorage.instance).refFromURL(url).delete();
    } catch (error) {
      throw StateError(
        'Os dados foram apagados, mas não foi possível remover a imagem do '
        'Firebase Storage: $error',
      );
    }
  }
}
