## HANDOFF: Papéis do painel migrados para o perfil; validação Flutter pendente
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
- Continuação em 08/12/2026: `isAdmin` do app e autorização das regras passaram a consultar `users/{uid}.role`; claims não são mais fonte de autorização. Promoção/rebaixamento `citizen`/`admin` disponível na aba Usuários, exceto para o próprio admin, com batch transacional de perfil e `auditoria` e proteção do último admin.
- Adicionada ação auditável `usuario_papel_alterado`; notification não é criada porque o contrato exige `occurrenceId` e mudança de papel não pertence a ocorrência.
- Testes atualizados para autorização por perfil, seletor, autopapel, auditoria e contagem do último admin. `firebase deploy --only firestore:rules --dry-run` compilou sem avisos; `node --check firebase/tests/firestore.rules.test.js` passou. `flutter analyze` e `flutter test` não iniciaram: `flutter` não está disponível no PATH nem nos locais usuais verificados.
- README atualizado: primeiro admin é definido manualmente em `users/{uid}.role`; `scripts/set_admin_claim.js` é opcional legado.
- Implementado `lib/services/admin_service.dart`: verificação do papel no perfil Firestore, filtros/consultas e operações de moderação, bloqueio, exclusão de dados Firestore e auditoria.
- Implementado `lib/admin/admin_panel_page.dart`: abas de ocorrencias, usuarios e historico; estados de carregamento/erro/vazio; responsividade; confirmacoes e mensagens de resultado.
- Integrado em `lib/screens/settings/settings_page.dart`: o item do painel aparece para perfil admin e a verificação reexecuta em mudanças de autenticação e ao reabrir Configurações. Foram preservadas alterações locais preexistentes nesse arquivo.
- `lib/services/notification_service.dart`: suporte a notificacao dentro da transacao de mudanca de status.
- `lib/utils/firestore_collections.dart` e `lib/utils/helpers.dart`: colecao `auditoria` e rotulos/grupos de status compativeis.
- `firebase/firestore.rules`, `firebase/firestore.indexes.json` e `firebase/tests/firestore.rules.test.js`: autorização por perfil, proteção de documentos, bloqueio, auditoria, status novos, índice e testes.
- `scripts/set_admin_claim.js`, `scripts/package.json` e `scripts/package-lock.json`: definicao da claim com Firebase Admin SDK e Application Default Credentials; nenhuma service account foi adicionada.
- Adicionados `test/admin_service_test.dart`, `test/admin_settings_visibility_test.dart` e `test/settings_navigation_test.dart`.
- Atualizados `README.md` e `doc/DECISIONS.md` (decisao D-023) com configuracao, divergencias, deploy e limitacoes.
- Na exclusao definitiva, imagens Firebase Storage sao removidas. Cloudinary requer servico privilegiado. Apagar a conta Auth de outra pessoa permanece como TODO para Cloud Function/Admin SDK.

### 3. Decisoes tomadas
- D-023: a autorizacao do painel usa o custom claim `role: "admin"`; o papel gravado no perfil nao concede privilegios administrativos. O nome da nova colecao de trilha e `auditoria`; `audit_logs` permanece por compatibilidade.
- D-024 (08/12/2026) supersede a parte de autorização da D-023: o papel do perfil Firestore é a fonte de autorização; ação de papel não envia notification sem occurrenceId.
- Status suportados incluem os antigos e `aberta`, `em_analise`, `em_andamento`, `resolvida`, `rejeitada` e `duplicada`. Rejeicao/duplicidade exige justificativa. A transicao grava historico, notifica o autor e audita na mesma transacao.
- Exclusao normal e logica (`visivel=false`, `excluidoEm`, `excluidoPor`); exclusao definitiva requer confirmacao adicional.
- Promoção/rebaixamento entre `citizen` e `admin` é oferecida na aba Usuários e auditada em uma única transação; o papel `manager` não pode ser atribuído por essa ação.
- Exclusao do Firebase Auth de terceiros e de imagens Cloudinary nao pode ser feita com seguranca pelo cliente atual; ficou documentada como trabalho futuro/manual.

