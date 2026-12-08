import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/screens/settings/settings_page.dart';

void main() {
  testWidgets('usuário comum não vê o item de administração', (tester) async {
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'citizen-1'),
    );
    await tester.pumpWidget(_settings(auth));
    await tester.pumpAndSettle();
    expect(find.text('Painel de administração'), findsNothing);
  });

  testWidgets('perfil admin revela e abre painel com Material', (tester) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('admin-1').set({'role': 'admin'});
    final auth = MockFirebaseAuth(
      signedIn: true, mockUser: MockUser(uid: 'admin-1'),
    );
    await tester.pumpWidget(_settings(auth, firestore: firestore));
    await tester.pumpAndSettle();
    expect(find.text('Painel de administração'), findsOneWidget);
    expect(find.text('Gerenciar ocorrências e usuários'), findsOneWidget);

    await tester.tap(find.text('Painel de administração'));
    await tester.pumpAndSettle();
    expect(find.text('Ocorrências'), findsOneWidget);
    expect(find.text('Usuários'), findsOneWidget);
    expect(find.text('Histórico'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login após abrir configurações atualiza o acesso', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('admin-1').set({'role': 'admin'});
    final auth = MockFirebaseAuth(
      mockUser: MockUser(uid: 'admin-1'),
    );
    await tester.pumpWidget(_settings(auth, firestore: firestore));
    await tester.pumpAndSettle();
    expect(find.text('Painel de administração'), findsNothing);

    await auth.signInWithCustomToken('test-token');
    await tester.pumpAndSettle();
    expect(find.text('Painel de administração'), findsOneWidget);
  });

  testWidgets('reabrir configurações consulta novamente o papel', (
    tester,
  ) async {
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'user-1'),
    );
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('user-1').set({'role': 'citizen'});
    await tester.pumpWidget(
      _settings(auth, isActive: false, firestore: firestore),
    );
    await firestore.collection('users').doc('user-1').update({'role': 'admin'});
    await tester.pumpWidget(_settings(auth, isActive: true, firestore: firestore));
    await tester.pumpAndSettle();
    expect(find.text('Painel de administração'), findsOneWidget);
  });
}

Widget _settings(
  MockFirebaseAuth auth, {
  bool isActive = true,
  FakeFirebaseFirestore? firestore,
}) => MaterialApp(
  home: Scaffold(
    body: SettingsPage(
      firebaseAuth: auth,
      firestore: firestore ?? FakeFirebaseFirestore(),
      onLogout: () {},
      isActive: isActive,
    ),
  ),
);
