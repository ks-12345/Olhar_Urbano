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

## D-008 — Fotos opcionais em Cloudinary unsigned

- **Data:** 29/11/2026
- **Divergência:** a documentação prevê foto, compressão e armazenamento, mas não fecha a configuração de upload nem o número de imagens.
- **Decisão:** cada ocorrência pode ter uma única foto opcional em `photoUrl`. O app comprime para JPEG, limita o arquivo enviado a 5 MB e usa upload preset unsigned; somente `CLOUDINARY_CLOUD_NAME` e `CLOUDINARY_UPLOAD_PRESET` são lidos por `--dart-define`. O serviço e as regras aceitam somente URL HTTPS de imagem no host `res.cloudinary.com`; a regra limita o campo a 2048 caracteres.
- **Motivo:** atende o MVP sem distribuir segredo no cliente e mantém relatos sem imagem quando o serviço não estiver configurado.

## D-009 — Escala de impacto e classificação positiva

- **Data:** 29/11/2026
- **Divergência:** a escala de impacto está marcada como “A definir” e o modelo conceitual cita Ponto Positivo, mas o contrato Firestore consolidado só define `occurrences`.
- **Decisão:** usar os valores `baixo`, `medio` e `alto` em `occurrences.impacto`. Representar pontos positivos na mesma coleção usando `categoryId: pontos_positivos`, com marcador/ícone e identificação próprios; não criar uma coleção paralela. O aviso de que relatos e apoios não são verificação oficial fica sempre visível no formulário e nos detalhes, sem checkbox, pois a documentação não exige ciência.
- **Motivo:** escala curta, consistente com o formulário existente e sem afirmar que o impacto seja prioridade institucional; a classificação preserva o contrato único e reduz duplicação de dados.

## D-020 — Busca de locais e limite de fotos no formulário

- **Data:** 02/12/2026
- **Divergência:** o pedido desta melhoria solicita uma ou mais fotos, mas o contrato compartilhado do Firestore e D-008 definem somente `photoUrl` (uma foto opcional por ocorrência). A documentação antiga menciona Firebase Storage, enquanto o código atual e D-008 usam Cloudinary unsigned.
- **Decisão:** preservar o contrato compatível com o site: uma foto JPEG opcional, comprimida até 5 MB e salva como URL HTTPS em `photoUrl`, via Cloudinary unsigned. Manter ImagePicker (galeria/câmera) e não introduzir lista de URLs, Firebase Storage nem alteração de regras nesta entrega.
- **Busca:** manter a ordem de provedores existente: Google Places quando `GOOGLE_PLACES_API_KEY` está configurada, senão Geoapify quando `GEOAPIFY_API_KEY` está configurada, senão Photon/OpenStreetMap. O bairro usa o campo fornecido pelo resultado quando existir; caso contrário usa reverse geocoding do Nominatim. Se não houver bairro, o campo manual permanece disponível e o envio continua exigindo um bairro informado.
- **Motivo:** mudanças no número e no campo de fotos afetariam o modelo, regras, painel e site consumidor do mesmo Firebase. Reutilizar a busca e o Cloudinary evita introduzir um provedor ou configuração de armazenamento paralelos.
- **Limitações:** provedores externos podem não retornar bairro ou resultados de estabelecimentos; Photon não exige chave, mas depende da disponibilidade pública. A escala de uma foto permanece até uma decisão coordenada de evolução do contrato compartilhado.

## D-010 — Contador transacional de apoios

- **Data:** 29/11/2026
- **Divergência:** a documentação diz expressamente que `apoiosCount` não existe e recomenda contar documentos em `supports`; porém, a coleção não tem leitura pública e a interface pública precisa exibir o total.
- **Decisão:** manter os documentos determinísticos `supports/{occurrenceId}_{userId}`, sem leitura pública, e acrescentar `occurrences.apoiosCount`, atualizado somente na mesma transação que cria o apoio. As regras validam o incremento unitário e a existência do documento do apoio; não há operação para remover ou editar apoio nesta versão.
- **Motivo:** permite exibir o total publicamente sem expor quem apoiou nem enfraquecer as permissões de leitura da coleção.

