# Fonte do site

O `index.html` e o `telas.js` de `../publico/` são gerados daqui. As imagens `app-*` de `../publico/img/` vêm do app, veja "Capturas". As outras são arquivos prontos. Precisa de Python 3.

```powershell
cd site/fonte
python telas.py
python monta.py
python monta_doc.py
node t.js
```

- `monta.py` junta `viva.html`, os `.css` e os `.js` e escreve `../publico/index.html`.
- `monta_doc.py` gera a documentação, em `../publico/docs/index.html`. Veja "Documentação", abaixo.
- `comum.py` tem o que os dois usam: ler arquivo, Lucide de `icones/` e ícone duotone.
- `telas.py` lê `telas-figma/`, `escuro.json` e `escurow.json` e escreve `../publico/telas.js`.
- `entende.js` entende dia, hora e repetição numa frase. `t.js` testa 47 frases.
- `temas.py` lê as cores das notas em `app/lib/base/tema/tokens.g.dart` e escreve o CSS delas.
- `abertura.js` monta as telas da abertura em peças e prende cada uma à rolagem.
- `motor.js` monta e anima as telas dentro dos celulares. `modal.js` tem os textos dos modais.

Se editar o `index.html` direto, a próxima geração apaga a mudança. Escolha um caminho só.

`telas-figma/` é uma cópia das telas do Figma em 22/12/2026. O leitor que tira essas telas de lá não está aqui: se uma tela mudar no Figma, ele precisa ser refeito.

## Foto de perfil

A mesma foto aparece em vários mockups, e em alguns ela já está impressa na imagem. Pra trocar em todos:

1. Substitua `perfil/claro.webp` (Gabriel) e `perfil/escuro.webp` (Antony). Qualquer tamanho serve, com o rosto no meio.
2. Rode `python perfil.py`.

## Fotos das notas

Os originais ficam em `fotos/`, e as cópias da página, em `../publico/img/`: `gato`, `praia`, `mesa` e `quadro`. Vieram do Unsplash. Cada nota usa a foto do assunto dela: a escolha está em `fotos()`, no `telas.py`.

## Capturas

As telas de notas, calendário, lembrete e tablet são fotos do app rodando com os dados de exemplo, no claro e no noturno. Mudou o design do app, tire de novo:

```powershell
cd app
$env:TELAS = "C:/pasta/das/fotos"
flutter test tool/capturas_test.dart
cd ../site/fonte
python capturas.py C:/pasta/das/fotos
```

Se uma tela mudar de altura, acerte os cortes em `const APP`, no `motor.js`.

## Documentação

`python monta_doc.py` escreve `../publico/docs/`. Rode quando mudar `docs/design.md`, `docs/tokens.json` ou um ícone.

- `doc.md` é o índice: a ordem das 8 seções, os cartões e onde entra cada exemplo. `## Título <- Nome` puxa o texto de "Nome" em `docs/design.md`, e `<- site: Nome` puxa do README do site. O texto não é copiado: vem de lá na hora.
- `doc_pecas.html` tem os exemplos do app, como botões, campos e blocos. `@dois nome` mostra no claro e no noturno. Todo botão faz alguma coisa: funciona, ou leva `data-diz` com um aviso curto do que ele faz no app.
- `doc.html`, `doc.css` e `doc.js` são a página. A fonte, o tema, os ícones e a barra de rolagem são os mesmos do site.
- `doc_icones.json` tem as palavras e o gesto de cada ícone. `padroes/` tem os fundos do cabeçalho.

O script para com erro se aparecer um título novo no `design.md` sem lugar no `doc.md`. Se for interno, ponha em `OMITE`, no `monta_doc.py`. Frase com pendência interna sai sozinha e aparece na lista do terminal: confira antes de publicar.

## Ícones animados

Os ícones duotone têm o mesmo desenho e o mesmo movimento do app. Cada camada se mexe sozinha.

**Onde aparecem**

- **Modelos prontos:** os seis ícones, na cor da nota de cada modelo. No cartão, mexem só com o mouse em cima ou no toque. No modal, mexe o da opção escolhida, quando a caixa branca chega nele.
- **Telas dos celulares:** o ícone segue o texto do lembrete. Mexe uma vez, quando a tela chega.
- **Campo do final:** mostra o ícone que o app escolheria pra frase. Sem pista, mostra o Geral.
- **Pílulas sobre preto:** duotone na cor do texto, parado, como no app. `pilulas()`, em `telas.py`, troca o ícone que vem do Figma e acerta as medidas. Na abertura, os dois ícones estão no svg de `viva.html` e se mexem uma vez, quando a linha deles chega (`GESTO`). O fim do gesto pega o começo do recuo do celular. As imagens prontas de `../publico/img/` foram retocadas à mão: se a pílula mudar, elas mudam junto.
- **Barra e topo da nota:** `telas.py` também põe a casinha na barra do Calendário e "Sincronizado" no topo da nota.

Nada fica repetindo, e com "reduzir movimento" ligado tudo fica parado.

**Arquivos**

- `duotone.py` lê o desenho em `docs/icones/`, a cor em `docs/tokens.json`, e o movimento e as palavras em `app/lib/base/icones/`. Escreve `duotone.json`, que é o do site. A documentação lê direto da fonte, sem passar por ele.
- `duotone.js` faz o movimento. As camadas usam as classes `c1` e `c2`. Não use `ap`, que é a dos celulares e anda com a rolagem. `duotone.css` tem as cores e o lugar do ícone no campo.

**Pra pôr ou mudar um ícone**

1. Mude o ícone no app e rode `python duotone.py`.
2. Na página, escreva `{{nome}}` em `viva.html`, com o nome do arquivo SVG. Pra mexer com o mouse em cima, ponha o botão no seletor do fim de `duotone.js`.
3. Numa tela de celular, ponha o texto do lembrete em `POR_TEXTO`, em `telas.py`.
4. Rode `python telas.py`, `python monta.py` e `node t.js`.
