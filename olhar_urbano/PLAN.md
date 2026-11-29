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
| `ocorrencias` | `categoria`, `descricao`, `endereco`, `latitude`, `longitude`, `usuarioId`, `status`, `criadoEm` | `userId`, `categoryId`, `descricao`, `photoUrl?`, `lat`, `lng`, `bairro`, `status`, `previsaoResolucao?`, `criadoEm`, `atualizadoEm` | migrar para `occurrences` e refatorar consumidores |
| `obras` | `titulo`, `descricao`, `endereco`, `status`, `latitude`, `longitude`, `previsao`, `criadoEm` | `works`: `titulo`, `descricao`, `lat`, `lng`, `periodo`, `status`, `criadoPor`, `criadoEm` | migrar para `works`; manter `endereco` como extensão de apresentação documentada nesta decisão |
| — | — | `categories`, `statuses`, `supports`, `road_blocks`, `notifications` | previstos no contrato; somente regras/índices nesta etapa quando aplicável |

Status inicial do app: `aberta`/`andamento`/`resolvida`; status documentados para ocorrências: `registrada`, `em_analise`, `em_andamento`, `resolvida`.

### Validação inicial — 29/11/2026

Os comandos abaixo foram tentados antes de qualquer alteração de código, mas não puderam ser executados porque `flutter` não está disponível no `PATH` deste ambiente:

```powershell
flutter pub get
flutter analyze
flutter test
```

Assim, não há diagnóstico automatizado inicial de erros pré-existentes. Ação manual: instalar/configurar o Flutter SDK no `PATH` e executar os três comandos na raiz deste app.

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
| 19 | 4 | Documentar acessibilidade | `docs/acessibilidade.md` | Critérios técnicos ainda parcialmente a definir no TCC |
| 20 | 5 | Ampliar testes unitários, widget e integração | `test/`, testes do Emulator | Firebase/Flutter tooling deve estar disponível |
| 21 | 5 | Roteiro de testes de usabilidade | `docs/` | Recrutamento e execução são ações manuais do grupo |
| 22 | 5 | Atualizar README e manual operacional | `README.md`, `docs/` | Manter ações manuais e variáveis sem credenciais |

## Dependências e riscos transversais

- A documentação consolidada está fisicamente em `doc/documentacao-consolidada.md`, embora suas próprias referências indiquem `docs/`; esta divergência está registrada em `DECISIONS.md`.
- A raiz Git é `C:/Users/brend/Desktop/Olhar_Urbano`, enquanto este app é o subdiretório `olhar_urbano`. Há alterações pré-existentes fora do escopo no repositório pai, que não serão incluídas em commits.
- A publicação de regras, a criação de categorias e perfis elevados e a execução de migração remota exigem acesso ao Firebase Console/credenciais fora deste ambiente.
