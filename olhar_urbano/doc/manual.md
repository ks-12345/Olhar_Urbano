# Manual resumido

## Cidadão

### Consultar a cidade

Abra o aplicativo para consultar relatos públicos, obras e interdições no mapa. Use a opção **Lista** para uma alternativa textual. Abra os filtros para combinar categoria, status, bairro e período; limpe os filtros para voltar à consulta geral. Relatos ocultados pela gestão não aparecem publicamente.

### Criar uma ocorrência

1. Entre ou crie uma conta. O cadastro do aplicativo gera um perfil `citizen`.
2. Abra **Relatar ocorrência**, escolha categoria e impacto, descreva o problema e informe o endereço/localização.
3. Anexe uma foto, se desejar e se o serviço Cloudinary estiver configurado. A foto é opcional.
4. Envie o relato e confira a confirmação. O relato pode aparecer no mapa/lista após ser salvo.

Relatos e apoios são contribuições comunitárias, não verificação oficial. Não inclua dados sensíveis de terceiros. Para apoiar um relato, abra seus detalhes e use **Apoiar**; cada conta pode apoiar uma única vez. Para denunciar, informe um motivo pelo botão **Denunciar**. A denúncia é privada e não remove automaticamente o relato.

### Acompanhar e proteger a conta

Consulte **Perfil** para ver seus relatos e notificações. Uma mudança de status feita pela gestão pode gerar notificação interna. Não compartilhe senha nem códigos de acesso; encerre a sessão em dispositivo compartilhado.

## Gestor

### Acessar o painel

Use a conta previamente autorizada com papel `manager` ou `admin` e abra o entrypoint Web `lib/admin/main_admin.dart`. O cadastro cidadão não concede acesso ao painel. Se a conta não tiver papel institucional, solicite habilitação ao administrador responsável.

### Operar o painel

- **Ocorrências:** pesquise e filtre a fila, abra o relato e atualize o status. A mudança de status registra auditoria e notificação ao autor na mesma operação.
- **Denúncias:** revise motivo e relato associado; marque a denúncia como analisada ou descartada conforme o procedimento local. Moderação de visibilidade/classificação é auditada.
- **Obras:** cadastre título, descrição, status, período e localização conforme dados confirmados pela instituição.
- **Interdições:** cadastre informações e coordenadas pontuais confirmadas. O MVP não representa geometria de trechos viários.

Antes de moderar, verifique o contexto e aplique critérios institucionais consistentes. Não prometa resposta oficial nem use conteúdo do painel para finalidade alheia ao serviço. Auditoria é imutável e deve ser tratada como registro institucional.

## Configuração e suporte

Configuração Firebase, Cloudinary, execução e publicação estão no [README](../README.md). O painel requer Firebase configurado e perfil elevado criado por pessoa autorizada. Este manual descreve o MVP; disponibilidade de fotos, contas elevadas e publicação depende das ações manuais listadas no README.
