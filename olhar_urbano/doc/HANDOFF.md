# HANDOFF: Fase B implementada; validacao pendente
**Data/hora e ultimo commit:** 03/12/2026 16:00 -0300; `41b4c60 docs: registrar etapa 5`. **Fase executada:** B (Etapa 5, tarefas 20 a 22).

## 1. Progresso
- Tarefas 1-2: [x] contrato canonico e roles citizen/manager/admin implementados.
- Tarefas 3-4: [~] regras, indices e testes estao versionados; testes do Emulator e publicacao continuam pendentes.
- Tarefas 5-16: [x] funcionalidades das etapas 2 e 3 implementadas; configuracoes externas e validacao remota permanecem manuais.
- Tarefas 17-19 (Fase A): [~] implementadas; formatacao, analyze, testes Flutter e verificacao humana continuam pendentes.
- Tarefas 20-22 (Fase B): [~] suite e documentacao estao presentes; validacao Flutter/Emulator nao executou nesta sessao.
- Tarefa 23 (Fase C): [~] identidade visual implementada nos commits anteriores; analyze/test continuam pendentes.
- Tarefa 24 (Fase D): [ ] nao iniciada.

## 2. O que foi feito na Fase B
- **Tarefa 20:** suite existente tem 45 casos Dart em 20 arquivos e 16 casos de regras em `firebase/tests/firestore.rules.test.js`. A cobertura inclui models/contrato, services e validacoes, filtros/contraste, widgets de formularios, apoio, denuncia, indicadores, mapa/lista, roles do painel, alteracao de status, auditoria e notificacao atomicas; regras incluem leitura publica limitada, perfil citizen, apoio e denuncia unicos e auditoria imutavel. Nenhum teste novo foi necessario nesta fase porque esses cenarios ja estavam cobertos.
- **Tarefa 21:** `doc/roteiro-usabilidade.md` contem perfis, tarefas de cidadao e gestor, metricas de sucesso/tempo/erros/SUS, modelo de anotacao e consentimento resumido. Nenhuma sessao com participantes foi realizada.
- **Tarefa 22:** `README.md` e `doc/manual.md` documentam pre-requisitos, FlutterFire, Cloudinary unsigned, Emulator, execucao app/painel, migracao, deploy e acoes manuais.
- `doc/PLAN.md` registra a Fase B. Nenhuma regra/indice/backend ou dependencia foi alterada nesta fase.

## 3. Decisoes tomadas
- Nenhuma decisao nova foi necessaria; o escopo seguiu D-001 em diante e os contratos documentados em `doc/DECISIONS.md`.
- Preservar o padrao StatefulWidget/setState, StreamBuilder e Firebase injetavel. Nenhum arquivo `firebase/package*.json` foi alterado.

## 4. Estado tecnico atual
- `git diff --check`: passou.
- `node --check firebase/tests/firestore.rules.test.js` e `node --check tools/migrate_firestore.js`: passaram sem saida/erro.
- Flutter: `flutter analyze` e `flutter test` nao executaram; o comando `flutter` nao foi encontrado no PATH e `C:\Users\brend\Desktop\flutter\bin\flutter.bat` nao existe neste ambiente.
- Emulator: `npm.cmd run test:rules` foi tentado em `firebase/`, mas falhou antes de iniciar porque `spawn java ENOENT`; Java/JDK nao esta no PATH. Nao houve resultado dos 16 testes de regras.
- O app segue usando `StatefulWidget`/`setState`, `StreamBuilder`, fakes e injecao de Firebase nos testes. Colecoes canonicas estao em `lib/utils/firestore_collections.dart`; roles: citizen, manager, admin.
- Variaveis de foto documentadas: `CLOUDINARY_CLOUD_NAME` e `CLOUDINARY_UPLOAD_PRESET`; sem API secret no cliente. Firebase requer `flutterfire configure` local.

## 5. Problemas e riscos em aberto
- Nao afirmar testes Flutter ou regras aprovados. Instalar/disponibilizar Flutter/Dart e JDK 11+ e executar os comandos abaixo.
- Acessibilidade da Fase A tambem aguarda validacao automatizada e humana, conforme `doc/acessibilidade.md`.
- Testes de usabilidade com participantes nao foram realizados; consentimento e politica institucional devem ser revistos antes de coleta formal.
- Alteracoes locais preexistentes do usuario em arquivos Dart permanecem fora deste commit, assim como `doc/figma/` nao rastreado.

## 6. Acoes manuais pendentes
1. Na pasta `olhar_urbano/`: `dart format` nos arquivos modificados, `flutter analyze` e `flutter test`.
2. Instalar JDK 11+ e, em `olhar_urbano/firebase/`, executar `npm.cmd run test:rules`. O pacote ja esta no workspace; nao foi necessario alterar `firebase/package*.json`.
3. Executar roteiro de usabilidade em ambiente isolado e registrar resultados anonimizados.
4. Seguir README para configuracao FlutterFire/Cloudinary, primeiro perfil institucional e publicacao manual das regras/indices apos testes.

## 7. Proximo passo exato
Validar as Fases A e B quando Flutter/Dart e JDK 11+ estiverem disponiveis; corrigir falhas encontradas e atualizar os resultados reais. Nao iniciar a Fase D sem pedido explicito do usuario.

## 8. Prompt de retomada
Continue o Olhar Urbano pela validacao das Fases A e B. Leia `AGENTS.md`, `doc/HANDOFF.md`, `doc/PLAN.md`, `doc/DECISIONS.md` e `doc/documentacao-consolidada.md`. Os testes Flutter nao executaram porque Flutter/Dart estao ausentes; os testes do Emulator falharam antes de iniciar por falta de Java no PATH. Execute primeiro format/analyze/test Flutter e depois `npm.cmd run test:rules` em `firebase/`, corrija falhas e registre resultados reais. Preserve alteracoes locais preexistentes em Dart e `doc/figma/`. A Fase D nao foi iniciada.
