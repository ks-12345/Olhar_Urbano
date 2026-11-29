
Copy of Olhar Urbano

Atualização contratual da Etapa 1 (29/11/2026): mapa e obras são consultas públicas. As coleções `occurrences` (somente documentos com `visivel: true`), `works`, `categories`, `statuses` e `road_blocks` podem ser lidas por visitantes; nenhuma tela pública exibe `userId`, nome ou e-mail. `users`, `notifications` e a identidade nos documentos de `supports` não são públicos. Cada ocorrência passa a ter `visivel` booleano obrigatório; novos relatos e registros migrados recebem `true`, e a moderação institucional pode defini-lo como `false`. Criação de relatos, apoio, denúncia e perfil continuam exigindo login. Esta atualização substitui quaisquer trechos anteriores deste documento que condicionem mapa ou obras ao login.
A cidade pelos olhos de quem vive nela
Status: Em desenvolvimento
Versão: 0.1 — Planejamento
Projeto: TCC — Desenvolvimento de Sistemas
Membros: @BRENDA RIBEIRO ALVES, @MARIA EDUARDA BEZERRA,
@VITÓRIA NUNES PEREIRA, @VIVIANE
Objetivo
Transformar a percepção da população sobre a cidade em informações organizadas,
georreferenciadas e úteis para acompanhar problemas urbanos, acessibilidade e condições
positivas da cidade.
Públicos
Cidadãos · Pessoas com mobilidade reduzida · Prefeitura · Vereadores · Jornalistas · Moderadores
· Administradores · Organizações/Instituições.
MVP
Mapa + ocorrências + acessibilidade + fotos + confirmações + pontos positivos + indicadores +
painel institucional.
Atalhos da documentação
01. Documentação
Documentação · Reúne a visão, o contexto, o problema, a hipótese, a justificativa, os objetivos, o escopo, as li…
02. Usuários e Personas
Documenta os perfis que utilizam ou consultam a plataforma, suas necessidades, permissões e limites. · Princí…
03 . Requisitos
Consolida requisitos funcionais, não funcionais, regras de negócio, segurança e acessibilidade. · Critérios gerai…
04 . Funcionalidades
Catálogo funcional do Olhar Urbano, incluindo mapa, cadastro, ocorrências, confirmação comunitária, pontos…
05 . UX\UI
Documenta identidade visual, paleta, tipografia, mascote, wireframes, protótipo, design system, fluxos e acess…
06. Banco de Dados
Área de modelagem conceitual e lógica do sistema, entidades, relacionamentos e dicionário de dados. · Entida…
07. Desenvolvimento
Documenta arquitetura, tecnologias, front-end, back-end, API, banco de dados, autenticação, segurança, ima…
08. Backlog e Sprints
Área de planejamento incremental do produto.  · Use os status:  ·
09. Testes
⚪ Backlog ·
�
� A fazer ·
�
� Em andamento…
Documenta plano, casos, testes funcionais, usabilidade, acessibilidade, segurança, bugs e homologação. · Pri…
10. Modelo de Negócio
Hipóteses de proposta de valor, público, parceiros, canais, receitas, custos, Canvas e sustentabilidade. · B2G,…
11 . TCC
Estrutura-base para redigir o trabalho acadêmico: introdução, contextualização, problema, hipótese, justificati…
12 . Escopo
Finalizar  · Visão Geral | Notion
13. Sprints
Sprint 1 · Sprint 2 - Desenvolvimento do Aplicativo do Cidadão
14. Desing
Design System / UI Kit · Galeria de fotos do Olli
15. Cronograma
Coleção
Firebase
Configurar SDK no Flutter · Configuração do Firebase / Cloud Firestore · Configurar SDK · Faça o download “go…
Figma
Preview of the page will be displayed here. Click to add content.
Princípios: neutralidade institucional; privacidade; acessibilidade; transparência; histórico/
auditoria; nenhuma parceria ou integração oficial deve ser tratada como existente sem
confirmação.
01. Documentação
Documentação
Reúne a visão, o contexto, o problema, a hipótese, a justificativa, os objetivos, o escopo, as
limitações e a visão de futuro do Olhar Urbano.
Diretrizes de redação
Linguagem clara e profissional, adequada a um TCC de Desenvolvimento de Sistemas.
Diferenciar decidido, planejado, hipótese e futuro.
Marcar decisões pendentes com
 A definir.
🔴
Não afirmar parcerias, contratos ou integrações oficiais inexistentes.
Hipótese
Uma plataforma colaborativa baseada em mapa, com registros georreferenciados, fotos, categorias, confirmaç…
Justificativa
O projeto é relevante porque reúne informações que normalmente ficam dispersas e dá visibilidade a barreiras…
Contextualização
Problemas urbanos são percebidos diariamente, mas suas informações ficam dispersas em reclamações indivi…
Escopo
Incluído no MVP · Cadastro, login, mapa, localização, criação de ocorrência, categoria, descrição, foto, impact…
Problema
Muitas pessoas encontram buracos, calçadas danificadas, iluminação inadequada, falta de rampas, elevadores…
Objetivo Geral
Desenvolver uma plataforma colaborativa que permita aos cidadãos registrar, visualizar, confirmar e acompanh…
Visão do Projeto
O Olhar Urbano é uma plataforma colaborativa baseada em mapa que transforma percepções da população e…
Visão do Futuro
Evoluções possíveis: IA para fotos, rotas acessíveis, integrações oficiais, notificações, transporte público, aplic…
Objetivos Específicos
Permitir cadastro e autenticação. · Registrar ocorrências urbanas. · Posicionar ocorrências no mapa por geoloc…
Limitações
O registro comunitário não é verificação oficial. · A qualidade dos dados depende das informações enviadas e…
Hipótese
Uma plataforma colaborativa baseada em mapa, com registros georreferenciados, fotos,
categorias, confirmação comunitária, status e indicadores, pode tornar mais organizada e
compreensível a percepção da população sobre problemas urbanos e acessibilidade.
A hipótese ainda deverá ser validada por protótipos, testes de usabilidade e avaliação com
usuários.
Justificativa
O projeto é relevante porque reúne informações que normalmente ficam dispersas e dá
visibilidade a barreiras urbanas, sem restringir a plataforma a reclamações. O registro de pontos
positivos valoriza boas práticas, acessibilidade e condições de mobilidade.
A organização de dados pode apoiar cidadãos, instituições e jornalistas na consulta de padrões e
situações, mantendo neutralidade e transparência.
Contextualização
Problemas urbanos são percebidos diariamente, mas suas informações ficam dispersas em
reclamações individuais, redes sociais, canais públicos diferentes ou nem chegam a ser
registradas. Barreiras de acessibilidade também podem ser invisíveis para parte da população.
O projeto propõe centralizar registros com localização, fotos, categoria, impacto, confirmações e
status para facilitar a compreensão das condições da cidade.
Escopo
Incluído no MVP
Cadastro, login, mapa, localização, criação de ocorrência, categoria, descrição, foto, impacto,
pontos positivos, confirmação, filtros, histórico e status; painel institucional, área pública e
consulta jornalística com dados agregados.
Fora do MVP
IA para análise de fotos, identificação automática, rotas acessíveis, integrações oficiais,
notificações, transporte público, aplicativo de manutenção, API pública, expansão para outras
cidades, tendências e previsão de incidência.
Problema
Muitas pessoas encontram buracos, calçadas danificadas, iluminação inadequada, falta de
rampas, elevadores quebrados, obstáculos, falhas no transporte e locais de risco, mas não existe
necessariamente uma forma única, organizada e transparente de registrar e acompanhar essas
situações.
O desafio aumenta para pessoas com deficiência, idosos e pessoas com mobilidade reduzida,
que enfrentam barreiras que podem não ser percebidas por outras pessoas.
Objetivo Geral
Desenvolver uma plataforma colaborativa que permita aos cidadãos registrar, visualizar, confirmar
e acompanhar problemas urbanos e questões relacionadas à acessibilidade, utilizando
geolocalização e dados organizados para facilitar a compreensão das condições da cidade.
Visão do Projeto
O Olhar Urbano é uma plataforma colaborativa baseada em mapa que transforma percepções da
população em informações georreferenciadas sobre problemas urbanos, acessibilidade e pontos
positivos.
Slogan: A cidade pelos olhos de quem vive nela.
Tipo: TCC de Desenvolvimento de Sistemas.
🟡
Status:
Diretriz
 Em desenvolvimento.
A plataforma organiza relatos para consulta pública e institucional, sem substituir a verificação
oficial de órgãos responsáveis ou a apuração jornalística.
Visão do Futuro
Evoluções possíveis: IA para fotos, rotas acessíveis, integrações oficiais, notificações, transporte
público, aplicativo para equipes de manutenção, API pública, expansão para outras cidades,
análise de tendências e previsão de regiões com maior incidência.
Todas são futuras, não fazem parte do MVP e dependem de validação e decisões posteriores.
Objetivos Específicos
1.
2.
3.
4.
5.
6.
7.
8.
9.
10.
11.
12.
13.
14.
15.
Permitir cadastro e autenticação.
Registrar ocorrências urbanas.
Posicionar ocorrências no mapa por geolocalização.
Permitir envio de fotografias.
Categorizar problemas.
Identificar impacto.
Permitir confirmação comunitária.
Registrar pontos positivos.
Oferecer filtros por categoria, localização e status.
Criar indicadores.
Disponibilizar informações públicas organizadas.
Criar área institucional de consulta e acompanhamento.
Criar área de consulta para jornalistas.
Criar mecanismos de moderação.
Preservar a privacidade dos usuários.
Limitações
O registro comunitário não é verificação oficial.
A qualidade dos dados depende das informações enviadas e da moderação.
Parcerias e integrações públicas ainda não existem como decisão do projeto.
🔴
Tecnologias, arquitetura, provedor de mapas, armazenamento e políticas de retenção estão
 A definir.
O MVP não cobre as funcionalidades futuras listadas.
02. Usuários e Personas
Documenta os perfis que utilizam ou consultam a plataforma, suas necessidades, permissões e
limites.
Princípios
A plataforma deve ser útil sem exigir que a pessoa informe condição de saúde ou deficiência.
Dados pessoais não devem ser expostos publicamente sem necessidade.
A atuação institucional deve ser neutra e auditável.
Jornalista
Pode consultar dados públicos, tendências, problemas por região, acessibilidade, ocorrências e possíveis paut…
Cidadão
Pode · Visualizar o mapa e os dados públicos. · Registrar ocorrências e pontos positivos. · Enviar fotos, descriç…
Pessoas com Mobilidade Reduzida
Inclui cadeirantes, idosos, pessoas com dificuldade de locomoção, pessoas com deficiência visual e outras sit…
Administrador
Possui gerenciamento geral da plataforma, incluindo configuração de categorias, perfis, permissões, moderaç…
Moderador
Responsabilidades · Analisar denúncias. · Identificar spam e conteúdo inadequado. · Lidar com registros duplic…
Organizações e Instituições
Perfil de consulta para universidades, organizações de acessibilidade, associações, instituições públicas e veíc…
Vereadores
Pode consultar ocorrências públicas, demandas, indicadores e problemas por região, se essa área for impleme…
Prefeitura
Acesso institucional planejado · Visualizar ocorrências e mapas. · Consultar indicadores e regiões com concent…
Jornalista
Pode consultar dados públicos, tendências, problemas por região, acessibilidade, ocorrências e
possíveis pautas.
A plataforma fornece dados e relatos; não substitui a verificação jornalística, a checagem de
fontes ou a apuração independente.
Cidadão
Pode
Visualizar o mapa e os dados públicos.
Registrar ocorrências e pontos positivos.
Enviar fotos, descrição, localização e impacto.
Confirmar ocorrências de outras pessoas.
Acompanhar seus registros e seus status.
Cuidados
Dados pessoais devem ser minimizados e não expostos publicamente sem necessidade.
Pessoas com Mobilidade Reduzida
Inclui cadeirantes, idosos, pessoas com dificuldade de locomoção, pessoas com deficiência
visual e outras situações de mobilidade reduzida.
Necessidades
Informações claras sobre barreiras e acessibilidade.
Interface navegável por diferentes meios de interação.
Registro e consulta sem obrigação de declarar condição pessoal de saúde ou deficiência.
Categorias e descrições que representem obstáculos reais.
Administrador
🔴
Possui gerenciamento geral da plataforma, incluindo configuração de categorias, perfis,
permissões, moderação, auditoria e manutenção operacional.
O conjunto exato de permissões, segregação de funções e procedimentos de recuperação está
 A definir.
Moderador
Responsabilidades
Analisar denúncias.
Identificar spam e conteúdo inadequado.
Lidar com registros duplicados.
Aplicar regras de moderação.
Registrar decisões relevantes no histórico/auditoria.
Critérios, filas e permissões detalhadas:
Organizações e Instituições
🔴
 A definir.
Perfil de consulta para universidades, organizações de acessibilidade, associações, instituições
públicas e veículos de comunicação.
Possíveis usos
Consultar dados agregados.
Apoiar estudos e ações de acessibilidade.
Identificar iniciativas positivas.
Construir parcerias futuras.
Parcerias são hipóteses de sustentabilidade e não devem ser tratadas como existentes.
Vereadores
Pode consultar ocorrências públicas, demandas, indicadores e problemas por região, se essa área
for implementada.
Restrições
Não pode apagar denúncias, alterar registros de cidadãos, manipular estatísticas, remover
críticas ou transformar a plataforma em ferramenta eleitoral.
Acesso institucional e permissões detalhadas:
Prefeitura
Acesso institucional planejado
Visualizar ocorrências e mapas.
 A definir.
Consultar indicadores e regiões com concentração de problemas.
Alterar status conforme permissões.
Registrar atualizações.
🔴
Nenhuma parceria ou integração oficial é considerada existente. Perfis, permissões e fluxo
institucional estão
 A definir.
03 . Requisitos
🔴
Consolida requisitos funcionais, não funcionais, regras de negócio, segurança e acessibilidade.
Critérios gerais
Cada requisito deve possuir ID, tipo, descrição, prioridade, status e módulo.
Requisitos ainda não decididos devem ser marcados como  A definir.
A base de dados de Requisitos desta área é a fonte operacional para acompanhamento.
Requisitos de Acessibilidade
Não exigir declaração de deficiência ou condição de saúde. · Usar linguagem clara, contraste adequado e nave…
Requisitos de Segurança
Proteger dados pessoais e minimizar coleta. · Autenticar usuários e controlar permissões por perfil. · Proteger…
Regras de Negócio
Confirmação comunitária ≠ verificação oficial. · Ocorrências podem ser públicas sem expor nome, e-mail ou tel…
Requisitos Funcionais
Table · Detalhamento e rastreabilidade: base de Requisitos.
Requisitos Não Funcionais
Usabilidade: fluxos claros e linguagem compreensível. · Acessibilidade: interface inclusiva e compatível com dif…
Tabela de Requisitos
Matriz de Requisitos
Requisitos de Acessibilidade
Não exigir declaração de deficiência ou condição de saúde.
Usar linguagem clara, contraste adequado e navegação compreensível.
Considerar pessoas cegas ou com baixa visão, cadeirantes, idosos e pessoas com dificuldade
de locomoção.
Oferecer alternativas textuais para imagens e informações essenciais.
Garantir que mapa, filtros, formulários e status tenham alternativa acessível.
Critério técnico/normativo de conformidade:
Requisitos de Segurança
Proteger dados pessoais e minimizar coleta.
Autenticar usuários e controlar permissões por perfil.
Proteger contra spam, abuso e conteúdo inadequado.
Preservar identidade do denunciante quando necessário.
Manter histórico de alterações e auditoria.
Evitar exposição pública de nome, e-mail e telefone sem necessidade.
🔴
🔴
 A definir.
Definir autenticação, armazenamento seguro, retenção, recuperação e resposta a incidentes:
 A definir.
Regras de Negócio

1. Confirmação comunitária ≠ verificação oficial.
2. Ocorrências podem ser públicas sem expor nome, e-mail ou telefone.
3. O acesso básico do cidadão deve ser gratuito.
4. Pontos positivos são parte central do produto, não um recurso secundário.
5. Vereadores não podem apagar denúncias, alterar registros, manipular estatísticas ou remover
   críticas.
6. A plataforma deve manter neutralidade institucional e não pode ser ferramenta eleitoral.
7. Alterações relevantes devem ter histórico/auditoria.
8. Status devem seguir o fluxo documentado e as permissões atribuídas.
9. Parcerias e integrações oficiais só podem ser declaradas após confirmação real.
   Requisitos Funcionais
   ID Requisito Prioridade Status
   RF-01 Cadastrar e
   autenticar usuários
   Alta 🟡 Planejado
   RF-02 Registrar ocorrência
   com descrição,
   categoria e
   localização
   Alta 🟡 Planejado
   RF-03 Enviar foto e informar
   impacto
   Alta 🟡 Planejado
   RF-04 Visualizar mapa,
   filtros e status
   Alta 🟡 Planejado
   RF-05 Confirmar ocorrência
   comunitariamente
   Alta 🟡 Planejado
   RF-06 Registrar pontos
   positivos
   Alta 🟡 Planejado
   RF-07 Manter histórico do
   usuário
   Média 🟡 Planejado
   RF-08 Oferecer áreas
   pública, institucional
   e jornalística
   Média 🟡 Planejado
   🟡
   RF-09
   Moderar conteúdo e
   registrar
   atualizações
   Alta
   Planejado
   Detalhamento e rastreabilidade: base de Requisitos.
   Requisitos Não Funcionais
   Usabilidade: fluxos claros e linguagem compreensível.
   Acessibilidade: interface inclusiva e compatível com diferentes necessidades.
   🔴
   Desempenho:
   A definir após escolha da arquitetura e volume esperado.
   Disponibilidade:
   A definir.
   🔴
   Escalabilidade: estrutura preparada para novos módulos e cidades futuras.
   Manutenibilidade: documentação e separação de responsabilidades.
   🔴
   Compatibilidade:
   A definir conforme plataformas escolhidas.
   Observabilidade: histórico, auditoria e registro de erros planejados.
   Tabela de Requisitos
   Matriz de Requisitos

