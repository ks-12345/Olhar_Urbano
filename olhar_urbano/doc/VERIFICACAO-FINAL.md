# Verificacao final do Olhar Urbano (Fase D)

**Data:** 03/12/2026.

## Como interpretar

- **VERIFICADO:** evidencia executada nesta sessao ou inspeccionada diretamente; o tipo de evidencia fica indicado.
- **PARCIAL:** implementacao/documentacao encontrada, mas falta execucao, ambiente ou confirmacao operacional.
- **PENDENTE:** nao foi possivel confirmar o requisito.

Esta auditoria nao substitui `flutter analyze`, testes Flutter, builds Web ou Emulator. Flutter/Dart e Java nao estao disponiveis no ambiente.

## 1. Treze pendencias originais do MVP

| Pendencia | Estado | Evidencia e limite |
| --- | --- | --- |
| Fotos | PARCIAL | `CloudinaryService` valida preset, HTTPS, URL Cloudinary e limite de 5 MB; `test/cloudinary_service_test.dart` existe. Upload real/preset nao foi exercitado. |
| Impacto | PARCIAL | Campo e validacao estao em `OccurrenceService`/modelo; `test/occurrence_service_test.dart` cobre valores validos e invalidos, mas nao foi executado. |
| Pontos positivos | PARCIAL | Modelo identifica `pontos_positivos` e mapa/lista tem apresentacao correspondente; testes Flutter pendentes. |
| Apoios | PARCIAL | `SupportService` usa transacao e ID deterministico; regras e testes de service/widget cobrem duplicidade, sem execucao do Emulator/Flutter. |
| Filtros | PARCIAL | `OccurrenceFilters` combina categoria, status, bairro e periodo; testes unitarios/widget existem e nao foram executados. |
| Indicadores | PARCIAL | Service agrega ocorrencias visiveis e tela trata estados; testes de service/widget existem, nao executados. |
| Painel | PARCIAL | Entry point institucional, roles e operacoes estao no codigo; testes widget existem, mas nao foram executados nem houve build Web. |
| Moderacao e auditoria | PARCIAL | Services e regras exigem auditoria nas mudancas administrativas; testes de regra/widget existem, Emulator indisponivel. |
| Roles | PARCIAL | Cadastro cria `citizen`; regras limitam criacao de perfil e impedem alteracao de role pelo cidadao; Emulator nao executado. |
| Interdicoes | PARCIAL | Modelo, consultas e cadastro de gestao existem; testes e build nao foram executados. |
| Privacidade | PARCIAL | Regras restringem colecoes privadas e telas publicas inspecionadas nao exibem nome/e-mail/UID; nao houve teste em runtime. Politica institucional de retencao segue pendente. |
| Acessibilidade | PARCIAL | Semantics, lista alternativa e testes estao no codigo; testes Flutter e validacao humana com TalkBack/VoiceOver/teclado nao foram feitos. Ver `doc/acessibilidade.md`. |
| Aviso comunitario | PARCIAL | Aviso de que relatos/apoios nao sao verificacao oficial esta no detalhe do mapa; teste Flutter nao executado. |

## 2. Fluxo ponta a ponta

**PARCIAL.** Existem componentes para cadastro de relato com foto opcional e impacto, mapa/lista, apoio, painel de status, notificacao e auditoria. Testes isolados Flutter e regras cobrem partes do fluxo. O fluxo completo nao foi executado contra Firebase/Cloudinary: Flutter e Java estao ausentes, e o preset Cloudinary e a conta de gestao dependem de configuracao externa.

## 3. Modelo de dados unico

**PARCIAL (inspecao estatica).** `lib/utils/firestore_collections.dart` centraliza os nomes usados em `lib/`; a busca estatica nao encontrou chamadas `.collection('nome')`/`.doc('nome')` com nomes de colecao canonicos fora desse arquivo. `test/firestore_collections_test.dart` verifica a relacao entre codigo, regras e testes, mas nao foi executado. Regras e testes do Emulator declaram explicitamente os caminhos Firestore.

O modelo no codigo usa `users`, `categories`, `statuses`, `occurrences`, `supports`, `works`, `road_blocks`, `notifications`, `reports` e `audit_logs`. Campos principais de ocorrencia incluem `userId`, `categoryId`, `descricao`, `photoUrl?`, `impacto`, `lat`, `lng`, `bairro`, `status`, `visivel`, `apoiosCount`, `criadoEm` e `atualizadoEm`. A documentacao consolidada ainda inclui trechos historicos de React/Firebase e descricoes de schema que podem divergir do app atual; comparar/atualizar esses trechos exige revisao documental ampla.

## 4. Seguranca

**PARCIAL.** Inspecao estatica confirmou ausencia de regra abrangente permissiva (sem match curinga final), leitura de `users`, `supports`, `reports`, `notifications` e `audit_logs` limitada por identidade/role e criacao de perfil proprio restrita a `citizen`. A verificacao automatizada das regras nao executou no Emulator.

