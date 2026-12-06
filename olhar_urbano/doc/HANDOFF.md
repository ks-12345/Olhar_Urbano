## HANDOFF: Painel administrativo implementado; Emulator pendente
**Data/hora e ultimo commit:** 2026-12-05 20:09 -03:00; `faa99b5de50c8b8772480ebc708b0ed0ba6bb4c5` (`03.12.26`). As alteracoes deste painel permanecem no worktree e nao foram commitadas porque ha alteracoes locais preexistentes no repositorio.

### 1. Progresso
Checklist das 22 tarefas do plano; [~] indica implementacao/validacao ainda parcial:
1. [~] Contrato Firebase e migracao dos dados legados.
2. [~] Roles e prevencao de autopromocao.
3. [~] Regras do Firestore compilam no dry-run; teste do Emulator e deploy pendentes.
4. [~] Indices e testes de regras versionados; Emulator nao executou.
5. [~] Upload seguro de fotos Cloudinary.
6. [~] Impacto da ocorrencia.
7. [~] Aviso de relato comunitario.
8. [~] Pontos positivos.
9. [~] Apoio unico por usuario.
10. [~] Filtros de ocorrencias.
11. [~] Obras e interdicoes.
12. [~] Notificacoes internas.
13. [~] Privacidade minima.
14. [~] Indicadores publicos agregados.
15. [~] Moderacao e trilha de auditoria; testes do Emulator pendentes.
16. [~] Painel institucional web.
17. [~] Acessibilidade geral; validacao manual pendente.
18. [~] Alternativa textual ao mapa.
19. [~] Documentacao de acessibilidade.
20. [~] Testes Flutter e de regras; Flutter passou, Emulator bloqueado por Java.
21. [~] Roteiro de usabilidade; aplicacao manual pendente.
22. [~] README/manual; configuracao e publicacao manuais pendentes.

Fases 23 (identidade visual) e 24 (auditoria final) tambem continuam parciais conforme as anotacoes abaixo; este trabalho nao declara o aceite final do MVP.

### 2. O que foi feito nesta etapa
- Implementado `lib/services/admin_service.dart`: verificacao do custom claim `role == "admin"`, filtros/consultas e operacoes de moderacao, bloqueio, exclusao de dados Firestore e auditoria.
- Implementado `lib/admin/admin_panel_page.dart`: abas de ocorrencias, usuarios e historico; estados de carregamento/erro/vazio; responsividade; confirmacoes e mensagens de resultado.
- Integrado em `lib/screens/settings/settings_page.dart`: o item do painel so aparece depois de confirmar a claim admin. Foram preservadas alteracoes locais que ja existiam nesse arquivo.
- `lib/services/notification_service.dart`: suporte a notificacao dentro da transacao de mudanca de status.
- `lib/utils/firestore_collections.dart` e `lib/utils/helpers.dart`: colecao `auditoria` e rotulos/grupos de status compativeis.
- `firebase/firestore.rules`, `firebase/firestore.indexes.json` e `firebase/tests/firestore.rules.test.js`: autorizacao por claim, protecao de documentos, bloqueio, auditoria, status novos, indice e testes.
- `scripts/set_admin_claim.js`, `scripts/package.json` e `scripts/package-lock.json`: definicao da claim com Firebase Admin SDK e Application Default Credentials; nenhuma service account foi adicionada.
- Adicionados `test/admin_service_test.dart`, `test/admin_settings_visibility_test.dart` e `test/settings_navigation_test.dart`.
- Atualizados `README.md` e `doc/DECISIONS.md` (decisao D-023) com configuracao, divergencias, deploy e limitacoes.
- Na exclusao definitiva, imagens Firebase Storage sao removidas. Cloudinary requer servico privilegiado. Apagar a conta Auth de outra pessoa permanece como TODO para Cloud Function/Admin SDK.

### 3. Decisoes tomadas
- D-023: a autorizacao do painel usa o custom claim `role: "admin"`; o papel gravado no perfil nao concede privilegios administrativos. O nome da nova colecao de trilha e `auditoria`; `audit_logs` permanece por compatibilidade.
- Status suportados incluem os antigos e `aberta`, `em_analise`, `em_andamento`, `resolvida`, `rejeitada` e `duplicada`. Rejeicao/duplicidade exige justificativa. A transicao grava historico, notifica o autor e audita na mesma transacao.
- Exclusao normal e logica (`visivel=false`, `excluidoEm`, `excluidoPor`); exclusao definitiva requer confirmacao adicional.
- Promocao/rebaixamento nao e oferecida na UI; apenas script Admin SDK. O script usa ADC e requer `GCLOUD_PROJECT`/projeto configurado, sem credenciais versionadas.
- Exclusao do Firebase Auth de terceiros e de imagens Cloudinary nao pode ser feita com seguranca pelo cliente atual; ficou documentada como trabalho futuro/manual.

