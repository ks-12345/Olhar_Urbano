import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/services/public_indicators_service.dart';

void main() {
  test('agrega mais de 500 relatos visíveis com páginas e exclui ocultos', () async {
    final firestore = FakeFirebaseFirestore();
    final now = DateTime(2026, 12, 1, 12);
    final recent = Timestamp.fromDate(now.subtract(const Duration(days: 3)));
    var batch = firestore.batch();

    for (var index = 0; index < 501; index++) {
      batch.set(
        firestore.collection('occurrences').doc('recent-$index'),
        _occurrence(
          createdAt: recent,
          categoryId: 'infraestrutura',
          bairro: index.isEven ? 'Centro' : 'Jardim',
        ),
      );
      if (index % 200 == 199) {
        await batch.commit();
        batch = firestore.batch();
      }
    }
    await batch.commit();

    await firestore.collection('occurrences').doc('older-10-days').set(
      _occurrence(
        createdAt: Timestamp.fromDate(now.subtract(const Duration(days: 10))),
        categoryId: 'acessibilidade',
        bairro: 'Centro',
      ),
    );
    await firestore.collection('occurrences').doc('older-40-days').set(
      _occurrence(
        createdAt: Timestamp.fromDate(now.subtract(const Duration(days: 40))),
        categoryId: 'seguranca_risco',
        bairro: 'Vila Nova',
      ),
    );
    await firestore.collection('occurrences').doc('hidden').set(
      _occurrence(createdAt: Timestamp.fromDate(now), visivel: false),
    );

    final data = await PublicIndicatorsService(
      firestore: firestore,
      clock: () => now,
      pageSize: 200,
    ).load();

    expect(data.records, hasLength(503));
    expect(data.periodTotals[IndicatorPeriod.last7Days], 501);
    expect(data.periodTotals[IndicatorPeriod.last30Days], 502);
    expect(data.periodTotals[IndicatorPeriod.all], 503);
    expect(data.records.any((record) => record.bairro == 'Vila Nova'), isTrue);
    expect(
      data.records.any((record) => record.createdAt.isAtSameMomentAs(now)),
      isFalse,
    );
  });
}

Map<String, Object> _occurrence({
  required Timestamp createdAt,
  String categoryId = 'infraestrutura',
  String bairro = 'Centro',
  bool visivel = true,
}) {
  return {
    'userId': 'private-author-id',
    'categoryId': categoryId,
    'descricao': 'Descrição válida de teste para indicador público.',
    'lat': -22.5643,
    'lng': -47.4017,
    'bairro': bairro,
    'status': 'registrada',
    'visivel': visivel,
    'impacto': 'medio',
    'apoiosCount': 0,
    'criadoEm': createdAt,
    'atualizadoEm': createdAt,
  };
}