### 4. Estado tecnico atual
- Última validação anterior a esta mudança: `flutter test` passou com 52 testes; `flutter analyze` terminou com 35 itens informativos. Nesta mudança os dois comandos foram tentados, mas não iniciaram porque `flutter` não está instalado/disponível no PATH. Rodar novamente após instalar/configurar Flutter 3.50.1/Dart 3.14.0.
- `git diff --check`: passou. `node --check firebase/tests/firestore.rules.test.js`: passou.
- `firebase deploy --only firestore:rules --dry-run`: passou; `cloud.firestore: rules file firebase/firestore.rules compiled successfully` e `Dry run complete!`.
- `npm.cmd run test:rules` em `firebase/`: bloqueado antes de iniciar o Emulator, pois o ambiente tem Java 8 e o Firebase Emulator requer JDK 11 ou superior. O deploy real e os testes do Emulator ainda estao pendentes.
- `firebase/firestore.rules`: nao restaram literais `/databases/$(database)/documents/` em chamadas de documento; todas usam `docPath`. Verificacao estatica confirmou chamadas `get`/`exists`/`getAfter`/`existsAfter` em uma linha.
- Instalacao npm de `scripts/` concluiu; Node local e 24.19.0 (fora das versoes engines documentadas 18/20/22) e npm reportou vulnerabilidades moderadas. Nao foi executado `npm audit fix`.
- State management: `StatefulWidget`/`setState`, `StreamBuilder` e Firebase injetavel, conforme padroes existentes.
- Colecoes relevantes: `users`, `occurrences`, `works`, `categories`, `statuses`, `supports`, `road_blocks`, `notifications`, `audit_logs` e `auditoria`. Perfil usa roles existentes `citizen`, `manager`, `admin`; `users/{uid}.role == admin` habilita o painel. Claim Firebase Auth é legado e ignorada.
- Status de ocorrencia incluem `registrada`, `aberta`, `em_analise`, `andamento`, `em_andamento`, `resolvida`, `rejeitada`, `duplicada`. `Occurrence.fromDoc` permanece tolerante a documentos antigos sem novos campos.
- Indice adicionado: `occurrences(userId ASC, criadoEm DESC)`.
- Configuracoes Cloudinary existentes: `CLOUDINARY_CLOUD_NAME` e `CLOUDINARY_UPLOAD_PRESET`; nenhuma API secret no cliente. O script admin usa ADC e nao inclui service account.
- Alteracoes preexistentes do usuario continuam no worktree, incluindo arquivos de assets, `lib/main.dart`, indicadores, testes e configuracao. Nao foram descartadas nem commitadas junto com este trabalho.

### 5. Problemas e riscos em aberto
- Regras e testes ainda precisam ser executados no Firebase Emulator com JDK 11+; deploy real não realizado. O dry-run atual compilou sem avisos.
- `flutter analyze` ainda reporta 35 informacoes, inclusive algumas do codigo novo. O requisito de analyze sem avisos/informacoes nao foi atendido.
- Exclusao de conta Firebase Auth de terceiros e limpeza de recursos Cloudinary precisam de Cloud Function/Admin SDK com credenciais servidoras.
- Acoes que exigem Firebase Console, validacao operacional e acessibilidade/usabilidade manual continuam pendentes.
- O worktree esta sujo por alteracoes preexistentes e novas; nao assumir que todo arquivo modificado pertence exclusivamente a esta tarefa.

### 6. Acoes manuais pendentes
1. Disponibilizar JDK 11+ (preferencialmente 17) e rodar `cd firebase; npm.cmd run test:rules`; corrigir erros reais antes de publicar.
2. Rodar `flutter analyze` e `flutter test` após disponibilizar Flutter 3.50.1/Dart 3.14.0; os 35 itens informativos e os 52 testes são a última medição anterior a esta mudança, não a validação atual.
3. O primeiro administrador agora é criado manualmente no Console Firestore alterando `users/{uid}.role` para `admin`; `scripts/set_admin_claim.js` é legado e não concede acesso.
4. Apos Emulator verde, publicar regras e indices: `firebase deploy --only firestore:rules` e `firebase deploy --only firestore:indexes` (selecionar o projeto correto).
5. Configurar/revisar no Firebase Console roles e acesso; testar bloqueio, moderacao, notificacao e auditoria com usuarios de teste.
6. Planejar Cloud Function/Admin SDK para apagar conta Auth e recursos Cloudinary; testar Storage e acessibilidade manualmente.

### 7. Proximo passo exato
Disponibilizar Flutter 3.50.1/Dart 3.14.0 e executar `flutter analyze` e `flutter test`; corrigir falhas desta mudança. Depois disponibilizar JDK 11+ e executar `cd firebase; npm.cmd run test:rules`. O dry-run atual compilou; publicar regras após validar com `firebase deploy --only firestore:rules`. Preservar alterações locais preexistentes do worktree.

### 8. Prompt de retomada
Você está continuando um projeto Flutter/Firebase. Leia `doc/HANDOFF.md`, `doc/PLAN.md`, `doc/DECISIONS.md` e `doc/documentacao-consolidada.md`; instale/configure Flutter 3.50.1 e rode `flutter analyze` e `flutter test` para validar a migração de autorização para `users/{uid}.role`. Depois disponibilize JDK 11+ e rode `cd firebase; npm.cmd run test:rules`. Só então publique com `firebase deploy --only firestore:rules`; preserve as alterações locais preexistentes.