# Title ID Tipo Descrição

Prioridad
1
Registro de Ocorrências
2
Registro de pontos positiv
3
Histórico do usuário
4
Cadastro e autenticação d
5
Visualização e filtros no m
6
Confirmação comunitária
7
8
Privacidade e minimização
Acessibilidade da interfac
RF - 02
Funcional
Registrar ocorrê
RF - 05
Funcional
RF - 06
Funcional
RF - 01
Funcional
RF - 03
Funcional
RF - 04
Funcional
RNF - 01
RNF - 02
Segurança
Acessibilidad
Alta
Registrar locais a
Alta
Permitir acompa
Permitir cadastro
Visualizar dados
Permitir confirm
Média
Alta
Alta
Alta
Proteger dados p
Alta
Considerar tecla
Alta
Catálogo funcional do Olhar Urbano, incluindo mapa, cadastro, ocorrências, confirmação
comunitária, pontos positivos, filtros, indicadores, moderação e áreas institucionais.
MVP
O MVP prioriza cadastro, login, mapa, localização, criação de ocorrência, categoria, descrição,
foto, impacto, pontos positivos, confirmação, filtros, histórico e status; também contempla áreas
pública, institucional e jornalística.
Categorias
Categorias iniciais:  ·
Cadastro e Login
🛣 Infraestrutura;  ·
♿ Acessibilidade;  ·
�
� Iluminação;  ·
�
� Obras;  ·
�
� Transporte;  ·…
Permite criar conta, autenticar, encerrar sessão e acessar recursos que exigem identificação. Dados coletados…
Registro de Ocorrências
Formulário para título/descrição, categoria, localização, fotos, impacto e envio. Deve informar que o registro é…
Mapa
Tela central para visualizar ocorrências e pontos positivos, localização, filtros por categoria/status/período, pes…
Geolocalização
Posiciona a ocorrência no mapa e permite consultar por região. Precisão, consentimento, tratamento de coord…
Fotos
Permite anexar evidências visuais às ocorrências e pontos positivos. Regras de tamanho, formatos, compressã…
Filtros
Filtros planejados: categoria, localização/região, status e período. Devem estar disponíveis no mapa e nas área…
Confirmação Comunitária
Outros usuários podem confirmar uma ocorrência. Exemplo: “Elevador quebrado — 23 pessoas confirmaram”. ·…
Pontos Positivos
Recurso essencial e diferencial do projeto. Permite registrar locais acessíveis, boas calçadas, rampas adequad…
Impacto da Ocorrência
O usuário informa o impacto percebido para ajudar na priorização e nos filtros. Escala, critérios e relação com…
Status das Ocorrências
�
� Relatada: registro enviado e ainda não analisado. ·
Moderação
🔵 Confirmada: recebeu confirmação comunitária; não…
Análise de denúncias, spam, conteúdo inadequado, duplicidades e aplicação das regras. Decisões relevantes…
Painel da Prefeitura
Área institucional planejada com login, dashboard, mapa, lista de ocorrências, consulta de usuários conforme…
Área de Vereadores
Consulta institucional de ocorrências públicas, demandas, indicadores e problemas por região. · Sem apagar d…
Área Jornalística
Consulta de dados públicos, mapas, filtros, estatísticas, acessibilidade e dados agregados para identificar ten…
Histórico do Usuário
Área para acompanhar ocorrências, pontos positivos, confirmações e atualizações relacionadas ao usuário. Vi…
Indicadores
Indicadores planejados sobre quantidade, categorias, status, regiões, períodos, confirmações e acessibilidade…
Dados Públicos
Disponibiliza ocorrências, pontos positivos, mapas, filtros e indicadores de forma organizada e neutra, evitand…
Mapa de Calor
Funcionalidade futura para identificar regiões com maior concentração de ocorrências. Não faz parte da decis…
Ocorrencias
Preview of the page will be displayed here. Click to add content.
Funcionalidades Futura
Estas funcionalidades não fazem parte do MVP e ficam separadas para evolução posterior: · Inteligência artifici…
Categorias
Categorias iniciais:
�
�
♿
💡
🚧
🚌
🚦
⚠
🏞
📍
 Infraestrutura;
 Acessibilidade;
 Iluminação;
 Obras;
 Transporte;
 Trânsito;
 Risco;
 Espaços Públicos;
 Outros.
Exemplos: buracos, calçadas quebradas, falta de rampas, elevadores quebrados, semáforos com
problemas, ruas sem iluminação, pontos de ônibus inacessíveis, obstáculos, locais perigosos e
obras.
Cadastro e Login
Permite criar conta, autenticar, encerrar sessão e acessar recursos que exigem identificação.
Dados coletados devem ser minimizados.
Método de autenticação e recuperação de conta:
�
�
 A definir.
Registro de Ocorrências
Formulário para título/descrição, categoria, localização, fotos, impacto e envio. Deve informar que
o registro é comunitário e não equivale a verificação oficial.
Mapa
Tela central para visualizar ocorrências e pontos positivos, localização, filtros por categoria/
status/período, pesquisa de regiões e concentração de ocorrências.
Mapa de calor: futuro, fora do MVP inicial se não houver capacidade técnica definida.
Geolocalização
Posiciona a ocorrência no mapa e permite consultar por região. Precisão, consentimento,
tratamento de coordenadas sensíveis e provedor de mapas:
Fotos
 A definir.
Permite anexar evidências visuais às ocorrências e pontos positivos. Regras de tamanho,
formatos, compressão, armazenamento, metadados e moderação:  A definir.
Fotos não devem expor dados pessoais desnecessários.
Filtros
Filtros planejados: categoria, localização/região, status e período. Devem estar disponíveis no
mapa e nas áreas de consulta pública, institucional e jornalística.
Confirmação Comunitária
Outros usuários podem confirmar uma ocorrência. Exemplo: “Elevador quebrado — 23 pessoas
confirmaram”.
Confirmação comunitária ≠ verificação oficial. Uma ocorrência muito confirmada ainda pode
não ter sido validada pelo órgão responsável. Regras contra abuso e duplicidade:  A definir.
Pontos Positivos
Recurso essencial e diferencial do projeto. Permite registrar locais acessíveis, boas calçadas,
rampas adequadas, estabelecimentos acessíveis, espaços públicos adaptados, boas condições
de mobilidade e iniciativas positivas.
Impacto da Ocorrência
🔴
O usuário informa o impacto percebido para ajudar na priorização e nos filtros. Escala, critérios e
relação com prioridade institucional:
 A definir; não deve substituir análise técnica.
Status das Ocorrências
�
�
🔵
🟠
🔧
🟢
⚫
Relatada: registro enviado e ainda não analisado.
Confirmada: recebeu confirmação comunitária; não é verificação oficial.
Em análise: está em avaliação/moderação ou consulta institucional.
Em manutenção: ação de correção foi informada.
Resolvida: problema marcado como solucionado conforme atualização registrada.
Arquivada: retirada do fluxo ativo por regra, duplicidade ou encerramento.
Quem pode alterar cada status e o fluxo de transição:
auditoria.
 A definir; mudanças devem ter
�
�
Moderação
Análise de denúncias, spam, conteúdo inadequado, duplicidades e aplicação das regras. Decisões
relevantes devem preservar histórico e permitir auditoria; critérios e permissões:
Painel da Prefeitura
 A definir.
Área institucional planejada com login, dashboard, mapa, lista de ocorrências, consulta de
usuários conforme permissão, atualização de status, indicadores e filtros.
Não implica parceria ou integração oficial existente.
Área de Vereadores
Consulta institucional de ocorrências públicas, demandas, indicadores e problemas por região.
Sem apagar denúncias, alterar registros, manipular estatísticas, remover críticas ou criar rankings
políticos/eleitorais.
Área Jornalística
Consulta de dados públicos, mapas, filtros, estatísticas, acessibilidade e dados agregados para
identificar tendências e possíveis pautas.
Relatos e dados devem ser verificados pelo jornalista; a plataforma não substitui apuração.
Histórico do Usuário
Área para acompanhar ocorrências, pontos positivos, confirmações e atualizações relacionadas
ao usuário. Visibilidade, retenção e exportação:
 A definir.
 A definir.
🔴
Indicadores planejados sobre quantidade, categorias, status, regiões, períodos, confirmações e
acessibilidade. Fórmulas, filtros, atualização e visualizações:
Dados Públicos
 A definir.
Disponibiliza ocorrências, pontos positivos, mapas, filtros e indicadores de forma organizada e
neutra, evitando exposição desnecessária de nome, e-mail e telefone.
Granularidade, anonimização e política de publicação:
 A definir.
Mapa de Calor
Funcionalidade futura para identificar regiões com maior concentração de ocorrências. Não faz
parte da decisão técnica do MVP; algoritmo, granularidade e critérios de privacidade:  A
definir.
Funcionalidades Futura
Estas funcionalidades não fazem parte do MVP e ficam separadas para evolução posterior:
Inteligência artificial para análise de fotografias.
Identificação automática de problemas.
Planejamento de rotas acessíveis.
Integração oficial com órgãos públicos.
Notificações.
Integração com transporte público.
Aplicativo para equipes de manutenção.
API pública.
Expansão para outras cidades.
Análise de tendências.
Previsão de regiões com maior incidência de problemas.
🔴
 A definir. Nenhuma integração ou parceria
�
�
Prioridade, viabilidade, tecnologia e dependências:
futura deve ser tratada como existente.
05 . UX\UI
Documenta identidade visual, paleta, tipografia, mascote, wireframes, protótipo, design system,
fluxos e acessibilidade da interface.
Regra visual
🔴
Usar emojis apenas nos títulos principais. Decisões de cores, fontes, mascote e componentes
ainda não informadas ficam como
 A definir.
Figma

Created with Figma
Publisher Figma Published 9/25/2026
Stitch - Design with AI

