## HANDOFF: Etapa 1 em validação
**Data/hora e último commit:** 29/11/2026, `a620900 test: cobrir acesso público e usar fakes Firebase`

### 1. Progresso

- [~] 1. Contrato único e migração: implementados; falta validação Flutter/Emulator no ambiente.
- [~] 2. Roles `citizen`, `manager`, `admin`: implementados e protegidos; falta validação final no Emulator.
- [~] 3. Regras e configuração Firebase: regras versionadas e revisadas para consulta pública; falta publicação e teste no Emulator.
- [~] 4. Índices e testes de regras: índices versionados e testes ampliados; falta execução no Emulator.
- [ ] 5. Fotos Cloudinary.
- [ ] 6. Impacto da ocorrência.
- [ ] 7. Aviso de relato comunitário.
- [ ] 8. Pontos positivos.
- [ ] 9. Apoios na interface.
- [ ] 10. Filtros.
- [ ] 11. Interdições.
- [ ] 12. Notificações internas.
- [ ] 13. Privacidade e aviso de uso.
- [ ] 14. Indicadores públicos.
- [ ] 15. Moderação e auditoria.
- [ ] 16. Painel institucional web.
- [ ] 17. Acessibilidade geral.
- [ ] 18. Alternativa textual ao mapa.
- [ ] 19. Documentação de acessibilidade.
- [ ] 20. Ampliação de testes.
- [ ] 21. Roteiro de usabilidade.
- [ ] 22. README e manual final.

### 2. O que foi feito nesta etapa

- Tarefa 1: consolidado o contrato em `occurrences`, `works` e `users`; a migração preserva os dados legados, mapeia `aberta` para `registrada`, `andamento` para `em_andamento`, `resolvida` para `resolvida` e grava `visivel: true`.
- Tarefa 2: cadastro continua gravando somente `role: citizen`; regras preservam a atribuição de `manager`/`admin` para ação administrativa.
- Tarefa 3: `firebase/firestore.rules` permite leitura pública de ocorrências visíveis, obras, categorias, status e interdições. Coleções pessoais e apoios não têm leitura pública. Mapa e obras não exigem login; relato e perfil direcionam visitante para autenticação.
- Tarefa 4: os testes do Emulator agora verificam leitura pública, escrita negada ao visitante, ocultação moderada, restrições de usuários/notificações e apoios. O smoke test usa `FakeFirebaseFirestore` e `MockFirebaseAuth` por injeção; telas e serviços recebem Firebase por construtor, mantendo as instâncias reais como padrão.

### 3. Decisões tomadas

- D-002 fixa `doc/` como local da documentação e continuidade.
- D-005 foi revisada: mapa e obras são públicos, sem expor identidade nas telas públicas.
- D-006 documenta o mapeamento de status legados.
- D-007 introduz `occurrences.visivel`; o mapa consulta somente `visivel == true` e registros ocultos não são legíveis por visitantes.

### 4. Estado técnico atual

- Não há resultado final de `flutter analyze` nem `flutter test`: `flutter` e `dart` não estão no `PATH` deste ambiente. O estado inicial informado foi 9 itens no analyze (8 infos de depreciação e 1 warning de import) e 1 teste falhando por Firebase não inicializado.
- `node --check tools/migrate_firestore.js` e `node --check firebase/tests/firestore.rules.test.js` passaram. `npm.cmd run test:rules` não iniciou o Emulator porque há somente Java 8; é necessário JDK 11+.
- Padrão do app: `StatefulWidget`/`setState` e `StreamBuilder`, sem novo gerenciador de estado. As dependências Firebase são injetáveis em `OlharUrbanoApp`, `ReportPage`, `MapPage`, `WorksPage`, `ProfilePage`, `AuthScreen` e `AuthService`.
- Coleções: `users`, `occurrences`, `works`, `categories`, `statuses`, `supports`, `road_blocks`, `notifications`, `audit_logs`. Roles: `citizen`, `manager`, `admin`. Em `occurrences`, além dos campos anteriores, `visivel` booleano é obrigatório.
- Dev dependencies pendentes de resolução por `flutter pub get`: `fake_cloud_firestore: ^4.5.0` e `firebase_auth_mocks: ^0.16.0`. Não há segredos nem variáveis de ambiente novas.

### 5. Problemas e riscos em aberto

- Sem Flutter/Dart no `PATH`, não foi possível formatar nem executar análise e testes; os itens da etapa não podem ser marcados como concluídos até essa validação.
- Sem JDK 11+, os testes reais das regras no Firebase Emulator não executam.
- A migração e a publicação de regras dependem de credenciais/Console Firebase. Ocorrências antigas sem `bairro` continuam deliberadamente ignoradas pela migração.
- O repositório pai contém alterações preexistentes fora de `olhar_urbano`; nenhum commit desta etapa as inclui.

### 6. Ações manuais pendentes

1. Disponibilizar Flutter 3.50.1/Dart 3.14.0 no `PATH` do terminal e executar, na raiz: `flutter pub get`, `flutter analyze` e `flutter test`.
2. Instalar/selecionar JDK 11+ e, em `firebase/`, executar `npm.cmd run test:rules`.
3. Publicar regras e índices: `npx firebase-tools deploy --only firestore --project SEU_PROJECT_ID`.
4. Criar manualmente o primeiro `manager`/`admin` no Firebase Console, como descrito em `firebase/README.md`.
5. Executar a simulação da migração com credenciais administrativas antes de usar `--execute`.

### 7. Próximo passo exato

Restaurar a capacidade de validação: configurar Flutter/Dart no `PATH`, instalar JDK 11+ e rodar os quatro comandos da seção anterior. Corrigir quaisquer resultados; só então marcar tarefas 1–4 como concluídas e iniciar a tarefa 5 (foto via Cloudinary), sem avançar antes disso.

### 8. Prompt de retomada

Você está continuando um projeto Flutter/Firebase. Leia `doc/HANDOFF.md`, `doc/PLAN.md`, `doc/DECISIONS.md` e `doc/documentacao-consolidada.md`, depois configure ou valide Flutter/Dart e JDK 11+ para concluir a validação das tarefas 1–4 sem refazer o que já foi implementado. Após testes verdes, continue a partir da tarefa 5.
