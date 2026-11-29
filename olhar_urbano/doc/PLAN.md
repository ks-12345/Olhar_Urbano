# Plano de execução do MVP

## Diagnóstico (Etapa 0)

### Estrutura e padrão atual

- `lib/main.dart`: inicialização do Firebase, navegação por `IndexedStack`, tela de cadastro de ocorrência e geocodificação.
- `lib/screens/`: telas de autenticação, mapa, perfil e obras; elas consultam o Firestore diretamente com `StreamBuilder`.
- `lib/models/`: modelos imutáveis para ocorrência e obra.
- `lib/services/`: serviços de autenticação, ocorrência, armazenamento e Firebase; no estado inicial, somente `screens/auth/auth_service.dart` é efetivamente usado pelo fluxo de autenticação.
- `lib/utils/helpers.dart`: conversões de valores Firestore e apresentação de status/categorias.
- State management: estado local com `StatefulWidget`/`setState`, dados reativos com `StreamBuilder`; não será introduzido outro padrão.

### Inventário do Firestore no código inicial

| Coleção atual | Campos usados | Contrato documentado | Ação da Etapa 1 |
| --- | --- | --- | --- |
| `users` | `uid`, `nome`, `email`, `tipo`, `criadoEm`, `ativo` | `nome`, `email`, `role`, `fcmToken?`, `criadoEm` | trocar `tipo` por `role`; não gravar `uid`/`ativo` no novo contrato |
| `ocorrencias` | `categoria`, `descricao`, `endereco`, `latitude`, `longitude`, `usuarioId`, `status`, `criadoEm` | `userId`, `categoryId`, `descricao`, `photoUrl?`, `lat`, `lng`, `bairro`, `status`, `visivel`, `previsaoResolucao?`, `criadoEm`, `atualizadoEm` | migrar para `occurrences` e refatorar consumidores |
| `obras` | `titulo`, `descricao`, `endereco`, `status`, `latitude`, `longitude`, `previsao`, `criadoEm` | `works`: `titulo`, `descricao`, `lat`, `lng`, `periodo`, `status`, `criadoPor`, `criadoEm` | migrar para `works`; manter `endereco` como extensão de apresentação documentada nesta decisão |
| — | — | `categories`, `statuses`, `supports`, `road_blocks`, `notifications` | previstos no contrato; somente regras/índices nesta etapa quando aplicável |

Status inicial do app: `aberta`/`andamento`/`resolvida`; status documentados para ocorrências: `registrada`, `em_analise`, `em_andamento`, `resolvida`.

### Validação inicial — 29/11/2026

O Flutter 3.50.1 e o Dart 3.14.0 estão disponíveis neste ambiente. Antes das alterações desta retomada:

```powershell
flutter pub get # concluído com sucesso
flutter analyze # 9 itens preexistentes
flutter test # 1 teste, 1 falha preexistente
```

O `flutter analyze` reportou 8 informações de depreciação em `package:flutter/material.dart` sugerindo `material_ui` e 1 warning de import não usado em `test/widget_test.dart`. A migração para `material_ui` fica fora do escopo; o import não usado deve ser corrigido ao alterar o teste. O `flutter test` falhou no único caso, `App starts smoke test`, com `[core/no-app] No Firebase App '[DEFAULT]' has been created`, pois `MapPage`, `WorksPage` e `ProfilePage` acessavam instâncias Firebase na construção. Não se deve mascarar isso com uma inicialização Firebase falsa no teste; a correção prevista é injeção de dependência e fakes.

### Validação da Etapa 1 — 29/11/2026

- `flutter pub get`, `flutter analyze` e `flutter test` não puderam ser executados nesta sessão: o comando `flutter` (e também `dart`) não está no `PATH` disponível para o agente.
- `node --check tools/migrate_firestore.js` e `node --check firebase/tests/firestore.rules.test.js` passaram.
- `npm.cmd run test:rules` iniciou o Firebase Emulator, mas falhou antes de executar os testes porque o ambiente possui apenas Java 8; a versão atual do `firebase-tools` requer JDK 11 ou superior. Também houve falhas não fatais de rede/autenticação do Firebase CLI neste sandbox.
- Após corrigir o ambiente, executar `flutter pub get` para resolver `fake_cloud_firestore` e `firebase_auth_mocks`, seguido de `flutter analyze`, `flutter test` e `npm.cmd run test:rules` em `firebase/`.

