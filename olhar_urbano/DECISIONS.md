# Decisões técnicas

Este arquivo registra decisões tomadas quando o código existente e a documentação consolidada divergem.

## D-001 — Contrato Firestore documentado é o contrato canônico

- **Data:** 29/11/2026
- **Divergência:** o app usa `ocorrencias`, `obras`, `usuarioId`, `categoria`, `latitude`, `longitude`, `tipo: cidadao` e status como `aberta`. O guia Firebase da documentação especifica `occurrences`, `works`, `userId`, `categoryId`, `lat`, `lng`, `role: citizen|manager|admin` e status `registrada|em_analise|em_andamento|resolvida`.
- **Decisão:** adotar integralmente o contrato documentado na Etapa 1, com script de migração para os documentos legados.
- **Motivo:** o contrato é explicitamente definido como a interface entre o app e o painel institucional; mantê-lo único evita incompatibilidades futuras e reduz as exceções nas regras.

## D-002 — Localização efetiva da documentação consolidada

- **Data:** 29/11/2026
- **Divergência:** a solicitação e o `AGENTS.md` referem `docs/documentacao-consolidada.md`, mas o arquivo presente no projeto é `doc/documentacao-consolidada.md`.
- **Decisão:** utilizar `doc/documentacao-consolidada.md` como fonte de verdade nesta etapa, sem mover ou duplicar o arquivo.
- **Motivo:** evitar uma alteração estrutural fora do escopo; a inconsistência continuará visível no handoff para correção futura coordenada.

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

## D-005 — Leitura do conteúdo requer autenticação

- **Data:** 29/11/2026
- **Divergência:** a interface inicial permitia abrir mapa e obras sem login, enquanto o guia Firebase determina que a leitura de ocorrências, obras e configurações exige usuário autenticado, justificando que o cidadão crie conta antes de consultar o mapa.
- **Decisão:** preservar a regra documentada de leitura autenticada e solicitar login ao abrir qualquer tela que lê Firestore; a tela inicial continua pública.
- **Motivo:** evita uma interface que inevitavelmente exibiria `permission-denied` e mantém app, regras e guia Firebase alinhados. Uma decisão futura pode tornar a consulta realmente pública, com alteração coordenada das regras.

## D-006 — Migração não inventa bairro ausente

- **Data:** 29/11/2026
- **Divergência:** os documentos legados em `ocorrencias` gravam endereço, mas não gravam o campo obrigatório `bairro` do novo contrato.
- **Decisão:** o script de migração ignora e relata registros sem `bairro`; eles devem ser completados manualmente e depois migrados em nova execução.
- **Motivo:** não é seguro inferir bairro de um endereço textual e gravar dado possivelmente incorreto. O novo formulário já exige esse campo.
