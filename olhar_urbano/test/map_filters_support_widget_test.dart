import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/screens/map/map_page.dart';

void main() {
  testWidgets('filtro do mapa atualiza a lista textual', (tester) async {
    final firestore = FakeFirebaseFirestore();
    for (final entry in [
      ('infra', 'infraestrutura'),
      ('access', 'acessibilidade'),
    ]) {
      await firestore.collection('occurrences').doc(entry.$1).set({
        'categoryId': entry.$2,
        'descricao': 'Relato de teste para ${entry.$2}.',
        'bairro': 'Centro',
        'status': 'registrada',
        'visivel': true,
        'lat': -22.56,
        'lng': -47.4,
      });
    }

    await tester.pumpWidget(MaterialApp(
      home: MapPage(firebaseAuth: MockFirebaseAuth(), firestore: firestore),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Lista'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byTooltip('Filtrar'));
    await tester.pumpAndSettle();

    final category = find.byType(DropdownButtonFormField<String>).first;
    await tester.ensureVisible(category);
    await tester.tap(category);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Acessibilidade').last);
    await tester.pumpAndSettle();

    expect(find.text('Ocorrências (1)'), findsOneWidget);
    expect(find.text('Ocorrências (2)'), findsNothing);
    expect(find.textContaining('Categoria: Acessibilidade'), findsOneWidget);
  });

  testWidgets('apoio no detalhe cria um único registro com Firestore fake', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('occurrences').doc('o1').set({
      'categoryId': 'infraestrutura',
      'descricao': 'Calçada danificada',
      'bairro': 'Centro',
      'status': 'registrada',
      'visivel': true,
      'lat': -22.56,
      'lng': -47.4,
      'apoiosCount': 0,
    });
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'citizen-1'),
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: MapPage(firebaseAuth: auth, firestore: firestore),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Lista'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.text('Infraestrutura'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apoiar (0)'));
    await tester.pumpAndSettle();

    expect(find.text('Seu apoio foi registrado.'), findsOneWidget);
    expect(
      (await firestore.collection('supports').doc('o1_citizen-1').get()).exists,
      isTrue,
    );
    expect(
      (await firestore.collection('occurrences').doc('o1').get())
          .data()?['apoiosCount'],
      1,
    );
  });

  testWidgets('detalhe da ocorrência exibe o impacto em português', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('occurrences').doc('o-impact').set({
      'categoryId': 'infraestrutura',
      'descricao': 'Calçada danificada bloqueia a passagem.',
      'bairro': 'Centro',
      'status': 'registrada',
      'visivel': true,
      'lat': -22.56,
      'lng': -47.4,
      'impacto': 'medio',
    });

    await tester.pumpWidget(MaterialApp(
      home: MapPage(firebaseAuth: MockFirebaseAuth(), firestore: firestore),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Lista'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.text('Infraestrutura'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Impacto percebido: Médio'), findsOneWidget);
  });
}