### 4. Estado tecnico atual
- `flutter test`: 52 testes passaram, sem falhas.
- `flutter analyze`: sem erros de compilacao, mas termina com 35 itens informativos; inclui deprecacoes Material preexistentes e sugestoes de estilo em `AdminService`. Resultado nao e analyze limpo.
- `git diff --check`: passou. `node --check firebase/tests/firestore.rules.test.js`: passou.
- `firebase deploy --only firestore:rules --dry-run`: passou; `cloud.firestore: rules file firebase/firestore.rules compiled successfully` e `Dry run complete!`.
- `npm.cmd run test:rules` em `firebase/`: bloqueado antes de iniciar o Emulator, pois o ambiente tem Java 8 e o Firebase Emulator requer JDK 11 ou superior. O deploy real e os testes do Emulator ainda estao pendentes.
- `firebase/firestore.rules`: nao restaram literais `/databases/$(database)/documents/` em chamadas de documento; todas usam `docPath`. Verificacao estatica confirmou chamadas `get`/`exists`/`getAfter`/`existsAfter` em uma linha.
- Instalacao npm de `scripts/` concluiu; Node local e 24.19.0 (fora das versoes engines documentadas 18/20/22) e npm reportou vulnerabilidades moderadas. Nao foi executado `npm audit fix`.
- State management: `StatefulWidget`/`setState`, `StreamBuilder` e Firebase injetavel, conforme padroes existentes.
- Colecoes relevantes: `users`, `occurrences`, `works`, `categories`, `statuses`, `supports`, `road_blocks`, `notifications`, `audit_logs` e `auditoria`. Perfil usa roles existentes `citizen`, `manager`, `admin`; claim Firebase Auth `role: "admin"` habilita o painel.
- Status de ocorrencia incluem `registrada`, `aberta`, `em_analise`, `andamento`, `em_andamento`, `resolvida`, `rejeitada`, `duplicada`. `Occurrence.fromDoc` permanece tolerante a documentos antigos sem novos campos.
- Indice adicionado: `occurrences(userId ASC, criadoEm DESC)`.
- Configuracoes Cloudinary existentes: `CLOUDINARY_CLOUD_NAME` e `CLOUDINARY_UPLOAD_PRESET`; nenhuma API secret no cliente. O script admin usa ADC e nao inclui service account.
- Alteracoes preexistentes do usuario continuam no worktree, incluindo arquivos de assets, `lib/main.dart`, indicadores, testes e configuracao. Nao foram descartadas nem commitadas junto com este trabalho.

### 5. Problemas e riscos em aberto
- Regras e testes ainda precisam ser executados no Firebase Emulator com JDK 11+; deploy nao realizado.
- `flutter analyze` ainda reporta 35 informacoes, inclusive algumas do codigo novo. O requisito de analyze sem avisos/informacoes nao foi atendido.
- Exclusao de conta Firebase Auth de terceiros e limpeza de recursos Cloudinary precisam de Cloud Function/Admin SDK com credenciais servidoras.
- Acoes que exigem Firebase Console, validacao operacional e acessibilidade/usabilidade manual continuam pendentes.
- O worktree esta sujo por alteracoes preexistentes e novas; nao assumir que todo arquivo modificado pertence exclusivamente a esta tarefa.

### 6. Acoes manuais pendentes
1. Disponibilizar JDK 11+ (preferencialmente 17) e rodar `cd firebase; npm.cmd run test:rules`; corrigir erros reais antes de publicar.
2. Rodar `flutter analyze` e decidir/corrigir as 35 informacoes sem migrar importacoes Material fora do escopo; `flutter test` ja passou com 52 testes.
3. Configurar ADC com `gcloud auth application-default login`; definir o projeto Firebase; executar `node scripts/set_admin_claim.js admin@exemplo.com` para conceder a primeira claim admin. Nao salvar service account no repositorio.
4. Apos Emulator verde, publicar regras e indices: `firebase deploy --only firestore:rules` e `firebase deploy --only firestore:indexes` (selecionar o projeto correto).
5. Configurar/revisar no Firebase Console roles e acesso; testar bloqueio, moderacao, notificacao e auditoria com usuarios de teste.
6. Planejar Cloud Function/Admin SDK para apagar conta Auth e recursos Cloudinary; testar Storage e acessibilidade manualmente.

### 7. Proximo passo exato
Disponibilizar JDK 11+ e executar `cd firebase; npm.cmd run test:rules`. Resolver quaisquer falhas reais de regras/testes; em seguida rodar novamente `flutter analyze` e `flutter test`. O dry-run do deploy das regras ja compilou com sucesso; a publicacao real de regras/indices permanece manual. Preservar todas as alteracoes preexistentes do worktree.

### 8. Prompt de retomada
Voce esta continuando um projeto Flutter/Firebase. Leia `doc/HANDOFF.md`, `doc/PLAN.md`, `doc/DECISIONS.md` e `doc/documentacao-consolidada.md`, depois continue a partir da validacao das regras do painel administrativo sem refazer o que estiver marcado como concluido. Comece por disponibilizar JDK 11+ e executar `cd firebase; npm.cmd run test:rules`; preserve as alteracoes locais preexistentes.
