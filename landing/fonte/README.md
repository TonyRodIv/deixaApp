# Fonte da landing

O `index.html` e o `telas.js` de `../site/` são gerados daqui. As imagens de `../site/img/` não: são arquivos prontos. Precisa de Python 3.

```powershell
cd landing/fonte
python telas.py
python monta.py
node t.js
```

- `monta.py` junta `viva.html`, os `.css` e os `.js` e escreve `../site/index.html`.
- `telas.py` lê `telas-figma/`, `escuro.json` e `escurow.json` e escreve `../site/telas.js`.
- `entende.js` entende dia, hora e repetição numa frase. `t.js` testa 47 frases.
- `motor.js` monta e anima as telas dentro dos celulares. `modal.js` tem os textos dos modais.

Se editar o `index.html` direto, a próxima geração apaga a mudança. Escolha um caminho só.

`telas-figma/` é uma cópia das telas do Figma em 22/12/2026. O leitor que tira essas telas de lá não está aqui: se uma tela mudar no Figma, ele precisa ser refeito.

## Ícones animados

Os ícones duotone têm o mesmo desenho e o mesmo movimento do app. Cada camada se mexe sozinha.

**Onde aparecem**

- **Modelos prontos:** Ideia (lâmpada), Projeto (alça e fecho), Reunião (argolas e dias), Feedback (linhas), Leitura (página vira) e Referência (marcador desce). No cartão, mexem só com o mouse em cima ou no toque. No modal, mexe o da opção escolhida, quando a caixa branca chega nele.
- **Telas dos celulares:** o ícone segue o texto do lembrete. Mexe uma vez, quando a tela chega.
- **Campo do final:** mostra o ícone que o app escolheria pra frase. Sem pista, mostra o Geral.

Nada fica repetindo, e com "reduzir movimento" ligado tudo fica parado.

**Arquivos**

- `duotone.py` lê o desenho em `docs/icones/`, a cor em `docs/tokens.json`, e o movimento e as palavras em `app/lib/base/icones/`. Escreve `duotone.json`.
- `duotone.js` faz o movimento. As camadas usam as classes `c1` e `c2`. Não use `ap`, que é a dos celulares e anda com a rolagem. `duotone.css` tem as cores e o lugar do ícone no campo.

**Pra pôr ou mudar um ícone**

1. Mude o ícone no app e rode `python duotone.py`.
2. Na página, escreva `{{nome}}` em `viva.html`, com o nome do arquivo SVG. Pra mexer com o mouse em cima, ponha o botão no seletor do fim de `duotone.js`.
3. Numa tela de celular, ponha o texto do lembrete em `POR_TEXTO`, em `telas.py`.
4. Rode `python telas.py`, `python monta.py` e `node t.js`.
