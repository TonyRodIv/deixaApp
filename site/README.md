# Site do Deixa: documentação

Atualizada em 22 de dezembro de 2026.

## O que é e como abrir

A página é HTML puro, sem framework e sem etapa de build: abra o `site/index.html` no navegador e ela roda, até sem servidor.

| Pasta | O que tem |
| --- | --- |
| `site/` | O que vai pro ar. Só esta pasta deve ser publicada |
| `fonte/` | Peças e scripts que geram o `site/`. O `README.md` de lá explica |

Dentro de `site/`, com as imagens em `site/img/`:

| Arquivo | O que tem |
| --- | --- |
| `index.html` | Página inteira: marcação, estilos e scripts |
| `docs/` | Documentação do design, com os ícones animados e os exemplos funcionando. É gerada por `fonte/monta_doc.py`. Nenhum link do site leva até ela: só abre pelo endereço, `/docs/`, e não aparece no Google |
| `favicon.svg`, `favicon.ico`, `img/icone-180.png` | Ícone da aba e do atalho no celular, feitos de `docs/marca/icone_do_app_claro.svg`, sem a grade do fundo |
| `telas.js` | Telas do app nos dois temas, comprimidas |
| `inicio.webp`, `painel.webp` | Celular da abertura no claro |
| `inicio-escuro.webp`, `painel-escuro.webp`, `frase-escuro.webp`, `avatar-escuro.webp` | Celular da abertura no noturno |
| `app-*.webp` | Fotos do app de verdade nos dois temas, usadas nos cartões e nos modais. Vêm de `fonte/capturas.py` |
| `toca.webp`, `frase.webp`, `avatar.webp`, `moldura.webp` | Outras peças da abertura e a moldura dos celulares |
| `gatos.webp` | Foto usada dentro das notas |
| `avatar.webp`, `avatar-escuro.webp` | Foto de perfil nos mockups. Pra trocar, veja `fonte/README.md`, em "Foto de perfil" |
| Demais `.webp` | Imagens de reserva dos cartões, enquanto as telas carregam |

A única coisa que vem de fora é a fonte Google Sans Flex, do Google Fonts. Sem internet, a página cai na fonte do sistema.

## Estrutura da página

São cinco partes, nesta ordem.

1. **Abertura** (`#cena`): “Seu dia começa numa frase.” O celular recua, a frase é digitada, o app entende e o lembrete toca.
2. **Cartões** (`#bento`): “E tem mais.” Dez cartões. Todos têm modal, menos o do tablet.
3. **Dúvidas** (`#duvidas`): sete perguntas que abrem e fecham, uma por vez.
4. **Final** (`#fim`): “Pode esquecer.” Um campo em que a pessoa escreve e vê o que o app entenderia.
5. **Rodapé** (`#rd`): três links e a marca grande.

A barra do topo tem a marca, o botão que roda a página sozinha e o botão de tema. O botão da barra está fora: só um "Baixar" aparece por vez, e já existem o da abertura e o do final. O estilo e o script dele continuam em `fonte/viva.html`.

No celular, esses botões ficam no menu. Ao tocar nele, a marca sai da barra e os botões entram na mesma linha. O X, um toque fora ou a rolagem fecham. No modo automático, o menu mostra o nome do botão e se fecha sozinho.

## Cores nos dois temas

A página abre no tema do aparelho, claro ou noturno, e acompanha se ele mudar. O botão da barra troca o tema. A escolha fica guardada no navegador, na chave `deixa-tema`, e passa a valer no lugar do aparelho.

As telas dos celulares também mudam: no claro aparece o Gabriel e no noturno a Alice.

| Parte | Claro | Noturno |
| --- | --- | --- |
| Abertura, começo | `#0c0c0c` | `#0c0c0c` |
| Abertura, depois da rolagem | `#f2f2f0` | `#17171a` |
| Fundo dos cartões | `#e9e9e6` | `#17171a` |
| Cartão neutro | `#ffffff` | `#242428` |
| Cartão preto | `#0c0c0c` | `#0c0c0c` |
| Widgets | `#ff9500` | `#6b3f00` |
| Notas | `#8ac2ff` | `#00336b` |
| Aviso ao chegar | `#ffce8a` | `#3d2600` |
| Nota ligada ao lembrete | `#b0eeeb` | `#005450` |
| Tablet | `#e6c9f5` | `#4a225d` |
| Dados | `#ffc2bd` | `#5f1610` |
| Topo do app | `#a4e5b2` | `#0f4a22` |
| Dúvidas | `#f2f2f0` | `#1d1d20` |
| Final | `#ffce8a` | `#3d2600` |
| Rodapé | `#0c0c0c` | `#0c0c0c` |

Duas cores têm sentido fixo nos dois temas: azul `#8ac2ff` é dia e laranja-claro `#ffce8a` é hora. No campo do final, verde `#a4e5b2` é repetição.

## Tipografia, espaço e tamanhos

A fonte é Google Sans Flex, nos pesos 500, 600 e 700.

| Uso | Tamanho no computador | Tamanho no celular |
| --- | --- | --- |
| Título da abertura | 46 a 88 px | 34 a 52 px |
| “Pode esquecer.” | 56 a 150 px | 56 px |
| “E tem mais.” | 44 a 72 px | 44 px |
| Título de cartão | 34 px | 28 px |
| Texto de cartão | 17 px | 17 px |
| Pergunta | 24 px | 21 px |

- Largura máxima do conteúdo: 1200 px, com margem mínima de 20 px.
- Cartões em grade de 12 colunas, com 20 px de espaço (12 px no celular).
- Cantos: 36 px nos cartões e modais (32 px no celular) e 28 px nos botões.
- Área de toque dos botões: 44 px.
- Mudanças de layout: 1160, 900 e 375 px.

