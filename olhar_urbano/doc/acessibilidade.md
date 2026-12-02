# Acessibilidade

## Validação automatizada

- `test/app_colors_accessibility_test.dart` calcula a razão de contraste WCAG entre as cores de texto do tema e fundos claros, e entre cores de status e o fundo branco. A execução ainda está pendente.
- `test/map_text_alternative_test.dart` verifica se a lista textual apresenta ocorrência, obra e interdição. A execução ainda está pendente.
- `flutter analyze` e `flutter test` não foram executados: o caminho fornecido (`C:\Users\brend\Desktop\flutter\bin\flutter.bat`) não existe neste ambiente e `flutter` não está no PATH.
- Nenhuma validação humana foi realizada nesta sessão.

## Checklist de validação manual

- [ ] TalkBack (Android): validar rótulos, leitura de status, carregamento e filtros.
- [ ] VoiceOver (iOS): validar rótulos, leitura de status, carregamento e filtros.
- [ ] Painel: navegar com Tab e Shift+Tab, acionar com Enter e fechar diálogos com Esc.
- [ ] Confirmar indicador de foco visível no painel.
- [ ] Conferir contraste de texto, ícones, marcadores e componentes em telas reais.
- [ ] Ampliar texto até 200% no app e no painel e conferir ausência de cortes e rolagem horizontal indevida.
- [ ] Verificar alternativa em lista para ocorrências, obras e interdições com filtros ativos e distância quando a localização estiver disponível.

Os itens acima ainda não foram validados manualmente. Não considerar a Etapa 4 concluída até executar as verificações automatizadas e a validação manual.