Stitch generates UIs for mobile and web applications, making design ideation fast and easy.
https://stitch.withgoogle.com/preview/5465748324141359538?node-id=1a39624da9e341be8f1896cdee39b02d
Wireframes
Registrar estruturas de mapa, cadastro/login, criação de ocorrência, detalhe, confirmação, pontos positivos, hi…
Paleta de Cores
Image · O guia especifica 8 cores principais com suas respectivas funções no sistema: · Laranja do Mascote (#…
Tipografia e Ìcones
Image · Fonte Utilizada: Poppins (descrita como "Moderna, legível e amigável"). A imagem exibe o alfabeto co…
Identidade Visual
Image · Título Principal: "Mais uma cidade melhor, juntos." · Subtítulo: "Sua rua, sua voz, mais mudanças para…
Protótipo
Protótipo navegável para validar fluxos do MVP, acessibilidade e entendimento de status. Ferramenta, link e ve…
Mascote Ollie
Image · Image · Image · Image · Image · Image · Image · Image · Image · Image
Fluxos de Navegação
Fluxos prioritários:  · visualizar mapa → filtrar → abrir ocorrência; cadastrar/login → registrar; registrar → confir…
Desing System
Componentes, tokens, estados, formulários, cards, filtros, mapas, alertas, tabelas e padrões de acessibilidade.…
Acessibilidade da Interface
Considerar teclado, leitor de tela, contraste, foco visível, textos alternativos, linguagem clara, tamanho ajustáv…
Wireframes
Registrar estruturas de mapa, cadastro/login, criação de ocorrência, detalhe, confirmação, pontos
positivos, histórico, painel institucional e consulta pública.
Ferramenta e versões:
�
�
Paleta de Cores
 A definir.
O guia especifica 8 cores principais com suas respectivas funções no sistema:
Laranja do Mascote ( #F5A623 ): Cor principal, botões e destaques.
Laranja Escuro ( #D97818 ): Hover (efeito ao passar o mouse), ícones e detalhes.
Azul Petróleo ( #164A5B ): Navegação, títulos e elementos importantes.
Azul Claro ( #DCEFF4 ): Fundos, mapas e áreas informativas.
Verde ( #4CAF72 ): Situação positiva / problema resolvido.
Amarelo ( #F4C542 ): Atenção / problema em análise.
Vermelho ( #D9534F ): Problemas críticos / denúncias.
Fundo ( #F7F8FA ): Fundo principal.
Texto ( #252525 ): Textos e títulos.
Cores
Hex
Uso
Laranja - Mascote
#F5A623
Cor principal, botões e
destaques
Laranja Escuro
#D97818
Hover, ícones e detalhes
Azul Petróleo
#164A5B
Navegação, títulos e
elementos importantes
Azul Claro
#DCEFF4
Fundos, mapas e áreas
informativas
Verde
#4CAF72
Situação positiva / problema
resolvido
Vermelho
#D9534F
Problemas críticos /
denúncias
Amarelo
#F4C542
Atenção / problema em
análise
Branco acinzentado
#F7F8FA
Fundo principal
Cinza - Carvão
#252525
Textos e títulos
Tipografia e Ìcones
Fonte Utilizada: Poppins (descrita como "Moderna, legível e amigável"). A imagem exibe o
alfabeto completo em maiúsculas e minúsculas, além dos numerais de 0 a 9.
Ícones de Linha (Outline): Apresenta uma coleção com 6 ícones na cor azul petróleo:
Home / Casa
Pino de localização / Mapa
Sino de notificação
Perfil de usuário / Boneco
Documento / Prancheta de relatório
Engrenagem de configurações
Barra de Amostragem: Uma linha horizontal no rodapé direito exibe círculos com a aplicação
lado a lado das cores principais do projeto.
Identidade Visual
Título Principal: "Mais uma cidade melhor, juntos."
Subtítulo: "Sua rua, sua voz, mais mudanças para Limeira."
Mascote: Um gato laranja com uma coleira contendo a letra "L" (de Limeira).
Descrição da Paleta: "Cores que traduzem a energia da nossa cidade, a confiança da
tecnologia e o cuidado com as pessoas."
Protótipo
🔴
Protótipo navegável para validar fluxos do MVP, acessibilidade e entendimento de status.
Ferramenta, link e versão:
 A definir.
Mascote Ollie

Fluxos de Navegação
Fluxos prioritários:
visualizar mapa → filtrar → abrir ocorrência; cadastrar/login → registrar; registrar → confirmar;
consultar histórico; moderar; atualizar status institucional.
Diagramas e ferramenta:
Desing System
 A definir.
🔴
🔴
Componentes, tokens, estados, formulários, cards, filtros, mapas, alertas, tabelas e padrões de
acessibilidade. Estrutura e biblioteca:
 A definir.
Acessibilidade da Interface
Considerar teclado, leitor de tela, contraste, foco visível, textos alternativos, linguagem clara,
tamanho ajustável e alternativa ao mapa visual.
Padrão de conformidade e plano de validação:
06. Banco de Dados
 A definir.
🔴
Área de modelagem conceitual e lógica do sistema, entidades, relacionamentos e dicionário de
dados.
Entidades iniciais
Usuário · Ocorrência · Categoria · Foto · Confirmação · Atualização · Denúncia · Status · Ponto
Positivo.
Nota
O SGBD, estratégia de migração, normalização detalhada e decisões de infraestrutura estão  A
definir.
Modelo Conceitual
Representar Usuário, Ocorrência, Categoria, Foto, Confirmação, Atualização, Denúncia, Status e Ponto Positivo…
Modelo Lógico
Converter entidades e relacionamentos em estruturas persistentes, chaves, restrições e índices. · SGBD, norm…
Entidades
Usuário · Ocorrência · Categoria · Foto · Confirmação · Atualização · Denúncia · Status · Ponto Positivo · Atribut…
Relacionamentos
Relações esperadas: usuário registra ocorrências e pontos positivos; ocorrência pertence a categoria e status;…
Dicionário de Dados
Registrar para cada campo: entidade, nome, descrição, tipo, tamanho/formato, obrigatório, origem, regra de va…
Olhar Urbano — Guia de configuração do Firebase
Onde salvar no repositório: docs/firebase-requisitos.md (arquivo novo) · Última revisão: 29/09/2026 · Respons…
Modelo Conceitual
Representar Usuário, Ocorrência, Categoria, Foto, Confirmação, Atualização, Denúncia, Status e
Ponto Positivo, incluindo atributos e regras de negócio.
Diagrama e ferramenta:
 A definir.
🔴
Modelo Lógico
Converter entidades e relacionamentos em estruturas persistentes, chaves, restrições e índices.
SGBD, normalização detalhada e estratégia de migração:  A definir.
Entidades
Usuário
Ocorrência
Categoria
Foto
Confirmação
Atualização
Denúncia
Status
Ponto Positivo
Atributos obrigatórios e opcionais:
Relacionamentos
 A definir.
🔴
Relações esperadas: usuário registra ocorrências e pontos positivos; ocorrência pertence a
categoria e status; ocorrência pode possuir fotos, confirmações, atualizações e denúncias.
Cardinalidades e regras de integridade:
�
�
 A definir.
Dicionário de Dados
Registrar para cada campo: entidade, nome, descrição, tipo, tamanho/formato, obrigatório,
origem, regra de validação, visibilidade e observações de privacidade.
Preenchimento detalhado:
�
�
 A definir conforme o modelo lógico.
Olhar Urbano — Guia de configuração do Firebase
Onde salvar no repositório: docs/firebase-requisitos.md (arquivo novo)
Última revisão: 29/09/2026
Responsável principal: integrante de banco de dados
Apoio: integrante de sistemas (Etapa 8 e variáveis de ambiente)
Este documento reúne tudo o que precisa ser feito e decidido no Firebase e nos serviços
associados (Cloudinary) para o projeto funcionar usando somente planos gratuitos. Siga na
ordem. Marque os itens do checklist final (seção 15) ao concluir cada um.
Sumário
1.
2.
3.
4.
5.
6.
7.
8.
9.
10.
11.
12.
13.
14.
15.
16.
Visão geral e decisões já tomadas
O que será usado e o que NÃO será usado
Divisão de responsabilidades
Pré-requisitos
Criar o projeto Firebase
Authentication
Cloud Firestore (criação do banco)
Modelo de dados detalhado
Regras de segurança do Firestore
Dados iniciais (categorias e primeiro administrador)
Índices do Firestore
Registrar o app Web e variáveis de ambiente
Cloudinary (fotos)
Limites do plano gratuito e boas práticas
Checklist final
Testes de validação
Problemas comuns e soluções
17.
18.
Pendências para fases futuras

1. Visão geral e decisões já tomadas
   Item
   Plano do Firebase
   Autenticação
   Banco de dados
   Decisão
   Spark (gratuito), sem cartão de crédito
   Firebase Authentication, e-mail e senha
   Um único Cloud Firestore (banco
   (default) )
   Fotos
   Cloudinary (plano gratuito). O Firestore
   guarda só a URL
   Notificações
   Notificações dentro do app (documentos em
   notifications ). Push real fica para o futuro
   Regras de gestor
   Campo role no documento do usuário em
   users
   Cloud Functions
   Não usar (exigem plano Blaze)
   Contador de apoios
   Contagem dos documentos de supports ,
   sem campo editável
   Por que o Storage do Firebase não é usado: desde as mudanças anunciadas pelo Google, o
   Cloud Storage for Firebase exige o plano Blaze (pago por uso, com cartão). Projetos no Spark não
   têm acesso a nenhum bucket e recebem erros 402/403. Como o grupo não possui cartão, as
   fotos vão para o Cloudinary.
2. O que será usado e o que NÃO será usado
   Será usado
   Firebase Authentication
   Cloud Firestore (um banco só)
   Registro de app Web (painel) e, mais adiante, app Android (Flutter)
   Cloudinary (fora do Firebase) para as imagens
   NÃO criar / NÃO ativar
   ❌
   Realtime Database (é outro banco, desnecessário)
   Cloud Storage for Firebase (exige Blaze) ❌
   ❌ Cloud Functions (exigem Blaze)
   ❌ Firebase Hosting (não é necessário para o TCC agora)
   ❌ Login com telefone (exige Blaze) e login com Google/outros provedores (fora do escopo)
   ❌ Upgrade para Blaze, em nenhuma hipótese
3. Divisão de responsabilidades
   Tarefa Banco Sistemas
   Criar o projeto Firebase ✅
   Convidar o outro integrante
   como Proprietário
   ✅
   Authentication ✅
   Criar o Firestore e escolher a
   região
   ✅
   Regras e arquivo firebase/
   firestore.rules no Git
   ✅
   Modelo de dados (aprovação
   conjunta)
   ✅ ✅
   Categorias iniciais e primeiro
   admin
   ✅
   Índices ✅
   Registrar o app Web e
   entregar as variáveis
   ✅
   Guardar as variáveis no .env
   local
   ✅
   Configurar o Cloudinary ✅ ou ✅ (qualquer um)
   Usar o modelo de dados no
   código
   ✅
   Regra de ouro: o modelo de dados (seção 8) é o contrato entre os dois. Nenhuma alteração de
   nome de campo ou de coleção sem avisar o outro.
4. Pré-requisitos
   Uma conta Google (Gmail) da integrante de banco. Recomenda-se uma conta do projeto ou
   pessoal de confiança, pois quem cria o projeto fica como Proprietário.
   A outra integrante também precisa de uma conta Google para ser convidada.
   Acesso ao console:
   https://console.firebase.google.com
   Um navegador atualizado (Chrome, Edge ou Firefox).
   O repositório do projeto já criado no GitHub.
5. Criar o projeto Firebase
   5.1 Criar
6. 
7. 
8. 
9. 

Acesse o console e clique em Criar um projeto (ou Adicionar projeto).
Nome: olhar-urbano . O Firebase gera um Project ID (por exemplo olhar-urbano-a1b2c ).
Anote-o. Ele não pode ser alterado depois.
Google Analytics: desative. Simplifica e não é necessário.
Clique em Criar projeto e aguarde.
5.2 Confirmar o plano
1.
No canto inferior esquerdo do console deve aparecer Spark (sem custo).
2.
Nunca clique em "Fazer upgrade".
5.3 Convidar o outro integrante como Proprietário
⚙
1.
2.
3.
4.
Clique na engrenagem
→ Configurações do projeto → aba Usuários e permissões.
Adicionar membro → e-mail Google da outra integrante.
Papel: Proprietário.
Confirme com ela que o convite chegou (ela também recebe um e-mail) e que o projeto
aparece na lista dela.
Por que Proprietário: assim as duas conseguem mexer em regras, usuários e configurações, e
ninguém fica dependente da outra, o que é importante perto do prazo.
6. Authentication
1.
2.
3.
4.
Menu Build → Authentication → Vamos começar.
Aba Método de login → E-mail/senha → Ativar o primeiro botão (e-mail/senha).
NÃO ativar "Link de e-mail (login sem senha)".
Salvar.
Configurações a conferir
Domínios autorizados (Authentication → Configurações → Domínios autorizados):
localhost já vem por padrão. Isso permite testar o painel em http://localhost:5173 . Se
algum dia hospedarem o painel, será preciso adicionar o domínio.
Política de senha: o padrão do Firebase exige no mínimo 6 caracteres. Para o TCC pode ficar
assim. Na interface, as telas devem orientar o usuário (por exemplo, "mínimo 6 caracteres").
Como usuários e papéis funcionam neste projeto
A conta de login (e-mail e senha) fica em Authentication.
O papel ( citizen , manager , admin ) fica no documento users/{uid} no Firestore.
O UID do Authentication é o ID do documento em users .
Cidadão: cria a própria conta pelo app. O documento em users é gravado com role =
citizen .
Gestor / admin: não se cadastram sozinhos. Um administrador cria a conta e define o papel
manualmente (seção 10.3). Isso é proposital: impede que alguém se promova.
7. Cloud Firestore (criação do banco)
1.
2.
3.
4.
5.
6.
Menu Build → Firestore Database → Criar banco de dados.
Edição: Standard.
ID do banco: deixe (default) .
Localização: southamerica-east1 (São Paulo) .
⚠
Não dá para mudar depois. Se errar, é preciso criar outro projeto.
Regras de segurança: escolha modo de produção. Assim o banco começa bloqueado e
nada fica aberto.
Ativar.
Nunca use o "modo de teste". Ele deixa o banco aberto para qualquer pessoa por 30 dias e viola
o requisito de segurança do escopo.
8. Modelo de dados detalhado
Convenções:
Nomes de coleções e campos em minúsculas, sem acento e sem espaço ( descricao , não
descrição ).
Nomes de campos compostos em camelCase ( criadoEm , previsaoResolucao ).
Datas como tipo timestamp do Firestore (nunca texto).
Valores fixos (status, papéis) como texto em minúsculas com underline.
8.1 users
ID do documento: o UID do Authentication.
Campo Tipo Obrigatório Descrição / valores
nome string sim Nome completo
email string sim E-mail da conta
role string sim citizen, manager
ou admin
fcmToken string não Reservado para push
futuro
criadoEm timestamp sim Data de criação
Exemplo:
users/9F2kQxExampleUid
  nome: "Maria Silva"
  email: "maria@exemplo.com"
  role: "citizen"
  criadoEm: 29/09/2026 10:00
8.2 categories
ID do documento: identificador em texto, escolhido à mão (por exemplo infraestrutura).
Campo Tipo Obrigatório Descrição
nome string sim Nome exibido
icone string sim Nome do ícone
(referência para o
app/painel)
cor string sim Cor hexadecimal da
paleta
ativa boolean sim true = aparece nas
telas
8.3 statuses (opcional agora)
Preparada para status configuráveis no futuro. Não é obrigatório cadastrar nada por enquanto.
O MVP usa os quatro status fixos como texto.
Campo Tipo Descrição
nome string Rótulo exibido
cor string Hexadecimal
ordem number Ordem na sequência
Status fixos do MVP (valores gravados em occurrences.status):
Valor gravado Rótulo exibido Cor da identidade Ícone
registrada Registrada Vermelho #D9534F
(selo "Problema")
Exclamação
em_analise Em análise Amarelo #F4C542 Relógio
em_andamento Em andamento Azul petróleo
#164A5B
Ferramenta/relógio
de areia
resolvida Resolvida Verde #4CAF72 Check
Observação: a identidade visual define selos apenas para Resolvido, Em análise e Problema. A
cor de "Em andamento" (petróleo) e o mapeamento de "Registrada" para "Problema" são uma
proposta a confirmar pelo grupo. Nunca usar cor como único indicador; sempre com ícone e
texto.
8.4 occurrences
ID do documento: gerado automaticamente pelo Firestore.
Campo Tipo Obrigatório Descrição
userId string sim UID do autor (==
auth.uid na
criação)
categoryId string sim ID de um documento
de categories
descricao string sim Texto do problema
photoUrl string não URL da foto no
Cloudinary
lat number sim Latitude
lng number sim Longitude
bairro string sim Bairro (para filtro e
dashboard)
status
previsaoResolucao
criadoEm
atualizadoEm
Observações:
string
sim
Um dos quatro
status. Na criação
deve ser
registrada
timestamp
não
Preenchido pelo
gestor
timestamp
sim
Data de criação
timestamp
sim
Última alteração
Não existe campo apoiosCount . A quantidade de apoios é obtida contando documentos de
supports com o mesmo occurrenceId .
Duplicidade (50 m, mesma categoria): a busca será feita por categoryId e faixa de lat /
lng , refinando a distância no próprio app. Se o desempenho pedir, adicionaremos um campo
geohash numa fase posterior.
Privacidade (LGPD): exibir na interface pública apenas o necessário sobre o autor (por
exemplo, primeiro nome ou nada). Documentar no TCC o aviso de termos de uso e a
possibilidade de moderação.
8.5 supports
ID do documento: {occurrenceId}_{userId} (montado pelo app). Isso impede apoio
duplicado e apoio em nome de outra pessoa.
Campo
Tipo
Obrigatório
Descrição
occurrenceId
userId
criadoEm
string
sim
ID da ocorrência
apoiada
string
sim
UID de quem apoiou
timestamp
sim
Data do apoio
Um apoio não pode ser alterado nem apagado nesta versão (regra). Se for necessário
"desapoiar" no futuro, altera-se a regra de forma controlada.
8.6 works (obras) e road_blocks (interdições)
Fase 3. Estrutura prevista:
Campo Tipo Descrição
titulo string Título
descricao string Detalhes
lat / lng number Localização do ponto
periodo map { inicio: timestamp,
fim: timestamp }
status string Em works: por exemplo
planejada, em_andamento,
concluida
criadoPor string UID do gestor
criadoEm timestamp Data de criação
Se uma interdição afetar um trecho (e não um ponto), será necessário definir como armazenar
(por exemplo, lista de coordenadas). A decidir na Fase 3.
8.7 notifications
ID: automático.
Campo Tipo Obrigatório Descrição
userId string sim Destinatário
occurrenceId string sim Ocorrência
relacionada
mensagem string sim Texto exibido
lida boolean sim false ao criar
criadoEm timestamp sim Data
O painel grava a notificação quando o gestor altera o status. O app lê as notificações do usuário
logado.
9. Regras de segurança do Firestore
9.1 Como aplicar

1. Firestore Database → aba Regras.
2. Apague o conteúdo atual e cole o bloco abaixo.
3. Clique em Publicar.
4. 

Salve o mesmo texto no repositório em firebase/firestore.rules (arquivo novo) e faça o
commit. O Git é a cópia oficial; o console é onde se publica.
9.2 Regras completas
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // ---------- Funções auxiliares ---------
    function isSignedIn() {
      return request.auth != null;
    }
    function isOwner(uid) {
      return isSignedIn() && request.auth.uid == uid;
    }
    function hasProfile() {
      return isSignedIn() &&
        exists(/databases/$(database)/documents/users/$(request.auth.uid));
    }
    function userData() {
      return get(/databases/$(database)/documents/users/$
(request.auth.uid)).data;
    }
    function isManager() {
      return hasProfile() && userData().role in ['manager', 'admin'];
    }
    function isAdmin() {
      return hasProfile() && userData().role == 'admin';
    }
    // ---------- Usuários ---------
    match /users/{uid} {
      allow read: if isOwner(uid) || isManager();
      // Ao se cadastrar, o usuário só pode se criar como cidadão
      allow create: if isOwner(uid) && request.resource.data.role == 'citizen';
      // O dono edita seu perfil, mas não muda o próprio papel. Só admin muda
papéis
      allow update: if (isOwner(uid) &&
                        request.resource.data.role == resource.data.role)
                       || isAdmin();
      allow delete: if false;
    }
    // ---------- Categorias e status (configuração) ---------
    match /categories/{id} {
      allow read: if isSignedIn();
      allow write: if isAdmin();
    }
    match /statuses/{id} {
      allow read: if isSignedIn();
      allow write: if isAdmin();
    }
    // ---------- Ocorrências ---------
    match /occurrences/{id} {
      allow read: if isSignedIn();
      allow create: if isSignedIn()
        && request.resource.data.userId == request.auth.uid
        && request.resource.data.status == 'registrada';
      allow update: if isSignedIn() && (
        // Dono: só descrição e foto
        (resource.data.userId == request.auth.uid
          && request.resource.data.diff(resource.data).affectedKeys()
               .hasOnly(['descricao', 'photoUrl', 'atualizadoEm']))
        ||
        // Gestor: só status e previsão
        (isManager()
          && request.resource.data.diff(resource.data).affectedKeys()
               .hasOnly(['status', 'previsaoResolucao', 'atualizadoEm'])
          && request.resource.data.status in
               ['registrada', 'em_analise', 'em_andamento', 'resolvida'])
      );
      allow delete: if isAdmin();
    }
    // ---------- Apoios ---------
    match /supports/{supportId} {
      allow read: if isSignedIn();
      // ID = occurrenceId_userId: impede apoio duplicado e apoio em nome de
outro
      allow create: if isSignedIn()
        && request.resource.data.userId == request.auth.uid
        && supportId == request.resource.data.occurrenceId + '_' +
request.auth.uid
        && exists(/databases/$(database)/documents/occurrences/$
(request.resource.data.occurrenceId));
      allow update, delete: if false;
    }
    // ---------- Obras e interdições ---------
    match /works/{id} {
      allow read: if isSignedIn();
      allow create, update: if isManager();
      allow delete: if isAdmin();
    }
    match /road_blocks/{id} {
      allow read: if isSignedIn();
      allow create, update: if isManager();
      allow delete: if isAdmin();
    }
    // ---------- Notificações ---------
    match /notifications/{id} {
      allow read: if isSignedIn() && resource.data.userId == request.auth.uid;
      allow create: if isManager();
      // O usuário só marca como lida
      allow update: if isSignedIn() && resource.data.userId ==
request.auth.uid
        &&
request.resource.data.diff(resource.data).affectedKeys().hasOnly(['lida']);
      allow delete: if false;
    }
  }
}
Tudo que não está descrito acima é negado por padrão.
9.3 Matriz de permissões (resumo)
Coleção
Ler
Criar
users
próprio usuário
ou gestor
próprio, só como
citizen
Alterar
Apagar
ninguém
próprio (sem
mudar role ) ou
admin
categories /
statuses
logado
admin
admin
admin
occurrences
supports
works /
road_blocks
notifications
logado
logado (dono,
status
registrada )
logado
próprio, ID
composto
logado
gestor/admin
só o destinatário
gestor/admin
9.4 Observações importantes sobre as regras
admin
dono (descrição
e foto) ou gestor
(status e
previsão)
ninguém
ninguém
gestor/admin
admin
só o
destinatário, só
o campo lida
ninguém
Leitura de ocorrências exige login. O escopo prevê que o cidadão cria conta antes de ver o
mapa, então isso é coerente. Se o grupo quiser mapa público sem login, é uma decisão a
registrar antes de alterar a regra.
Custo das regras: cada verificação de papel faz uma leitura extra em users . No volume de
um TCC, isso cabe folgadamente na cota gratuita.
O painel também precisa verificar o papel (interface), mas a proteção real é esta das
regras.
Ninguém aprova mudança de regra "para destravar" um erro sem entender a causa. Ao
ver permission-denied , primeiro identifique qual regra bloqueou (use o Simulador ou o
Monitor de Regras).
10. Dados iniciais
10.1 Como o console grava
Gravações feitas pelo console ignoram as regras. Por isso é possível criar o primeiro admin e as
categorias manualmente.
10.2 Categorias iniciais
Firestore Database → Dados → Iniciar coleção, ID da coleção: categories . Crie 5
documentos, digitando o ID do documento manualmente (não use ID automático).
ID do
documento
nome
icone
acessibilidad
e
Acessibilidade
accessible
cor
#164A5B
infraestrutur
a
seguranca_risc
o
pontos_positiv
os
obras_interdic
oes
Infraestrutura
construction
Segurança e
risco
warning
#D9534F
#F4C542
Pontos positivos
check_circle
Obras e
interdições
engineering
#4CAF72
#D97818
Tipos: nome , icone e cor como string; ativa como boolean.
ativa
true
true
true
true
true
As cores seguem a paleta da identidade visual. O marcador de acessibilidade usa o Azul
Petróleo por proposta ainda a confirmar (a identidade só diz "azul"). Se o grupo definir outro
tom, basta editar o campo cor depois; a arquitetura permite.
10.3 Criar o primeiro administrador
1.
Authentication → Usuários → Adicionar usuário. Informe e-mail e senha de teste (guarde a
senha em local seguro, nunca no GitHub). Copie o UID gerado.
2.
3.
Firestore → Dados → Iniciar coleção users → ID do documento = o UID copiado.
Campos:
nome (string): nome do admin
email (string): o mesmo e-mail
role (string): admin
criadoEm (timestamp): data atual
10.4 Criar um gestor (procedimento repetível)
Igual ao 10.3, mas com role = manager . Use este procedimento sempre que for necessário
liberar um novo gestor no painel.
10.5 Conta de cidadão para testes
Será criada pelo próprio app/tela de cadastro quando existir (com role = citizen ), o que
também testa as regras. Até lá, não precisa criar.
11. Índices do Firestore
Consultas que combinam filtro e ordenação em campos diferentes exigem índices compostos.
Consultas simples não precisam.
11.1 Índices previstos para o MVP
Coleção
Campos (nesta ordem)
occurrences
occurrences
status (asc) + criadoEm
(desc)
categoryId (asc) +
criadoEm (desc)
occurrences
occurrences
bairro (asc) + criadoEm
(desc)
userId (asc) + criadoEm
(desc)
occurrences
notifications
categoryId (asc) + lat
(asc)
userId (asc) + criadoEm
(desc)
Para quê
Lista do painel filtrada por
status
Filtro por categoria
Filtro por bairro
"Meus chamados"
Busca de duplicidade por
faixa de latitude
Notificações do usuário
11.2 Como criar
Jeito mais simples para iniciantes: deixe o código rodar a consulta. Se faltar índice, o console
do navegador mostra um erro com um link. Clicar no link abre o Firestore com o índice já
preenchido. Basta confirmar e aguardar alguns minutos.
Depois, o mesmo índice deve ser anotado em firebase/firestore.indexes.json para ficar
versionado (isso será feito junto quando os índices forem surgindo).
12. Registrar o app Web e variáveis de ambiente
12.1 Registrar
⚙
1.
Configurações do projeto → Geral → Seus apps → ícone Web </> .
2.
3.
4.
Apelido: painel-web .
Não marque "Firebase Hosting".
Registrar app. O Firebase mostra um objeto firebaseConfig . Você também pode revê-lo
depois na mesma tela.
12.2 Os valores
Campo do Firebase
apiKey
Variável de ambiente
VITE_FIREBASE_API_KEY
authDomain
projectId
VITE_FIREBASE_AUTH_DOMAIN
VITE_FIREBASE_PROJECT_ID
storageBucket
messagingSenderId
VITE_FIREBASE_STORAGE_BUCKET (pode ficar
vazio; não usaremos o Storage)
VITE_FIREBASE_MESSAGING_SENDER_ID
appId
12.3 Onde guardar
VITE_FIREBASE_APP_ID
No arquivo painel_web/.env (novo, local, nunca versionado).
No Git vai apenas o painel_web/.env.example , com os nomes das variáveis e valores
vazios.
Confirme que o .gitignore contém .env . Conferir antes do primeiro commit que
o .env não aparece em git status .
12.4 A apiKey do Firebase é secreta?
A chave de configuração do Firebase Web identifica o projeto e vai para o navegador de qualquer
forma. Ela não substitui as regras de segurança. Quem protege os dados são as regras do
Firestore (seção 9). Mesmo assim, mantemos as chaves fora do GitHub, como manda o escopo.
12.5 App Android
Fica para o início do Flutter: registrar o app Android com o applicationId definido na criação
do projeto e baixar o google-services.json (também fora do Git). Não fazer agora.
13. Cloudinary (fotos)
1.
2.
Crie a conta gratuita em
grupo.
https://cloudinary.com. Sem cartão. Se pedir cartão, pare e avise o
Anote o Cloud name (no Dashboard).
⚙
3.
Settings
→ Upload → Upload presets → Add upload preset:
Nome: olhar_urbano_ocorrencias
Signing mode: Unsigned
Pasta: ocorrencias
Formatos permitidos: jpg, png, webp
Transformação de entrada: limitar largura a 1280 px, qualidade automática
( c_limit,w_1280,q_auto )
4.
Nome de arquivo único: ativado
Salvar.
Variáveis do painel:
Variável
Valor
VITE_CLOUDINARY_CLOUD_NAME
seu cloud name
VITE_CLOUDINARY_UPLOAD_PRESET
olhar_urbano_ocorrencias
Nunca usar nem guardar a API Key e o API Secret do Cloudinary no código do painel ou do app.
Limitação a documentar no TCC: o upload sem assinatura não é vinculado ao login do Firebase.
Mitiga-se com as restrições do preset (formato, tamanho, pasta). Uploads assinados exigiriam um
servidor e ficam como trabalho futuro. A exclusão de fotos no Cloudinary não é feita pelo cliente.
14. Limites do plano gratuito e boas práticas
Valores aproximados do Spark para o Firestore (confira sempre em
https://
firebase.google.com/pricing, pois podem mudar):
Recurso
Armazenamento
Leituras
Escritas
Exclusões
Limite gratuito aproximado
1 GiB
~50 mil por dia
~20 mil por dia
~20 mil por dia
Boas práticas para não estourar a cota durante o desenvolvimento:
Evite listeners em tempo real em telas que não precisam.
Use paginação ( limit ) nas listas do painel.
Não deixe um teste em laço (loop) gravando ou lendo sem parar.
Acompanhe o uso em Firestore → Uso.
Segurança geral:
Nunca colocar chaves, senhas ou .env no GitHub.
Nunca voltar as regras para "aberto" ( allow read, write: if true ) nem por poucos
minutos.
Senhas de teste dos usuários admin/gestor guardadas fora do repositório (por exemplo,
gerenciador de senhas).
Trocar as senhas de teste antes da apresentação do TCC.
15. Checklist final
Projeto e acesso
Projeto olhar-urbano criado no plano Spark
Project ID anotado e compartilhado com o grupo
Segundo integrante convidado como Proprietário e com acesso confirmado
Google Analytics desativado
Authentication
Método E-mail/senha ativado
localhost presente nos domínios autorizados
Firestore
Banco criado em southamerica-east1 , modo produção
Regras da seção 9 publicadas no console
Arquivo firebase/firestore.rules commitado no repositório
Coleção categories com 5 documentos (IDs manuais)
Primeiro admin criado (Authentication + documento em users com role = admin )
App Web e ambiente
App Web painel-web registrado (sem Hosting)
Valores do firebaseConfig entregues ao integrante de sistemas por canal privado (não pelo
GitHub)
.env local criado e .env presente no .gitignore
.env.example commitado com valores vazios
Cloudinary
Conta criada sem cartão
Preset olhar_urbano_ocorrencias criado como Unsigned
Cloud name anotado
Validação
Testes da seção 16 executados com sucesso
16. Testes de validação
16.1 Simulador de regras
Firestore → Regras → Simulador de regras.
Operação
1
get
Autenticado
não
Local
Resultado
esperado
categories/
infraestrutur
a
2
get
sim (UID
qualquer)
categories/
infraestrutur
a
3
create
sim (UID X)
users/Y , com
role =
citizen (Y ≠ X)
4
create
sim (UID X)
users/X , com
role = admin
❌
 Negado
✅
 Permitido
❌
 Negado
❌
 Negado
5 create sim (UID X) users/X, com
role =
citizen
✅ Permitido
6 update sim (cidadão) occurrences/
qualquer,
campo status
❌ Negado
7 delete sim (cidadão) occurrences/
qualquer
❌ Negado
Os testes 5 a 7 podem exigir preencher o corpo do documento no simulador. Se algum for
trabalhoso, o teste de fumaça com o painel e o app (etapa 11 da Fase 1) cobrirá os mesmos
casos.
16.2 Conferência visual
Firestore: categories com 5 documentos e users com 1 documento.
Authentication: o usuário admin listado, com o mesmo UID do documento em users.
17. Problemas comuns e soluções
Sintoma Causa provável O que fazer
permission-denied ao ler
no painel
Usuário sem documento em
users, ou role errado
Conferir se existe users/
{uid} com o UID exato e
role correto
permission-denied ao
gravar ocorrência
userId diferente do
auth.uid ou status
diferente de registrada
Ajustar os campos enviados
The query requires an
index
Falta índice composto Clicar no link do erro e criar o
índice; aguardar alguns
minutos
Erro 402/403 em Storage Storage no Spark Não usar Storage. Usar
Cloudinary
auth/invalid-api-key ou
variável undefined
.env ausente, com nome
errado ou dev server não
reiniciado
Conferir o prefixo VITE_,
salvar e reiniciar npm run
dev
auth/operation-not
allowed
E-mail/senha não ativado Ativar em Authentication
Login funciona mas o painel
nega acesso
Quota exceeded do Firestore
Região errada no Firestore
Usuário não é manager /
admin
Ajustar o role em users/
{uid}
Consultas demais em um dia
Paginar, reduzir listeners;
aguardar a renovação diária
da cota
Escolha equivocada na
criação
Não dá para mudar. Criar
novo projeto
18. Pendências para fases futuras
Definir o bairro: geocodificação reversa no app (pacote geocoding ) com campo editável.
Impacta filtros e dashboard.
Definir como armazenar interdições por trecho.
Definir status "Em andamento" e cor final com o grupo.
Push real (FCM) exigiria Cloud Functions/Blaze: trabalho futuro.
Uploads assinados no Cloudinary: trabalho futuro.
Mapa público sem login, se o grupo quiser: exige ajuste consciente nas regras.
Moderação e LGPD: texto de termos de uso e política de privacidade para a documentação.
Versionar firestore.indexes.json conforme os índices forem criados.
07. Desenvolvimento
Documenta arquitetura, tecnologias, front-end, back-end, API, banco de dados, autenticação,
segurança, imagens, geolocalização e integrações.
Regra: nenhuma tecnologia será inventada. Onde não houver decisão registrada, usar  A
definir.
Arquitetura do Sistema
Camadas, módulos, comunicação, responsabilidades, implantação e decisões de infraestrutura:
Tecnologias
🔴 A definir. ·…
Nenhuma tecnologia foi definida no escopo recebido. Linguagens, frameworks, bibliotecas, serviços e ferrame…
Back - end
Preview of the page will be displayed here. Click to add content.
API
Contratos para autenticação, CRUD de ocorrências, filtros, mapa, confirmações, pontos positivos, status, mod…
Front - end
Preview of the page will be displayed here. Click to add content.
Armazenamento de Imagens
Definir upload, formatos, tamanho, compressão, metadados, acesso, retenção, exclusão e moderação de fotos…
Segurança
Proteção de dados, permissões, moderação, auditoria, privacidade do denunciante, anti-spam e exposição mí…
Banco de Dados
Persistência das entidades do modelo, consultas por localização/categoria/status e histórico de alterações. · S…
Integrações
Não há integração oficial definida com prefeitura, órgãos públicos, transporte ou outros serviços. · Possíveis in…
Geolocalização
Definir captura de localização, precisão, pesquisa de endereço, mapas, privacidade de coordenadas e tratame…
Autenticação
Cadastro, login, sessão, recuperação e controle de acesso por perfil. Método, política de senha, sessões e aut…
Arquitetura do Sistema
🔴
Camadas, módulos, comunicação, responsabilidades, implantação e decisões de infraestrutura:
 A definir.
A arquitetura deve suportar mapa, registros, moderação, consulta pública, áreas institucionais e
evolução incremental.
Tecnologias
🔴
Nenhuma tecnologia foi definida no escopo recebido. Linguagens, frameworks, bibliotecas,
serviços e ferramentas:
 A definir.
Não preencher com escolhas presumidas.
API
Contratos para autenticação, CRUD de ocorrências, filtros, mapa, confirmações, pontos positivos,
status, moderação e indicadores.
Estilo, versionamento, documentação e autenticação da API:
Armazenamento de Imagens
 A definir.
Definir upload, formatos, tamanho, compressão, metadados, acesso, retenção, exclusão e
moderação de fotos.
Serviço e política:
�
�
 A definir.
Segurança
Proteção de dados, permissões, moderação, auditoria, privacidade do denunciante, anti-spam e
exposição mínima de dados pessoais.
Controles técnicos e processo de incidentes:
Banco de Dados
 A definir.
🔴
Persistência das entidades do modelo, consultas por localização/categoria/status e histórico de
alterações.
SGBD, hospedagem, backup, migração e monitoramento:  A definir.
Integrações
Não há integração oficial definida com prefeitura, órgãos públicos, transporte ou outros serviços.
Possíveis integrações são futuras/hipóteses e dependem de validação, autorização e decisão
técnica.
Geolocalização
Definir captura de localização, precisão, pesquisa de endereço, mapas, privacidade de
coordenadas e tratamento de áreas sensíveis.
Provedor e biblioteca:
�
�
Autenticação
 A definir.
🔴
Cadastro, login, sessão, recuperação e controle de acesso por perfil. Método, política de senha,
sessões e autenticação institucional:
 A definir.
08. Backlog e Sprints
Área de planejamento incremental do produto.
Use os status:
⚪
 Backlog ·
�
�
 A fazer ·
 Em andamento ·
�
�
 Concluído ·  Atrasado.
A base de Backlog concentra tarefas, área, sprint, prioridade, responsável e prazo. O MVP possui
uma página própria nesta área.
🟢
�
� Sprint 01
Preview of the page will be displayed here. Click to add content.
Sprint 02
�
�
Preview of the page will be displayed here. Click to add content.
Sprint 03
�
�
Preview of the page will be displayed here. Click to add content.
Sprint 04
�
�
Preview of the page will be displayed here. Click to add content.
Backlog Futuro
Funcionalidades fora do MVP: IA para fotos, identificação automática, rotas acessíveis, integrações oficiais, no…
Backlog Geral
Use a base de dados de Backlog para registrar tarefa, área, sprint, prioridade, status, responsável e prazo. · St…
Bugs
Registrar defeito, severidade, status, responsável, data, reprodução, evidência e solução na base de Bugs. · Fl…
Melhorias
Registrar oportunidades de usabilidade, acessibilidade, desempenho, clareza de dados e evolução do produto.…
MVP - Versão Inicial
Aplicativo · Cadastro · Login · Mapa e localização · Criação de ocorrência · Categoria e descrição · Foto · Impac…
Backlog
Detalhar usuários, personas e permissões · Coleção
Backlog Futuro
Funcionalidades fora do MVP: IA para fotos, identificação automática, rotas acessíveis,
integrações oficiais, notificações, transporte público, aplicativo de manutenção, API pública,
expansão para outras cidades, análise de tendências e previsão de incidência.
Prioridade e viabilidade:
Backlog Geral
⚪
 A definir.
🔴
Use a base de dados de Backlog para registrar tarefa, área, sprint, prioridade, status, responsável
e prazo.
Status:
�
�
 Backlog ·
 A fazer ·
 Em andamento ·
�
�
 Concluído ·  Bloqueado.
🟢
Bugs
Registrar defeito, severidade, status, responsável, data, reprodução, evidência e solução na base
de Bugs.
Fluxo sugerido:
�
�
Melhorias
 A fazer →
 Em andamento →
�
�
 Concluído ou  Bloqueado.
Registrar oportunidades de usabilidade, acessibilidade, desempenho, clareza de dados e
evolução do produto. Não confundir melhoria futura com requisito confirmado.
MVP - Versão Inicial
Aplicativo
Cadastro
Login
Mapa e localização
Criação de ocorrência
Categoria e descrição
Foto
Impacto
Pontos positivos
Confirmação comunitária
Filtros
Histórico
Status
Painel institucional
Login
Dashboard
Mapa e lista de ocorrências
Consulta de usuários conforme permissão
🟢
Atualização de status
Indicadores
Filtros
Área pública e jornalística
Mapa
Consulta de ocorrências
Filtros
Indicadores/estatísticas
Dados agregados
Tecnologias e critérios de aceite:
Backlog
Detalhar usuários, personas e permissões
Coleção
🔴
 A definir.

# Title Área Sprint Prioridade Descrição

1
Detalhar usuários, person
Documentaç
01
Alta
Consolidar
2
Implementar cadastro e lo
3
Desenvolvim
02
Alta
Definir aute
Implementar mapa e geolo
4
Funcionalida
Definir tecnologias e arqu
02
Alta
Desenvolvim
01
Alta
Definir prov
Decisão ain
5
Redigir capítulos do TCC
6
Criar modelo conceitual e
7
Executar testes funcionais
8
Validar escopo do MVP
9
Criar wireframes do MVP
10
Implementar registro de o
11
Estruturar painel institucio
12
TCC
04
Média
Atualizar te
Banco de
01
Alta
Testes
04
Alta
Modelar en
Registrar c
Documentaç
01
Alta
Confirmar f
UX/UI
01
Alta
Funcionalida
02
Alta
Mapear tela
Categoria,
Funcionalida
04
Média
Mapa, lista
Implementar confirmação
Funcionalida
03
Alta
Garantir qu
09. Testes
Documenta plano, casos, testes funcionais, usabilidade, acessibilidade, segurança, bugs e
homologação.
Princípio
Testes devem verificar comportamento, experiência, inclusão, proteção de dados e aderência aos
requisitos; resultados devem ser registrados e rastreáveis.
Plano de Testes
Definir escopo, objetivos, ambientes, dados, papéis, critérios de entrada/saída, riscos, evidências e responsáv…
Casos de Teste
Cada caso deve conter ID, requisito relacionado, pré-condições, passos, dados, resultado esperado, resultado…
Testes Funcionais
Cobrir cadastro/login, criação de ocorrência, categoria, localização, foto, impacto, confirmação, pontos positiv…
Testes de Usabilidade
Avaliar compreensão do mapa, criação de registro, confirmação, filtros, status, pontos positivos, linguagem e f…
Bugs Encontrados
Usar a base de Bugs para registrar ID, problema, severidade, status, responsável, data, evidência e solução. N…
Testes de Segurança
Verificar autenticação, autorização, exposição de dados pessoais, permissões, spam, upload de fotos, auditori…
Homologação
Validar se o MVP atende aos requisitos e objetivos antes de uma entrega considerada concluída. Participantes,…
Teste de Acessibilidade
Verificar teclado, foco, leitor de tela, contraste, textos alternativos, tamanho, linguagem e alternativas ao mapa…
Bugs
Preview of the page will be displayed here. Click to add content.
Plano de Testes
Definir escopo, objetivos, ambientes, dados, papéis, critérios de entrada/saída, riscos, evidências
e responsáveis.
Ferramentas, ambiente e cronograma:
Casos de Teste
🔴
 A definir.
Cada caso deve conter ID, requisito relacionado, pré-condições, passos, dados, resultado
esperado, resultado obtido, evidência e status.
Casos detalhados:
�
�
 A definir conforme requisitos implementados.
Testes Funcionais
Cobrir cadastro/login, criação de ocorrência, categoria, localização, foto, impacto, confirmação,
pontos positivos, filtros, histórico, status, moderação e áreas de consulta.
Testes de Usabilidade
Avaliar compreensão do mapa, criação de registro, confirmação, filtros, status, pontos positivos,
linguagem e facilidade de encontrar informações.
Perfil e roteiro de participantes:
 A definir.
Bugs Encontrados
🔴
Usar a base de Bugs para registrar ID, problema, severidade, status, responsável, data, evidência
e solução. Não apagar histórico de defeitos corrigidos.
Testes de Segurança
Verificar autenticação, autorização, exposição de dados pessoais, permissões, spam, upload de
fotos, auditoria, sessões e abuso de confirmações.
Metodologia e ambiente:
�
�
 A definir.
Homologação
�
�
Validar se o MVP atende aos requisitos e objetivos antes de uma entrega considerada concluída.
Participantes, critérios de aceite, evidências e data:
Teste de Acessibilidade
 A definir.
Verificar teclado, foco, leitor de tela, contraste, textos alternativos, tamanho, linguagem e
alternativas ao mapa visual.
Critério normativo e ferramentas:
�
�
 A definir.
10. Modelo de Negócio
Hipóteses de proposta de valor, público, parceiros, canais, receitas, custos, Canvas e
sustentabilidade.
B2G, B2B e parcerias institucionais são hipóteses futuras, não contratos existentes. O acesso
básico do cidadão deve ser gratuito.
Proposta de Valor
Transformar relatos da população sobre a cidade em informação georreferenciada, organizada, colaborativa e…
Fontes de Receita
Hipóteses futuras · B2G: contratação/licenciamento por prefeituras ou órgãos públicos. · B2B: serviços para e…
Estrutura de Custos
Custos potenciais: desenvolvimento, hospedagem, banco de dados, mapas/geolocalização, armazenamento d…
Business Model Canvas
Proposta de valor: informação urbana colaborativa e acessível. · Segmentos: cidadãos, instituições, jornalistas…
Estratégia de Sustentabilidade
Hipótese: manter acesso básico gratuito para cidadãos e buscar sustentabilidade futura por licenciamento B2…
Público
Cidadãos, pessoas com mobilidade reduzida, prefeitura, vereadores, jornalistas, moderadores, administradore…
Canais
Canais de acesso e divulgação: plataforma pública, painel institucional, área jornalística e possíveis ações insti…
Parceiros
Possíveis parceiros futuros: universidades, organizações de acessibilidade, associações, instituições públicas…
Proposta de Valor
Transformar relatos da população sobre a cidade em informação georreferenciada, organizada,
colaborativa e acessível, incluindo problemas, acessibilidade e pontos positivos.
Diferenciais: mapa colaborativo, confirmação comunitária, indicadores, áreas institucionais/
jornalísticas e dados públicos neutros.
Fontes de Receita
Hipóteses futuras
B2G: contratação/licenciamento por prefeituras ou órgãos públicos.
B2B: serviços para empresas ou instituições de mobilidade, acessibilidade, urbanismo e
infraestrutura.
Não existem contratos ou receitas confirmadas.
Estrutura de Custos
Custos potenciais: desenvolvimento, hospedagem, banco de dados, mapas/geolocalização,
armazenamento de imagens, segurança, manutenção, suporte, testes e acessibilidade.
Valores e fornecedores:
 A definir.
Business Model Canvas
🔴
Proposta de valor: informação urbana colaborativa e acessível.
Segmentos: cidadãos, instituições, jornalistas e organizações.
Canais: plataforma, painel e áreas de consulta.
Relacionamento: participação comunitária, transparência e moderação.
Receitas: hipóteses B2G/B2B.
Recursos-chave: sistema, dados, mapa, equipe e governança.
Atividades-chave: desenvolvimento, moderação, manutenção e evolução.
Parcerias-chave: hipóteses institucionais.
Custos: infraestrutura, desenvolvimento, segurança e operação.
🔴
Itens ainda não validados:
 A definir.
Estratégia de Sustentabilidade
Hipótese: manter acesso básico gratuito para cidadãos e buscar sustentabilidade futura por
licenciamento B2G, serviços B2B e parcerias institucionais.
A estratégia deve preservar neutralidade, privacidade, acessibilidade e independência dos dados.
Modelo validado e plano operacional:
 A definir.
Público
🔴
Cidadãos, pessoas com mobilidade reduzida, prefeitura, vereadores, jornalistas, moderadores,
administradores e organizações/instituições.
Acesso básico da população: hipótese de ser gratuito.
Canais
Canais de acesso e divulgação: plataforma pública, painel institucional, área jornalística e
possíveis ações institucionais.
Canais de aquisição, comunicação e suporte:
 A definir.
Parceiros
🔴
Possíveis parceiros futuros: universidades, organizações de acessibilidade, associações,
instituições públicas e veículos de comunicação.
Nenhuma parceria é existente ou confirmada; trata-se de hipótese institucional.
11 . TCC
Estrutura-base para redigir o trabalho acadêmico: introdução, contextualização, problema,
hipótese, justificativa, objetivos, fundamentação teórica, metodologia, desenvolvimento,
resultados, considerações finais e referências.
Controle acadêmico
As decisões e evidências devem ser atualizadas conforme o sistema for desenvolvido e testado.
Referências bibliográficas ainda não fornecidas ficam
Introdução
 A definir.
Apresentar o Olhar Urbano, sua proposta colaborativa baseada em mapa e a relevância de organizar informaçõ…
Problema de Pesquisa
Como uma plataforma colaborativa georreferenciada pode organizar registros da população sobre problemas…
Hipótese
A organização de registros com mapa, fotos, categorias, confirmações, status e indicadores pode tornar mais…
Justificativa
Justificar a relevância social, técnica e acadêmica de reunir informações dispersas, dar visibilidade à acessibili…
Fundamentação Teórica
Temas a pesquisar: participação cidadã, cidades inteligentes, acessibilidade urbana, sistemas colaborativos, g…
Contextualização
Descrever a dispersão de reclamações, a dificuldade de acompanhamento e as barreiras enfrentadas por pess…
Metedologia
Descrever pesquisa, levantamento de requisitos, modelagem, prototipação, desenvolvimento, testes funcionai…
Desenvolvimento
Apresentar requisitos, UX/UI, arquitetura, modelo de dados, implementação do MVP, regras de negócio, privac…
Referências
Registrar livros, artigos, normas, sites e materiais consultados conforme o padrão acadêmico exigido. · Lista d…
Considerações Finais
Retomar problema, objetivos, hipótese, resultados, limitações e possíveis evoluções. Não declarar sucesso ant…
Resultados
Registrar protótipos, funcionalidades implementadas, resultados de testes, evidências, limitações e percepção…
🔴
Objetivos
Geral · Desenvolver plataforma colaborativa para registrar, visualizar, confirmar e acompanhar problemas urba…
Introdução
Apresentar o Olhar Urbano, sua proposta colaborativa baseada em mapa e a relevância de
organizar informações sobre problemas urbanos, acessibilidade e pontos positivos.
Texto acadêmico final e referências:
 A definir.
Problema de Pesquisa
🔴
Como uma plataforma colaborativa georreferenciada pode organizar registros da população sobre
problemas urbanos, acessibilidade e condições positivas da cidade para facilitar visualização e
acompanhamento?
🔴
Formulação final e recorte geográfico:
Hipótese
 A definir.
A organização de registros com mapa, fotos, categorias, confirmações, status e indicadores pode
tornar mais compreensível a percepção coletiva sobre as condições da cidade.
Validação empírica:
�
�
 A definir.
Justificativa
Justificar a relevância social, técnica e acadêmica de reunir informações dispersas, dar
visibilidade à acessibilidade e valorizar pontos positivos, mantendo privacidade e neutralidade.
Fundamentação Teórica
Temas a pesquisar: participação cidadã, cidades inteligentes, acessibilidade urbana, sistemas
colaborativos, geolocalização, dados públicos, privacidade, moderação e usabilidade.
Autores, conceitos e referências:
�
�
Contextualização
 A definir.
Descrever a dispersão de reclamações, a dificuldade de acompanhamento e as barreiras
enfrentadas por pessoas com deficiência, idosos e pessoas com mobilidade reduzida.
Metedologia
Descrever pesquisa, levantamento de requisitos, modelagem, prototipação, desenvolvimento,
testes funcionais/usabilidade/acessibilidade/segurança e homologação.
Método, participantes, instrumentos e cronograma:
 A definir.
Desenvolvimento
Apresentar requisitos, UX/UI, arquitetura, modelo de dados, implementação do MVP, regras de
negócio, privacidade, moderação e áreas pública/institucional/jornalística.
Tecnologias e detalhes implementados devem ser preenchidos após decisão.
Referências
Registrar livros, artigos, normas, sites e materiais consultados conforme o padrão acadêmico
exigido.
Lista de referências e norma de formatação:
 A definir.
 A definir.
🔴
🔴
Retomar problema, objetivos, hipótese, resultados, limitações e possíveis evoluções. Não declarar
sucesso antes da validação do projeto.
Resultados
Registrar protótipos, funcionalidades implementadas, resultados de testes, evidências, limitações
e percepção dos participantes.
Resultados reais:
�
�
Objetivos
Geral
 A definir após execução.
Desenvolver plataforma colaborativa para registrar, visualizar, confirmar e acompanhar problemas
urbanos e acessibilidade por meio de geolocalização e dados organizados.
Específicos
Usar a lista completa da página Objetivos Específicos da documentação como base do texto
final.
12 . Escopo
Finalizar
Visão Geral | Notion

O Olhar Urbano será uma plataforma digital colaborativa destinada ao registro, visualizaç…
https://app.notion.com/p/Vis-o-Geral-3e495e02501f80dea5f9d7b9b3ae8329?source=copy_link
13. Sprints
Sprint 1
PDF · Sobre o projeto · O projeto consiste no desenvolvimento de uma Plataforma de Zeladoria e Acessibilidad…
Sprint 2 - Desenvolvimento do Aplicativo do Cidadão
SENAI Luiz Vargas — Desenvolvimento de Sistemas
Sprint 1
PDF
Sobre o projeto
O projeto consiste no desenvolvimento de uma Plataforma de Zeladoria e Acessibilidade
Urbana Colaborativa, chamada Olhar Urbano, criada para aproximar cidadãos e gestores
públicos por meio de uma plataforma digital de comunicação e acompanhamento de problemas
urbanos.
A plataforma permitirá que cidadãos registrem ocorrências relacionadas à acessibilidade,
infraestrutura, segurança e riscos urbanos, adicionando fotos e localização. Outros usuários
poderão apoiar ocorrências já existentes, contribuindo para sua priorização.
Além do aplicativo mobile, o projeto contará com um painel web administrativo, destinado aos
gestores responsáveis pelo acompanhamento e tratamento das ocorrências.
O sistema também permitirá acompanhar o andamento dos chamados, visualizar obras e
interdições e consultar rotas alternativas acessíveis.
O que o projeto vai fazer?
Painel para o Cidadão
Visualizar ocorrências no mapa da cidade
Registrar problemas urbanos
Adicionar fotos às ocorrências
Capturar automaticamente a localização por GPS
Verificar ocorrências já registradas
Acompanhar o status dos próprios chamados
Receber notificações sobre alterações no chamado e no mapa
Visualizar obras e interdições
Consultar possíveis rotas alternativas acessíveis
Registrar pontos positivos de acessibilidade.
As categorias principais serão:
Categoria
Acessibilidade
Infraestrutura
Segurança e risco
Pontos positivos
Obras e interdições
Para o Gestor
Painel para o Administrator
Visualizar ocorrências em mapa
Utilizar mapa de calor
Filtrar ocorrências
Alterar status dos chamados
Informar previsão de resolução
Gerenciar obras e interdições
Visualizar métricas e gráficos
Exemplos
Calçadas ruins, falta de rampas, elevadores
quebrados
Buracos, lâmpadas queimadas, vazamentos
Falta de iluminação, árvores com riscos de
queda
Rampas adequadas, calçadas acessíveis
Obras e vias interditadas
Acompanhar os problemas mais recorrentes
A proposta prevê especificamente mapa de calor, filtros por tipo, bairro, status e período, além do
controle de status das ocorrências.
O que já foi feito?
Definição do problema.
Definição dos objetivos do projeto.
Definição do público-alvo.
Definição da identidade visual.
Definição da paleta de cores.
O que ainda falta fazer?
DESENVOLVIMENTO
Levantamento e definição dos requisitos.
Definição das funcionalidades do aplicativo.
Definição das funcionalidades do painel administrativo.
Criação dos fluxos de navegação.
Criação dos wireframes.
Criação dos protótipos das telas.
Definição da arquitetura do sistema.
Modelagem do banco de dados.
Configuração do projeto React.
Configuração do projeto Flutter.
Configuração do Firebase.
Desenvolvimento do aplicativo mobile.
Desenvolvimento do painel web.
Integração entre aplicativo, painel e banco de dados.
Implementação das notificações.
Implementação das funcionalidades de acessibilidade.
Testes.
Correção de erros.
Documentação.
Preparação da apresentação final.
VALIDAÇÃO
Testes funcionais.
Testes de usabilidade.
Testes de acessibilidade.
Testes de responsividade.
Testes de autenticação e permissões.
Testes de integração com Firebase.
Correção de bugs.
TCC
Documentação técnica.
Diagramas/modelagem.
Registro dos testes.
Manual ou documentação de utilização.
Preparação da apresentação.
Preparação da demonstração final.
Documentação técnica.
Tecnologias Utilizadas
Tecnologia/Ferramenta Utilização
React Desenvolvimento da interface do sistema web
administrativo.
Vite Ambiente de desenvolvimento e build do
front-end.
JavaScript Implementação da lógica e funcionalidades da
aplicação web.
Firebase Authentication Autenticação e gerenciamento de acesso dos
usuários.
Cloud Firestore Armazenamento e gerenciamento dos dados
em tempo real.
Firebase Storage Armazenamento das imagens das ocorrências.
Firebase Cloud Messaging Envio de notificações push.
Node.js Regras de negócio e automações do sistema.
Flutter / Dart Desenvolvimento da aplicação mobile.
Git Controle de versão do projeto.
GitHub Hospedagem e colaboração no repositório do
projeto.
Telas e Funcionalidades Planejadas
Aplicativo Mobile
Tela Funcionalidade
Splash Apresentação do aplicativo
Login/Cadastro Autenticação do usuário
Mapa Visualização das ocorrências
Reportar ocorrência Cadastro de novos problemas
Foto/Localização Registro visual e geográfico
Categorias Classificação do problema
Detalhes da ocorrência Informações completas
Apoiar ocorrência Confirmação de problemas existentes
Meus chamados Acompanhamento dos registros
Obras e interdições Visualização de intervenções
Rota acessível Sugestão de trajeto alternativo
Notificações Atualizações dos chamados
Perfil Dados e configurações
Acessibilidade Configurações de acessibilidade
Painel Web
Tela Funcionalidade
Login administrativo Controle de acesso
Dashboard Visão geral dos dados
Mapa Visualização geográfica
Mapa de calor Identificação de regiões com maior
concentração
Ocorrências Gerenciamento dos chamados
Detalhes Visualização completa
Status Atualização do andamento
Obras Cadastro e acompanhamento
Interdições Controle de vias interditadas
Relatórios Métricas e gráficos
Usuários Gerenciamento de acesso
Cronograma Geral – até dezembro/2026
Sprint Período Foco
Sprint 1 Setembro/2026 Planejamento + estrutura
Sprint 2 Outubro/2026 Desenvolvimento do cidadão
Sprint 3 Novembro/2026 Painel administrativo +
integração
Sprint 4 Dezembro/2026 Testes + documentação +
entrega
Sprint 1 – Planejamento e Fundação
Período - Setembro/2026 Objetivo
Criar a base do projeto e deixar a estrutura pronta para o desenvolvimento.
Entrega: Protótipo + estrutura inicial funcional do projeto.
Definir requistos
Criar identidade visual
Configurar Git/Github
Finalizar fluxo do sistema
Finalizar protótipos
Criar projeto React + Vite
Criar Projeto Flutter
Configurar Firebase
Criar estrutura inicial do Firestore
Configurar Authentication
Definir modelo de dados
Criar Estrutura inicial do painel
Sprint 2 – Aplicativo do Cidadão
Período - Outubro/2026 Objetivo
Desenvolver as principais funcionalidades utilizadas pelo cidadão.
Entrega: Aplicativo mobile com fluxo principal funcionando
Login/Cadastro
Tela Inicial
Localização
Mapa
Criação de ocorrência
Seleção de categoria
Upload de foto
Registro no Firestore
Visualização das ocorrências
Detalhes da ocorrência
Sistema de apoio
Meus chamados
Status do chamado
Sprint 3 – Painel Administrativo
Período - Novembro/2026 Objetivo
Desenvolver a parte destinada aos gestores e integrar as duas plataformas.
Entrega: Ecossistema integrado
Login administrativo
Dashboard
Mapa administrativo
Lista de Ocorrências
Filtros
Mapa de calor
Detalhes da ocorrências
Alteração de status
Previsão de resolução
Cadastro de obras
Cadastro de interdições
Métricas
Gráficos
Integração com Firestore
Integração cidadão - gestor
Sprint 4 – Finalização e Entrega
Período - Dezembro/2026 Objetivo
Garantir que o sistema esteja funcionando, documentado e preparado para apresentação.
Entrega: Versão final do sistema + documentação + apresentação do TCC
Testes Funcionais
Testes de Integração
Testes de Acessibilidade
Testes de Usabilidade
Correção de Bugs
Testes em diferentes dispositivos
Revisão da interface
Revisão do banco
Revisão das permissões
Documentação
Manual do sistema
Evidências dos testes
Preparação da apresentação
Preparação da demonstração
Deploy/versão final
Entregas Obrigatórias por Sprint
Sprint Entrega obrigatória
Sprint 1 Requisitos + protótipos + arquitetura +
ambientes configurados
Sprint 2 Aplicativo mobile com cadastro e registro de
ocorrências funcionando
Sprint 3 Painel web integrado ao aplicativo e
gerenciamento das ocorrências
Sprint 4 Sistema validado + documentação +
apresentação final
Riscos e pontos de atenção
Risco Impacto Prevenção
Falha de internet Alto Considerar
sincronização posterior
Problemas de GPS Médio Permitir ajuste/validação da
localização
Imagens muito grandes Médio Compressão e limite de
tamanho
Dados duplicados Médio Sistema de apoio e
identificação de ocorrências
próximas
Reports falsos Alto Moderação e mecanismos de
validação
Problemas de acessibilidade Alto Testes com recursos
assistivos
Falhas no Firebase Alto Monitoramento e validação
das operações
Problemas de autenticação Alto Controle de permissões e
roles
Falta de integração entre
sistemas
Alto Testar continuamente o fluxo
cidadão → Firebase
→ gestor
Escopo muito grande Alto Priorizar funcionalidades
essenciais
Atraso no desenvolvimento
Falta de testes
Alto
Divisão clara das tarefas por
Sprint
Alto
Reservar o Sprint 4 para
validação
Sprint 2 - Desenvolvimento do Aplicativo do Cidadão
SENAI Luiz Vargas — Desenvolvimento de Sistemas
Integrantes: Brenda R. Alves; Maria E. Bezerra; Vitória N. Pereira; Viviane V.
Nunes.
Local: Limeira – São Paulo
Período: 30/09/2026 a 13/10/2026

1. Período
   O Sprint 2 foi planejado para o período de 30 de setembro a 13 de outubro de 2026, dando
   continuidade às atividades de planejamento e definição da identidade visual realizadas durante o
   Sprint 1.
2. Objetivo
   Dar início ao desenvolvimento do aplicativo mobile Olhar Urbano, utilizando Flutter e Dart, com
   foco na construção das interfaces do cidadão, no desenvolvimento visual da tela de login, na
   evolução da identidade visual do projeto e na preparação da estrutura necessária para a
   integração com os serviços do Firebase.
   O sprint também tem como objetivo estabelecer as bases para o desenvolvimento das
   funcionalidades de autenticação, registro de ocorrências urbanas, localização geográfica e
   armazenamento de imagens.
3. O que foi desenvolvido?
   Durante o Sprint 2, foram realizadas atividades relacionadas à construção inicial do aplicativo e à
   identidade visual do projeto.
   Desenvolvimento visual da tela de login, contendo campos para e-mail e senha e botão de
   acesso.
   Continuidade do desenvolvimento da identidade visual do Olhar Urbano por meio da criação
   do mascote Ollie.
   Definição da proposta visual do mascote, um gato laranja criado para representar o aplicativo
   e tornar sua comunicação mais amigável.
   Organização inicial das atividades relacionadas à estrutura do aplicativo mobile.
   Configuração inicial dos serviços do Firebase, conforme as atividades realizadas pela equipe.
   A integração funcional da tela de login com o Firebase Authentication, assim como o
   funcionamento completo do registro e da consulta de ocorrências, permanece sujeita à
   implementação e à validação prática.
   3.1. Desenvolvimento do mascote Ollie
   O Ollie foi desenvolvido como mascote oficial do Olhar Urbano, representado por um gato laranja
   que contribui para a identidade visual e a comunicação do projeto.
   Sua proposta é aproximar os cidadãos da plataforma por meio de uma representação visual
   acolhedora e de fácil reconhecimento. O mascote poderá ser utilizado nas telas do aplicativo, em
   mensagens informativas, notificações e materiais de divulgação.
   As diferentes poses e expressões do Ollie permitem ampliar suas possibilidades de utilização,
   mantendo a consistência visual do projeto.
   Registro visual do mascote
   Figura 1 — Mascote Ollie, do projeto Olhar Urbano.
   Fonte: Elaborado pela equipe (2026).
   Olhar Urbano
4. Funcionalidades trabalhadas
   As atividades do sprint estão relacionadas à preparação da interface do cidadão e à estrutura
   necessária para o desenvolvimento das funcionalidades do aplicativo.
   4.1. Interface de login
   Foi desenvolvida a parte visual da tela de login, com campos destinados ao preenchimento de e
   mail e senha e um botão para acesso. Essa interface servirá como base para a futura integração
   com o Firebase Authentication.
   4.2. Identidade visual
   Foi desenvolvido o mascote Ollie, complementando a identidade visual definida no Sprint 1. Sua
   utilização busca tornar a experiência visual do aplicativo mais amigável e fortalecer o
   reconhecimento da plataforma.
   4.3. Preparação da integração com o Firebase
   A equipe iniciou atividades de configuração dos serviços do Firebase, que serão utilizados no
   gerenciamento dos usuários, no armazenamento de dados das ocorrências e no envio de
   imagens.
   A integração efetiva desses serviços com o aplicativo deverá ser verificada por meio de testes
   funcionais.
5. Tecnologias utilizadas
   Tecnologia
   Flutter
   Dart
   Firebase Authentication
   Cloud Firestore
   Firebase Storage
   GPS
   Git e GitHub
   Utilização
   Desenvolvimento da interface do aplicativo
   mobile.
   Linguagem utilizada para a implementação da
   lógica da aplicação.
   Serviço previsto para autenticação e
   gerenciamento de usuários.
   Banco de dados para armazenamento e
   consulta das informações das ocorrências.
   Serviço destinado ao armazenamento das
   imagens enviadas pelos cidadãos.
   Recurso previsto para obter a localização
   geográfica das ocorrências.
   Controle de versão e organização do código
   fonte.
6. Critérios de conclusão do Sprint 2
   O Sprint 2 tem como foco o desenvolvimento inicial da interface do aplicativo mobile, a criação do
   mascote Ollie e a preparação da estrutura necessária para a integração com os serviços do
   Firebase.
   Para validar integralmente as funcionalidades previstas, será necessário confirmar o
   funcionamento da autenticação de usuários, do cadastro e gerenciamento de sessão, do
   armazenamento e da consulta de ocorrências no Cloud Firestore, da captura da localização
   geográfica e do envio e da recuperação de imagens pelo Firebase Storage.
   As funcionalidades deverão ser consideradas concluídas somente após sua implementação e
   realização dos testes correspondentes.
7. Entrega esperada
   A entrega deste sprint consiste no desenvolvimento inicial da interface do aplicativo mobile Olhar
   Urbano, incluindo a tela visual de login e o desenvolvimento do mascote Ollie, além da preparação
   da estrutura necessária para a integração com os serviços do Firebase.
   Essa etapa estabelece a base para a continuidade do desenvolvimento das funcionalidades de
   autenticação, registro e visualização de ocorrências urbanas nos próximos ciclos.
8. O que ainda falta fazer?
   As atividades abaixo permanecem pendentes de implementação, conclusão ou validação,
   conforme o andamento do projeto e o cronograma da equipe.
   8.1. Estrutura e navegação do aplicativo
   Implementar a tela Splash.
   Finalizar a tela de cadastro.
   Desenvolver a tela inicial da área do cidadão.
   Implementar o menu de navegação.
   Configurar o acesso às funcionalidades de mapa, ocorrências e perfil.
   8.2. Autenticação e gerenciamento de sessão
   Integrar a tela de login ao Firebase Authentication.
   Implementar o cadastro de usuários.
   Implementar a funcionalidade de logout.
   Implementar e validar o controle de sessão do usuário.
   Testar as validações de campos e as mensagens de erro da autenticação.
   8.3. Mapa e visualização das ocorrências
   Implementar o mapa no aplicativo.
   Exibir a localização atual do usuário.
   Exibir as ocorrências registradas no mapa.
   Implementar pins por categoria de ocorrência.
   Permitir a visualização dos detalhes básicos de cada ocorrência.
   8.4. Registro de ocorrências
   Implementar o botão “Registrar ocorrência”.
   Desenvolver a seleção da categoria da ocorrência.
   Implementar o campo de descrição.
   Integrar a captura automática da localização.
   Implementar a utilização do GPS para obter as coordenadas.
   Permitir a captura ou seleção de fotos.
   Implementar a visualização prévia da foto selecionada.
   Desenvolver a tela de confirmação do registro.
   8.5. Integração com o Firebase
   Revisar a estrutura da coleção de ocorrências no Cloud Firestore.
   Implementar o cadastro das ocorrências no Cloud Firestore.
   Implementar a consulta das ocorrências armazenadas.
   Concluir a integração entre o registro de ocorrências e o Firebase Storage.
   Garantir que as imagens enviadas sejam associadas às respectivas ocorrências.
   Verificar as regras de acesso e as permissões dos serviços utilizados.
   8.6. Testes e validação
   Realizar testes integrados do cadastro e do login.
   Validar o controle de sessão e o logout.
   Validar a captura e o armazenamento das coordenadas GPS.
   Testar o envio e a recuperação das imagens.
   Verificar o armazenamento e a consulta dos dados no Firebase.
   Corrigir os erros identificados durante os testes.
   Validar o fluxo completo de registro e visualização de ocorrências.
   A conclusão dessas atividades permitirá avançar na construção de uma versão funcional do Olhar
   Urbano, integrando autenticação, registro de ocorrências, localização geográfica, armazenamento
   de dados e visualização das informações.
9. Próximo sprint
   As atividades que não forem concluídas durante o Sprint 2 serão reavaliadas e priorizadas de
   acordo com sua importância para o funcionamento do aplicativo Olhar Urbano.
   O Sprint 3 será direcionado ao desenvolvimento do painel administrativo web, utilizando React,
   Vite e JavaScript, com integração ao Firebase. O objetivo será permitir que os gestores públicos
   visualizem as ocorrências registradas pelos cidadãos, consultem seus detalhes e iniciem o
   gerenciamento dos chamados.
   As funcionalidades pendentes do aplicativo mobile, especialmente as relacionadas à
   autenticação, ao registro e à visualização das ocorrências, serão consideradas no planejamento
   dos próximos ciclos de desenvolvimento, conforme as prioridades e os objetivos do projeto.
10. Desing
    Design System / UI Kit
    Este documento estabelece as diretrizes visuais, componentes de interface e fundamentos de experiência do…
    Galeria de fotos do Olli
    Image · Image · Image · Image · Image · Image · Image · Image · Image · Image
    Design System / UI Kit
    Este documento estabelece as diretrizes visuais, componentes de interface e fundamentos de
    experiência do usuário (UX/UI) para a plataforma Olhar Urbano. O objetivo deste ecossistema de
    design é garantir consistência estética, acessibilidade e agilidade no desenvolvimento de
    interfaces voltadas à zeladoria urbana e ao engajamento cidadão no município de Limeira.
    Textos Principais e Slogan
    Image · Título Principal: "A cidade pelos olhos de quem vive nela" · Mascote: Olli · Descrição da Paleta:  · A pale…
    Cores Principais - Cores e Códigos Hexadecimais
    Image · O guia especifica 8 cores principais com suas respectivas funções no sistema: · Laranja do Mascote (#…
    Marcadores do Mapa
    Image · Ícones circulares coloridos com símbolos internos para indicar ocorrências na cidade: · Círculo Vermel…
    Botões e Estados
    Exemplos de como os botões de ação e status devem se comportar na interface: · Image · Principal: Botão tota…
    Tipografia e ìcones
    Image · Fonte Utilizada: Poppins (descrita como "Moderna, legível e amigável"). A imagem exibe o alfabeto co…
    Barra de Navegação Inferior (Tab Bar)
    Image · Início: Ícone de casa estilizado com contorno integrado de silhueta felina. · Mapa: Pino de localização g…
    Textos Principais e Slogan
    Título Principal: "A cidade pelos olhos de quem vive nela"
    Mascote: Olli
    Descrição da Paleta:
    A paleta de cores do Olhar Urbano foi desenvolvida para transmitir acolhimento, confiança,
    acessibilidade e conexão com a cidade. A combinação de tons quentes e frios cria uma
    identidade visual alegre, moderna e amigável, aproximando a plataforma da população.
    Laranja — #F5A623
    Representa energia, criatividade, proximidade e otimismo. Também remete ao Ollie, mascote do
    projeto.
    Laranja escuro — #D97818
    Complementa o laranja principal, trazendo profundidade, destaque e equilíbrio visual.
    Azul-petróleo — #164A5B
    Transmite confiança, segurança, estabilidade e responsabilidade.
    Azul-claro — #DCEFF4
    Representa leveza, tranquilidade, acessibilidade e clareza.
    Verde — #4CAF72
    Simboliza sustentabilidade, cuidado com os espaços públicos e qualidade de vida.
    Vermelho — #D9534F
    Utilizado para indicar alertas, situações de risco e problemas que precisam de atenção.
    Amarelo — #F4C542
    Representa atenção, positividade e valorização de informações importantes.
    Cinza-claro — #F7F8FA
    Proporciona neutralidade, organização e conforto visual nas interfaces.
    Preto suave — # 252525
    Garante contraste, legibilidade e equilíbrio na apresentação dos textos.
    Conceito geral: A identidade visual combina cores vibrantes e acolhedoras com tons que
    transmitem confiança e organização. Dessa forma, o Olhar Urbano apresenta uma comunicação
    acessível e convidativa, reforçando a ideia de que a cidade é construída e cuidada por todos que
    vivem nela.
    Cores Principais - Cores e Códigos Hexadecimais
    O guia especifica 8 cores principais com suas respectivas funções no sistema:
    Laranja do Mascote ( #F5A623 ): Cor principal, botões e destaques.
    Laranja Escuro ( #D97818 ): Hover (efeito ao passar o mouse), ícones e detalhes.
    Cores
    Azul Petróleo ( #164A5B ): Navegação, títulos e elementos importantes.
    Azul Claro ( #DCEFF4 ): Fundos, mapas e áreas informativas.
    Verde ( #4CAF72 ): Situação positiva / problema resolvido.
    Amarelo ( #F4C542 ): Atenção / problema em análise.
    Vermelho ( #D9534F ): Problemas críticos / denúncias.
    Fundo ( #F7F8FA ): Fundo principal.
    Texto ( #252525 ): Textos e títulos.
    Hex
    Laranja - Mascote
    #F5A623
    Laranja Escuro
    #D97818
    Azul Petróleo
    #164A5B
    Azul Claro
    #DCEFF4
    Verde
    #4CAF72
    Vermelho
    #D9534F
    Amarelo
    #F4C542
    Branco acinzentado
    #F7F8FA
    Cinza - Carvão

# 252525

Marcadores do Mapa
Uso
Cor principal, botões e
destaques
Hover, ícones e detalhes
Navegação, títulos e
elementos importantes
Fundos, mapas e áreas
informativas
Situação positiva / problema
resolvido
Problemas críticos /
denúncias
Atenção / problema em
análise
Fundo principal
Textos e títulos
Ícones circulares coloridos com símbolos internos para indicar ocorrências na cidade:
Círculo Vermelho com Exclamação (▲): Buraco na rua.
Círculo Amarelo com Lâmpada: Iluminação com problema.
Círculo Azul com Cadeirante: Falta de acessibilidade.
Círculo Azul Escuro com Linhas Separadas (/ ): Rua interditada.
Círculo Verde com Check (✓): Cidade em boas condições.
Botões e Estados
Exemplos de como os botões de ação e status devem se comportar na interface:
Principal: Botão totalmente preenchido em laranja com o texto "+ Relatar um problema".
Secundário: Botão totalmente preenchido em azul petróleo com o texto " Pesquisar".
Contorno: Botão vazado com borda fina azul e o texto "Cancelar".
Status (Tags de acompanhamento):
Resolvido: Tag verde com ícone de check (✓).
Em análise: Tag amarela com ícone de relógio (
).
Problema: Tag vermelha com ícone de exclamação (
Tipografia e ìcones
).
🕒
⚠
Fonte Utilizada: Poppins (descrita como "Moderna, legível e amigável"). A imagem exibe o
alfabeto completo em maiúsculas e minúsculas, além dos numerais de 0 a 9.
Ícones de Linha (Outline): Apresenta uma coleção com 6 ícones na cor azul petróleo:
Home / Casa
Pino de localização / Mapa
Sino de notificação
Perfil de usuário / Boneco
Documento / Prancheta de relatório
Engrenagem de configurações
Barra de Amostragem: Uma linha horizontal no rodapé direito exibe círculos com a aplicação
lado a lado das cores principais do projeto.
Barra de Navegação Inferior (Tab Bar)
Início: Ícone de casa estilizado com contorno integrado de silhueta felina.
Mapa: Pino de localização geográfica universal modificado com orelhas sutilmente integradas
no topo.
Relatar: Botão de ação flutuante (FAB) circular destacado com o ícone do mascote em vetor
vazado.
Notificação: Ícone de sino tradicional adaptado com formato superior arredondado.
Configuração: Engrenagem de sistema cujos dentes mimetizam o formato de patinhas ou
orelhas arredondadas.
Estados do Componente
1.
O componente possui três estados visuais bem definidos para indicar o status da navegação e
guiar os olhos do usuário:
Padrão (Default/Inactive): Exibe os ícones em formato de linha (outline) utilizando o token
Azul Petróleo com opacidade reduzida, indicando que a seção está disponível, mas não
selecionada.
2.
3.
Item Ativo (Active Highlight): Quando o usuário seleciona uma aba (como Mapa ou Início), o
ícone correspondente passa a ser preenchido por completo e ganha um fundo em formato de
pílula arredondada utilizando o token Azul Claro (#DCEFF4) . Isso cria um contraste
imediato de foco visual.
Botão Central de Ação (FAB - Relatar): Posicionado exatamente ao centro da barra, este
botão quebra a linha de leitura horizontal para destacar a jornada principal do aplicativo.
Utiliza o fundo preenchido com o token Laranja Mascote (#F5A623) em formato circular
permanente, independente da aba em que o usuário navegue.
Diretrizes de Implementação de Código
Tipografia interna: Os rótulos de texto (labels) abaixo de cada ícone devem obrigatoriamente
utilizar a fonte Poppins em tamanho reduzido (variando entre 10px e 12px ).
Comportamento Responsivo: A barra deve permanecer fixa na base da tela ( position:
fixed; bottom: 0; ), aplicando uma leve sombra superior ( box-shadow ) ou uma borda fina
no tom do token Fundo Principal para se separar sutilmente do mapa ou dos fluxos de
conteúdo que rolam ao fundo.
Galeria de fotos do Olli

15. Cronograma
    Coleção
    Todo 1
    Sprint 1 - 29.09
    Todo
    In Progress 0
    Done 0
    Coleção — Cronograma de Sprint
    Todo 1
    Sprint 1 - 29.09
    Todo
    Sprint 1 - 29.09
    Coleção

# Tarefas Marcações Status

1
Definição do problema
2
Definição dos objetivos
3
Definição do público-alvo
4
Planejamento
Feito
Planejamento
Feito
Planejamento
Feito
Definição da proposta do projeto
Planejamento
Feito
5
6
Definição das categorias de ocorrências
Definição das funcionalidades do cidadã
7
Definição das funcionalidades do gestor
8
Definição das telas do aplicativo
9
Definição das telas do painel administra
10
Definição das tecnologias
11
Planejamento
Feito
Planejamento
Feito
Planejamento
Feito
Planejamento
Feito
Planejamento
Feito
Planejamento
Feito
Levantamento dos riscos e pontos de at
Firebase
Configurar SDK no Flutter
Planejamento
Feito
Passo 1: Instalar as ferramentas de linha de comando · Antes de começar, certifique-se de que você já tem a Fi…
Configuração do Firebase / Cloud Firestore
Tutorial — Conectando o Olhar Urbano ao Firebase pelo VS Code · Tutorial — Conectando o Olhar Urbano ao Fi…
Configurar SDK
Passo 1: Baixar o arquivo de configuração · No Console do Firebase, acesse as Configurações do Projeto (ícon…
Faça o download “google-services.json” e adicionar aos arquivos
google-services.json
1.
Para tornar os valores de configuração do arquivo google-services.json acessíveis aos
SDKs do Firebase, você precisa do plug-in do Gradle para os Serviços do Google.
DSL do Kotlin (build.gradle.kts)
plugins {
// ...
// Add the dependency for the Google services Gradle plugin
}
id("com.google.gms.google-services") version "4.5.0" apply false
Adicione o plug-in como uma dependência do arquivo build.gradle.kts no nível do projeto:
Arquivo do Gradle no nível raiz (nível do projeto) ( <project></project>/build.gradle.kts ):
1.
Em seguida, no arquivo build.gradle.kts do módulo (nível do app) , adicione o plug-in
google-services e todos os SDKs do Firebase que você quer usar no app:
plugins {
id("com.android.application")
// Add the Google services Gradle plugin
id("com.google.gms.google-services")
  ...
}
dependencies {
// Import the Firebase BoM
implementation(platform("com.google.firebase:firebase-bom:34.19.0"))
// TODO: Add the dependencies for Firebase products you want to use
// When using the BoM, don't specify versions in Firebase dependencies
implementation("com.google.firebase:firebase-analytics")
// Add the dependencies for any other desired Firebase products
// [https://firebase.google.com/docs/android/setup#available-libraries](https://firebase.google.com/docs/android/setup#available-libraries)
}
1.
Depois de adicionar o plug-in e os SDKs desejados, sincronize seu projeto do Android com os
arquivos do Gradle.
Configurar SDK no Flutter
Passo 1: Instalar as ferramentas de linha de comando
Antes de começar, certifique-se de que você já tem a Firebase CLI instalada no seu computador e
que já fez login nela executando o comando firebase login no terminal [1].
Em seguida, instale a ferramenta do FlutterFire executando o seguinte comando no seu terminal:
dart pub global activate flutterfire_cli
Passo 2: Configurar o seu aplicativo
Navegue até a pasta raiz do seu projeto Flutter no terminal e execute o comando de configuração
[1]:
flutterfire configure
Esse assistente interativo vai [1]:
1.
Pedir para você selecionar seu projeto Firebase (você pode selecionar o seu projeto
OlharUrbano ).
2.
3.
4.
Perguntar para quais plataformas você deseja dar suporte (Android, iOS, Web, macOS, etc.).
Criar os aplicativos correspondentes no seu Console do Firebase automaticamente.
Gerar o arquivo lib/firebase_options.dart no seu projeto Flutter com todas as chaves de
configuração necessárias [1].
Passo 3: Adicionar o pacote do Firebase Core
No terminal do seu projeto Flutter, adicione o pacote principal do SDK do Firebase [1]:
flutter pub add firebase_core
Passo 4: Inicializar o Firebase no seu código
Abra o seu arquivo lib/main.dart . Importe o Firebase Core, o arquivo de configurações gerado
e atualize a sua função main() para inicializar o Firebase de forma assíncrona [1]:
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // Arquivo gerado no Passo 2
Future<void></void> main() async {
// Garante a inicialização correta dos bindings do Flutter
  WidgetsFlutterBinding.ensureInitialized();
// Inicializa o Firebase com as opções da plataforma atual
}
await Firebase.initializeApp(
options: DefaultFirebaseOptions.currentPlatform,
);
runApp(const MyApp());
Passo 5: Adicionar outros serviços (Opcional)
Se você quiser usar outros produtos do Firebase no seu app Flutter (como o Cloud Firestore ou o
Analytics), basta adicionar o plugin correspondente no terminal [1]:
flutter pub add firebase_analytics
Sempre que você adicionar um novo plugin do Firebase ou passar a suportar uma nova
plataforma, lembre-se de rodar novamente o comando flutterfire configure para manter
as configurações do seu app sempre atualizadas
Configuração do Firebase / Cloud Firestore
Tutorial — Conectando o Olhar Urbano ao Firebase pelo VS Code
O que vamos fazer · Até agora fizemos: · Snippet · Agora vamos fazer: · Snippet · Ou seja: o código do aplicativ…
Tutorial — Conectando o Olhar Urbano ao Firebase pelo VS Code
O que vamos fazer
Até agora fizemos:
Firebase
│
└── Cloud Firestore
├── users
├── categories
├── occurrences
├── supports
├── works
├── road_blocks
└── notifications
Agora vamos fazer:
VS Code
│
├── React
├── Vite
├── JavaScript
│
└── Firebase SDK
│
↓
       Cloud Firestore
Ou seja: o código do aplicativo vai conseguir conversar com o banco que
acabamos de criar.

1. Abrir o projeto no VS Code
   Primeiro, abra no VS Code a pasta do projeto Olhar Urbano.
   Você deve conseguir visualizar algo parecido com:
   ⚠
   OlharUrbano/
   ├── src/
   ├── public/
   ├── package.json
   ├── vite.config.js
   └── ...
   É importante abrir a pasta principal do projeto, aquela que contém o
   package.json.
2. Abrir o terminal
   No VS Code:
   Terminal → Novo Terminal
   Ou use:
   Ctrl + `
   Vai aparecer algo parecido com:
   PSC:\...\OlharUrbano>
   Antes de fazer qualquer coisa, podemos verificar se o Node e o npm estão funcionando:
   node-v
   e:
   npm-v
   Se aparecerem versões, está tudo certo.
3. Instalar o Firebase
   No terminal do VS Code, dentro da pasta do projeto:
   npm install firebase
   O Firebase recomenda esse método para projetos JavaScript com
   ferramentas de build como Vite.
   Depois disso, o package.json deverá passar a ter o Firebase entre as
   dependências.
4. Cadastrar o aplicativo Web no Firebase
   Agora voltamos para o Firebase Console.
   Você já está dentro do projeto:
   OlharUrbano
   No painel do projeto, precisamos ter um aplicativo Web registrado.
   Na sua tela anterior já aparecia:
   🟠
   Olhar Urbano Web
   Então essa parte aparentemente já foi feita.
   O Firebase fornece, ao registrar o app Web, um objeto de configuração que será usado para
   conectar o projeto ao código.
   👍
5. Pegar a configuração do Firebase
   No Firebase:
   Configurações do projeto
   Depois procure a área:
   Seus apps
   e selecione o aplicativo:
   Olhar Urbano Web
   Procure a configuração do SDK.
   Você verá algo parecido com:
   constfirebaseConfig= {
   apiKey:"...",
   authDomain:"...",
   projectId:"...",
   storageBucket:"...",
   messagingSenderId:"...",
   appId:"..."
   };
   ⚙
   ⚠
   NÃO copie esse exemplo
   Quando você fizer, vai copiar os valores que o seu próprio Firebase
   fornecer.
6. Criar uma pasta para o Firebase
   No VS Code, dentro de src , crie uma pasta:
   src/
   └── firebase/
   Dentro dela, crie:
   src/
   └── firebase/
   └── config.js
   Então teremos:
   OlharUrbano/
   ├── src/
   │   ├── firebase/
   │   │   └── config.js
   │   └── ...
   ├── package.json
   └── ...
7. Configurar o Firebase
   No arquivo:
   src/firebase/config.js
   vamos colocar:
   import {initializeApp }from"firebase/app";import {getFirestore }from"firebase/
   firestore";import {getAuth }from"firebase/auth";constfirebaseConfig= {// COLE A
   CONFIGURAÇÃO DO SEU FIREBASE AQUI
   };constapp=initializeApp(firebaseConfig);exportconstdb=getFirestore(app);exportc
   onstauth=getAuth(app);
   A inicialização com initializeApp() e a obtenção de referências para
   Firestore e Authentication seguem o padrão modular atual do SDK Web.
   🔥
8. O que esse código está fazendo?
   Essa parte é importante para você entender.
   Primeiro:
   import {initializeApp }from"firebase/app";
   Estamos trazendo a função que inicializa o Firebase.
   Depois:
   import {getFirestore }from"firebase/firestore";
   Estamos trazendo o Firestore.
   E:
   import {getAuth }from"firebase/auth";
   traz o Authentication.
   Depois:
   constapp=initializeApp(firebaseConfig);
   Isso conecta o nosso projeto React ao projeto:
   OlharUrbano
   no Firebase.
   E:
   exportconstdb=getFirestore(app);
   cria nossa conexão com o banco.
   Podemos pensar:
   db
   ↓
   Cloud Firestore
   E:
   exportconstauth=getAuth(app);
   cria nossa conexão com o sistema de login:
   auth
   ↓
   Firebase Authentication
9. Testar a conexão com o Firestore
   Agora vamos fazer nosso primeiro teste real.
   Crie:
   src/firebase/teste.js
   Coloque:
   import {collection,getDocs }from"firebase/firestore";import {db }from"./
   config";exportasyncfunctiontestarFirebase()
   {constresultado=awaitgetDocs(collection(db,"categories"));resultado.forEach((doc
   umento) => {console.log(documento.id,documento.data());
   });
   }
   Esse código acessa:
   categories
   no Firestore e lê os documentos existentes. A API modular do Firestore usa
   funções como collection() e getDocs() para esse tipo de leitura.
10. Fazer o teste no React
    Depois podemos chamar essa função temporariamente em algum componente.
    Por exemplo:
    import {useEffect }from"react";import {testarFirebase }from"./firebase/
    teste";functionApp() {useEffect(() => {testarFirebase();
    }, []);return (
    );
    }exportdefaultApp;
11. Rodar o projeto
    No terminal:
    npm run dev
    O Vite vai mostrar algo parecido com:
    Local: [http://localhost:5173/](http://localhost:5173/)
    Abra esse endereço no navegador.
    Depois:
    F12 → Console
    Se estiver funcionando, você deverá encontrar algo parecido com:
    acessibilidade
    {nome: "Acessibilidade", ...}
    infraestrutura
    {nome: "Infraestrutura", ...}
    obras_interdicoes
    {nome: "Obras e Interdições", ...}
    pontos_positivos
    {nome: "Pontos positivos", ...}
    seguranca_risco
    {nome: "Segurança e risco", ...}
    🎉
    🔐
    Isso provaria que o React conseguiu acessar o Firestore.
12. Depois fazemos o Authentication
    Depois que a conexão com o Firestore funcionar, o próximo passo será configurar:
    Authentication → E-mail/senha
    A ideia será:
    Usuário
    ↓
    Tela de cadastro
    ↓
    Firebase Authentication
    ↓
    UID
    ↓
    Firestore
    ↓
    users/{UID}
    O Firebase Authentication fornece o uid do usuário autenticado, que podemos usar para
    relacionar o usuário aos documentos do Firestore.
    Por exemplo:
    users
    └── UID_REAL_DO_USUARIO
    ├── nome
    ├── email
    └── role
    Isso vai substituir aquele:
    abc123
    que usamos nos testes.
    📍
13. Depois vem a criação de ocorrências
    Quando o login estiver funcionando, faremos algo muito mais interessante:
    Usuário
    ↓
    Clica em "Relatar"
    ↓
    Preenche:
    ├── Categoria
    ├── Descrição
    ├── Foto
    └── Localização
    ↓
    Firebase
    ↓
    occurrences
    E o Firestore receberá algo como:
    occurrences
    └── ID_DA_OCORRENCIA
    ├── userId
    ├── categoryId
    ├── descricao
    ├── photoUrl
    ├── localizacao
    ├── bairro
    ├── status
    ├── apoiosCount
    ├── criadoEm
    └── atualizadoEm
    🗺
14. Depois conectamos isso ao mapa
    Aí o fluxo do Olhar Urbano começa a ficar realmente funcional:
    FIREBASE
    │
    ↓
    Cloud Firestore
    │
    occurrences
    │
    ↓
    ┌─────────────┐
    │
    MAPA│
    │      📍     │
    │   📍   📍   │
    │       📍    │
    └─────────────┘
    Cada ocorrência terá latitude e longitude e poderá ser representada por um
    pin.
    📸
15. E depois o Firebase Storage
    Para fotos, teremos:
    Celular
    ↓
    Tira foto
    ↓
    Firebase Storage
    ↓
    URL da imagem
    ↓
    Firestore
    No Firestore ficará algo como:
    photoUrl: "URL_DA_FOTO"
    e o arquivo da foto ficará no Storage.
    🔔
16. E por último as notificações
    Quando uma ocorrência mudar de status:
    registrada
    ↓
    em_analise
    ↓
    em_andamento
    ↓
    resolvida
    poderemos gerar uma notificação:
    🔔 Sua ocorrência foi atualizada.
    Isso posteriormente poderá envolver Firebase Cloud Messaging.
    🧭
    Ordem que eu recomendo para vocês
    Para não tentar fazer tudo de uma vez, eu seguiria exatamente esta ordem:
    ETAPA 1
    ✅ Criar projeto Firebase
    ↓
    ETAPA 2
    ✅ Criar coleções Firestore
    ↓
    ETAPA 3
    ⬅ ESTAMOS AQUI
    Conectar Firebase ao VS Code
    ↓
    ETAPA 4
    Firebase Authentication
    ↓
    ETAPA 5
    Cadastro / Login
    ↓
    ETAPA 6
    Criar ocorrências
    ↓
    ETAPA 7
    Fotos → Firebase Storage
    ↓
    ETAPA 8
    GPS / localização
    ↓
    ETAPA 9
    Mapa + pins
    ↓
    ETAPA 10
    Apoiar ocorrências
    ↓
    ETAPA 11
    Obras e interdições
    ↓
    ETAPA 12
    Notificações
    ↓
    ETAPA 13
    Regras de segurança do Firestore
    Durante o desenvolvimento do Olhar Urbano, foi realizada a configuração inicial do Firebase,
    utilizando o Cloud Firestore como banco de dados da aplicação. O objetivo dessa etapa foi
    estruturar as informações que serão utilizadas pelo aplicativo e pelo painel administrativo.
    O Firestore foi organizado em coleções, nas quais cada coleção representa um conjunto de
    informações relacionadas a uma funcionalidade do sistema. A estrutura definida possui sete
    coleções principais: users , categories , occurrences , supports , works , road_blocks e
    notifications .
17. Coleção users
    A coleção users foi utilizada para armazenar os dados complementares dos usuários
    autenticados.
    Foram definidos campos como:
    nome ;
    email ;
    role ;
    fcmToken ;
    criadoEm .
    O campo role permite diferenciar os tipos de usuários do sistema, como
    citizen, manager e admin.
    As senhas não são armazenadas nessa coleção. O Firebase Authentication
    é responsável pelo cadastro, login, e-mail, senha e identificação do usuário
    por meio do UID.
18. Coleção categories
    A coleção categories foi criada para armazenar as categorias utilizadas na classificação das
    ocorrências.
    Foram cadastradas cinco categorias iniciais:
    acessibilidade ;
    infraestrutura ;
    seguranca_risco ;
    pontos_positivos ;
    obras_interdicoes .
    Cada categoria possui informações como:
    nome ;
    icone ;
    cor ;
    ativa .
    Essa estrutura permite que o aplicativo identifique e organize visualmente
    os diferentes tipos de ocorrências.
19. Coleção ocorrências
    A coleção ocorrências foi definida como a principal coleção do sistema, sendo responsável
    pelo armazenamento das ocorrências registradas pelos cidadãos.
    Foram estruturados campos para:
    identificação do usuário ( userId );
    categoria ( categoryId );
    descrição;
    foto;
    localização;
    bairro;
    status;
    quantidade de apoios;
    previsão de resolução;
    data de criação;
    data de atualização.
    A localização foi organizada como um campo do tipo map , contendo:
    localizacao
    ├── latitude
    ├── longitude
    └── geohash
    Também foi criado um registro de teste para representar uma ocorrência de infraestrutura.
    Os status definidos para as ocorrências são:
    registrada
    em_analise
    em_andamento
    resolvida
    seguindo o fluxo:
    Registrada → Em análise → Em andamento → Resolvida.
20. Coleção supports
    A coleção supports foi criada para registrar os apoios realizados pelos usuários nas
    ocorrências existentes.
    Cada registro possui:
    occurrenceId ;
    userId ;
    criadoEm .
    Foi definida uma identificação utilizando a combinação do ID da ocorrência
    com o ID do usuário, permitindo controlar a duplicidade de apoios.
21. Coleção obras
    A coleção obras foi estruturada para armazenar informações sobre obras cadastradas pelos
    gestores.
    Os campos definidos foram:
    titulo ;
    descricao ;
    localizacao ;
    status ;
    periodo ;
    criadoPor .
    A localização utiliza latitude e longitude, enquanto o período possui uma
    data inicial e uma data final.
    Também foi criado um registro de teste representando uma reforma de
    calçada.
22. Coleção bloqueio de estradas
    A coleção bloqueios de estradas foi criada para representar interdições de ruas, vias ou
    locais.
    Foram utilizados os campos:
    titulo ;
    descricao ;
    localizacao ;
    periodo ;
    criadoPor .
    A localização foi estruturada inicialmente utilizando latitude e longitude,
    enquanto o período contém início e fim da interdição.
    Foi criado um registro de teste representando a interdição de uma rua.
23. Coleção notificações
    Por fim, foi criada a coleção notificações , destinada ao armazenamento das notificações
    relacionadas aos usuários e às ocorrências.
    Os campos definidos foram:
    userId ;
    occurrenceId ;
    mensagem ;
    lida ;
    criadoEm .
    Foi criado um registro de teste com uma mensagem informando que uma
    ocorrência foi atualizada.
    Estrutura final do Firestore
    Ao final dessa etapa, a estrutura inicial do banco ficou organizada da seguinte forma:
    Cloud Firestore
    │
    ├── users
    │
    ├── categories
    │
    ├── occurrences
    │
    ├── supports
    │
    ├── works
    │
    ├── road_blocks
    │
    └── notifications
    Essa organização permite separar os diferentes tipos de informação utilizados pelo Olhar
    Urbano, facilitando posteriormente a integração entre o aplicativo, o painel administrativo e o
    banco de dados.
    🔐
    Observação sobre segurança e armazenamento
    Além do Firestore, o projeto prevê o uso de outros serviços do Firebase:
    Firebase Authentication: cadastro, login, e-mail, senha e UID;
    Cloud Firestore: dados estruturados da aplicação;
    Firebase Storage: armazenamento das fotos das ocorrências;
    Firebase Cloud Messaging: notificações push.
    As imagens das ocorrências não serão armazenadas diretamente no Firestore. Elas serão
    armazenadas no Firebase Storage, enquanto o Firestore manterá apenas a referência/URL da
    imagem.
    ⚠
    Estado atual
    Nesta etapa, foram criadas as coleções e registros de teste para validar a estrutura inicial do
    banco. Os dados utilizados durante essa configuração, como abc123 , ocorrencia001 e
    coordenadas de exemplo, são apenas dados de teste e posteriormente deverão ser substituídos
    pelos dados reais gerados pela aplicação. O documento também orienta que as senhas nunca
    sejam armazenadas no Firestore.
    Tutorial — Conectando o Olhar Urbano ao Firebase pelo VS Code
    O que vamos fazer
    Até agora fizemos:
    Firebase
    │
    └── Cloud Firestore
    ├── users
    ├── categories
    ├── occurrences
    ├── supports
    ├── works
    ├── road_blocks
    └── notifications
    Agora vamos fazer:
    VS Code
    │
    ├── React
    ├── Vite
    ├── JavaScript
    │
    └── Firebase SDK
    │
    ↓
    Cloud Firestore
    Ou seja: o código do aplicativo vai conseguir conversar com o banco que
    acabamos de criar.
24. Abrir o projeto no VS Code
    Primeiro, abra no VS Code a pasta do projeto Olhar Urbano.
    Você deve conseguir visualizar algo parecido com:
    OlharUrbano/
    ├── src/
    ├── public/
    ├── package.json
    ├── vite.config.js
    └── ...
    ⚠
    É importante abrir a pasta principal do projeto, aquela que contém o
    package.json.
25. Abrir o terminal
    No VS Code:
    Terminal → Novo Terminal
    Ou use:
    Ctrl + `
    Vai aparecer algo parecido com:
    PSC:\...\OlharUrbano>
    Antes de fazer qualquer coisa, podemos verificar se o Node e o npm estão funcionando:
    node-v
    e:
    npm-v
    Se aparecerem versões, está tudo certo.
26. Instalar o Firebase
    No terminal do VS Code, dentro da pasta do projeto:
    npm install firebase
    O Firebase recomenda esse método para projetos JavaScript com
    ferramentas de build como Vite.
    Depois disso, o package.json deverá passar a ter o Firebase entre as
    dependências.
27. Cadastrar o aplicativo Web no Firebase
    Agora voltamos para o Firebase Console.
    Você já está dentro do projeto:
    OlharUrbano
    No painel do projeto, precisamos ter um aplicativo Web registrado.
    Na sua tela anterior já aparecia:
    🟠
    👍
    Olhar Urbano Web
    Então essa parte aparentemente já foi feita.
    O Firebase fornece, ao registrar o app Web, um objeto de configuração que será usado para
    conectar o projeto ao código.
28. Pegar a configuração do Firebase
    No Firebase:
    Configurações do projeto
    Depois procure a área:
    Seus apps
    e selecione o aplicativo:
    Olhar Urbano Web
    Procure a configuração do SDK.
    Você verá algo parecido com:
    constfirebaseConfig= {
    apiKey:"...",
    authDomain:"...",
    projectId:"...",
    storageBucket:"...",
    messagingSenderId:"...",
    appId:"..."
    };
    ⚙
    ⚠
    NÃO copie esse exemplo
    Quando você fizer, vai copiar os valores que o seu próprio Firebase
    fornecer.
29. Criar uma pasta para o Firebase
    No VS Code, dentro de src , crie uma pasta:
    src/
    └── firebase/
    Dentro dela, crie:
    src/
    └── firebase/
    └── config.js
    Então teremos:
    OlharUrbano/
    ├── src/
    │   ├── firebase/
    │   │   └── config.js
    │   └── ...
    ├── package.json
    └── ...
30. Configurar o Firebase
    No arquivo:
    src/firebase/config.js
    vamos colocar:
    import {initializeApp }from"firebase/app";import {getFirestore }from"firebase/
    firestore";import {getAuth }from"firebase/auth";constfirebaseConfig= {// COLE A
    CONFIGURAÇÃO DO SEU FIREBASE AQUI
    };constapp=initializeApp(firebaseConfig);exportconstdb=getFirestore(app);exportc
    onstauth=getAuth(app);
    A inicialização com initializeApp() e a obtenção de referências para
    Firestore e Authentication seguem o padrão modular atual do SDK Web.
    🔥
31. O que esse código está fazendo?
    Essa parte é importante para você entender.
    Primeiro:
    import {initializeApp }from"firebase/app";
    Estamos trazendo a função que inicializa o Firebase.
    Depois:
    import {getFirestore }from"firebase/firestore";
    Estamos trazendo o Firestore.
    E:
    import {getAuth }from"firebase/auth";
    traz o Authentication.
    Depois:
    constapp=initializeApp(firebaseConfig);
    Isso conecta o nosso projeto React ao projeto:
    OlharUrbano
    no Firebase.
    E:
    exportconstdb=getFirestore(app);
    cria nossa conexão com o banco.
    Podemos pensar:
    db
    ↓
    Cloud Firestore
    E:
    exportconstauth=getAuth(app);
    cria nossa conexão com o sistema de login:
    auth
    ↓
    Firebase Authentication
32. Testar a conexão com o Firestore
    Agora vamos fazer nosso primeiro teste real.
    Crie:
    src/firebase/teste.js
    Coloque:
    import {collection,getDocs }from"firebase/firestore";import {db }from"./
    config";exportasyncfunctiontestarFirebase()
    {constresultado=awaitgetDocs(collection(db,"categories"));resultado.forEach((doc
    umento) => {console.log(documento.id,documento.data());
    });
    }
    Esse código acessa:
    categories
    no Firestore e lê os documentos existentes. A API modular do Firestore usa
    funções como collection() e getDocs() para esse tipo de leitura.
33. Fazer o teste no React
    Depois podemos chamar essa função temporariamente em algum componente.
    Por exemplo:
    import {useEffect }from"react";import {testarFirebase }from"./firebase/
    teste";functionApp() {useEffect(() => {testarFirebase();
    }, []);return (
    );
    }exportdefaultApp;
34. Rodar o projeto
    No terminal:
    npm run dev
    O Vite vai mostrar algo parecido com:
    Local: [http://localhost:5173/](http://localhost:5173/)
    Abra esse endereço no navegador.
    Depois:
    F12 → Console
    Se estiver funcionando, você deverá encontrar algo parecido com:
    acessibilidade
    {nome: "Acessibilidade", ...}
    infraestrutura
    {nome: "Infraestrutura", ...}
    obras_interdicoes
    {nome: "Obras e Interdições", ...}
    pontos_positivos
    {nome: "Pontos positivos", ...}
    seguranca_risco
    {nome: "Segurança e risco", ...}
    🎉
    🔐
    Isso provaria que o React conseguiu acessar o Firestore.
35. Depois fazemos o Authentication
    Depois que a conexão com o Firestore funcionar, o próximo passo será configurar:
    Authentication → E-mail/senha
    A ideia será:
    Usuário
    ↓
    Tela de cadastro
    ↓
    Firebase Authentication
    ↓
    UID
    ↓
    Firestore
    ↓
    users/{UID}
    O Firebase Authentication fornece o uid do usuário autenticado, que podemos usar para
    relacionar o usuário aos documentos do Firestore.
    Por exemplo:
    users
    └── UID_REAL_DO_USUARIO
    ├── nome
    ├── email
    └── role
    Isso vai substituir aquele:
    abc123
    que usamos nos testes.
    📍
36. Depois vem a criação de ocorrências
    Quando o login estiver funcionando, faremos algo muito mais interessante:
    Usuário
    ↓
    Clica em "Relatar"
    ↓
    Preenche:
    ├── Categoria
    ├── Descrição
    ├── Foto
    └── Localização
    ↓
    Firebase
    ↓
    occurrences
    E o Firestore receberá algo como:
    occurrences
    └── ID_DA_OCORRENCIA
    ├── userId
    ├── categoryId
    ├── descricao
    ├── photoUrl
    ├── localizacao
    ├── bairro
    ├── status
    ├── apoiosCount
    ├── criadoEm
    └── atualizadoEm
    🗺
37. Depois conectamos isso ao mapa
    Aí o fluxo do Olhar Urbano começa a ficar realmente funcional:
    FIREBASE
    │
    ↓
    Cloud Firestore
    │
    occurrences
    │
    ↓
    ┌─────────────┐
    │
    MAPA│
    │      📍     │
    │   📍   📍   │
    │       📍    │
    └─────────────┘
    Cada ocorrência terá latitude e longitude e poderá ser representada por um
    pin.
    📸
38. E depois o Firebase Storage
    Para fotos, teremos:
    Celular
    ↓
    Tira foto
    ↓
    Firebase Storage
    ↓
    URL da imagem
    ↓
    Firestore
    No Firestore ficará algo como:
    photoUrl: "URL_DA_FOTO"
    e o arquivo da foto ficará no Storage.
    🔔
39. E por último as notificações
    Quando uma ocorrência mudar de status:
    registrada
    ↓
    em_analise
    ↓
    em_andamento
    ↓
    resolvida
    poderemos gerar uma notificação:
    🔔 Sua ocorrência foi atualizada.
    Isso posteriormente poderá envolver Firebase Cloud Messaging.
    🧭
    Ordem que eu recomendo para vocês
    Para não tentar fazer tudo de uma vez, eu seguiria exatamente esta ordem:
    ETAPA 1
    ✅ Criar projeto Firebase
    ↓
    ETAPA 2
    ✅ Criar coleções Firestore
    ↓
    ETAPA 3
    ⬅ ESTAMOS AQUI
    Conectar Firebase ao VS Code
    ↓
    ETAPA 4
    Firebase Authentication
    ↓
    ETAPA 5
    Cadastro / Login
    ↓
    ETAPA 6
    Criar ocorrências
    ↓
    ETAPA 7
    Fotos → Firebase Storage
    ↓
    ETAPA 8
    GPS / localização
    ↓
    ETAPA 9
    Mapa + pins
    ↓
    ETAPA 10
    Apoiar ocorrências
    ↓
    ETAPA 11
    Obras e interdições
    ↓
    ETAPA 12
    Notificações
    ↓
    ETAPA 13
    Regras de segurança do Firestore
    Configurar SDK
    Passo 1: Baixar o arquivo de configuração
40. 
41. 
42. 

No Console do Firebase, acesse as Configurações do Projeto (ícone de engrenagem no
topo).
Role até a seção Seus aplicativos e selecione o seu app Android ( OlharUrbano.app ).
Clique em baixar o arquivo google-services.json .
4.
Mova esse arquivo para dentro da pasta app/ (no nível do módulo) do seu projeto no Android
Studio.
Passo 2: Configurar os arquivos Gradle
Precisamos adicionar o plugin dos Serviços do Google e as dependências do Firebase.
**1. No seu arquivo build.gradle de nível de projeto (raiz):**Adicione o plugin de serviços do
Google na seção de plugins:
// Se estiver usando Kotlin DSL (build.gradle.kts)
// Se estiver usando Kotlin DSL (build.gradle.kts)
plugins {
id("com.android.application") version "8.5.0" apply false
// Adicione esta linha:
}
id("com.google.gms.google-services") version "4.4.2" apply false
**2. No seu arquivo build.gradle de nível de módulo ( app/build.gradle ):**Aplique o plugin
e adicione a BoM (Bill of Materials) do Firebase, que gerencia as versões das bibliotecas
automaticamente para você:
plugins {
id("com.android.application")
// Adicione esta linha:
id("com.google.gms.google-services")
}
dependencies {
// Importe a BoM do Firebase
implementation(platform("com.google.firebase:firebase-bom:33.4.0"))
// Adicione a biblioteca do Firebase Analytics
implementation("com.google.firebase:firebase-analytics")
}
Passo 3: Sincronizar o Projeto
Clique em "Sync Now" no topo do Android Studio para que o Gradle baixe as dependências
necessárias.
Passo 4: Inicializar o Firebase (Kotlin)
O SDK se inicializa automaticamente usando as informações do google-services.json ao
iniciar o aplicativo. No seu código Kotlin, se você quiser usar qualquer recurso do Firebase (como
o Analytics), basta chamá-lo:
import com.google.firebase.analytics.FirebaseAnalytics
import com.google.firebase.analytics.analytics
import com.google.firebase.Firebase
class MainActivity : AppCompatActivity() {
private lateinit var analytics: FirebaseAnalytics
override fun onCreate(savedInstanceState: Bundle?) {
super.onCreate(savedInstanceState)
setContentView(R.layout.activity_main)
}
// Inicializa o Analytics
analytics = Firebase.analytics
}
