## HANDOFF: Etapa 2 concluída (validações pendentes)
**Data/hora e último commit de implementação:** 29/11/2026, `50a3615 feat: informar uso e privacidade no cadastro`. O handoff será registrado em seguida no commit `docs: handoff etapa 2`.

### 1. Progresso

- Tarefa 1 — [x] implementação e validação Flutter anterior informada pela usuária; [~] validação das regras no Emulator pendente.
- Tarefa 2 — [x] roles implementados e validação Flutter anterior informada pela usuária; [~] validação das regras no Emulator pendente.
- Tarefa 3 — [x] configuração/regras versionadas e validação Flutter anterior informada pela usuária; [~] publicação e execução no Emulator pendentes.
- Tarefa 4 — [x] índices/testes versionados e validação Flutter anterior informada pela usuária; [~] execução dos testes no Emulator pendente.
- [~] 5. Fotos Cloudinary: upload opcional unsigned implementado; falta configurar o preset/cloud name e validar regras no Emulator.
- [~] 6. Impacto: campo obrigatório, persistido e exibido; análise final pela CLI e validação no Emulator pendentes.
- [~] 7. Aviso de relato comunitário: aviso visível no formulário e nos detalhes; análise final pela CLI pendente.
- [~] 8. Pontos positivos: criação, marcador próprio, detalhes e lista do autor implementados; validação final das regras pendente.
- [~] 9. Apoios: documento determinístico, transação, contador e testes implementados; execução das regras no Emulator pendente.
- [~] 10. Filtros: filtros no mapa e perfil, estados e índices implementados; análise final pela CLI pendente.
- [~] 11. Interdições: leitura pública, lista e marcador quando há coordenadas implementados; cadastro permanece para o painel da Etapa 3.
- [~] 12. Notificações internas: central, leitura pelo destinatário, marcação e contador implementados; criação permanece para o painel e validação das regras pendente.
- [~] 13. Privacidade: aviso no cadastro, aviso público e documentação implementados; análise final pela CLI pendente.
- [ ] 14. Indicadores públicos.
- [ ] 15. Moderação e auditoria.
- [ ] 16. Painel institucional web.
- [ ] 17. Acessibilidade geral.
- [ ] 18. Alternativa textual ao mapa.
- [ ] 19. Documentação de acessibilidade.
- [ ] 20. Testes finais unitários, widget e integração.
- [ ] 21. Roteiro de usabilidade.
- [~] 22. README atualizado com as ações manuais do Cloudinary e validação; manual final permanece para a Etapa 5.

### 2. O que foi feito nesta etapa

- Tarefa 5 — commit `fe720c8`: upload opcional de uma foto por ocorrência para Cloudinary, compressão JPEG, limite de 5 MB, progresso, seleção por câmera/galeria, remoção/troca, validação de URL, permissões Android/iOS, variáveis `--dart-define` e instrução para preset unsigned.
- Tarefa 6 — commit `75185f5`: escala obrigatória de impacto `baixo`, `medio` ou `alto`, persistida em `occurrences.impacto` e exibida nas telas do relato.
- Tarefa 7 — decisão registrada no commit `815287b`: aviso de que relatos e apoios comunitários não são verificação oficial, sem checkbox porque a documentação não exige ciência.
- Tarefa 8 — commit `d99d2d9`: pontos positivos em `occurrences`, usando `categoryId: pontos_positivos`, com marcador/ícone e identificação próprios e listagem no perfil.
- Tarefa 9 — commit `308ca02`: apoio com ID `occurrenceId_userId`, criação transacional com incremento de `apoiosCount`, sem leitura pública de `supports`, duplicidade bloqueada e testes de regras adicionados. Não há remoção de apoio nesta versão.
- Tarefa 10 — commit `306e6da`: filtros de categoria, status, bairro e período, ação para limpar e indicação de filtros ativos; índices versionados. Consultas limitadas às 500 ocorrências visíveis mais recentes e filtragem combinada no cliente.
- Tarefa 11 — commit `c88c53d`: modelo e leitura pública de `road_blocks`, lista com status/período e marcador quando existem coordenadas. Não foi criada interface de cadastro para gestores nesta etapa.
- Tarefa 12 — commit `972e6f0`: central privada de notificações in-app, marcação como lida e contador de não lidas. Não há push; criação de notificações fica para o painel.
- Tarefa 13 — commit `50a3615`: aviso de privacidade acessível no cadastro, tela pública sem identificação pessoal e [privacidade.md](./privacidade.md), incluindo dados, visibilidade, retenção e publicação.
- Os testes de regras cobrem foto/impacto, apoios e contador, notificações, dados pessoais, pontos positivos e interdições. Foram escritos, mas não executados no Emulator.
- A dependência Flutter para seleção e compressão de imagens foi adicionada. Não foi adicionado segredo; `.env.example` contém apenas nomes de variáveis.

### 3. Decisões tomadas

