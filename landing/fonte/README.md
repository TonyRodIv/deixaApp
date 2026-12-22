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