## D-011 — Limite e execução dos filtros

- **Data:** 29/11/2026
- **Divergência:** os filtros combináveis não têm uma lista completa de índices definida e a documentação prevê consulta de região, categoria, status e período.
- **Decisão:** buscar no mapa somente ocorrências `visivel == true`, ordenadas por `criadoEm` e limitadas às 500 mais recentes; os filtros combinados de categoria, status, bairro e período são aplicados no cliente. O perfil aplica os mesmos filtros aos próprios documentos visíveis, com limite de 500 registros recentes. Os índices compostos para visibilidade/data e usuário/visibilidade/data estão versionados.
- **Motivo:** reduz o número máximo de documentos carregados por sessão e evita criar um índice para cada combinação de filtros; a lista não promete resultados além das 500 ocorrências mais recentes.

## D-012 — Interdições cadastradas pelo painel futuro

- **Data:** 29/11/2026
- **Divergência:** a documentação coloca obras/interdições na Fase 3 e deixa a geometria de trechos “A decidir”.
- **Decisão:** na Etapa 2, interdições são somente lidas/exibidas em lista e mapa quando houver latitude e longitude pontuais. Cadastro e atualização ficam restritos a `manager`/`admin` e serão realizados pelo painel da Etapa 3; não há interface de cadastro cidadão nem geometria de trechos.
- **Motivo:** entrega a consulta pública sem inventar um contrato de segmentos viários.

## D-013 — Notificações internas e retenção pendente

- **Data:** 29/11/2026
- **Divergência:** o contrato prevê mensagens geradas pelo painel ao mudar status, mas ainda não existe painel nem prazo de retenção aprovado.
- **Decisão:** o app lista e marca como lidas notificações privadas do destinatário; a criação permanece com gestores/painel, sem push. O perfil só mostra contador e não há prazo de exclusão automática para dados, fotos ou notificações até decisão institucional.
- **Motivo:** implementa a central in-app sem antecipar funções do painel nem inventar política de retenção.

## D-014 — Validação de regras depende de JDK 11+

- **Data:** 29/11/2026
- **Divergência:** testes das regras foram escritos, mas o ambiente disponível não tem JDK 11 ou superior.
- **Decisão:** registrar a execução do Emulator como pendente; não afirmar que as regras foram testadas. O comando para execução manual é `cd firebase && npm.cmd run test:rules`.
- **Motivo:** a ausência do runtime bloqueia o Firebase Emulator, não a implementação nem os testes Flutter.

## D-015 — Sem opção de relato anônimo no MVP

- **Data:** 29/11/2026
- **Divergência:** a documentação exige privacidade nas telas públicas, mas não define um fluxo de criação anônima.
- **Decisão:** todos os relatos continuam vinculados ao usuário autenticado. O app não exibe nome, e-mail ou UID em telas públicas e não adiciona modo anônimo.
- **Motivo:** mantém a rastreabilidade privada e não inventa uma política de anonimização que ainda está “A definir”.

## D-016 — Nomes oficiais de coleções centralizados

- **Data:** 29/11/2026
- **Divergência:** telas e serviços repetiam literais de nomes de coleções, facilitando divergência entre o app e as regras.
- **Decisão:** nomes de coleções usados pelo app e pelo painel ficam em `lib/utils/firestore_collections.dart`; regras e testes do Emulator confirmam os mesmos identificadores. As coleções oficiais desta etapa são:

