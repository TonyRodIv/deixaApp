# Deixa

App de notas e lembretes em português. A pessoa escreve como fala ("Ligar pra Ana amanhã 9h") e o app entende o dia e a hora. O projeto já se chamou NoteApp, e o arquivo do Figma ainda usa esse nome.

## Pastas

- `app/`: aplicativo em Flutter, pacote `deixa_app`. Se não existir, ainda falta criar (comando no `README.md`).
- `landing/`: página pronta, em HTML puro. `landing/site/` é o que vai pro ar, `landing/fonte/` gera. `landing/README.md` explica a página e `landing/fonte/README.md` explica como gerar de novo.
- `docs/design.md`: regras de tela, componentes, movimento, desempenho e bateria. **Leia antes de criar qualquer tela.**
- `docs/tokens.json`: cores claro e noturno, paleta, raios e estilos de texto.
- `docs/figma.md`: ID de cada tela e componente no Figma.
- `docs/icones/` e `docs/marca/`: SVGs exportados do Figma, nas cores do claro.
- `docs/frases_teste.txt`: 47 frases com a resposta esperada.

## Como falar com o Tony

- Português do Brasil, coloquial, direto e com humor. Opinião forte é bem-vinda.
- Duvide quando ele estiver errado e diga por quê.
- Não faça nada que ele não pediu. Se tiver uma ideia extra, sugira em uma linha.
- Ele é designer e programador: pode usar termo de dev, sem palestra.

## Decisões fechadas

**App**
- Material 3 foi testado e rejeitado. Use o `MaterialApp` se precisar, mas nada na tela pode ter cara de componente padrão do Material.
- Sem degradê. Cor sempre vem de token, nunca solta no widget.
- Todo canto arredondado usa a curva contínua do iOS, com 60% de suavização.
- Ícones Lucide originais em botão, campo e pílula. Preenchidos só em Concluir, Editar e Excluir. O resto é duotone, de `docs/icones/`.
- Cor tem significado: dia é azul, hora é laranja, aviso é amarelo escuro.
- O app abre em Agenda ou em Notas, conforme a escolha da pessoa.
- Criar lembrete tem três etapas: rápido, expandido e confirmação em frase.
- Nota salva sozinha. Não existe botão de salvar.
- Painel alto mostra a tela anterior menor atrás, sobre fundo preto.
- Lembrete tocando: a versão em uso é a Simples. A Completa continua no Figma.
- Funciona sem conta. Entrar com o Google é opcional e serve pra guardar no Drive.
- O calendário do celular é só leitura. A landing promete isso com todas as letras.

**Texto**
- Simples e do dia a dia. Nada de metáfora nem frase poética.
- "Seu celular", nunca "iPhone".
- Nada em caixa alta. Hora no formato 09:00.

**Landing**
- A abertura atual é a definitiva. Sem celular girado em 3D.
- Só um botão "Baixar" visível por vez.
- No celular, o menu abre dentro da própria barra.
- No claro, a pessoa é o Gabriel, com a coruja. No noturno, é o Antony, com o coelho.

**Figma**
- Claro em cima, noturno embaixo.
- Ligações de protótipo só na página Fluxo.
- Mudou uma tela, atualize a página Documentação junto.

## Ideias pra portar bem no Flutter

São sugestões, não decisões. Confirme o pacote e a versão antes de adotar.

- **Tema:** um `ThemeExtension` gerado de `docs/tokens.json`, com claro e noturno.
- **Cantos:** compare o `RoundedSuperellipseBorder`, do próprio Flutter, com um pacote que aceite `smoothing: 0.6`. Teste no Android de verdade.
- **Molas:** "260 / 32" vira `SpringDescription(mass: 1, stiffness: 260, damping: 32)`.
- **Entender frases:** porte `landing/fonte/entende.js` pra Dart e use `docs/frases_teste.txt` como teste. O contrato das respostas está em `landing/fonte/t.js`.
- **Widgets da tela inicial:** exigem código nativo em cada sistema. Deixe pro final.
- **iOS primeiro no papel:** o design foi pensado em medidas de iPhone (440 × 956) e cita APIs do iOS. No Windows, o teste é no Android.

## O que falta decidir

Não invente resposta pra estes pontos. Pergunte.

1. ID do app nas lojas. `com.antony` é provisório e não muda depois de publicar.
2. Android e iOS juntos, ou um primeiro.
3. Banco local, gerência de estado e estrutura de pastas do Flutter.
4. Permissão do Drive. O design diz que o app só enxerga a própria pasta.
5. Conflito quando a mesma nota é editada em dois aparelhos.
6. Se o app vai calcular a hora de sair. A landing mostra isso no modal "Avisa na hora certa".
7. Hora padrão quando a pessoa escreve só o dia. A ideia é 9h.
8. Pasta, filtro ou categoria: hoje os três nomes aparecem.
9. Compartilhar com outras pessoas e como elas aceitam ou recusam.
10. Destino do botão "Baixar" e se vão existir as páginas Contato e Privacidade.
11. Se o nome Deixa está livre no INPI, nas lojas e em domínio.

## Antes de publicar

- Trocar as fotos de gatinho, que são provisórias.
- Trocar as fotos de perfil. A coruja e o coelho parecem personagens de Pokémon.

## Por onde começar

1. Criar `app/` e fazer rodar no Android.
2. Base: tokens, tema, fonte Google Sans Flex, ícones e canto contínuo.
3. Tela Início, claro `101:3203` e noturno `132:440`, com o alternador entre Agenda e Notas.
4. Criar lembrete, já com o entendimento de frases.

Compare cada tela com o Figma nos dois temas antes de dizer que terminou.
