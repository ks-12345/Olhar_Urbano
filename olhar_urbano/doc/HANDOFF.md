## HANDOFF: Etapa 6 — Impacto implementada; validação pendente
**Data:** 02/12/2026. Etapas anteriores: commits `34c6957 test: ampliar cobertura de modelos e widgets`, `233ac26 docs: adicionar roteiro de usabilidade` e `68ea32d docs: atualizar README e manual operacional`. Flutter/Dart não estão disponíveis no PATH deste ambiente; a validação desta etapa ainda precisa ser executada localmente.

### 1. Progresso das 22 tarefas

- Tarefa 1 — [x] contrato e migração implementados conforme handoff anterior; migração remota não foi executada nesta sessão.
- Tarefa 2 — [x] roles `citizen`, `manager`, `admin` e prevenção de autopromoção implementadas.
- Tarefa 3 — [~] regras versionadas; publicação e execução no Emulator pendentes.
- Tarefa 4 — [~] índices e testes de regras versionados; execução no Emulator pendente.
- Tarefa 5 — [x] envio de foto opcional via Cloudinary implementado; preset e credenciais de execução dependem de configuração manual.
- Tarefa 6 — [x] impacto implementado.
- Tarefa 7 — [x] aviso de relato comunitário implementado.
- Tarefa 8 — [x] pontos positivos implementados em `occurrences`.
- Tarefa 9 — [x] apoio determinístico e contador transacional implementados; validação no Emulator pendente.
- Tarefa 10 — [x] filtros implementados; consulta cidadã continua limitada às 500 ocorrências visíveis mais recentes conforme D-011.
- Tarefa 11 — [x] consulta de obras/interdições e cadastro de gestão implementados; geometria de trecho permanece fora do MVP.
- Tarefa 12 — [x] notificações internas implementadas; sem push.
- Tarefa 13 — [x] privacidade mínima implementada; não há relato anônimo.
- Tarefa 14 — [x] indicadores implementados; custo crescente de leitura permanece documentado em D-017.
- Tarefa 15 — [x] denúncia, moderação e auditoria implementadas; regras não foram validadas no Emulator nesta sessão.
- Tarefa 16 — [x] painel institucional implementado; operação real exige configuração e conta elevada.
- Tarefa 17 — [~] melhorias de acessibilidade presentes no código e documentação local; validação final Flutter/leitor de tela não confirmada nesta sessão.
- Tarefa 18 — [~] alternativa textual ao mapa presente; testes específicos existentes, mas não executados nesta sessão.
- Tarefa 19 — [~] `doc/acessibilidade.md` presente como alteração local; conclusão/verificação da Etapa 4 não pôde ser confirmada pelo handoff de origem, que estava na Etapa 3.
- Tarefa 20 — [~] cobertura unitária/widget existente e ampliada com testes de conversão de modelos; teste de consulta pública por `visivel == true` acrescentado aos testes do Emulator. Flutter e Emulator não executaram nesta sessão.
- Tarefa 21 — [x] roteiro de usabilidade criado em `doc/roteiro-usabilidade.md`; recrutamento e sessões são ações manuais.
- Tarefa 22 — [x] README operacional e manual cidadão/gestor criados/atualizados.

### 2. Trabalho desta etapa

- **Etapa 6 — Impacto:** confirmada a decisão D-009 em `doc/DECISIONS.md`: valores `baixo`, `medio` e `alto` no campo `occurrences.impacto`; a escala não está definida no documento consolidado, então essa decisão existente é a referência. O formulário já exigia seleção e o serviço/modelo já persistiam/validavam o campo antes desta etapa.
- Centralizada a tradução de impacto para `Baixo`, `Médio` e `Alto` em `lib/utils/helpers.dart`; mapa e perfil apresentam os rótulos legíveis. Documentos antigos sem `impacto` continuam convertidos para `null` pelo modelo.
- Adicionados testes sem Firebase real para persistência/rejeição no serviço (`test/occurrence_service_test.dart`), detalhe do mapa (`test/map_filters_support_widget_test.dart`) e leitura legada sem impacto (`test/model_contract_test.dart`). O teste de widget já existente cobre seleção no formulário e gravação do valor.
- Arquivos alterados: `lib/utils/helpers.dart`, `lib/screens/map/map_page.dart`, `lib/screens/profile/profile_page.dart`, `test/occurrence_service_test.dart`, `test/map_filters_support_widget_test.dart`, `test/model_contract_test.dart`.