## Animações

Nada se mexe fora da vista: cada cartão só anima quando está na tela, e tudo para com um modal aberto ou a aba escondida.

| Animação | Como funciona |
| --- | --- |
| Abertura | Presa à rolagem. Subir a página desfaz. As telas são em peças: a agenda sobe linha por linha, a frase é digitada tecla a tecla e o alarme se monta em ordem. Está em `fonte/abertura.js` |
| “Vou te lembrar amanhã às 9h” | Cada palavra digitada traz a parte dela no celular |
| Widgets | Trocam a cada 3,4 s. Os que ficam deslizam, os outros se dissolvem |
| Topo do app | Sete situações, uma a cada 2,4 s |
| Troca de tema | O tema novo abre em círculo a partir do botão, em 0,62 s |
| Modo automático | Segue de onde a página está até o fim, com parada em cada fileira, nas dúvidas e no final. Não repete a abertura. No fim da página, volta pro topo e segue |
| Nome do modo automático | Ao tocar, o botão abre, mostra o nome por 2,4 s e volta a ser só o ícone. No computador, isso também acontece uma vez, 1 s depois da abertura |
| Rever animação | O nome aparece depois de 6 s parado na abertura, ou meio segundo depois de voltar pra ela, e some em 2,4 s |
| Barra do navegador | Acompanha a cor da barra do topo em cada parte, pelo `theme-color` |

Texto que muda (modal e resposta do final) usa `trocaTexto`, em `fonte/modal.js`. O ícone de rodar e o destaque das abas usam a mola `--salta`, em `fonte/formas.css`. A ideia veio do [Fluid UI](https://fluidui.willradoux.com/pt/), que é em React, refeita aqui sem dependência.

A curva padrão é `cubic-bezier(.2,.9,.25,1)`. Com “reduzir movimento” ligado no aparelho, a página aparece montada e parada. O botão de rodar sozinha liga o movimento, porque aí a pessoa pediu.

## Telas do app e modais

O modal não rola: em tela estreita, o celular encolhe pra caber embaixo do texto.

As telas dentro dos celulares são de dois tipos. As do Figma são HTML, e cada parte entra e sai sozinha. As de notas, calendário e lembrete são fotos do app, cortadas em faixas que entram uma depois da outra (`const APP`, em `fonte/motor.js`).

Em Notas do seu jeito, a pessoa monta uma nota só. Cada aba muda uma coisa: a cor, o fundo ou a foto, e a escolha continua na aba seguinte. As opções da aba ficam ao lado do celular. As cores são as do app, lidas por `fonte/temas.py`.

| Cartão | Título do modal | Abas |
| --- | --- | --- |
| Vou te lembrar amanhã às 9h | Escreveu, ele entendeu | Você escreve · Ele confirma · Você corrige |
| Seu dia na tela inicial | Seu dia na tela inicial | Seu dia · Suas notas · Sua semana |
| Modelos prontos | Modelos prontos | Compras · Viagem · Receita · Projeto · Reunião · Ideia |
| Notas do seu jeito | Notas do seu jeito | Cor · Fundo · Foto · Busca |
| Junto com o seu calendário | Junto com o seu calendário | O mês · Feriados · Antes da reunião |
| A lista vai junto | A nota vai junto com o lembrete | Na nota · No lembrete · No trabalho |
| Chegou, avisou | Avisa na hora certa | Pra onde ir · Tá na hora · Ficou pra trás |
| Suas notas são suas | Suas notas são suas | Sem conta · Sem internet · No seu Drive · Trazer e levar |
| O app muda com o seu dia | O app muda com o seu dia | Dia livre · Dia corrido · Dia feito |

O modal fecha no X, no Esc ou clicando fora. As setas do teclado trocam de aba.

## Como mudar as coisas

Tudo aparece no `site/index.html`, mas ele é gerado: mude nas peças de `fonte/` e gere de novo. Procure pelo nome da coluna do meio.

| Quero mudar | Procure por | Detalhe |
| --- | --- | --- |
| Texto de um modal | `const CARDS` | Cor, título e abas, na ordem |
| Conteúdo dos modelos | `const MODS` | Cor, fundo, ícone, nome, título, categoria e blocos. `[x]` é feito, `[ ]` é a fazer, `-` é tópico |
| Perguntas | `id="duvidas"` | Cada pergunta é um par `dt` e `dd` |
| Frases de exemplo do final | `const EXS` | Uma frase por item |
| Cores do noturno | `.noite` no CSS e `const NF` no script | Mude nos dois lugares |
| Botão Baixar | `BAIXAR`, em `fonte/monta.py` | Baixa o APK da release no GitHub. A versão vem de `app/pubspec.yaml`: depois de publicar o app, rode `python monta.py`. No final, uma linha avisa que o iOS está planejado |
| Barra de rolagem | `rolagem.css` e `rolagem.js`, em `fonte/` | Fina e translúcida, só com mouse. No toque fica a do sistema |
| Ordem dos widgets | `const COMP` | Nome do widget e posição |

As telas do app mudam primeiro no Figma e depois são geradas de novo em `telas.js`. Não dá pra editar esse arquivo à mão.

## O que falta decidir

- [ ] Se vão existir as páginas Contato e Privacidade
- [ ] Se o app vai calcular a hora de sair. A página não promete mais isso: mostra o lugar e a hora do compromisso
- [ ] Se o nome Deixa está livre no INPI, nas lojas e em domínio
- [ ] Trocar as fotos de gatinho, que são provisórias
