import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/admin/admin_app.dart';

void main() {
  testWidgets('manager acessa o painel após validar o papel', (tester) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('manager-1').set({
      'nome': 'Gestora',
      'email': 'gestora@example.test',
      'role': 'manager',
      'criadoEm': DateTime(2026),
    });
    await tester.pumpWidget(
      AdminApp(
        firebaseAuth: MockFirebaseAuth(
          signedIn: true,
          mockUser: MockUser(uid: 'manager-1'),
        ),
        firestore: firestore,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Painel institucional'), findsOneWidget);
    expect(find.text('Acesso: manager'), findsOneWidget);
  });

  testWidgets('citizen recebe mensagem clara e não acessa o painel', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('citizen-1').set({
      'nome': 'Cidadã',
      'email': 'cidada@example.test',
      'role': 'citizen',
      'criadoEm': DateTime(2026),
    });
    await tester.pumpWidget(
      AdminApp(
        firebaseAuth: MockFirebaseAuth(
          signedIn: true,
          mockUser: MockUser(uid: 'citizen-1'),
        ),
        firestore: firestore,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Acesso restrito'), findsOneWidget);
    expect(find.text('Visão geral'), findsNothing);
  });

  testWidgets('usuário sem sessão recebe formulário de login', (tester) async {
    await tester.pumpWidget(
      AdminApp(
        firebaseAuth: MockFirebaseAuth(signedIn: false),
        firestore: FakeFirebaseFirestore(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Painel institucional'), findsOneWidget);
    expect(find.byKey(const ValueKey('admin-email')), findsOneWidget);
    expect(find.byKey(const ValueKey('admin-password')), findsOneWidget);
  });

  testWidgets('navega pelas filas institucionais com estados vazios', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('manager-2').set({
      'nome': 'Gestor',
      'email': 'gestor@example.test',
      'role': 'manager',
      'criadoEm': DateTime(2026),
    });
    await tester.pumpWidget(
      AdminApp(
        firebaseAuth: MockFirebaseAuth(
          signedIn: true,
          mockUser: MockUser(uid: 'manager-2'),
        ),
        firestore: firestore,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Ocorrências'));
    await tester.pumpAndSettle();
    expect(
      find.text('Nenhuma ocorrência encontrada com esses filtros.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Denúncias'));
    await tester.pumpAndSettle();
    expect(find.text('Não há denúncias pendentes.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Obras e interdições'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma obra cadastrada.'), findsOneWidget);
    await tester.tap(find.text('Cadastrar obra'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('work-new-Título')),
      'Reforma da praça',
    );
    await tester.enterText(
      find.byKey(const ValueKey('work-new-Descrição')),
      'Reforma da praça central.',
    );
    await tester.enterText(
      find.byKey(const ValueKey('work-new-Latitude')),
      '-22.5',
    );
    await tester.enterText(
      find.byKey(const ValueKey('work-new-Longitude')),
      '-47.4',
    );
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Reforma da praça'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Interdições'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma interdição cadastrada.'), findsOneWidget);
    await tester.tap(find.text('Cadastrar interdição'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('road-block-new-Título')),
      'Interdição da avenida',
    );
    await tester.enterText(
      find.byKey(const ValueKey('road-block-new-Status')),
      'ativa',
    );
    await tester.tap(find.text('Salvar').last);
    await tester.pumpAndSettle();
    expect(find.text('Interdição da avenida'), findsOneWidget);

    final roadBlockId =
        (await firestore.collection('road_blocks').get()).docs.single.id;
    await tester.tap(find.byTooltip('Editar interdição'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(ValueKey('road-block-$roadBlockId-Título')),
      'Interdição encerrada',
    );
    await tester.tap(find.text('Salvar').last);
    await tester.pumpAndSettle();
    expect(find.text('Interdição encerrada'), findsOneWidget);
    expect(
      (await firestore.collection('road_blocks').get()).docs,
      hasLength(1),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('status pelo painel grava auditoria e notificação', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('manager-3').set({
      'nome': 'Gestor',
      'email': 'gestor@example.test',
      'role': 'manager',
      'criadoEm': DateTime(2026),
    });
    await firestore.collection('categories').doc('infraestrutura').set({
      'nome': 'Infraestrutura',
      'icone': 'route',
      'cor': '#D9534F',
      'ativa': true,
    });
    await firestore.collection('occurrences').doc('occurrence-1').set({
      'userId': 'citizen-3',
      'categoryId': 'infraestrutura',
      'descricao': 'Buraco extenso na calçada junto à praça.',
      'lat': -22.5,
      'lng': -47.4,
      'bairro': 'Centro',
      'status': 'registrada',
      'visivel': true,
      'impacto': 'medio',
      'apoiosCount': 0,
      'criadoEm': DateTime(2026, 1, 1),
      'atualizadoEm': DateTime(2026, 1, 1),
    });
    await tester.pumpWidget(
      AdminApp(
        firebaseAuth: MockFirebaseAuth(
          signedIn: true,
          mockUser: MockUser(uid: 'manager-3'),
        ),
        firestore: firestore,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ocorrências'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Infraestrutura'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Registrada'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Em análise').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar status'));
    await tester.pumpAndSettle();

    final occurrence = await firestore
        .collection('occurrences')
        .doc('occurrence-1')
        .get();
    final notificationId = occurrence.data()?['lastNotificationId'] as String?;
    expect(occurrence.data()?['status'], 'em_analise');
    expect(notificationId, isNotNull);
    expect((await firestore.collection('audit_logs').get()).docs, hasLength(1));
    expect(
      (await firestore.collection('notifications').doc(notificationId).get())
          .data()?['userId'],
      'citizen-3',
    );
    expect(tester.takeException(), isNull);
  });
}