| Coleção | Campos principais |
| --- | --- |
| `users` | `nome`, `email`, `role`, `fcmToken?`, `criadoEm` |
| `occurrences` | `userId`, `categoryId`, `descricao`, `photoUrl?`, `lat`, `lng`, `bairro`, `status`, `visivel`, `previsaoResolucao?`, `criadoEm`, `atualizadoEm`, `impacto?`, `apoiosCount?`, `moderationStatus?`, `lastAuditLogId?`, `lastNotificationId?` |
| `works` | `titulo`, `descricao`, `endereco?`, `lat`, `lng`, `periodo?`, `status`, `criadoPor`, `criadoEm` |
| `categories` | `nome`, `icone`, `cor`, `ativa` |
| `statuses` | `nome`, `cor`, `ordem` |
| `supports` | `occurrenceId`, `userId`, `criadoEm` |
| `road_blocks` | `titulo`, `descricao`, `lat?`, `lng?`, `periodo?`, `status`, `criadoPor`, `criadoEm` |
| `notifications` | `userId`, `occurrenceId`, `mensagem`, `lida`, `criadoEm` |
| `audit_logs` | `actorId`, `action`, `targetCollection`, `targetId`, `criadoEm`, `before`, `after` |
| `reports` | `occurrenceId`, `reporterId`, `motivo`, `status`, `criadoEm` |

- **Motivo:** uma fonte compartilhada no código reduz erros tipográficos. O teste Flutter impede literais de coleção em `lib/` e compara os nomes já estabelecidos com regras e testes do Emulator.

## D-017 — Cálculo de indicadores públicos no plano Spark

- **Data:** 29/11/2026
- **Divergência:** o Firestore oferece agregação `count()` mas não oferece `GROUP BY`/distinct por bairro; carregar a lista atual do mapa, limitada a 500 documentos, não produziria totais completos.
- **Decisão:** calcular o total dos períodos (7 dias, 30 dias e todo o período) por consultas `count()` com `visivel == true`. Para agrupar categoria, status e bairro, ler ocorrências visíveis em páginas de 200 documentos, usando cursor até não haver próxima página; não aplicar um teto global nem reutilizar o limite de 500 do mapa. A tela carrega sob demanda ao ser aberta e só repete as leituras quando o usuário solicita atualização; não mantém listener em tempo real.
- **Motivo:** preserva totais completos sem adicionar coleção/materialização ou Cloud Functions fora do plano Spark. Cada atualização lê uma vez todas as ocorrências públicas para agrupamento, além das três agregações; o consumo cresce com o volume e deve ser acompanhado no console do Firestore. Os agregados e as páginas não são uma única transação, portanto podem divergir momentaneamente se novos relatos forem gravados durante a leitura.

## D-018 — Denúncia e auditoria de moderação

- **Data:** 29/11/2026
- **Divergência:** a documentação não define mesclagem nem exclusão de relatos denunciados, e uma alteração de moderação sem trilha auditável não permite reconstruir a decisão institucional.
- **Decisão:** denúncias ficam em `reports` com ID determinístico `{occurrenceId}_{reporterId}`, motivo obrigatório (10–1000 caracteres), estado inicial `pendente` e estados de revisão `analisada` ou `descartada`. O autor da denúncia e gestores podem ler; somente gestores podem atualizar o estado e ninguém pode apagar a denúncia. Denúncias não são visíveis publicamente.
- **Decisão:** ações de gestor/admin em status ou visibilidade são gravadas numa transação com um documento imutável em `audit_logs`. Os campos `before` e `after` registram somente `status`, `visivel` e `moderationStatus`; a ocorrência guarda `lastAuditLogId`. Os estados de moderação são `normal`, `ocultada`, `spam` e `duplicidade`; marcar spam/duplicidade também torna o relato invisível. Mesclar relatos fica fora do MVP porque não está previsto na documentação.
- **Validação adiada:** os testes de regras foram atualizados, mas não executados no Emulator porque falta JDK 11+ no ambiente. Não se considera as regras validadas até executar `cd firebase && npm.cmd run test:rules`.
- **Ação manual:** as regras Firestore foram alteradas e precisam ser publicadas com `npx --prefix firebase firebase deploy --only firestore --project olharurbano-e9203`.
- **Motivo:** ID determinístico bloqueia repetição por usuário nas regras, e escrita atômica impede atualizações institucionais sem auditoria correspondente. O acesso privado limita a exposição do motivo e do autor da denúncia.

