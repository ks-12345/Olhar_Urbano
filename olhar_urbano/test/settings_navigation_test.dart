import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/screens/settings/settings_page.dart';
import 'package:olhar_urbano/services/public_indicators_service.dart';

void main() {
  testWidgets('configurações abre destinos com Material e voltar', (
    WidgetTester tester,
  ) async {
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'settings-test'),
    );
    final firestore = FakeFirebaseFirestore();

    await tester.pumpWidget(
      MaterialApp(
        restorationScopeId: 'settings-test',
        home: Scaffold(
          body: SettingsPage(
            firebaseAuth: auth,
            firestore: firestore,
            onLogout: () {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('Meu perfil'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Meu perfil'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Obras e interdições'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Obras e interdições'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsWidgets);
    await tester.tap(find.text('Todas'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Indicadores'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Indicadores'), findsOneWidget);
    final periodDropdown = find.byType(
      DropdownButtonFormField<IndicatorPeriod>,
    );
    expect(periodDropdown, findsOneWidget);
    await tester.tap(periodDropdown);
    await tester.pumpAndSettle();
    expect(find.text('Todo o período'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Todo o período'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Notificações'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Notificações'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