No estado versionado apos esta tarefa, `lib/firebase_options.dart` e `android/app/google-services.json` ficam fora do Git; a busca nos arquivos rastreados nao encontrou literal de API key Firebase nem atribuicao de segredo Cloudinary. `google-services.json` foi removido do indice, preservando o arquivo local, e adicionado ao `.gitignore`. O arquivo contem configuracao cliente Firebase (chave publica, nao segredo de servidor) e ja aparece no historico Git anterior; restricoes de API devem ser conferidas no Console. Nenhum API secret Cloudinary e usado pelo cliente; apenas nome de cloud e preset unsigned via `--dart-define`.

## 5. Analise, testes, builds e Emulator

| Comando | Estado | Resultado observado |
| --- | --- | --- |
| `flutter analyze` | PENDENTE | Nao iniciou: `flutter` nao encontrado no PATH. |
| `flutter test` | PENDENTE | Nao iniciou pelo mesmo motivo; nenhum total de testes aprovados pode ser informado. |
| `flutter build web` (app) | PENDENTE | Nao iniciou pelo mesmo motivo. |
| `flutter build web --target=lib/admin/main_admin.dart --output=build/web-admin` | PENDENTE | Nao iniciou pelo mesmo motivo. |
| `cd firebase; npm.cmd run test:rules` | PENDENTE | Tentativa falhou antes de iniciar o Emulator: `spawn java ENOENT`. |
| `node --check firebase/tests/firestore.rules.test.js` | VERIFICADO | Passou sem erro. |
| `node --check tools/migrate_firestore.js` | VERIFICADO | Passou sem erro. |
| `git diff --check` | VERIFICADO | Passou; avisos de conversao CRLF nao sao erros. |

## 6. Privacidade em telas publicas

**PARCIAL (inspecao estatica).** Inspecao de mapa, indicadores, obras e home nao encontrou interpolacao de nome, e-mail ou UID em texto de telas publicas. As regras de `occurrences` permitem leitura publica apenas quando `visivel == true`; o autor pode ler o proprio relato. Nao foi feita verificacao com dados de producao nem teste automatizado em runtime.

## 7. Acessibilidade

**PARCIAL.** Testes automatizados previstos/codificados cobrem contraste, labels/alvos, escala de texto, fluxo de foco/teclado e lista do mapa, mas `flutter test` nao rodou. TalkBack, VoiceOver, teclado fisico, foco em dispositivo e ampliacao a 200% dependem de validacao humana ainda pendente.

## 8. Documentacao

**PARCIAL.** Foram encontrados `README.md`, `doc/manual.md`, `doc/DECISIONS.md`, `doc/privacidade.md`, `doc/acessibilidade.md`, `doc/identidade-visual.md` e `doc/roteiro-usabilidade.md`. README/manual cobrem setup, execucao, Emulator, migracao, deploy e acoes manuais. A documentacao consolidada preserva material de planejamento antigo (inclusive React/Vite e descricoes de dados anteriores); nao foi reescrita integralmente. Esta auditoria e a decisao D-022 registram a configuracao Firebase local ignorada pelo Git.

## 9. Acoes manuais pendentes e limitacoes

1. Instalar/disponibilizar Flutter 3.50.1/Dart 3.14 e executar `dart format` nos arquivos alterados, `flutter analyze`, `flutter test`, `flutter build web` e `flutter build web --target=lib/admin/main_admin.dart --output=build/web-admin`. Corrigir e registrar resultados reais.
2. Disponibilizar JDK 17 (ou minimo 11 compativel com Firebase CLI) e executar `cd firebase; npm.cmd run test:rules`; corrigir falhas reportadas pelo Emulator.
3. No Firebase Console, revisar restricoes das chaves publicas de cliente e habilitar Authentication/Firestore; criar o primeiro `manager`/`admin` por processo autorizado.
4. Revisar regras/indices e, depois dos testes, publicar com `npx --prefix firebase firebase deploy --only firestore --project olharurbano-e9203`. Nenhum deploy foi feito nesta auditoria.
5. Configurar `flutterfire configure --project=olharurbano-e9203` em clones/plataformas novas; manter os arquivos gerados fora do Git.
6. Configurar preset Cloudinary unsigned e fornecer `CLOUDINARY_CLOUD_NAME` e `CLOUDINARY_UPLOAD_PRESET`; nunca usar API secret no app.
7. Substituir placeholders de logo/mascote conforme `doc/identidade-visual.md`.
8. Fazer validacao manual de acessibilidade, revisar retencao/consentimento institucional e executar o roteiro de usabilidade em ambiente isolado.
9. A API key Firebase de cliente esteve em `google-services.json` de commits antigos. Ela nao e segredo de servidor; se a politica do projeto exigir remocao integral do historico, restringir/rotacionar a chave no Console e planejar limpeza de historico Git em operacao coordenada.

**Conclusao:** a auditoria documental e estatica da Fase D foi registrada. O aceite final do produto permanece pendente ate os comandos Flutter, testes de regras e fluxo ponta a ponta serem executados em ambiente configurado.
