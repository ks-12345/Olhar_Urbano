# Roteiro de testes de usabilidade

## Objetivo

Avaliar se cidadãos conseguem registrar e acompanhar relatos urbanos e se gestores conseguem moderar relatos e manter informações institucionais. O roteiro é formativo: não substitui testes de segurança nem validação técnica.

## Participantes

- **Cidadãos:** 5 a 8 pessoas que usem smartphone e consultem serviços ou informações do bairro. Buscar variedade de idade e familiaridade digital.
- **Acessibilidade:** convidar, se possível, 2 a 3 pessoas que usem leitor de tela, ampliação ou navegação por teclado; registrar esse perfil sem associá-lo a uma avaliação clínica.
- **Gestores:** 3 a 5 pessoas com experiência em atendimento, zeladoria, obras ou moderação. Se não houver acesso a gestores reais, usar participantes representando o papel e identificar essa limitação no relatório.

Participação é voluntária. Não usar dados pessoais reais ou conteúdo identificável durante as sessões.

## Preparação e protocolo

1. Preparar ambiente de demonstração com contas e conteúdo fictícios, incluindo um relato com foto, obras, interdição e denúncia.
2. Testar conexão, dispositivo, leitor de tela quando aplicável, gravação autorizada e links do ambiente antes de cada sessão.
3. Explicar que se avalia o sistema, não a pessoa; pedir que pense em voz alta; não orientar durante a tarefa, salvo risco de desconforto ou bloqueio prolongado.
4. Obter consentimento antes de iniciar. Duração estimada: 30–45 minutos para cidadão e 25–35 minutos para gestor.
5. Encerrar perguntando o que foi difícil, o que faltou e se a pessoa se sentiu segura ao compartilhar as informações solicitadas.

## Tarefas

### Cidadão

1. Registre uma ocorrência de infraestrutura, descreva o problema, informe endereço/localização e anexe uma foto.
2. Encontre um relato de outra pessoa e apoie-o uma única vez. Pergunte o que a interface comunica após a ação.
3. Filtre ocorrências por categoria, status, bairro e período; remova os filtros.
4. Alterne entre Mapa e Lista e localize o mesmo relato nas duas visualizações.
5. Denuncie um relato de demonstração, selecione/informe um motivo e confirme o envio.

### Gestor

1. Entre no painel com perfil de gestor; confirmar que uma conta de cidadão não recebe acesso institucional.
2. Localize uma ocorrência e altere seu status. Verifique a confirmação visível no painel.
3. Abra a fila de denúncias, analise uma denúncia e modere o relato conforme o cenário fornecido.
4. Cadastre uma obra com título, descrição, período, status e localização.

Não executar alterações em projeto Firebase de produção. Nos testes, usar emulador ou ambiente isolado.

## Métricas

Para cada tarefa, registrar conclusão independente (sim/não), tempo em segundos, número de erros e pedidos de ajuda. Um erro é uma ação que não atinge a meta, exige correção ou leva a um estado inesperado; anotar também erros recuperados. Registrar observações e citações curtas anonimizadas.

- **Taxa de sucesso:** tarefas concluídas sem ajuda ÷ tarefas tentadas × 100.
- **Tempo:** mediana e intervalo dos tempos das tarefas concluídas; reportar tarefas abandonadas separadamente.
- **Erros:** total e tipos por tarefa, além da proporção de participantes que os encontraram.
- **SUS:** aplicar os 10 itens padrão após as tarefas, escala de 1 (discordo totalmente) a 5 (concordo totalmente), alternando a pontuação dos itens pares. Calcular `(soma ajustada) × 2,5` (0–100); relatar média, mediana e número de respostas. A pontuação não é percentual de sucesso.

## Modelo de registro

| Sessão | Perfil codificado | Dispositivo/tecnologia assistiva | Tarefa | Sucesso (S/N) | Tempo (s) | Erros e recuperação | Ajuda | Observações |
|---|---|---|---|---|---:|---|---|---|
| C01/G01 | cidadão/gestor; sem nome |  |  |  |  |  |  |  |

Ao final, consolidar por tarefa: tentativas, sucessos, taxa, mediana de tempo, erros frequentes e evidências observadas. Separar achados de interpretação e priorizar correções por impacto e frequência.

## Consentimento resumido

“Sua participação neste teste de usabilidade do Olhar Urbano é voluntária. Avaliaremos a interface, não seu desempenho. Você pode deixar de participar ou interromper a sessão a qualquer momento, sem prejuízo. As respostas serão registradas sem seu nome e usadas para melhorar o protótipo e apoiar o trabalho acadêmico. Não inclua dados pessoais ou relatos reais. Com sua autorização, a sessão poderá ser gravada apenas para análise pela equipe; a gravação será armazenada com acesso restrito e apagada após a análise. Você pode participar sem gravação. Dúvidas podem ser dirigidas à equipe responsável pelo projeto.”

Marcar separadamente: ☐ aceito participar; ☐ aceito gravação de áudio/vídeo. Informar contato institucional da equipe e prazo de retenção aprovado antes da coleta. O texto é um resumo operacional e deve ser revisado pela orientação institucional/ética aplicável antes de recrutamento formal.
