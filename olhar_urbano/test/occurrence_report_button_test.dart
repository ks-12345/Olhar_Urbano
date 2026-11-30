import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/widgets/occurrence_report_button.dart';

void main() {
  testWidgets('formulário envia motivo de denúncia para o Firestore fake', (
    WidgetTester tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OccurrenceReportButton(
            occurrenceId: 'occurrence-1',
            firebaseAuth: MockFirebaseAuth(
              signedIn: true,
              mockUser: MockUser(uid: 'citizen-1'),
            ),
            firestore: firestore,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Denunciar'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      'O relato está duplicado no mesmo endereço.',
    );
    await tester.tap(find.text('Enviar denúncia'));
    await tester.pumpAndSettle();

    final report = await firestore
        .collection('reports')
        .doc('occurrence-1_citizen-1')
        .get();
    expect(report.data()?['motivo'], 'O relato está duplicado no mesmo endereço.');
    expect(find.text('Denúncia enviada para análise.'), findsOneWidget);
  });
}
