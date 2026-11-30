## HANDOFF: Etapa 3 concluída
**Data/hora e último commit de implementação:** 29/11/2026 (horário não registrado), `4592905 feat: implementar painel institucional web`. Este handoff foi registrado em commit separado.

### 1. Progresso

- Tarefa 1 — [x] contrato e migração implementados; análise/testes Flutter verificados. [~] Testes de regras no Emulator pendentes por falta de JDK 11+.
- Tarefa 2 — [x] roles `citizen`, `manager` e `admin` e bloqueio de autopromoção implementados; validação Flutter concluída. [~] Testes de regras no Emulator pendentes.
- Tarefa 3 — [x] regras versionadas e analisadas por sintaxe/testes existentes. [~] Regras alteradas na Etapa 3 precisam ser publicadas; Emulator pendente.
- Tarefa 4 — [x] índices e testes das regras versionados; JSON e sintaxe JavaScript validados. [~] Testes do Emulator pendentes.
- Tarefa 5 — [x] foto opcional via Cloudinary, compressão, limite, progresso, tratamento de erro e permissões implementados. [~] Preset unsigned e testes das regras ainda dependem de ações manuais.
- Tarefa 6 — [x] impacto obrigatório implementado, persistido e exibido. [~] Testes das regras no Emulator pendentes.
- Tarefa 7 — [x] aviso de relato comunitário exibido no formulário e nos detalhes.
- Tarefa 8 — [x] pontos positivos implementados em `occurrences`, com ícone distinto e listagem no perfil.
- Tarefa 9 — [x] apoios determinísticos e transacionais, contador e bloqueio de duplicidade implementados. [~] Testes das regras no Emulator pendentes.
- Tarefa 10 — [x] filtros, estados e índices implementados. A consulta do app cidadão ainda filtra no cliente sobre as 500 ocorrências visíveis mais recentes.
- Tarefa 11 — [x] leitura pública e exibição de interdições implementadas; cadastro/edição ficou para o painel da Etapa 3 e agora está disponível nele.
- Tarefa 12 — [x] central privada de notificações implementada; criação pelo painel agora grava notificações de status atomicamente com a auditoria.
- Tarefa 13 — [x] aviso e documentação de privacidade implementados; nenhuma tela pública revela dados pessoais do autor e não há relato anônimo.
- Tarefa 14 — [x] indicadores públicos por período, categoria, status e bairro implementados e testados.
- Tarefa 15 — [x] denúncias, moderação e auditoria imutável implementadas; [~] testes das regras por papel aguardam o Emulator.
- Tarefa 16 — [x] painel Flutter Web implementado, widget/service tests e build Web passaram; [~] publicar as regras/índices atualizados e executar os testes no Emulator.
- Tarefa 17 — [ ] acessibilidade geral não iniciada.
- Tarefa 18 — [ ] alternativa textual ao mapa não iniciada.
- Tarefa 19 — [ ] documentação de acessibilidade não iniciada.
- Tarefa 20 — [~] testes unitários e de widget foram ampliados ao longo das Etapas 1–3; os testes de regras no Emulator e uma rodada final de integração da Etapa 5 ainda faltam.
- Tarefa 21 — [ ] roteiro de usabilidade não iniciado.
- Tarefa 22 — [~] README e instruções operacionais atualizados; manual final permanece para a Etapa 5.

### 2. O que foi feito nesta etapa

