# Aviso de uso e privacidade

## Dados coletados

- Cadastro: nome e e-mail para autenticação e identificação da conta.
- Relato: categoria, descrição, impacto percebido, bairro, coordenadas,
  horário de criação/atualização e, opcionalmente, uma foto.
- Apoio: identificador da ocorrência, identificador do usuário autenticado e
  data do apoio.
- Denúncia: identificadores da ocorrência e do usuário denunciante, motivo e
  estado da análise. O motivo e a identidade do denunciante ficam restritos ao
  próprio usuário e à gestão.
- Auditoria de moderação: identificador do gestor, ação, ocorrência e valores
  de status/visibilidade antes e depois. A leitura é restrita à gestão e os
  registros não podem ser alterados nem apagados pelo app.
- Notificações internas: destinatário, ocorrência relacionada, mensagem,
  estado de leitura e data.
- Obras e interdições: dados operacionais cadastrados por gestores.

## Visibilidade

- Nome, e-mail, UID e perfil são privados; telas públicas não os exibem.
- Relatos com `visivel: true`, pontos positivos, obras, categorias, status e
  interdições são consultáveis publicamente. Relatos e pontos positivos não
  são verificação oficial.
- Apoios não são lidos publicamente. O total exibido é um contador mantido em
  transação no documento da ocorrência.
- Notificações só podem ser lidas pelo destinatário.
- Denúncias são privadas; o autor da denúncia e gestores podem consultá-las.
- Registros de auditoria são acessíveis somente a gestores e administradores.
- O cadastro mostra este aviso antes de criar a conta e permite abri-lo pelo
  link “Uso e privacidade”.

## Retenção e publicação

O projeto ainda não definiu prazo de retenção nem fluxo de exclusão de contas e
relatos. Até que uma política institucional seja definida, não há exclusão
automática configurada; a remoção/moderação de conteúdo visível é restrita às
permissões institucionais existentes. Esta limitação deve ser revista antes de
uma publicação com usuários reais.
Denúncias e auditorias também não têm prazo de retenção definido e não são
apagadas pelo app; a política institucional deve definir a retenção antes da
publicação.

O MVP publica apenas dados de relatos marcados como visíveis e não publica
identificadores pessoais nas telas públicas. Fotos são enviadas a um preset
unsigned do Cloudinary e a URL é armazenada em `occurrences.photoUrl`.
O preset e as políticas de retenção da conta Cloudinary devem ser configurados
e revisados manualmente.

## Limitações

O conteúdo é colaborativo, depende das informações enviadas por usuários e
pode ser moderado. Relatos, impactos e apoios não substituem vistoria, análise
técnica ou confirmação de órgão público. O MVP não fornece canal oficial de
atendimento nem garante resposta institucional.
