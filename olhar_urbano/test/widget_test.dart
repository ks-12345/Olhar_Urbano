// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:olhar_urbano/main.dart';
import 'package:olhar_urbano/screens/auth/auth_screen.dart';
import 'package:olhar_urbano/services/auth_service.dart';
import 'package:olhar_urbano/services/cloudinary_service.dart';
import 'package:olhar_urbano/services/occurrence_service.dart';

void main() {
  testWidgets('App starts smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      OlharUrbanoApp(
        firebaseAuth: MockFirebaseAuth(),
        firestore: FakeFirebaseFirestore(),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('splash apresenta identidade visual e a navegação tem cinco abas', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      OlharUrbanoApp(
        firebaseAuth: MockFirebaseAuth(),
        firestore: FakeFirebaseFirestore(),
      ),
    );
    expect(find.text('Olhar Urbano'), findsOneWidget);
    expect(find.text('A cidade pelos olhos de quem vive nela'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    final nav = tester.widget<NavigationBar>(
  find.byType(NavigationBar),
);

expect(nav.destinations, hasLength(5));

expect(find.text('Início'), findsOneWidget);
expect(find.text('Mapa'), findsOneWidget);
expect(find.text('Relatar'), findsOneWidget);
expect(find.text('Avisos'), findsOneWidget);
expect(find.text('Configurações'), findsOneWidget);
  });

  testWidgets('cadastro oferece acesso ao aviso de privacidade', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AuthScreen(
          authService: AuthService(
            firebaseAuth: MockFirebaseAuth(),
            firestore: FakeFirebaseFirestore(),
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Cadastre-se'));
    await tester.tap(find.text('Cadastre-se'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Uso e privacidade').first);
    await tester.tap(find.text('Uso e privacidade'));
    await tester.pumpAndSettle();

    expect(find.text('Uso e privacidade'), findsWidgets);
    expect(find.textContaining('Relatos visíveis'), findsOneWidget);
  });

  testWidgets('formulário registra ocorrência com Firestore fake', (
    WidgetTester tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    var reverseGeocodeCalled = false;
    final firebaseAuth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'citizen-test'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReportPage(
            firebaseAuth: firebaseAuth,
            firestore: firestore,
            occurrenceService: OccurrenceService(firestore: firestore),
            addressGeocoder: (_) async => const GeoPoint(-22.5643, -47.4017),
            neighborhoodGeocoder: (lat, lng) async {
              reverseGeocodeCalled = true;
              expect(lat, -22.5643);
              expect(lng, -47.4017);
              return 'Centro';
            },
            cloudinaryService: CloudinaryService(
              cloudName: '',
              uploadPreset: '',
            ),
          ),
        ),
      ),
    );

    final dropdowns = find.byType(DropdownButtonFormField<String>);
    await tester.ensureVisible(dropdowns.at(0));
    await tester.tap(dropdowns.at(0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Infraestrutura').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Médio').last);
    await tester.tap(find.text('Médio').last);
    await tester.pumpAndSettle();

    final textFields = find.byType(TextFormField);
    await tester.ensureVisible(textFields.at(0));
    await tester.enterText(
      textFields.at(0),
      'Buraco dificulta a passagem de pedestres.',
    );
    await tester.enterText(textFields.at(1), 'Rua Central, 100');

    final submitButton = find.descendant(
      of: find.byType(ElevatedButton),
      matching: find.text('Enviar ocorrência'),
    );
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    final occurrences = await firestore.collection('occurrences').get();
    expect(occurrences.docs, hasLength(1));
    expect(reverseGeocodeCalled, isTrue);
    final occurrence = occurrences.docs.single.data();
    expect(occurrence['userId'], 'citizen-test');
    expect(occurrence['categoryId'], 'infraestrutura');
    expect(
      occurrence['descricao'],
      'Buraco dificulta a passagem de pedestres.',
    );
    expect(occurrence['lat'], -22.5643);
    expect(occurrence['lng'], -47.4017);
    expect(occurrence['bairro'], 'Centro');
    expect(occurrence['status'], 'registrada');
    expect(occurrence['visivel'], isTrue);
    expect(occurrence['impacto'], 'medio');
    expect(occurrence['apoiosCount'], 0);
    expect(occurrence, isNot(contains('photoUrl')));
    expect(find.text('Ocorrência registrada com sucesso!'), findsOneWidget);
  });

  testWidgets(
    'formulário informa quando os campos obrigatórios são inválidos',
    (WidgetTester tester) async {
      final firestore = FakeFirebaseFirestore();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReportPage(
              firebaseAuth: MockFirebaseAuth(
                signedIn: true,
                mockUser: MockUser(uid: 'citizen-test'),
              ),
              firestore: firestore,
              occurrenceService: OccurrenceService(firestore: firestore),
              cloudinaryService: CloudinaryService(
                cloudName: '',
                uploadPreset: '',
              ),
            ),
          ),
        ),
      );

      final dropdowns = find.byType(DropdownButtonFormField<String>);
      await tester.ensureVisible(dropdowns.at(0));
      await tester.tap(dropdowns.at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Infraestrutura').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Médio').last);
      await tester.tap(find.text('Médio').last);
      await tester.pumpAndSettle();

      final submitButton = find.descendant(
        of: find.byType(ElevatedButton),
        matching: find.text('Enviar ocorrência'),
      );
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pump();

      expect(
        find.text('Revise os campos destacados antes de registrar.'),
        findsOneWidget,
      );
      expect((await firestore.collection('occurrences').get()).docs, isEmpty);
    },
  );
}