## D-019 — Painel com paginação e notificações de status atômicas

- **Data:** 29/11/2026
- **Decisão:** o painel acessível a `manager`/`admin` usa páginas Firestore de 25 documentos para ocorrências, denúncias, obras e interdições. As consultas de ocorrências aceitam categoria e status simultaneamente; denúncias pendentes são ordenadas por `criadoEm`. O perfil `citizen` pode autenticar, mas recebe tela de acesso restrito.
- **Decisão:** a alteração de status grava ocorrência, auditoria e notificação ao autor na mesma transação. `occurrences.lastNotificationId` referencia o documento criado e permite que as regras validem a notificação com `getAfter`; status/visibilidade sem auditoria e status sem notificação são rejeitados. Notificações de mudanças de status não são criadas para ações de visibilidade/moderação.
- **Índices:** adicionados `occurrences(categoryId ASC, status ASC, criadoEm DESC)` e `reports(status ASC, criadoEm DESC)` para as consultas paginadas do painel.
- **Ação manual:** regras e índices mudaram nesta tarefa e precisam ser publicados com `npx --prefix firebase firebase deploy --only firestore --project olharurbano-e9203`.
- **Motivo:** paginação por cursor evita o teto arbitrário de 500 documentos; o apontador explícito na ocorrência dá às regras uma forma verificável de exigir que a notificação esteja no mesmo commit.

## D-021 — Identidade visual e tipografia

- **Data:** 03/12/2026
- **Decisão:** centralizar a paleta oficial em `lib/theme/app_colors.dart`; usar Poppins local para corpo e Pathway Gothic One local para títulos e chamadas display. A família display pode ser trocada somente em `AppTypography.display`.
- **Contraste:** botões laranja/amarelo usam texto escuro; estados usam os matizes da paleta em fundos suavizados com rótulo textual escuro. O laranja oficial não é usado como texto normal sobre branco.
- **Mapeamento de status em Minhas ocorrências:** `registrada` → `Aguardando análise`; `em_analise` → `Em análise`; `em_andamento` → `Em andamento`; `resolvida` → `Resolvida`. Os filtros são `Todas`, `Em análise` (somente `em_analise`) e `Resolvidas` (somente `resolvida`); outros estados permanecem disponíveis em `Todas`. A lista continua acessível em Meu perfil.
- **Navegação:** as cinco abas passam a ser Início, Mapa, Relatar, Avisos e Configurações. Obras, indicadores e perfil/histórico ficam acessíveis na Home ou em Configurações. Não foram alterados dados nem regras Firebase.
- **Referências visuais:** as dez capturas de `doc/figma/` foram abertas e revisadas; orientaram splash, autenticação, home, mapa, detalhe, relato, ocorrências, notificações e configurações.


## D-022 - Configuração cliente Firebase local

- **Data:** 03/12/2026
- **Decisão:** arquivos gerados pelo FlutterFire (`lib/firebase_options.dart` e `android/app/google-services.json`) ficam locais e ignorados pelo Git. A configuração Android continua no checkout local; em clones novos, executar `flutterfire configure --project=olharurbano-e9203`.
- **Segurança:** o arquivo Android contém configuração cliente e chave pública de identificação do Firebase, não um segredo de servidor. Restringir a chave aos aplicativos/APIs necessários no Console. Nenhuma chave Cloudinary secreta deve existir no app; o upload usa apenas preset unsigned.
- **Motivo:** manter configuração por clone fora do histórico versionado e exigir geração explícita para cada ambiente. O arquivo já esteve em commits anteriores; esta decisão não reescreve o histórico Git.

## D-023 — Administração por custom claim e auditoria compatível

> **Superada em parte pela D-024:** custom claim deixou de ser fonte de autorização; o script permanece legado opcional.

