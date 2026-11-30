import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/occurrence_model.dart';
import '../models/report_model.dart';
import '../models/road_block_model.dart';
import '../models/work_model.dart';
import '../utils/firestore_collections.dart';

class PanelPage<T> {
  const PanelPage({
    required this.items,
    required this.lastDocument,
    required this.hasMore,
  });

  final List<T> items;
  final DocumentSnapshot<Map<String, dynamic>>? lastDocument;
  final bool hasMore;
}

class PanelCounts {
  const PanelCounts({
    required this.visibleOccurrences,
    required this.pendingReports,
    required this.works,
    required this.roadBlocks,
  });

  final int visibleOccurrences;
  final int pendingReports;
  final int works;
  final int roadBlocks;
}

class InstitutionalPanelService {
  InstitutionalPanelService({
    required this.firestore,
    this.pageSize = 25,
  }) {
    if (pageSize < 1) {
      throw ArgumentError.value(pageSize, 'pageSize', 'Deve ser maior que zero.');
    }
  }

  final FirebaseFirestore firestore;
  final int pageSize;

  Future<PanelCounts> loadCounts() async {
    final counts = await Future.wait([
      firestore
          .collection(FirestoreCollections.occurrences)
          .where('visivel', isEqualTo: true)
          .count()
          .get(),
      firestore
          .collection(FirestoreCollections.reports)
          .where('status', isEqualTo: 'pendente')
          .count()
          .get(),
      firestore.collection(FirestoreCollections.works).count().get(),
      firestore.collection(FirestoreCollections.roadBlocks).count().get(),
    ]);
    return PanelCounts(
      visibleOccurrences: counts[0].count ?? 0,
      pendingReports: counts[1].count ?? 0,
      works: counts[2].count ?? 0,
      roadBlocks: counts[3].count ?? 0,
    );
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchCategories() => firestore
      .collection(FirestoreCollections.categories)
      .orderBy('nome')
      .snapshots();

  Future<PanelPage<Occurrence>> loadOccurrences({
    String? categoryId,
    String? status,
    DocumentSnapshot<Map<String, dynamic>>? after,
  }) async {
    Query<Map<String, dynamic>> query = firestore
        .collection(FirestoreCollections.occurrences)
        .orderBy('criadoEm', descending: true);
    if (categoryId != null && categoryId.isNotEmpty) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }
    if (status != null && status.isNotEmpty) {
      query = query.where('status', isEqualTo: status);
    }
    return _loadPage(
      query,
      after,
      (document) => Occurrence.fromDoc(document),
    );
  }

  Future<PanelPage<OccurrenceReport>> loadPendingReports({
    DocumentSnapshot<Map<String, dynamic>>? after,
  }) async {
    final query = firestore
        .collection(FirestoreCollections.reports)
        .where('status', isEqualTo: 'pendente')
        .orderBy('criadoEm', descending: true);
    return _loadPage(
      query,
      after,
      (document) => OccurrenceReport.fromDoc(document),
    );
  }

  Future<PanelPage<Work>> loadWorks({
    DocumentSnapshot<Map<String, dynamic>>? after,
  }) {
    final query = firestore
        .collection(FirestoreCollections.works)
        .orderBy('criadoEm', descending: true);
    return _loadPage(query, after, (document) => Work.fromDoc(document));
  }

  Future<PanelPage<RoadBlock>> loadRoadBlocks({
    DocumentSnapshot<Map<String, dynamic>>? after,
  }) {
    final query = firestore
        .collection(FirestoreCollections.roadBlocks)
        .orderBy('criadoEm', descending: true);
    return _loadPage(query, after, (document) => RoadBlock.fromDoc(document));
  }

