import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/admin/admin_panel_page.dart';
import 'package:olhar_urbano/services/admin_service.dart';

void main() {
  testWidgets('seletor confirma promoção e registra a auditoria', (tester) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('admin-1').set({
      'nome': 'Admin', 'email': 'admin@example.test', 'role': 'admin',
      'criadoEm': DateTime(2026),
    });
    await firestore.collection('users').doc('citizen-1').set({
      'nome': 'Pessoa', 'email': 'pessoa@example.test', 'role': 'citizen',
      'criadoEm': DateTime(2026),
    });
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'admin-1', email: 'admin@example.test'),
    );
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: AdminUsersPage(
        service: AdminService(firebaseAuth: auth, firestore: firestore),
        admin: auth.currentUser!,
      )),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pessoa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alterar papel'));
    await tester.pumpAndSettle();
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Administrador').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Um administrador pode ver e alterar'), findsOneWidget);
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect((await firestore.collection('users').doc('citizen-1').get()).data()?['role'], 'admin');
    expect(find.text('Papel atualizado para Administrador.'), findsOneWidget);
    expect((await firestore.collection('auditoria').get()).docs.single.data()['acao'], 'usuario_papel_alterado');
  });

  testWidgets('ação de papel fica desabilitada para o admin logado', (tester) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('admin-1').set({
      'nome': 'Admin', 'email': 'admin@example.test', 'role': 'admin',
      'criadoEm': DateTime(2026),
    });
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'admin-1', email: 'admin@example.test'),
    );
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: AdminUsersPage(
        service: AdminService(firebaseAuth: auth, firestore: firestore),
        admin: auth.currentUser!,
      )),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    final action = tester.widget<TextButton>(find.widgetWithText(TextButton, 'Alterar papel'));
    expect(action.onPressed, isNull);
    expect(find.text('Você não pode alterar o próprio papel.'), findsOneWidget);
  });
}
