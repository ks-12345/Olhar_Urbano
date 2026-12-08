# Olhar Urbano

MVP Flutter/Firebase para registrar ocorrências urbanas colaborativas, consultar mapa e obras e apoiar a gestão institucional.

## Pré-requisitos

- Flutter 3.50.1 (Dart 3.14.0) e Git.
- Node.js 18, 20 ou 22 e npm para os testes das regras.
- JDK 11 ou superior para iniciar o Firebase Emulator Suite.
- Projeto Firebase com Authentication (e-mail/senha) e Cloud Firestore habilitados.
- FlutterFire CLI para gerar opções Firebase localmente. O arquivo `lib/firebase_options.dart` não é versionado.
- Conta Cloudinary e upload preset unsigned para habilitar fotos. Sem Cloudinary configurado, o relato pode ser criado sem foto.

## Configuração

1. Abra esta pasta (`olhar_urbano`) e instale dependências:

   ```powershell
   flutter pub get
   ```

2. Na raiz do app, configure Firebase para o projeto `olharurbano-e9203`:

   ```powershell
   dart pub global activate flutterfire_cli
   flutterfire configure --project=olharurbano-e9203
   ```

   O FlutterFire CLI gera `lib/firebase_options.dart` e a configuração Android local `android/app/google-services.json`; ambos são ignorados pelo Git. Confira Authentication por e-mail/senha e Cloud Firestore no Console. Nunca versione credenciais privadas.

3. Configure fotos sem API secret. No Console Cloudinary, crie preset **Unsigned**, restrinja formatos e tamanho de upload e passe os dois valores ao iniciar:

   ```powershell
   flutter run --dart-define=CLOUDINARY_CLOUD_NAME=SEU_CLOUD_NAME --dart-define=CLOUDINARY_UPLOAD_PRESET=SEU_PRESET
   ```

   `--dart-define` define valores de build/execução, não torna uma API secret segura no cliente. Nunca passe o API secret.

## Executar

Na raiz do app, rode o cliente:

```powershell
flutter run
```

Para abrir o painel institucional no Edge:

```powershell
flutter run -d edge -t lib/admin/main_admin.dart
```

O primeiro `manager`/`admin` precisa ter conta Firebase Authentication e documento `users/{uid}` com `nome`, `email`, `role` e `criadoEm`, criado por pessoa autorizada no Console. O cadastro do aplicativo cria exclusivamente `citizen`.

O acesso administrativo é determinado por `users/{uid}.role` no Firestore. O campo `role` deve ser `citizen`, `manager` ou `admin`; o painel e as regras usam esse documento, e conta bloqueada não tem privilégios administrativos. Para criar o primeiro administrador, crie a conta no Firebase Authentication e, no Console do Firestore, altere manualmente o campo `role` do documento `users/{uid}` para `admin`. As promoções e rebaixamentos seguintes podem ser feitas na aba **Usuários** do painel, com auditoria. O usuário precisa recarregar a sessão/tela para refletir mudanças de autorização.

O script `scripts/set_admin_claim.js` é opcional e legado. Custom claims não concedem mais acesso no app nem nas regras. Não é necessário instalar ou executar o script para administrar usuários.


## Firebase Emulator e testes

Com Node/npm, dependências do pacote de regras instaladas e JDK 11+ no `PATH`:

```powershell
cd firebase
npm.cmd install
npm.cmd run test:rules
```

Os testes iniciam o emulador Firestore automaticamente usando a configuração versionada. Para análise e testes Flutter, volte à raiz do app:

```powershell
cd ..
flutter analyze
flutter test
```

Esses comandos usam fakes/injeção no Flutter; não precisam de Firebase real. Testes de regras não publicam dados e não substituem validação do projeto configurado.

## Migração

O script `tools/migrate_firestore.js` converte coleções legadas para o contrato atual. Antes de executar, faça backup, instale as dependências documentadas em `tools/README.md`, autentique uma conta administrativa apropriada e confira o modo de execução e os registros ignorados, especialmente documentos sem bairro. Não execute migração contra produção sem revisão e backup. O script não inventa bairro ausente.

## Publicação de regras e índices

Após revisão e testes no Emulator, publique no projeto definido:

```powershell
firebase deploy --only firestore:rules
```

Esse comando publica as regras usando o projeto selecionado/configurado no Firebase CLI. Para publicar também os índices, execute `firebase deploy --only firestore:indexes`. A publicação precisa ser feita por alguém com acesso ao projeto; não foi realizada por este README.

## Checklist do Firebase Console

- [ ] Authentication: habilitar provedor e-mail/senha.
- [ ] Firestore: confirmar banco e região esperada.
- [ ] Criar categorias e status conforme o contrato em `doc/DECISIONS.md`.
- [ ] Criar conta de primeiro administrador e definir `users/{uid}.role = "admin"` manualmente no Firestore.
- [ ] Conferir regras e índices publicados no projeto `olharurbano-e9203`.
- [ ] Cloudinary: preset unsigned com formatos e limites adequados; nenhum API secret no app.
- [ ] Confirmar cópias de segurança e política institucional de retenção antes de uso com dados reais.

## Ações manuais

1. Instalar/configurar Flutter 3.50.1 e JDK 11+ no ambiente de desenvolvimento.
2. Executar `flutterfire configure --project=olharurbano-e9203` em cada clone/plataforma que precise do Firebase.
3. Criar o preset Cloudinary unsigned e fornecer os dois `--dart-define` ao executar o app.
4. Criar o primeiro perfil de gestão no Firebase Console.
5. Criar o primeiro administrador definindo manualmente `role = "admin"` em `users/{uid}` no Console do Firestore. `scripts/set_admin_claim.js` é legado opcional e não autoriza mais o app.
6. Executar `cd firebase; npm.cmd install; npm.cmd run test:rules` com JDK 11+ disponível.
7. Publicar as regras com `firebase deploy --only firestore:rules` e os índices com `firebase deploy --only firestore:indexes` após validar os testes.
8. Revisar o plano de retenção, backups e consentimento institucional antes de recrutamento ou operação com dados reais.
9. A exclusão de usuário remove perfil, ocorrências e apoios do Firestore, mas não apaga a conta de Firebase Authentication. **TODO:** implementar uma Cloud Function/Admin SDK para apagar a conta Auth e recursos Cloudinary (sem expor API secret). Imagens Firebase Storage são removidas na exclusão definitiva.

## Documentação

- [Roteiro de usabilidade](doc/roteiro-usabilidade.md)
- [Manual resumido](doc/manual.md)
- [Acessibilidade](doc/acessibilidade.md)
- [Plano](doc/PLAN.md), [decisões](doc/DECISIONS.md), [handoff](doc/HANDOFF.md) e [documentação consolidada](doc/documentacao-consolidada.md)

O modelo canônico de coleções Firestore está centralizado em `lib/utils/firestore_collections.dart`; decisões de campos e divergências estão em `doc/DECISIONS.md`.
