# Olhar Urbano

MVP Flutter/Firebase para relatos urbanos e consulta pública de mapa e obras.

Inclui indicadores públicos por período, categoria, status e bairro. Os totais
por período usam a agregação `count()` do Firestore; o agrupamento completo
percorre as ocorrências visíveis em páginas. A estratégia e seu impacto de
leituras no plano Spark estão descritos em [D-017](doc/DECISIONS.md#d-017--cálculo-de-indicadores-públicos-no-plano-spark).

## Ações manuais

1. Instale o Flutter 3.50.1 (Dart 3.14.0) e deixe `flutter` disponível no `PATH`; depois execute `flutter pub get`, `flutter analyze` e `flutter test` na raiz do app.
2. Regras e índices Firestore foram atualizados para denúncias, auditoria e consultas paginadas do painel. Publique-os no projeto `olharurbano-e9203` com `npx --prefix firebase firebase deploy --only firestore --project olharurbano-e9203`.
3. Crie perfis `manager` ou `admin` somente pelo Console conforme [firebase/README.md](firebase/README.md); o aplicativo cria apenas `citizen`.
4. Para os testes de regras, instale JDK 11 ou superior e execute `npm.cmd run test:rules` dentro de `firebase/`.
5. No Cloudinary, crie um upload preset com modo **Unsigned**. Configure o limite e os formatos permitidos no preset; não coloque API secret no aplicativo. Inicie o app com `--dart-define=CLOUDINARY_CLOUD_NAME=SEU_CLOUD_NAME --dart-define=CLOUDINARY_UPLOAD_PRESET=SEU_PRESET`. Sem essas duas configurações, o cadastro de ocorrências continua disponível sem foto. `.env.example` contém apenas nomes de variáveis, não é carregado automaticamente pelo Flutter.
6. Rode o painel institucional com `flutter run -d edge -t lib/admin/main_admin.dart`. O primeiro `manager` ou `admin` precisa ter conta no Firebase Authentication e documento `users/{uid}` criado manualmente no Console; o procedimento detalhado está em [firebase/README.md](firebase/README.md).
7. Se `lib/firebase_options.dart` não existir no clone local, instale o FlutterFire CLI e execute `flutterfire configure` na raiz do app para gerar a configuração local do projeto. Esse arquivo não é versionado.

Os documentos de projeto ficam em `doc/`, inclusive o plano, as decisões e o handoff de continuidade.

O envio de foto usa `image_picker` e `flutter_image_compress`; a transferência unsigned usa a dependência `http` já empregada pelo app.

## Contrato de coleções Firestore

Os nomes oficiais ficam centralizados em `lib/utils/firestore_collections.dart`.
Regras e testes do Emulator usam os mesmos nomes.

| Coleção | Campos principais |
| --- | --- |
| `users` | `nome`, `email`, `role`, `fcmToken?`, `criadoEm` |
| `occurrences` | `userId`, `categoryId`, `descricao`, `photoUrl?`, `lat`, `lng`, `bairro`, `status`, `visivel`, `previsaoResolucao?`, `criadoEm`, `atualizadoEm`, `impacto?`, `apoiosCount?`, `moderationStatus?`, `lastAuditLogId?`, `lastNotificationId?` |
| `works` | `titulo`, `descricao`, `endereco?`, `lat`, `lng`, `periodo?`, `status`, `criadoPor`, `criadoEm` |
| `categories` | `nome`, `icone`, `cor`, `ativa` |
| `statuses` | `nome`, `cor`, `ordem` |
| `supports` | `occurrenceId`, `userId`, `criadoEm` |
| `road_blocks` | `titulo`, `descricao`, `lat?`, `lng?`, `periodo?`, `status`, `criadoPor`, `criadoEm` |
| `notifications` | `userId`, `occurrenceId`, `mensagem`, `lida`, `criadoEm` |
| `audit_logs` | `actorId`, `action`, `targetCollection`, `targetId`, `criadoEm`, `before`, `after` |
| `reports` | `occurrenceId`, `reporterId`, `motivo`, `status`, `criadoEm` |

O documento [DECISIONS.md](doc/DECISIONS.md) registra o contrato completo e
decisões relativas à evolução dos campos. Denúncias e auditoria estão
detalhadas em [D-018](doc/DECISIONS.md#d-018--denúncia-e-auditoria-de-moderação).
O painel, a paginação e a notificação atômica estão definidos em
[D-019](doc/DECISIONS.md#d-019--painel-com-paginação-e-notificações-de-status-atômicas).