- **Data:** 05/12/2026
- **Divergência:** o pedido do painel usa o claim `role: admin`, a coleção `auditoria` e status `rejeitada`/`duplicada`; o painel institucional existente autoriza `manager/admin` por documento de perfil, mantém a auditoria histórica em `audit_logs` e usa apenas os status já definidos no contrato.
- **Decisão:** o novo painel do app e as operações administrativas usam exclusivamente o custom claim `role: admin`; promoção/rebaixamento permanece fora do cliente e é feita pelo script Admin SDK. As operações novas gravam em `auditoria` com os nomes de campos solicitados, mantendo `audit_logs` e suas regras para não quebrar o painel institucional existente. Os status canônicos antigos continuam aceitos, `aberta` é apenas alias de apresentação legado, e `rejeitada`/`duplicada` são extensões novas; rejeição/duplicidade exigem justificativa.

## D-024 — Papel administrativo no perfil Firestore

- **Contexto:** o plano Spark não oferece Cloud Functions neste projeto; o fluxo anterior por custom claim obrigava uso de Admin SDK para cada promoção e não permitia gerenciar papéis pelo painel.
- **Decisão:** a fonte de autorização para o app e as regras é `users/{uid}.role`, com bloqueio verificado no mesmo perfil. Administradores podem atribuir `citizen` ou `admin` a outros usuários pela aba Usuários; cada alteração grava `lastAdminAuditId` e `auditoria` no mesmo batch/transação. O papel `manager` continua reservado ao processo institucional e não é atribuído por esta ação. `scripts/set_admin_claim.js` permanece apenas como ferramenta legada, sem efeito de autorização.
- **Notificações:** não é criada notificação para alteração de papel, pois o contrato atual exige `occurrenceId` e não define notificações sem ocorrência.
- **Primeiro administrador:** pessoa autorizada define `role = admin` manualmente em `users/{uid}` pelo Console do Firestore.
- **Dados de usuário:** o campo opcional `bloqueado` impede criação de ocorrências, apoios e denúncias. Não existe coleção de comentários no modelo atual. A exclusão apaga perfil e dados relacionados no Firestore, mas não a conta Auth; isso requer Cloud Function/Admin SDK.
- **Imagens:** exclusão definitiva remove imagens que sejam do Firebase Storage. Ocorrências usam Cloudinary no cliente e apagar um recurso Cloudinary requer API secret/serviço privilegiado, portanto o cliente não tenta fazê-lo.
- **Índices:** acrescentado `occurrences(userId ASC, criadoEm DESC)` para abrir ocorrências de um usuário; os streams novos de ocorrências/auditoria usam apenas ordenação simples.
- **Motivo:** adotar o requisito explícito de claim sem renomear/remover contratos usados pelo painel institucional, e não expor segredos de servidor no Flutter Web.

## D-025 — Busca geográfica priorizada em Limeira

- **Contexto:** a busca Photon anterior consultava uma bbox de praticamente todo o Brasil, tinha limite de cinco resultados e não ordenava por proximidade. No Flutter Web o endpoint pode falhar por CORS.
- **Decisão:** a busca sem provedor por chave usa Photon com centro e bbox configuráveis em `SearchConfig`, limit 15, `lat`/`lon`, `location_bias_scale` e `lang=pt`; resultados são filtrados e ordenados no cliente. Em falha (incluindo timeout/CORS), a tela oferece fallback explícito para Nominatim; ele não é chamado automaticamente durante autocomplete, respeita o limite de uma requisição por segundo e usa o Referer natural do browser sem cabeçalho customizado. O serviço fica atrás da interface `AddressSearchService`.
- **Divergência:** esta tarefa solicita Nominatim e maior cobertura da busca; a nota da busca no `doc/PLAN.md` dizia para não adicionar provedor/dependência. Prevalece a solicitação explícita atual; nenhuma dependência nova foi adicionada.
- **Limitação:** A política pública do Nominatim proíbe autocomplete no cliente; por isso a busca alternativa exige ação explícita após erro do Photon. O serviço continua sujeito a disponibilidade/CORS; se ambos falharem, a tela permite marcar no mapa ou informar manualmente. Nenhum proxy ou função de servidor foi introduzido no plano Spark.
