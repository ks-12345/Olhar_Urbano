import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/models/occurrence_model.dart';
import 'package:olhar_urbano/utils/occurrence_filters.dart';

Occurrence _occurrence({
  String categoryId = 'infraestrutura',
  String status = 'registrada',
  String bairro = 'Centro',
  DateTime? criadoEm,
}) {
  return Occurrence(
    id: 'one',
    userId: 'private-user-id',
    categoryId: categoryId,
    descricao: 'Descrição válida para uma ocorrência urbana.',
    photoUrl: null,
    impacto: 'medio',
    lat: -22.5,
    lng: -47.4,
    bairro: bairro,
    status: status,
    visivel: true,
    previsaoResolucao: null,
    criadoEm: criadoEm,
    atualizadoEm: null,
    apoiosCount: 0,
  );
}

void main() {
  test('combina categoria, status, bairro e período', () {
    final now = DateTime(2026, 11, 29);
    final matches = OccurrenceFilters(
      categoryId: 'infraestrutura',
      status: 'registrada',
      bairro: 'cent',
      period: PeriodFilter.last7Days,
    ).apply(
      [
        _occurrence(criadoEm: now.subtract(const Duration(days: 6))),
        _occurrence(
          categoryId: 'acessibilidade',
          criadoEm: now.subtract(const Duration(days: 1)),
        ),
        _occurrence(criadoEm: now.subtract(const Duration(days: 8))),
        _occurrence(bairro: 'Jardim', criadoEm: now),
      ],
      now: now,
    );

    expect(matches, hasLength(1));
    expect(matches.single.bairro, 'Centro');
  });

  test('período todos inclui relatos sem data', () {
    expect(
      const OccurrenceFilters().apply([_occurrence()]),
      hasLength(1),
    );
    expect(const OccurrenceFilters().isActive, isFalse);
  });
}
