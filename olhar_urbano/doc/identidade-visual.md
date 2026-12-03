# Identidade visual

A identidade do app e do painel usa a paleta centralizada em `lib/theme/app_colors.dart` e as fontes locais Poppins e Pathway Gothic One. Para substituir a fonte display, altere `AppTypography.display` em `lib/theme/app_colors.dart` e atualize o asset correspondente no `pubspec.yaml`.

## Imagens substituíveis

| Arquivo | Conteúdo | Uso | Tamanho recomendado |
| --- | --- | --- | --- |
| `assets/images/logo.png` | Logo horizontal Olhar Urbano | Início, fallback textual no app | 1200 × 360 px, PNG transparente |
| `assets/images/mascot_idle.png` | Gato sentado | Splash | 1024 × 1024 px, PNG transparente |
| `assets/images/mascot_wave.png` | Gato acenando | Login e cadastro | 1024 × 1024 px, PNG transparente |
| `assets/images/nav/inicio_ativo.png` / `inicio_inativo.png` | Ícone de início nas cores laranja/azul petróleo | Barra inferior | 96 × 96 px |
| `assets/images/nav/mapa_ativo.png` / `mapa_inativo.png` | Ícone do mapa | Barra inferior | 96 × 96 px |
| `assets/images/nav/relatar_ativo.png` / `relatar_inativo.png` | Ícone de relato | Barra inferior | 96 × 96 px |
| `assets/images/nav/avisos_ativo.png` / `avisos_inativo.png` | Ícone de avisos | Barra inferior | 96 × 96 px |
| `assets/images/nav/config_ativo.png` / `config_inativo.png` | Ícone de configurações | Barra inferior | 96 × 96 px |

As imagens entregues são placeholders PNG, podem ser substituídas mantendo os nomes. `AppLogo` e `AppMascot` fornecem Semantics e fallback com ícone se um asset falhar. A barra inferior atualmente usa ícones vetoriais do Material para preservar badge e estados; os PNGs de navegação são reservados à substituição visual futura.

## Contraste e conteúdo

Texto e ícone sobre os botões laranja e amarelo usam `#252525`. Status sempre trazem rótulo além da cor. A fonte display escolhida é Pathway Gothic One; Poppins é usada no texto corrido.

As dez capturas de tela de `doc/figma/` foram abertas e revisadas. A composição das telas considera essas referências e a especificação escrita da tarefa 23.
