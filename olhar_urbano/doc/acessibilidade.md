# Acessibilidade

## Verificacao automatizada

- `test/app_colors_accessibility_test.dart` calcula contraste WCAG AA de texto em fundos claros, texto nos botoes laranja/amarelo, texto nos chips de status compostos sobre branco e cores dos marcadores e icones da paleta.
- `test/accessibility_test.dart` verifica os cinco rotulos da navegacao e o tamanho dos alvos em 360 dp com texto a 200%; tambem exercita Tab, Enter e Escape no painel institucional.
- `test/map_text_alternative_test.dart` verifica ocorrencias, obras e interdicoes na lista e os filtros de status/bairro. `test/map_filters_support_widget_test.dart` verifica o filtro por categoria.
- `test/responsive_layout_test.dart` percorre as telas em 360, 600 e 1200 dp com escala de texto 200% e falha se Flutter reportar excecao de layout.
- Os testes estao escritos, mas nao executaram nesta sessao: o Flutter indicado (`C:\Users\brend\Desktop\flutter\bin\flutter.bat`) nao existe neste ambiente e `flutter` nao esta no PATH. Portanto, nao ha resultado automatico aprovado a reportar.

## Checklist de validacao manual

- [ ] Android TalkBack: rotulos, ordem de leitura, marcadores, status, filtros e anuncios de carregamento/erro.
- [ ] iOS VoiceOver: rotulos, ordem de leitura, marcadores, status, filtros e anuncios de carregamento/erro.
- [ ] Painel: percorrer todas as abas e controles com Tab e Shift+Tab.
- [ ] Painel: ativar controles focados com Enter e fechar dialogos com Escape.
- [ ] Painel: confirmar anel/indicador visivel de foco em todas as telas e dialogs.
- [ ] App e painel: ampliar texto do sistema ate 200% e conferir cortes e rolagem horizontal.
- [ ] Conferir contraste de texto, status, foco, icones e componentes em telas reais.
- [ ] Conferir alvos de toque de pelo menos 48 x 48 dp em aparelhos.
- [ ] Usar a alternativa Lista com cada filtro; conferir distancia aproximada quando permissao e localizacao estiverem disponiveis.

Nenhum teste com TalkBack, VoiceOver, teclado fisico ou aparelhos foi feito pelo agente. Marcar esses itens somente depois de validacao humana. A execucao dos testes automatizados tambem continua pendente ate o Flutter estar disponivel.
