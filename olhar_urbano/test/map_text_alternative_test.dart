import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/screens/map/map_page.dart';

void main() {
  testWidgets('alternativa textual mostra ocorrências, obras e interdições', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('occurrences').doc('o1').set({
      'categoryId': 'infraestrutura',
      'descricao': 'Calçada danificada',
      'bairro': 'Centro',
      'status': 'em_andamento',
      'visivel': true,
      'lat': -22.56,
      'lng': -47.4,
    });
    await firestore.collection('works').doc('w1').set({
      'titulo': 'Reforma da praça',
      'endereco': 'Praça Central',
      'status': 'em_andamento',
      'lat': -22.56,
      'lng': -47.4,
    });
    await firestore.collection('road_blocks').doc('r1').set({
      'titulo': 'Rua interditada',
      'descricao': 'Obras na via',
      'status': 'ativa',
      'lat': -22.56,
      'lng': -47.4,
    });

    await tester.pumpWidget(MaterialApp(
      home: MapPage(firebaseAuth: MockFirebaseAuth(), firestore: firestore),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Lista'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Infraestrutura'), findsOneWidget);
    expect(find.text('Reforma da praça'), findsOneWidget);
    expect(find.text('Rua interditada'), findsOneWidget);
    expect(find.textContaining('Status: Em andamento'), findsWidgets);
  });
}
