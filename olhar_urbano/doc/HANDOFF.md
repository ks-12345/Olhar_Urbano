# HANDOFF: Fase D auditada; aceite final pendente
**Data/hora e ultimo commit:** 03/12/2026 16:00 -0300; `38379a2 docs: verificar estado final do MVP`.

## 1. Progresso
- Tarefas 1-2: [~] contrato e roles implementados; nao revalidados ponta a ponta nesta sessao.
- Tarefas 3-4: [~] regras, indices e testes versionados; Emulator nao iniciou por falta de Java e deploy e manual.
- Tarefas 5-16: [~] funcionalidades estao no codigo; testes Flutter/Emulator nao executaram nesta sessao.
- Tarefas 17-19 (Fase A): [~] implementadas; analise, testes Flutter e validacao humana pendentes.
- Tarefas 20-22 (Fase B): [~] suite e documentacao existem; validacao Flutter/Emulator pendente.
- Tarefa 23 (Fase C): [~] identidade visual implementada; analise/testes pendentes.
- Tarefa 24 (Fase D): [~] auditoria estatica/documental entregue em `doc/VERIFICACAO-FINAL.md`; aceite do produto aguarda comandos e verificacao operacional.

## 2. O que foi feito na Fase D
- Auditados os 13 itens originais do MVP, fluxo ponta a ponta, modelo de dados, seguranca, builds/testes, privacidade, acessibilidade, documentacao e acoes manuais em `doc/VERIFICACAO-FINAL.md`. Cada item tem estado VERIFICADO/PARCIAL/PENDENTE e evidencia/limite.
- Busca estatica nao encontrou literais de colecoes canonicas em chamadas `.collection()`/`.doc()` no codigo `lib/`; nomes estao em `FirestoreCollections`. Regras foram inspecionadas para escopo de leitura e default-deny; o Emulator nao executou.
- `android/app/google-services.json` deixou de ser rastreado, foi adicionado ao `.gitignore` e sua copia local foi preservada. README explica que o FlutterFire gera configuracao local. `lib/firebase_options.dart` ja era ignorado.
- D-022 em `doc/DECISIONS.md` documenta configuracao Firebase local e diferenca entre chave publica cliente e segredo servidor.
- `doc/PLAN.md` e `doc/HANDOFF.md` registram o estado da Fase D.
- Commits desta fase: `cc43011 fix: manter configuracao Firebase fora do Git`; `38379a2 docs: verificar estado final do MVP`.

## 3. Decisoes e divergencias
- D-022: configuracoes Firebase geradas ficam locais/ignoradas; clones novos devem executar `flutterfire configure --project=olharurbano-e9203`. Nenhum historico Git foi reescrito.
- `google-services.json` contem chave publica de cliente Firebase, nao segredo de servidor, e esteve em commits anteriores. A chave deve ter restricoes adequadas no Console; limpeza integral do historico requer operacao coordenada caso a politica exija.
- `doc/documentacao-consolidada.md` ainda contem material historico React/Vite e trechos de modelo anteriores; a atualizacao integral exige revisao documental ampla.

## 4. Estado tecnico atual
- `git diff --check`: passou. `node --check firebase/tests/firestore.rules.test.js` e `node --check tools/migrate_firestore.js`: passaram.
- `flutter analyze`, `flutter test`, `flutter build web` e build do painel nao iniciaram: `flutter` nao encontrado no PATH; `C:\Users\brend\Desktop\flutter\bin\flutter.bat` nao existe. Sem total de testes aprovado.
- `npm.cmd run test:rules` em `firebase/` falhou antes do Emulator com `spawn java ENOENT`. Nenhum dos 16 testes de regras foi executado.
- Existem 45 casos Flutter em 20 arquivos e 16 casos Emulator em um arquivo, segundo contagem estatica; nenhum resultado de execucao e inferido dessa contagem.
- Colecoes canonicas: `users`, `occurrences`, `works`, `categories`, `statuses`, `supports`, `road_blocks`, `notifications`, `audit_logs`, `reports`. Principais campos de ocorrencia incluem `userId`, `categoryId`, `descricao`, `photoUrl?`, `impacto`, `lat`, `lng`, `bairro`, `status`, `visivel`, `apoiosCount`, `criadoEm`, `atualizadoEm`. Roles: `citizen`, `manager`, `admin`.
- Padrao segue `StatefulWidget`/`setState`, `StreamBuilder` e Firebase injetavel. Variaveis Cloudinary: `CLOUDINARY_CLOUD_NAME` e `CLOUDINARY_UPLOAD_PRESET`; nenhum API secret no cliente.
- A busca nos arquivos atualmente rastreados nao encontrou literal de API key Firebase nem atribuicao de segredo Cloudinary. Configuracao Firebase gerada esta fora do indice atual, mas permanece no historico anterior como arquivo cliente publico.

## 5. Problemas e riscos em aberto
- Aceite ponta a ponta nao confirmado em execucao. Faltam Flutter/Dart, JDK e configuracao de servicos.
- Restricoes da chave Firebase, login e Firestore devem ser conferidos no Console. Nenhum deploy foi feito.
- TalkBack, VoiceOver, teclado fisico, texto a 200%, contraste em dispositivos e usabilidade com participantes ainda nao foram verificados por humanos.
- Documentacao consolidada historica pode conflitar com o codigo atual; a divergencia esta listada no relatorio final.
- Alteracoes locais preexistentes do usuario em Dart e `doc/figma/` foram preservadas e ficaram fora dos commits desta fase.

## 6. Acoes manuais pendentes
1. Disponibilizar Flutter 3.50.1/Dart 3.14 e executar `dart format` nos arquivos alterados, `flutter analyze`, `flutter test`, `flutter build web` e `flutter build web --target=lib/admin/main_admin.dart --output=build/web-admin`.
2. Disponibilizar JDK 17 (minimo 11 compativel com Firebase CLI) e executar `cd firebase; npm.cmd run test:rules`; corrigir falhas reais.
3. Revisar restricoes de chaves Firebase, habilitar Authentication/Firestore e criar primeiro perfil `manager`/`admin` por processo autorizado.
4. Revisar e, apos testes, publicar regras/indices com `npx --prefix firebase firebase deploy --only firestore --project olharurbano-e9203`.
5. Configurar FlutterFire em clones novos; configurar preset Cloudinary unsigned com `CLOUDINARY_CLOUD_NAME` e `CLOUDINARY_UPLOAD_PRESET`.
6. Substituir placeholders de logo/mascote e executar os checklists de acessibilidade, usabilidade, retencao e consentimento institucional.
7. Se a politica tratar a chave publica de cliente do historico como material a remover, avaliar restricao/rotacao e limpeza coordenada do historico Git.

## 7. Proximo passo exato
Executar os comandos e validacoes manuais listados em `doc/VERIFICACAO-FINAL.md` quando Flutter/Dart, JDK e servicos estiverem configurados; corrigir apenas defeitos confirmados e registrar os resultados. Nenhuma outra fase foi iniciada.

## 8. Prompt de retomada
Continue a auditoria final do Olhar Urbano. Leia `AGENTS.md`, `doc/HANDOFF.md`, `doc/PLAN.md`, `doc/DECISIONS.md`, `doc/documentacao-consolidada.md` e `doc/VERIFICACAO-FINAL.md`. Flutter/Dart nao estavam disponiveis e o Emulator falhou antes de iniciar por falta de Java; execute os comandos listados no relatorio e nao declare aceite sem resultados reais. Preserve alteracoes locais do usuario em Dart e `doc/figma/`. Nenhum deploy foi realizado.
