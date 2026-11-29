# Decisões técnicas

Este arquivo registra decisões tomadas quando o código existente e a documentação consolidada divergem.

## D-001 — Contrato Firestore documentado é o contrato canônico

- **Data:** 29/11/2026
- **Divergência:** o app usa `ocorrencias`, `obras`, `usuarioId`, `categoria`, `latitude`, `longitude`, `tipo: cidadao` e status como `aberta`. O guia Firebase da documentação especifica `occurrences`, `works`, `userId`, `categoryId`, `lat`, `lng`, `role: citizen|manager|admin` e status `registrada|em_analise|em_andamento|resolvida`.
- **Decisão:** adotar integralmente o contrato documentado na Etapa 1, com script de migração para os documentos legados.
- **Motivo:** o contrato é explicitamente definido como a interface entre o app e o painel institucional; mantê-lo único evita incompatibilidades futuras e reduz as exceções nas regras.

## D-002 — Localização efetiva da documentação consolidada

- **Data:** 29/11/2026
- **Divergência:** havia referências para `docs/documentacao-consolidada.md`, enquanto a orientação atual fixa a documentação em `doc/`.
- **Decisão:** `doc/documentacao-consolidada.md` é a fonte de verdade. `doc/PLAN.md`, `doc/DECISIONS.md` e `doc/HANDOFF.md` centralizam também os documentos de continuidade; o `AGENTS.md` foi atualizado para esses caminhos.
- **Motivo:** elimina a duplicidade de fontes e segue o caminho definido para a documentação do projeto.

## D-003 — Perfis elevados não são atribuídos pelo cliente

- **Data:** 29/11/2026
- **Divergência:** o cadastro atual grava `tipo: cidadao`, enquanto o guia Firebase prevê `role` e proíbe cadastro autônomo de gestores/admins.
- **Decisão:** o cadastro do app sempre grava somente `role: citizen`; `manager` e `admin` serão atribuídos por um administrador ou manualmente no Firebase Console, conforme o procedimento documentado.
- **Motivo:** impede autopromoção e é compatível com as regras de segurança do Firestore.

## D-004 — Extensão transitória `endereco` em `works`

- **Data:** 29/11/2026
- **Divergência:** o modelo detalhado de `works` não lista `endereco`, mas o app o exibe e a documentação funcional prevê informações de localização.
- **Decisão:** preservar `endereco` como campo opcional de apresentação em `works`, sem torná-lo obrigatório nem usá-lo para autorização, filtros indexados ou auditoria.
- **Motivo:** mantém a tela atual útil e não conflita com os campos obrigatórios do contrato; poderá ser substituído por uma representação mais completa de localização em etapa futura.

## D-005 — Mapa e obras são públicos com privacidade por padrão

- **Data:** 29/11/2026
- **Divergência:** a versão anterior desta decisão exigia autenticação para mapa e obras, mas a orientação revisada do MVP determina consulta pública.
- **Decisão:** visitantes podem ler `occurrences` visíveis, `works`, `categories`, `statuses` e `road_blocks`. `users` e `notifications` permanecem acessíveis apenas ao dono ou a `manager`/`admin`; `supports` não permite leitura pública. Mapa e obras deixam de pedir login; relatar, apoiar, denunciar e ver o perfil continuam exigindo autenticação e levam à tela de login quando aplicável.
- **Motivo:** permite a consulta pública prevista pelo MVP sem expor telas de identidade, e-mail ou UID. As regras continuam protegendo as coleções pessoais e as ações de escrita.

## D-006 — Migração não inventa bairro ausente e normaliza status legados

- **Data:** 29/11/2026
- **Divergência:** os documentos legados em `ocorrencias` gravam endereço, mas não gravam o campo obrigatório `bairro` do novo contrato.
- **Decisão:** o script de migração ignora e relata registros sem `bairro`; eles devem ser completados manualmente e depois migrados em nova execução. Os status legados são normalizados como `aberta` → `registrada`, `andamento` → `em_andamento` e `resolvida` → `resolvida`.
- **Motivo:** não é seguro inferir bairro de um endereço textual e gravar dado possivelmente incorreto. O mapeamento explícito preserva o significado dos status no contrato único.

## D-007 — Visibilidade pública explícita de ocorrências

- **Data:** 29/11/2026
- **Divergência:** a regra revisada exige ocultar relatos moderados para visitantes, mas o contrato anterior não tinha um campo que permitisse consultas públicas comprovadamente seguras pelas regras do Firestore.
- **Decisão:** `occurrences.visivel` é booleano obrigatório: novos relatos e os migrados recebem `true`; apenas `manager`/`admin` podem alterá-lo junto às atualizações institucionais. Visitantes consultam `occurrences` com `visivel == true`; autor e perfis elevados podem ler o próprio relato ou qualquer relato conforme suas permissões.
- **Motivo:** regras do Firestore não filtram campos nem permitem uma consulta pública ampla que possa incluir registros ocultos. O campo explícito impede a leitura de conteúdo moderado por visitantes e mantém a consulta do mapa verificável.
