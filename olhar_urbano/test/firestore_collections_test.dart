import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/utils/firestore_collections.dart';

void main() {
  test('nomes de coleções não são literais no código de lib', () {
    final libDirectory = Directory('lib');
    final collectionLiteral = RegExp(
      r"""\.(?:collection|collectionGroup)\(\s*(['"])([\w-]+)\1\s*\)""",
    );
    final violations = <String>[];

    for (final entity in libDirectory.listSync(recursive: true)) {
      if (entity is! File ||
          !entity.path.endsWith('.dart') ||
          entity.path.replaceAll('\\', '/') ==
              'lib/utils/firestore_collections.dart') {
        continue;
      }

      final content = entity.readAsStringSync();
      if (collectionLiteral.hasMatch(content)) {
        violations.add(entity.path);
      }
    }

    expect(violations, isEmpty);
    expect(
      FirestoreCollections.all.toSet(),
      hasLength(FirestoreCollections.all.length),
    );
  });

  test('coleções existentes têm o mesmo nome em regras e testes Firebase', () {
    final rules = File('firebase/firestore.rules').readAsStringSync();
    final emulatorTests = File('firebase/tests/firestore.rules.test.js')
        .readAsStringSync();
    const alreadyDeclared = <String>{
      FirestoreCollections.users,
      FirestoreCollections.occurrences,
      FirestoreCollections.works,
      FirestoreCollections.categories,
      FirestoreCollections.statuses,
      FirestoreCollections.supports,
      FirestoreCollections.roadBlocks,
      FirestoreCollections.notifications,
      FirestoreCollections.auditLogs,
      FirestoreCollections.reports,
    };

    for (final name in alreadyDeclared) {
      expect(rules, contains('/$name/'));
      expect(emulatorTests, contains("'$name/"));
    }
  });
}
