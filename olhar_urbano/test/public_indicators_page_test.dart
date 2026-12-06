import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/screens/indicators/indicators_page.dart';
import 'package:olhar_urbano/services/public_indicators_service.dart';

void main() {
  testWidgets('exibe indicadores sem revelar a identidade do autor', (
    WidgetTester tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    final now = DateTime(2026, 12, 1, 12);
    await firestore.collection('occurrences').doc('visible').set({
      'userId': 'private-author-id',
      'categoryId': 'infraestrutura',
      'descricao': 'Descrição pública de exemplo para uma ocorrência.',
      'lat': -22.5643,
      'lng': -47.4017,
      'bairro': 'Centro',
      'status': 'registrada',
      'visivel': true,
      'impacto': 'medio',
      'apoiosCount': 0,
      'criadoEm': Timestamp.fromDate(now.subtract(const Duration(days: 2))),
      'atualizadoEm': Timestamp.fromDate(now),
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PublicIndicatorsPage(
            service: PublicIndicatorsService(
              firestore: firestore,
              clock: () => now,
              pageSize: 2,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Indicadores públicos'), findsOneWidget);
    expect(find.text('Infraestrutura'), findsOneWidget);
    final listScrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Centro'),
      240,
      scrollable: listScrollable,
    );
    expect(find.text('Centro'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Aguardando análise'),
      240,
      scrollable: listScrollable,
    );
    expect(find.text('Aguardando análise'), findsOneWidget);
    expect(find.text('private-author-id'), findsNothing);
  });

  testWidgets('apresenta estado vazio quando não há relatos visíveis', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PublicIndicatorsPage(
            service: PublicIndicatorsService(
              firestore: FakeFirebaseFirestore(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Nenhuma ocorrência encontrada neste período'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('todo o período inclui ocorrências antigas', (
    WidgetTester tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    final now = DateTime(2026, 12, 1, 12);
    await firestore.collection('occurrences').doc('old-visible').set({
      'categoryId': 'infraestrutura',
      'status': 'registrada',
      'bairro': 'Centro',
      'visivel': true,
      'criadoEm': Timestamp.fromDate(now.subtract(const Duration(days: 90))),
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PublicIndicatorsPage(
            service: PublicIndicatorsService(
              firestore: firestore,
              clock: () => now,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Nenhuma ocorrência encontrada neste período'),
      findsOneWidget,
    );
    await tester.tap(find.byType(DropdownButtonFormField<IndicatorPeriod>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Todo o período'));
    await tester.pumpAndSettle();

    expect(find.text('Infraestrutura'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('apresenta erro e ação para tentar novamente', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PublicIndicatorsPage(service: _FailingIndicatorsService()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Não foi possível carregar os indicadores'),
      findsOneWidget,
    );
    expect(find.text('Tentar novamente'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FailingIndicatorsService extends PublicIndicatorsService {
  _FailingIndicatorsService() : super(firestore: FakeFirebaseFirestore());

  @override
  Future<PublicIndicatorsData> load() {
    return Future.error(StateError('Falha simulada de conexão.'));
  }
}
