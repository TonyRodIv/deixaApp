# Deixa

App de notas e lembretes pra Android, em português. Você escreve como fala e o app entende o dia e a hora.

<a href="https://github.com/TonyRodIv/deixaApp/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/imagens/botao-baixar-noturno.webp"><img src="docs/imagens/botao-baixar-claro.webp" alt="Baixar para Android" height="44"></picture></a>
<a href="https://deixaapp.vercel.app/"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/imagens/botao-site-noturno.webp"><img src="docs/imagens/botao-site-claro.webp" alt="Abrir o site" height="44"></picture></a>
<a href="https://deixaapp.vercel.app/docs/"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/imagens/botao-documentacao-noturno.webp"><img src="docs/imagens/botao-documentacao-claro.webp" alt="Documentação" height="44"></picture></a>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/imagens/abertura-noturno.webp">
  <img src="docs/imagens/abertura-claro.webp" alt="Abertura da página do Deixa, com a frase Seu dia começa numa frase e a tela inicial do app ao lado">
</picture>

## O app hoje

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/imagens/app-noturno.webp">
  <img src="docs/imagens/app-claro.webp" alt="Quatro telas do app em celulares: tela inicial com a frase do dia, lista de notas, nota com foto de capa e detalhe de um lembrete">
</picture>

- **Lembretes em uma frase.** "Ligar pra Ana amanhã às 9h" já vira um lembrete. O dia aparece em azul e a hora em laranja.
- **Notas com cor, fundo, capa e fotos.** Elas salvam sozinhas e podem ficar ligadas a um lembrete.
- **Calendário.** Os compromissos do seu celular e os feriados do Brasil aparecem junto dos lembretes. O app só lê o calendário.
- **Aviso por lugar.** O celular avisa quando você chega ou sai.
- **Widgets.** São seis, pra tela inicial.
- **Celular e tablet**, no claro e no noturno.
- **Funciona sem conta e sem internet.** Entrar com o Google é opcional.

A versão pra iPhone ainda não existe.

## Instalar

1. Abra a [versão mais nova](https://github.com/TonyRodIv/deixaApp/releases/latest) no celular e baixe o arquivo `.apk`.
2. Abra o arquivo e aceite a instalação. O Android avisa que ele não veio da loja.

O próprio app avisa quando sai uma versão nova.

## O que ele faz

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/imagens/cartoes-noturno.webp">
  <img src="docs/imagens/cartoes-claro.webp" alt="Cartões do site: confirmação do lembrete, widgets, modelos prontos, notas e calendário">
</picture>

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

## Fotos

As fotos das telas vêm do [Unsplash](https://unsplash.com/pt-br). O gato é de Manja Vitolic e a praia, de Quino Al.
