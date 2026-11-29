// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:olhar_urbano/main.dart';
import 'package:olhar_urbano/screens/auth/auth_screen.dart';
import 'package:olhar_urbano/services/auth_service.dart';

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
}
