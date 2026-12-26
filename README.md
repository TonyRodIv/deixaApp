# Deixa

App de notas e lembretes: a pessoa escreve como fala e o app entende o dia e a hora.

> Em desenvolvimento. O design e o site estão prontos. O app em Flutter está no começo.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/imagens/abertura-noturno.webp">
  <img src="docs/imagens/abertura-claro.webp" alt="Abertura da página do Deixa, com a frase Seu dia começa numa frase e a tela inicial do app ao lado">
</picture>

## Você escreve, ele entende

"Ligar pra Ana amanhã às 9h" já vira um lembrete. O dia aparece em azul e a hora em laranja.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/imagens/frase-noturno.webp">
  <img src="docs/imagens/frase-claro.webp" alt="O app reconhecendo o dia e a hora na frase Ligar pra Ana amanhã às 9h">
</picture>

## O que ele faz

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/imagens/cartoes-noturno.webp">
  <img src="docs/imagens/cartoes-claro.webp" alt="Oito cartões: confirmação do lembrete, widgets, modelos prontos, notas, calendário, aviso ao chegar, sincronização com o Drive e topo que muda com o dia">
</picture>

As imagens são do site, com as telas feitas no Figma.

## Pastas

| Pasta | O que tem |
| --- | --- |
| `app/` | Aplicativo em Flutter (pacote `deixa_app`) |
| `site/publico/` | Página do Deixa, em HTML puro, pronta pra publicar |
| `site/fonte/` | Peças e scripts que geram a página |
| `docs/` | Regras de design, tokens, ícones e mapa do Figma |

## Rodar o app

```powershell
cd app
flutter pub get
flutter run
```

## Abrir o site

Abra `site/publico/index.html` no navegador. Não precisa instalar nada.

## Design

[Documentação do design](https://deixaapp.vercel.app/docs/): cores, ícones, componentes e regras de tela.

[Arquivo no Figma](https://www.figma.com/design/AVTbKhJ9t1yhI76qpQXOwR/NoteApp)