- **Tarefa 20:** adicionados `test/model_contract_test.dart` para conversão de `Occurrence`/`Work`, `test/map_filters_support_widget_test.dart` para filtro e apoio pela interface e uma verificação de consulta pública visível mais rejeição de consulta irrestrita em `firebase/tests/firestore.rules.test.js`. Nenhuma regra ou índice foi alterado. A suíte Flutter existente também contém testes para formulário válido/inválido, Cloudinary, denúncia, indicadores, contraste, lista/mapa, login por papel do painel, obra/interdição e mudança de status com auditoria/notificação. Não foi possível executar a suíte nesta sessão.
- **Tarefa 21:** criado `doc/roteiro-usabilidade.md` com perfis, tarefas cidadãs/gestor, métricas, tabela de registro e resumo de consentimento.
- **Tarefa 22:** atualizado `README.md` com pré-requisitos, Firebase/FlutterFire, Cloudinary, Emulator, execução, migração, deploy, checklist de Console e ações manuais; criado `doc/manual.md` para cidadão e gestor.
- Este handoff substitui o estado anterior, que ainda indicava Etapa 3.

### 3. Decisões e divergências

- Não houve alteração em regras ou índices nesta etapa. A publicação continua pendente devido a mudanças anteriores, conforme D-018/D-019.
- D-014 permanece: testes de regra não são considerados aprovados sem execução no Emulator.
- O caminho Flutter fornecido (`C:\Users\brend\Desktop\flutter\bin\flutter.bat`) não existe neste ambiente, embora tenha sido verificado. Não migrei para `material_ui`.
- O handoff anterior não documentava a conclusão da Etapa 4. Por isso tarefas 17–19 ficam parciais até uma validação de acessibilidade e uma conferência do histórico dessa etapa.

### 4. Validação técnica observada nesta sessão

- `dart format`, `flutter analyze` e `flutter test`: **não executados** — `dart` e `flutter` não foram encontrados no PATH (`where.exe` também não localizou executáveis). Resultado histórico não valida as mudanças atuais. `git diff --check` passou.
- `npm.cmd run test:rules` em `firebase/`: **falhou antes de executar os testes**, exit code 1, com `spawn java ENOENT` / JDK ausente no PATH. O CLI também emitiu aviso de propriedade `flutter` desconhecida no `firebase.json`, arquivo que já tinha alteração local e foi preservado.
- A integração com Emulator, logo, permanece pendente. Não foi executado build Web nesta sessão.
- Modelo: Flutter com `StatefulWidget`/`setState`, `StreamBuilder`, serviços injetados e fakes (`fake_cloud_firestore`, `firebase_auth_mocks`). Não há Firebase real nos testes Flutter.
- Roles: `citizen`, `manager`, `admin`. Coleções e campos canônicos estão listados em README e D-016; `lib/utils/firestore_collections.dart` centraliza os nomes.

### 5. Critérios finais de aceite

- Fluxos das 22 tarefas: implementados em código/documentação segundo estado acima; tarefas 3–4 e 17–20 seguem parciais por validações pendentes.
- Contrato único de dados: documentado e centralizado conforme commits anteriores; não foi possível executar uma nova checagem global nesta sessão.
- Regras e índices versionados: sim, segundo handoff anterior; **testes no Emulator não passaram nem foram executados** nesta sessão.
- `flutter analyze` sem erros/avisos e `flutter test` verde: **não verificado** nesta sessão; portanto critério pendente.
- Fluxo ponta a ponta cidadão → foto/ocorrência → apoio → status pelo gestor → notificação/auditoria: implementado por componentes conforme testes existentes e logs atômicos, mas **não validado ponta a ponta contra Firebase/Emulator nesta sessão**.