- D-008: uma foto opcional por ocorrência em `photoUrl`; Cloudinary unsigned, JPEG comprimido e máximo de 5 MB.
- D-009: impacto `baixo|medio|alto`; pontos positivos como categoria em `occurrences`; aviso comunitário sem checkbox.
- D-010: contador `apoiosCount` atualizado em transação com o documento determinístico em `supports`, sem leitura pública.
- D-011: filtros combinados no cliente sobre as 500 ocorrências visíveis mais recentes.
- D-012: interdições lidas/exibidas nesta etapa; cadastro e atualização pelo painel na Etapa 3.
- D-013: notificações privadas, sem push, criadas pelo painel; retenção automática não definida.
- D-014: testes de regras pendentes por falta de JDK 11+; não foi afirmado que o Emulator rodou. Comando manual: `cd firebase && npm.cmd run test:rules`.
- D-015: não há relato anônimo, pois a documentação não define esse fluxo.

### 4. Estado técnico atual

- Testes Flutter: o executor integrado executou os arquivos de teste do projeto após a última correção e formatação: **8 aprovados, 0 falhas**.
- `flutter analyze` e `flutter test` pela CLI não puderam ser executados nesta sessão porque `flutter` não está reconhecido no `PATH`. A ferramenta de diagnósticos do workspace não encontrou erros em `lib/` e `test/`. A validação anterior informada pela usuária registrou 7 infos de depreciação do Material, sem erros ou warnings; não foi feita migração para `material_ui`.
- Regras Firebase: `node --check firebase/tests/firestore.rules.test.js` passou e `firebase/firestore.indexes.json` foi validado como JSON. Os testes do Emulator não foram executados; o ambiente disponível tem Java 8 e requer JDK 11+.
- Padrões: `StatefulWidget`/`setState` e `StreamBuilder`; Firebase permanece injetável por construtor, sem acesso a `Firebase*.instance` em construtores ou `initState`.
- Coleções relevantes: `users`, `occurrences`, `supports`, `works`, `road_blocks`, `notifications`, `categories` e `statuses`. Roles: `citizen`, `manager`, `admin`.
- Campos adicionados/usados em `occurrences`: `visivel`, `photoUrl` opcional, `impacto`, `apoiosCount` e `categoryId: pontos_positivos`. `supports` usa `{occurrenceId}_{userId}`; notificações são consultáveis pelo destinatário; `road_blocks` são públicos para leitura.
- Variáveis sem segredos: `CLOUDINARY_CLOUD_NAME` e `CLOUDINARY_UPLOAD_PRESET`, fornecidas ao app por `--dart-define`.

### 5. Problemas e riscos em aberto

- As regras e índices ainda não foram publicados nem testados no Emulator; isso deve ocorrer antes de confiar em produção.
- O upload de fotos permanece indisponível até configurar um preset Cloudinary unsigned. O projeto não inclui API secret.
- Filtros aplicados no cliente cobrem somente as 500 ocorrências mais recentes; resultados anteriores ao limite não aparecem.
- O cadastro de interdições e a geração de notificações dependem do painel institucional da Etapa 3.
- Não há prazo institucional de retenção nem fluxo de exclusão automática definido para contas, relatos, fotos ou notificações.
- A CLI Flutter não está no `PATH`; o executor integrado de testes passou, mas o `flutter analyze` final precisa ser executado em um ambiente com Flutter.
- A raiz do repositório contém outras alterações/arquivos não versionados preexistentes fora do escopo desta etapa. Os commits foram limitados aos arquivos de `olhar_urbano`; não incluir nem limpar essas alterações.

### 6. Ações manuais pendentes

1. Instalar/configurar JDK 11+ e executar, a partir de `olhar_urbano`, `cd firebase && npm.cmd run test:rules`; registrar e corrigir eventuais falhas.
2. Em ambiente com Flutter disponível, executar na raiz do app `flutter analyze` e `flutter test`. Não migrar para `material_ui` por causa dos avisos conhecidos de depreciação.
3. Criar e revisar no Cloudinary um upload preset **unsigned**, definir formatos/limites e iniciar o app com `--dart-define=CLOUDINARY_CLOUD_NAME=... --dart-define=CLOUDINARY_UPLOAD_PRESET=...`.
4. Publicar regras e índices no projeto Firebase após validar no Emulator.
5. Criar/atribuir o primeiro perfil `manager`/`admin` pelo procedimento já documentado, sem habilitar autopromoção pelo app.

### 7. Próximo passo exato

Iniciar somente a **Etapa 3, tarefa 14: indicadores públicos**. Primeiro consultar o detalhamento da tarefa e a documentação consolidada, sem refazer tarefas 1–13. Em paralelo, resolver as ações manuais pendentes de validação Flutter e Emulator antes de publicar regras.

### 8. Prompt de retomada

Você está continuando um projeto Flutter/Firebase. Leia `doc/HANDOFF.md`, `doc/PLAN.md`, `doc/DECISIONS.md` e `doc/documentacao-consolidada.md`, depois continue a partir da tarefa 14 (indicadores públicos) sem refazer o que está marcado como concluído. Não inicie tarefas posteriores sem solicitação explícita.