- Tarefa 14 — commit `989a8cf feat: adicionar indicadores públicos de ocorrências`. O serviço usa `count()` para totais por período e percorre todas as ocorrências visíveis em páginas para agrupar categoria, status e bairro. A tela trata carregamento, vazio, erro e atualização; não expõe identidade do autor. A estratégia de leituras no plano Spark está em D-017.
- Tarefa 15 — commit `aa8c9cd feat: adicionar denúncias e auditoria de moderação`. Criada a coleção privada `reports`, com ID determinístico por ocorrência/denunciante; ações de status e visibilidade geram auditoria atômica e imutável. Spam e duplicidade ocultam o relato. Mesclagem ficou fora do MVP.
- Tarefa 16 — commit `4592905 feat: implementar painel institucional web`. Criado o entrypoint [main_admin.dart](../lib/admin/main_admin.dart), login com autorização por `manager`/`admin`, bloqueio explícito de `citizen`, dashboard, consultas paginadas de 25 documentos, filtros de ocorrências incluindo ocultas, fila de denúncias e gestão de obras/interdições. Mudanças de status gravam ocorrência, auditoria e notificação ao autor na mesma transação.
- Arquivos principais de T16: [admin_app.dart](../lib/admin/admin_app.dart), páginas em `lib/admin/`, [institutional_panel_service.dart](../lib/services/institutional_panel_service.dart), [occurrence_moderation_service.dart](../lib/services/occurrence_moderation_service.dart), [firestore.rules](../firebase/firestore.rules), [firestore.indexes.json](../firebase/firestore.indexes.json) e seus testes.
- Foram adicionados testes de painel com `fake_cloud_firestore`/mocks para papéis, navegação, cadastro/edição de obra e interdição e mudança de status com auditoria/notificação.
- A configuração local `lib/firebase_options.dart` não foi versionada; foi adicionada ao `.gitignore` e o README documenta sua geração com FlutterFire.

### 3. Decisões tomadas

- D-017 — totais por período usam consultas agregadas `count()`; agrupamentos completos percorrem ocorrências visíveis em páginas de 200, sem reutilizar o limite de 500 do mapa. A atualização não é uma transação e o custo de leituras cresce com o volume no plano Spark.
- D-018 — denúncias usam `reports/{occurrenceId}_{reporterId}`, motivo obrigatório e estados `pendente|analisada|descartada`. Moderação/auditoria registra `status`, `visivel` e `moderationStatus`; mesclagem não está no escopo documentado.
- D-019 — painel usa paginação de 25 documentos e notificação de status atômica com ocorrência/auditoria; `lastNotificationId` permite às regras exigir que a notificação seja criada no mesmo commit. Índices compostos: `occurrences(categoryId ASC, status ASC, criadoEm DESC)` e `reports(status ASC, criadoEm DESC)`.
- D-014 permanece vigente: testes de regras foram escritos, mas não executados no Emulator sem JDK 11+; o comando manual é `cd firebase && npm.cmd run test:rules`.

### 4. Estado técnico atual

- Flutter 3.50.1 / Dart 3.14.0.
- `flutter analyze`: **22 infos**, todas de depreciação do import `package:flutter/material.dart`; **0 warnings e 0 erros**. A CLI retornou código 1 por causa dessas infos. Não migrar para `material_ui`.
- `flutter test --reporter=compact`: **31 testes passaram, 0 falhas**. O teste focado `flutter test test/admin_app_test.dart` também passou: 5 testes.
- `flutter build web --no-pub -t lib/admin/main_admin.dart`: passou.
- `node --check firebase/tests/firestore.rules.test.js`, validação JSON de `firebase/firestore.indexes.json` e `git diff --check`: passaram.
- Testes do Firebase Emulator: **não executados**. Não afirmar validação das regras; falta JDK 11+.
- Padrões: telas usam `StatefulWidget`/`setState`, `StreamBuilder` e serviços Firebase injetados por construtor. O entrypoint do painel inicializa Firebase após `WidgetsFlutterBinding.ensureInitialized()`.
- Entrada do painel: `flutter run -d edge -t lib/admin/main_admin.dart`.
- Roles: `citizen`, `manager`, `admin`. O primeiro perfil elevado é criado manualmente no Console.
- Coleções oficiais e campos principais:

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

