import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/firestore_collections.dart';
import '../utils/helpers.dart';

enum IndicatorPeriod { last7Days, last30Days, all }

extension IndicatorPeriodLabel on IndicatorPeriod {
  String get label => switch (this) {
    IndicatorPeriod.last7Days => 'Últimos 7 dias',
    IndicatorPeriod.last30Days => 'Últimos 30 dias',
    IndicatorPeriod.all => 'Todo o período',
  };

  DateTime? startAt(DateTime reference) => switch (this) {
    IndicatorPeriod.last7Days => reference.subtract(const Duration(days: 7)),
    IndicatorPeriod.last30Days => reference.subtract(const Duration(days: 30)),
    IndicatorPeriod.all => null,
  };
}

class PublicIndicatorRecord {
  const PublicIndicatorRecord({
    required this.categoryId,
    required this.status,
    required this.bairro,
    required this.createdAt,
  });

  final String categoryId;
  final String status;
  final String bairro;
  final DateTime createdAt;
}

class PublicIndicatorsData {
  const PublicIndicatorsData({
    required this.generatedAt,
    required this.periodTotals,
    required this.records,
  });

  final DateTime generatedAt;
  final Map<IndicatorPeriod, int> periodTotals;
  final List<PublicIndicatorRecord> records;
}

class PublicIndicatorsService {
  PublicIndicatorsService({
    required this._firestore,
    DateTime Function()? clock,
    int pageSize = 200,
  }) : _clock = clock ?? DateTime.now,
       _pageSize = pageSize {
    if (pageSize < 1) {
      throw ArgumentError.value(
        pageSize,
        'pageSize',
        'Deve ser maior que zero.',
      );
    }
  }

  final FirebaseFirestore _firestore;
  final DateTime Function() _clock;
  final int _pageSize;

  Future<PublicIndicatorsData> load() async {
    final generatedAt = _clock();
    final visibleOccurrences = _firestore
        .collection(FirestoreCollections.occurrences)
        .where('visivel', isEqualTo: true)
        .orderBy('criadoEm', descending: true);

    final totals = await Future.wait(
      IndicatorPeriod.values.map((period) async {
        Query<Map<String, dynamic>> query = visibleOccurrences;
        final startAt = period.startAt(generatedAt);
        if (startAt != null) {
          query = query.where(
            'criadoEm',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startAt),
          );
        }
        final snapshot = await query.count().get();
        return MapEntry(period, snapshot.count ?? 0);
      }),
    );

    final records = <PublicIndicatorRecord>[];
    var pageQuery = visibleOccurrences.limit(_pageSize);
    while (true) {
      final page = await pageQuery.get();
      for (final document in page.docs) {
        final data = document.data();
        final createdAt = lerData(data['criadoEm']);
        if (createdAt == null) continue;

        records.add(
          PublicIndicatorRecord(
            categoryId: data['categoryId'] as String? ?? '',
            status: data['status'] as String? ?? '',
            bairro: data['bairro'] as String? ?? '',
            createdAt: createdAt,
          ),
        );
      }

      if (page.docs.length < _pageSize) break;
      pageQuery = visibleOccurrences
          .startAfterDocument(page.docs.last)
          .limit(_pageSize);
    }

    return PublicIndicatorsData(
      generatedAt: generatedAt,
      periodTotals: Map.fromEntries(totals),
      records: List.unmodifiable(records),
    );
  }
}