### 6. Problemas, riscos e ações manuais

1. Disponibilizar Flutter 3.50.1/Dart 3.14.0 no ambiente e executar na raiz do app: `flutter analyze` e `flutter test`.
2. Disponibilizar JDK 11+ no `PATH`; em `firebase/`, executar `npm.cmd install` (se necessário) e `npm.cmd run test:rules`. Corrigir eventuais falhas reveladas; não houve mudança de regras nesta etapa.
3. Publicar as regras/índices previamente alterados para `olharurbano-e9203` após a validação: `npx --prefix firebase firebase deploy --only firestore --project olharurbano-e9203`.
4. Rodar FlutterFire configure, criar preset unsigned Cloudinary e primeiro perfil de gestão conforme README.
5. Realizar sessões de usabilidade; revisar consentimento com a orientação e definir contato/prazo de retenção antes de recrutamento formal.
6. Confirmar a validação da Etapa 4 (leitor de tela, foco e contraste) e fechar tarefas 17–19.
7. Avaliar retenção de contas, relatos, fotos e notificações; custo dos indicadores aumenta com o volume.

### 7. Estado do workspace e commits

Há alterações preexistentes fora desta entrega em Gradle, `firebase.json`, painel/mapa/tema, registrants de plataformas, `pubspec.lock`, `android/app/google-services.json`, `doc/acessibilidade.md`, `test/map_text_alternative_test.dart` e `manual.md` na raiz do repositório pai. Foram preservadas e não incluídas nos commits da Etapa 5. Não altere `firebase/package.json`/lock sem aviso. Os commits desta etapa usaram arquivos explicitamente selecionados; não usar `git add -A` nem `git commit -a`.

### 8. Próximo passo exato

Disponibilizar Flutter/Dart e, na raiz `olhar_urbano/`, executar `dart format lib/utils/helpers.dart lib/screens/map/map_page.dart lib/screens/profile/profile_page.dart test/model_contract_test.dart test/occurrence_service_test.dart test/map_filters_support_widget_test.dart`, `flutter analyze` e `flutter test`. Corrigir falhas reveladas e atualizar este handoff com os resultados. Depois, revisar o status da Etapa 4. Nenhuma regra ou índice foi alterado na Etapa 6.

### 9. Prompt de retomada

Você está continuando o Olhar Urbano. Leia `AGENTS.md`, `doc/HANDOFF.md`, `doc/PLAN.md`, `doc/DECISIONS.md` e `doc/documentacao-consolidada.md`. Preserve alterações locais. Primeiro disponibilize Flutter/Dart e valide as alterações pendentes desta sessão com `dart format lib/main.dart`, `flutter analyze` e `flutter test`. O formulário usa Google Places, Geoapify ou Photon para sugestões, Nominatim para bairro reverso e Cloudinary para foto única (`photoUrl`). Veja D-020 e o plano desta melhoria. Depois revisite pendências da Etapa 4 e Emulator. Não faça commit sem instrução; selecione arquivos explicitamente se autorizado.

### Continuidade adicional — busca e fotos (02/12/2026)

- Atualizado `doc/PLAN.md` com diagnóstico, tarefas, riscos e critérios para a melhoria de localização/fotos.
- Implementada classificação visual de sugestões de endereço e estabelecimento, captura de bairro fornecido por Geoapify/Photon, fallback reverso Nominatim e proteção contra resultados geocodificados atrasados. Edição manual do endereço invalida coordenadas e bairro anteriores.
- Fotos já existentes permanecem com seleção câmera/galeria, compressão, prévia, remoção, progresso e Cloudinary unsigned. D-020 registra por que o campo continua singular para compatibilidade com regras e site.
- `flutter analyze`, `flutter test` e `dart format lib/main.dart` foram tentados e não iniciaram: executáveis não encontrados no PATH. `git diff --check` foi a verificação disponível.