- Configuração sem segredos: `CLOUDINARY_CLOUD_NAME` e `CLOUDINARY_UPLOAD_PRESET` via `--dart-define`. O arquivo `lib/firebase_options.dart` é gerado localmente por `flutterfire configure` e não é versionado.

### 5. Problemas e riscos em aberto

- Regras e índices mudaram na Tarefa 16 e ainda precisam ser publicados. Até a publicação, o painel pode não conseguir executar as escritas protegidas pelas regras novas.
- Testes das regras no Emulator continuam pendentes por falta de JDK 11+; a checagem de sintaxe JavaScript não substitui esses testes.
- Indicadores consultam todas as ocorrências visíveis em páginas a cada atualização; acompanhar leituras/custo no plano Spark. As consultas agregadas e a leitura paginada podem divergir momentaneamente durante novas gravações.
- Upload de fotos depende do preset Cloudinary unsigned; uploads unsigned não são vinculados à autenticação Firebase.
- O período de retenção/exclusão automática de contas, relatos, fotos e notificações continua sem definição institucional.
- `git status` ainda contém arquivos locais não incluídos no commit, incluindo mudança em `firebase/package.json`, `firebase/package-lock.json` e arquivos de plataformas/configuração Flutter. Foram preservados; inspecionar antes de futuros commits e não os descartar em lote. Nenhuma alteração do repositório pai fora de `olhar_urbano` foi incluída.

### 6. Ações manuais pendentes

1. Instalar JDK 11 ou superior e, a partir de `olhar_urbano`, executar `cd firebase && npm.cmd run test:rules`. Os testes estão escritos, mas ainda não rodaram.
2. Publicar as regras e índices alterados para `olharurbano-e9203`: `npx --prefix firebase firebase deploy --only firestore --project olharurbano-e9203`. As regras de `occurrences` agora exigem auditoria e uma notificação nova no mesmo commit quando o status muda, por meio de `lastAuditLogId`/`lastNotificationId`; as regras de `reports` e `audit_logs` cobrem denúncias e logs imutáveis por papel. Índices novos: `occurrences(categoryId ASC, status ASC, criadoEm DESC)` e `reports(status ASC, criadoEm DESC)`.
3. Criar um preset **unsigned** no Cloudinary, definir formatos/limites e executar o app com `--dart-define=CLOUDINARY_CLOUD_NAME=... --dart-define=CLOUDINARY_UPLOAD_PRESET=...`. Não criar nem adicionar API secret ao app.
4. Criar o primeiro usuário `manager` ou `admin` no Firebase Authentication e documento `users/{uid}` com `nome`, `email`, `role` e `criadoEm` pelo Console. O passo a passo está em [firebase/README.md](../firebase/README.md).
5. Se o arquivo local `lib/firebase_options.dart` não existir, executar `dart pub global activate flutterfire_cli` e `flutterfire configure` na raiz do app; selecionar `olharurbano-e9203` e as plataformas necessárias.
6. Executar o painel com `flutter run -d edge -t lib/admin/main_admin.dart` após configurar Firebase e criar um perfil elevado.

### 7. Próximo passo exato

Iniciar a **Etapa 4, tarefa 17: melhorias gerais de acessibilidade**, somente após receber/autorização para os critérios detalhados dessa etapa. Não iniciar agora. Próximos alvos prováveis: widgets e telas em `lib/`, testes de acessibilidade e, depois, `doc/acessibilidade.md`. Ao concluir a Etapa 4, executar `flutter analyze` e `flutter test` e registrar o estado em um novo handoff.

### 8. Prompt de retomada

Você está continuando um projeto Flutter/Firebase. Leia `doc/HANDOFF.md`, `doc/PLAN.md`, `doc/DECISIONS.md` e `doc/documentacao-consolidada.md`, depois continue a partir da tarefa 17 sem refazer o que está marcado como concluído. Não inicie tarefas posteriores à Etapa 4 nem faça alterações fora do escopo autorizado.
