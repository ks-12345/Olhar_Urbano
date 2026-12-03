import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/admin/admin_app.dart';
import 'package:olhar_urbano/main.dart';

void main() {
  testWidgets('navegacao do app preserva rotulos e alvos com texto a 200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 900),
            textScaler: TextScaler.linear(2),
          ),
          child: MainNavigation(
            firebaseAuth: MockFirebaseAuth(),
            firestore: FakeFirebaseFirestore(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final navigation = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(navigation.destinations, hasLength(5));

   expect(find.text('Início'), findsOneWidget);
   expect(find.text('Mapa'), findsOneWidget);
   expect(find.text('Relatar'), findsOneWidget);
   expect(find.text('Avisos'), findsOneWidget);
   expect(find.text('Configurações'), findsOneWidget);
    expect(navigation.height, greaterThanOrEqualTo(108));
    final avisosButton = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byTooltip('Avisos'),
    );
    expect(tester.getSize(avisosButton).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(avisosButton).height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tab e Enter ativam controle focado no painel', (tester) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('manager-keyboard').set({
      'nome': 'Gestor',
      'email': 'gestor@example.test',
      'role': 'manager',
      'criadoEm': DateTime(2026),
    });
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'manager-keyboard'),
    );
    await tester.pumpWidget(AdminApp(firebaseAuth: auth, firestore: firestore));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(auth.currentUser, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('painel suporta foco de teclado e Escape fecha o dialogo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('manager-a11y').set({
      'nome': 'Gestor',
      'email': 'gestor@example.test',
      'role': 'manager',
      'criadoEm': DateTime(2026),
    });
    await tester.pumpWidget(
      AdminApp(
        firebaseAuth: MockFirebaseAuth(
          signedIn: true,
          mockUser: MockUser(uid: 'manager-a11y'),
        ),
        firestore: firestore,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FocusTraversalGroup), findsWidgets);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, isNotNull);

    await tester.tap(find.text('Obras e interdições'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cadastrar obra'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