## Plano das 22 tarefas

| # | Etapa | Tarefa e ordem | Arquivos principais previstos | Riscos |
| --- | --- | --- | --- | --- |
| 1 | 1 | Consolidar o contrato Firebase (`users`, `occurrences`, `works`) e criar migração dos dados legados | `lib/models/*`, telas, serviços, `tools/migrate_firestore.js`, documentação | Dados remotos legados exigem credenciais administrativas para migração real |
| 2 | 1 | Aplicar roles `citizen`, `manager`, `admin` e impedir autopromoção | serviço de auth, regras, migração | Perfis já existentes possuem `tipo` e precisam ser convertidos |
| 3 | 1 | Versionar regras do Firestore e configuração do Firebase | `firebase/firestore.rules`, `firebase.json` | Regras dependem de publicação manual no Firebase Console |
| 4 | 1 | Versionar índices e testes das regras no Emulator | `firebase/firestore.indexes.json`, `firebase/tests/*`, `package.json` | Emulator/Node podem não estar disponíveis neste ambiente |
| 5 | 2 | Envio seguro de fotos ao Cloudinary e URL em ocorrências | serviço/tela de fotos, `.env.example` | Preset Cloudinary exige configuração manual; nenhuma chave secreta no app |
| 6 | 2 | Capturar e persistir impacto da ocorrência | modelo, formulário, regras | Escala de impacto precisa seguir a decisão mínima documentada |
| 7 | 2 | Exibir aviso de relato comunitário | tela de cadastro/detalhes | Linguagem deve deixar claro que não há verificação oficial |
| 8 | 2 | Criar fluxo de pontos positivos | modelos, formulário, mapa, regras | Definir representação compatível com o contrato único |
| 9 | 2 | Implementar apoio único por usuário | `supports`, serviços/telas, regras | Contagem não pode ser campo editável |
| 10 | 2 | Implementar filtros de categoria, status, bairro e período | mapa, consultas, índices | Consultas compostas podem demandar índices extras |
| 11 | 2 | Exibir obras e cadastrar estrutura de interdições | modelos/telas, regras | Interdição por trecho continua decisão futura da documentação |
| 12 | 2 | Notificações internas por atualização de status | `notifications`, telas, regras | Sem push/Cloud Functions; criação ocorrerá no painel futuro |
| 13 | 2 | Privacidade mínima e aviso de uso | telas, documentação, regras | Evitar qualquer exposição pública de dados pessoais |
| 14 | 3 | Indicadores públicos agregados | consultas/telas públicas | Fórmulas e custo de consultas exigem cuidado no plano Spark |
| 15 | 3 | Moderação e trilha de auditoria | regras, modelos, painel | Fluxos e coleções de auditoria precisam ser explicitados antes de escrever |
| 16 | 3 | Painel institucional web | app web, autenticação, regras | Depende de variáveis Firebase e perfis `manager`/`admin` manuais |
| 17 | 4 | Melhorias gerais de acessibilidade | widgets e semântica | Validar leitor de tela, contraste e foco sem quebrar mapa |
| 18 | 4 | Alternativa textual acessível ao mapa | tela/listagem de ocorrências | Deve refletir filtros e estado de carregamento/erro |
| 19 | 4 | Documentar acessibilidade | `doc/acessibilidade.md` | Critérios técnicos ainda parcialmente a definir no TCC |
| 20 | 5 | Ampliar testes unitários, widget e integração | `test/`, testes do Emulator | Firebase/Flutter tooling deve estar disponível |
| 21 | 5 | Roteiro de testes de usabilidade | `doc/` | Recrutamento e execução são ações manuais do grupo |
| 22 | 5 | Atualizar README e manual operacional | `README.md`, `doc/` | Manter ações manuais e variáveis sem credenciais |

## Dependências e riscos transversais

- A documentação consolidada e os documentos de continuidade ficam em `doc/`; referências antigas a `docs/` foram removidas do `AGENTS.md`.
- A raiz Git é `C:/Users/brend/Desktop/Olhar_Urbano`, enquanto este app é o subdiretório `olhar_urbano`. Há alterações pré-existentes fora do escopo no repositório pai, que não serão incluídas em commits.
- A publicação de regras, a criação de categorias e perfis elevados e a execução de migração remota exigem acesso ao Firebase Console/credenciais fora deste ambiente.
