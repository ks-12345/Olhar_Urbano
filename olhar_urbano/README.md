# Olhar Urbano

MVP Flutter/Firebase para relatos urbanos e consulta pública de mapa e obras.

## Ações manuais

1. Instale o Flutter 3.50.1 (Dart 3.14.0) e deixe `flutter` disponível no `PATH`; depois execute `flutter pub get`, `flutter analyze` e `flutter test` na raiz do app.
2. No Firebase Console, publique `firebase/firestore.rules` e `firebase/firestore.indexes.json` com `npx firebase-tools deploy --only firestore --project SEU_PROJECT_ID`.
3. Crie perfis `manager` ou `admin` somente pelo Console conforme [firebase/README.md](firebase/README.md); o aplicativo cria apenas `citizen`.
4. Para os testes de regras, instale JDK 11 ou superior e execute `npm.cmd run test:rules` dentro de `firebase/`.

Os documentos de projeto ficam em `doc/`, inclusive o plano, as decisões e o handoff de continuidade.
