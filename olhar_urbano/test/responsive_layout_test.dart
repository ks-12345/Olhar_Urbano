import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:olhar_urbano/main.dart';

void main() {
  testWidgets('navegação e telas não transbordam em larguras comuns', (
    WidgetTester tester,
  ) async {
    for (final width in [360.0, 600.0, 1200.0]) {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      final firestore = FakeFirebaseFirestore();
      final auth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(
          uid: 'layout-user',
          email: 'cidadao-com-endereco-muito-longo@example.test',
          displayName: 'Cidadão com nome extenso para teste responsivo',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(width, 900),
              textScaler: const TextScaler.linear(2),
            ),
            child: MainNavigation(firebaseAuth: auth, firestore: firestore),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final homeException = tester.takeException();
      expect(
        homeException,
        isNull,
        reason: 'Início em $width px: $homeException',
      );

      final destinations = [
        'Mapa',
        'Registrar',
        'Obras',
        'Perfil',
        'Indicadores',
      ];
      for (var index = 0; index < destinations.length; index++) {
        await tester.tapAt(Offset(width * (index + 1.5) / 6, 870));
        await tester.pumpAndSettle();
        final exception = tester.takeException();
        expect(
          exception,
          isNull,
          reason: '${destinations[index]} em $width px: $exception',
        );
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