  Future<void> saveWork({
    String? id,
    required String actorId,
    required String titulo,
    required String descricao,
    required String endereco,
    required String status,
    required double lat,
    required double lng,
    DateTime? inicio,
    DateTime? fim,
  }) async {
    if (actorId.trim().isEmpty) {
      throw ArgumentError('O gestor autenticado é obrigatório.');
    }
    _validateCoordinate(lat, -90, 90, 'latitude');
    _validateCoordinate(lng, -180, 180, 'longitude');
    final reference = id == null
        ? firestore.collection(FirestoreCollections.works).doc()
        : firestore.collection(FirestoreCollections.works).doc(id);
    final data = <String, Object?>{
      'titulo': _requiredText(titulo, 'título', 160),
      'descricao': _requiredText(descricao, 'descrição', 2000),
      'endereco': endereco.trim(),
      'lat': lat,
      'lng': lng,
      'periodo': _period(inicio, fim),
      'status': _requiredText(status, 'status', 80),
    };
    if (id == null) {
      await reference.set({
        ...data,
        'criadoPor': actorId,
        'criadoEm': FieldValue.serverTimestamp(),
      });
    } else {
      await reference.update(data);
    }
  }

  Future<void> saveRoadBlock({
    String? id,
    required String actorId,
    required String titulo,
    required String descricao,
    required String status,
    double? lat,
    double? lng,
    DateTime? inicio,
    DateTime? fim,
  }) async {
    if (actorId.trim().isEmpty) {
      throw ArgumentError('O gestor autenticado é obrigatório.');
    }
    if (descricao.trim().length > 2000) {
      throw ArgumentError('A descrição deve ter no máximo 2000 caracteres.');
    }
    if ((lat == null) != (lng == null)) {
      throw ArgumentError('Informe latitude e longitude juntas.');
    }
    if (lat != null) _validateCoordinate(lat, -90, 90, 'latitude');
    if (lng != null) _validateCoordinate(lng, -180, 180, 'longitude');
    final reference = id == null
        ? firestore.collection(FirestoreCollections.roadBlocks).doc()
        : firestore.collection(FirestoreCollections.roadBlocks).doc(id);
    final data = <String, Object?>{
      'titulo': _requiredText(titulo, 'título', 160),
      'descricao': descricao.trim(),
      'status': _requiredText(status, 'status', 80),
      'periodo': _period(inicio, fim),
      if (lat != null && lng != null) 'lat': lat,
      if (lat != null && lng != null) 'lng': lng,
      if (lat == null && lng == null) 'lat': FieldValue.delete(),
      if (lat == null && lng == null) 'lng': FieldValue.delete(),
    };
    if (id == null) {
      data.remove('lat');
      data.remove('lng');
      if (lat != null && lng != null) {
        data['lat'] = lat;
        data['lng'] = lng;
      }
      await reference.set({
        ...data,
        'criadoPor': actorId,
        'criadoEm': FieldValue.serverTimestamp(),
      });
    } else {
      await reference.update(data);
    }
  }

  void _validateCoordinate(
    double value,
    double minimum,
    double maximum,
    String label,
  ) {
    if (!value.isFinite || value < minimum || value > maximum) {
      throw ArgumentError('$label fora do intervalo permitido.');
    }
  }

  String _requiredText(String value, String label, int maximum) {
    final clean = value.trim();
    if (clean.isEmpty || clean.length > maximum) {
      throw ArgumentError('Informe $label (máximo de $maximum caracteres).');
    }
    return clean;
  }

  Map<String, Object> _period(DateTime? inicio, DateTime? fim) => {
    if (inicio != null) 'inicio': Timestamp.fromDate(inicio),
    if (fim != null) 'fim': Timestamp.fromDate(fim),
  };

  Future<PanelPage<T>> _loadPage<T>(
    Query<Map<String, dynamic>> query,
    DocumentSnapshot<Map<String, dynamic>>? after,
    T Function(QueryDocumentSnapshot<Map<String, dynamic>>) map,
  ) async {
    var pageQuery = query;
    if (after != null) pageQuery = pageQuery.startAfterDocument(after);
    pageQuery = pageQuery.limit(pageSize + 1);
    final snapshot = await pageQuery.get();
    final hasMore = snapshot.docs.length > pageSize;
    final documents = snapshot.docs.take(pageSize).toList(growable: false);
    return PanelPage<T>(
      items: documents.map(map).toList(growable: false),
      lastDocument: documents.isEmpty ? null : documents.last,
      hasMore: hasMore,
    );
  }
}
