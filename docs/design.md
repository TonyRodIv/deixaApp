# Regras de design do app

Texto tirado da página Documentação do Figma em 22/12/2026. Se o Figma mudar, vale o Figma.

## Regras de ouro

- Cor, raio e opacidade vêm de variável. Valor solto no arquivo é erro.
- Todo componente funciona em Claro e Noturno. O tema troca pelo modo da variável, não por uma cópia pintada à mão.
- Todo canto arredondado usa a suavização do iOS: 60% (Corner smoothing no Figma).
- Lucide só em botão, input e na nuvem da nota. Preenchido só em Concluir, Editar e Excluir. O resto é duotone, até dentro da pílula sobre noir.
- Botões vizinhos com a mesma função formam um grupo conectado.
- Uma ação principal por painel, em accent/primary. Criar mora só no + da barra: lembrete na agenda, nota nas notas.

## Mapa das telas

| Tela | Pra que serve | Como é montada |
| --- | --- | --- |
| Primeiro uso | Configurar na primeira vez | 7 passos. Tudo que pede permissão pode ficar pra depois |
| Início | Ver o dia e o próximo lembrete | Topo noir com resumo + painel com a agenda |
| Início/Notas | Ver as fixadas e as recentes | Topo noir com 2 fixadas + painel com grade |
| Agenda | Ver a semana e marcar lembretes | Tela cheia: semana, busca e lista. Concluído risca e mostra Desfazer |
| Calendário | Ver o mês e pular de dia | Topo noir com o mês e um ponto por lembrete que falta, até 3, na cor do ícone + painel com a lista do dia |
| Notas | Achar uma nota | Tela cheia: filtros, busca e grade de 188 |
| Nota aberta | Ler e escrever | Com ou sem capa. Sincronia no topo, formatação e Me lembrar no rodapé |
| Busca | Achar nota ou lembrete | Campo ativo, resultados por tipo e teclado. Sem resultado, oferece criar |
| Lembrete aberto | Consultar e agir | Só leitura e ações. Atrasado troca o dia por aviso e Adiar por Remarcar |
| Editar lembrete | Mudar os campos | Campos fechados que expandem um por vez |
| Nova nota | Começar em branco ou por modelo | 10 modelos que abrem uma nota com seções prontas. Lista de compras e Mala de viagem já vêm com itens |
| Perfil | Ajustes e conta | Topo noir com a pessoa + painel de ajustes. Sobre abre no texto da versão |
| Ajustes do Perfil | Editar, resumo, categorias, Drive | Painel alto por item. Sair é um painel curto que pede confirmação |
| Widgets | Ver e criar sem abrir o app | 7 famílias, e cada uma troca de formato quando a pessoa redimensiona. Veja Widgets, abaixo |

### Widgets

Linhas × colunas: 1×2, 1×4, 2×2, 2×4 e 4×4. Raio 28. Container de dentro flutua a 10 da borda, com raio 18. O tamanho escolhe o formato: três casas já ganham o de quatro. Claro e escuro seguem a Aparência do app. Em Sistema, o widget troca sozinho quando o celular escurece.

| Família | 1×2 | 1×4 | 2×2 | 2×4 | 4×4 |
| --- | --- | --- | --- | --- | --- |
| Cabeçalho | O próximo horário | Dia, total e próximo | Dia, total e próximo | A frase do topo do app | Frase, data e criar |
| Agenda | Próximo lembrete | Próximo, com concluir | Próximo, com concluir | Lista de hoje | Dia inteiro |
| Seu dia | Quantos faltam | Quantos faltam e o progresso | Progresso | Progresso | Dia inteiro |
| Calendário | Data de hoje | Semana | Mês só com números | Semana e o próximo | Mês e o próximo |
| Notas | A nota do topo | A nota do topo | Uma nota | Duas notas | Até quatro notas |
| Nota com foto | Não tem | Não tem | Foto | Foto | Foto |
| Criar | Lembrete e nota | Lembrete e nota | Um em cima do outro | Não tem | Não tem |

## Criar lembrete

| Etapa | O que acontece |
| --- | --- |
| 1 · Rápido | Digita uma frase. Dia e hora reconhecidos ficam marcados no texto. A seta vai direto pra confirmação. |
| 2 · Expandido | É o mesmo painel, que cresce junto com o dedo. A frase fica no lugar, os atalhos somem e os campos fechados aparecem. Um puxão curto ou um toque na alça já basta. Puxar pra baixo recolhe. Tocar em um abre só ele, e escolher o dia já fecha. |
| 3 · Confirmar | A frase completa aparece em pílulas sobre noir. Tocar numa pílula troca só aquela parte. |

## Prioridade do cabeçalho do Início

Proposta. Quando mais de um caso vale ao mesmo tempo, mostra só o primeiro da lista:

1. Reunião começando em até 15 min
2. Chegada em um local com lembrete
3. Prazo ou ação pendente hoje
4. Resumo do dia

## Cores por tema

| Token | Claro | Noturno | Uso |
| --- | --- | --- | --- |
| bg/canvas | #F3F3F1 | #0C0C0C | Fundo geral |
| bg/atras | #000000 | #000000 | Atrás dos painéis altos |
| surface/card | #FFFFFF | #141414 | Painel e cartão |
| surface/container | #E6E6E3 | #1B1B1B | Botão, input, item de grupo |
| surface/container-high | #D8D8D4 | #292929 | Um nível acima do container |
| text/primary | #111111 | #F5F5F5 | Título e corpo de nota |
| text/secondary | #636360 | #9A9A9A | Apoio, data, legenda |
| accent/primary | #111111 | #F5F5F5 | Ação principal, item ativo |
| accent/on-primary | #FFFFFF | #0C0C0C | Texto sobre o accent |
| feedback/danger-container | #FFC2BF | #6B1914 | Fundo de excluir |
| feedback/on-danger | #8C201A | #FFA5A0 | Texto e ícone de excluir |

O topo de Início, Calendário e confirmação é noir (neutral/950) nos dois temas. O painel é que muda.

## Raios, cantos e espaços

| Raio | Valor | Onde |
| --- | --- | --- |
| radius/sm | 8 | Canto interno |
| radius/md | 12 | Botão pequeno |
| radius/lg | 18 | Canto externo |
| radius/xl | 24 | Bloco e mapa |
| radius/2xl | 28 | Botão largo |
| radius/max | 32 | Limite |

- Única exceção ao limite de 32: o topo do painel usa 42 pra acompanhar o aparelho.
- Sempre 60%, a curva contínua do iOS. Vale pra todo canto com raio: tela, painel, card, botão, campo, tecla e imagem.
- No Figma: ícone de canto > Corner smoothing > iOS. Componente novo já nasce com isso.
- No código: style .continuous no SwiftUI. Não se aplica a raio 0 nem a vetor de ícone.
- Escala 4, 8, 12, 16, 24.
- Margem lateral da tela: 24. Vão de grade: 12. Vão de grupo conectado: 2.
- Área de toque: 44 ou mais. A toolbar usa 46, busca 48 e botão largo 56. Os filtros têm 34 de altura visual e precisam de área de toque estendida.

## Tipografia

Os valores estão em `tokens.json`.

- No máximo três estilos por card ou linha.
- Hierarquia vem primeiro do peso e da cor, depois do tamanho.
- Texto de leitura usa text/primary. text/secondary é só apoio.
- Frases em caixa normal. Nada de TUDO MAIÚSCULO, nem nos dias da semana.
- Horas no formato 09:00. Datas como 19 de dezembro, ou 19 dez em espaço curto.
- Títulos quebram em até duas linhas. Em card, a descrição corta na segunda.

## Ícones

São 73 duotone, em `docs/icones/`. No Figma, ficam na página Documentação, seção Ícones.

**Camadas**

| Camada | Claro | Noturno | O que é |
| --- | --- | --- | --- |
| Base | 30% | 36% | Uma silhueta cheia, sem contorno |
| Apoio | 50% | 56% | Traço 1,5 ou forma secundária. Opcional |
| Detalhe | 100% | 100% | O que explica o ícone. Traço 2 ou forma cheia |

**Regras**

- Quadro de 24, área útil de 20. Antes de desenhar, escolha a forma: quadrado 18×18, retrato 13 a 14×19, paisagem 18×13,5 ou círculo 19.
- Uma cor só por ícone, com um tom no claro e outro no noturno.
- Data comemorativa é a exceção: tem duas. A principal manda na forma, a segunda entra só no detalhe. A lista fica em `_segundaCor`, no `gera_base.dart`.
- Nenhuma parte transparente aparece por baixo de outra. A peça termina reta na borda da vizinha, e só a ponta livre é redonda. Risco ou brilho desenhado inteiro dentro da Base pode.
- Vão e recorte têm pelo menos 1 px no tamanho 24. Se couber, 1,5.
- Brilho sempre em cima, à esquerda.
- No SVG, só M, L, H, V, C e Z, em coordenada absoluta.

**Movimento**

- Cada camada tem o seu, em `gestoDe`, no `icone_vivo.dart`. A tampa do lixo abre, a chama do bolo balança, o ponteiro gira.
- Só uma vez: em estado vazio, no lembrete recém-criado e nas opções do primeiro uso. Em lista parada, não.
- Entrada e gesto somam 1,4 s. Tocar numa opção repete só o gesto, em 1 s.
- Camadas transparentes vizinhas andam juntas, pra não aparecer uma por baixo da outra.
- Na economia de bateria ou com "reduzir movimento", o ícone já aparece parado.
- A landing usa os mesmos movimentos. Mudou aqui, rode `landing/fonte/duotone.py`.

**Como criar um novo**

1. Veja se um dos que existem já resolve.
2. Desenhe Base, Detalhe e, se faltar leitura, Apoio.
3. Teste em 24 px, nos dois temas, ao lado dos outros. Se ficou mais pesado que os vizinhos, tire uma parte.
4. No Figma, crie a variável `categoria/nome` e o componente `Duotone/Nome`.
5. Salve o SVG em `docs/icones/`, ponha a cor em `docs/tokens.json` e rode `dart run tool/gera_base.dart` dentro de `app/`.
6. Em `app/lib/base/icones/`, ponha as palavras em `icone_do_texto.dart`, o nome em `nomes.dart` e o gesto em `icone_vivo.dart`.

**Como o app escolhe**

- Olha as palavras do título. O grupo mais específico vem antes na lista e vence.
- Sem nenhuma pista, usa o Geral: um papel com um sino. O Lembrete fica pra aviso e destaque na nota.

## Componentes

### Grupo conectado

- Baseado no Material 3. Vão de 2 entre os itens.
- Cantos das pontas em radius/lg (18). Cantos internos em radius/sm (8).
- O item ativo usa accent/primary e fica com os quatro cantos em radius/lg.
- Vale na horizontal, na vertical e em grade. Só agrupe ações da mesma família.
- Alternador de agenda e notas: dois ícones de 50×46, sempre à direita do título. Lista é agenda, folha é notas. Calendário é só pro mês, na barra.
- Barra de baixo: o botão da esquerda é o Calendário no Início e a casinha no Calendário e no Perfil. Os dois ícones são text/secondary. A foto é sempre o Perfil e não muda quando ele abre. Com ele aberto, tocar nela volta pra tela de antes, no estado em que estava.
- Título da tela expandida, em 40 Bold: na agenda, dia, número e mês numa linha (Sáb, 19 dez). Em notas, só Notas, sem contagem.

### Editor de texto

| Peça | Regra |
| --- | --- |
| Toolbar compacta | Rodapé da nota: negrito, inserir bloco e imagem. O negrito já abre a completa |
| Toolbar completa | 8 ações e um X na frente, que volta pra compacta. O voltar do celular faz o mesmo |
| Menu de seleção | Flutua sobre o texto marcado, em accent/primary |
| Inserir bloco | Grade 3×3 conectada |
| Checklist | Caixa de 26 com borda quando vazia, texto riscado quando feita |
| Callout | Ícone duotone, título em SemiBold |
| Código | Google Sans Code 14 |

### Nota aberta

- O corpo usa text/primary. Cinza é só pra apoio.
- A capa é imagem, sem degradê. Ela aparece em 300 de altura e o painel arredondado sobe por cima. Status bar clara nos dois temas.
- Foto no texto: raio 24, legenda em 14 e vão de 4 entre fotos. No lembrete, a foto fica entre os dados e o local. Na lista ela entra com margem; a capa vai de borda a borda.
- Tudo que fica sobre foto (botão, pílula e pin) é de vidro: neutral/950 a 40% + estilo Vidro/Sobre foto, com desfoque 40.
- A nota salva sozinha, sem botão. No topo, Nota/Sincronia mostra só um ícone e poucas palavras: Sincronizado, Sincronizando ou Só neste aparelho. Sem o nome da categoria.
- No rodapé, Botão/Me lembrar (150×56) liga um lembrete à nota. Os estados estão logo abaixo.

### Ícone e categoria na nota nova

- À esquerda do título fica um quadrado tracejado de 28, com um + dentro. Ele abre Ícone ou capa. Escolheu uma capa, ele some; tirou a capa sem ter ícone nem categoria, ele volta.
- Nota em branco nasce sem categoria. Com um filtro ligado, nasce nele. O modelo já traz a dele.
- A etiqueta "Categoria" fica embaixo do título, cinza. Sem escolha, some sozinha depois de 20 segundos: apaga e o texto sobe, em 700 ms. Espera se a pessoa estiver digitando ou com um painel aberto. Depois, só pelos três pontinhos.
- Escolhida, ela fica: ícone, nome e fundo na família da cor do ícone, tom 50 no claro e 900 a 60% no noturno. Se a nota não tem ícone, o da categoria entra ao lado do título.
- O painel termina com Sem categoria e Nova categoria. O nome é sempre "categoria", nunca pasta nem filtro.

### Tema da nota

- Cada nota tem uma cor e um fundo. O padrão é sem cor e liso.
- Ícone em nota colorida é claro ou escuro, em text/primary, sem cor: o da nota, o do card, o do lembrete ligado e o da categoria. O pino fixado vira botão cheio. Só a nota sem cor usa ícone colorido.
- Cores, nesta ordem: Sem cor, Amarelo, Laranja, Vermelho, Verde, Menta, Azul e Roxo.

| Parte | Claro | Noturno |
| --- | --- | --- |
| Folha | tom 50 | tom 900 a 35% sobre surface/card |
| Caixa: código, botões do topo, barra de formatação | tom 100 | tom 900 a 60% sobre surface/card |
| Bolinha no menu | tom 200 | tom 800 |
| Apoio dentro da caixa | neutral/700 em vermelho, azul e roxo | neutral/400 em amarelo, laranja, verde e menta |

- Todo texto tem contraste de 4,5 ou mais, e o pino tem 3. Dia, hora, link e pino escurecem ou clareiam na folha colorida até chegar lá. Um teste mede todas as cores.
- Fundos: liso, pontos, linhas e quadriculado. text/primary a 7% no claro e 9% no noturno, passo de 28, ponto de 2,5. Começa embaixo do título, rola junto e fica atrás de foto e caixa. Só pinta o que está à vista.
- Com desenho no fundo, a linha do corpo passa a ter 28 e os blocos fecham em múltiplos de 28. Assim o parágrafo fica sempre em cima da linha. Com letra grande, o passo cresce junto.
- O card da nota usa a cor, sem o desenho. No banco e no arquivo exportado é um texto só, como `azul/pontos`.

### Menu suspenso

- Sai do botão ⋯, cresce do canto de cima à direita e volta pro mesmo lugar, na mola de forma. O botão fica em accent/primary enquanto ele está aberto. Tocar fora ou voltar fecha. A tela de trás não escurece.
- Largura 264, raio 24, surface/card, borda border/subtle e 8 de respiro.
- Em cima, três botões com ícone e nome: Tema (64), Ícone ou capa (o resto) e Categoria (76). Embaixo, Excluir nota, com a lixeira preenchida em feedback/on-danger.
- Tema abre dentro do próprio menu, que cresce. A nota muda na hora, sem Salvar.

### Capa e corte

- Segurar na capa abre um painel baixo: Trocar capa, Ajustar e Remover capa. Remover já remove, e o aviso tem Desfazer.
- Cortar é uma peça só, `ajustaFoto`: arrastar, aproximar, girar 90° e formato. Perfil é quadrado com círculo por cima. Capa tem só o formato dela. Nota e lembrete têm deitada, quadrada e em pé.
- Aparece logo depois de escolher foto de perfil ou de capa. Nas outras, pelo Ajustar.
- O corte grava um arquivo novo. O antigo só sai do celular quando nada guardado usa ele.
- No checklist, o item com o cursor mostra um X que apaga ele inteiro. O cursor passa pro vizinho, então dá pra apagar vários sem mexer o dedo.

### Cartão de novidades no Perfil

- Aparece depois de atualizar. O cartão inteiro é o botão e abre as Novidades.
- O X chega 20 segundos depois, no lugar que já era dele. Só conta com o Perfil aberto e o app na frente. Com leitor de tela, ele está lá desde o começo.
- Abrir ou tocar no X tira o cartão de vez.

### Estados da nota

**Sincronia, no topo**

| Quando aparece | O que a pessoa faz |
| --- | --- |
| Tudo já está na nuvem | Nada. É o estado normal |
| Subindo a última mudança | Nada. Some sozinho |
| Sem internet ou falhou ao subir | Pode continuar escrevendo. Sobe quando a conexão voltar |

**Me lembrar, no rodapé**

| Quando aparece | O que o toque faz |
| --- | --- |
| O texto não tem dia nem hora | Abre a escolha de dia e hora |
| A pessoa escreveu um dia ou uma hora | Marca o lembrete na hora. Nunca marca sozinho |
| A nota já tem lembrete | Abre o lembrete pra editar ou tirar |

O texto reconhecido vira a sugestão do botão, com o dia em azul e a hora em laranja.

### Lembretes

- Consultar e editar são telas separadas. O calendário apaga os dias que já passaram.
- Excluir usa as cores de feedback/danger e fica sempre por último. Painel alto fica sobre preto (bg/atras), com a tela anterior 12 atrás, a 90% e na cor ou foto dela.
- Dados e vínculos usam duotone num quadro sem fundo, com borda de 1 em border/subtle. Os campos de edição usam Lucide.
- Cor tem significado: dia é azul, hora é laranja, aviso é amarelo. Vale pro texto reconhecido, pro relógio e pro sino.

### Cards e pílulas

- Card de nota: 188 de largura, raio 24, com capa ou com ícone duotone. Nunca os dois. A pessoa escolhe em Mais opções, Ícone ou capa: escolher um tira o outro. Sem escolha, vale o ícone da categoria.
- Nota fixada mostra o pin de 22 no canto superior direito.
- Pílulas do resumo: 48 de altura, texto 28, sempre sobre noir.

### Nota aberta

- Enter cria a linha seguinte. Tocar no vazio embaixo do texto também, ou usa a última se ela estiver vazia.
- A linha do cursor fica sempre entre os botões de cima e a barra de baixo, com o teclado subindo ou já aberto.

### Calendário

- O calendário do celular é só leitura. Feriados do Brasil são do app, já vêm ligados e têm ícone próprio.
- Data repetida aparece uma vez. Com os feriados do app ligados, os do celular somem.
- O título diz "Agenda de sexta" nos dias perto. Longe disso, só a data: "30 de janeiro de 26".

### Ainda falta definir

- Conflito: a mesma nota editada em dois aparelhos.
- Compartilhar nota e lembrete com outras pessoas.
- Pessoas convidadas: como aceitar e recusar um lembrete.
- Pasta, filtro ou categoria: hoje os três nomes aparecem.

### Casos do cabeçalho

A frase muda conforme o momento. Sempre sobre noir, no Claro e no Noturno. Os quatro últimos são novos.

- Um lembrete só: a pílula fala o nome dele e mostra o ícone. A partir de dois, ela conta quantos são. Lembrete nunca usa a foto na pílula.
- Nota em "Parou em": a pílula mostra o ícone dela, ou a capa numa miniatura redonda.
- O ícone dentro da pílula é duotone na cor do texto dela, nas duas camadas. Com texto de 28, ele tem 32 e fica no meio da altura.
- A pílula com o nome mostra só o primeiro nome.
- Sem foto, a pessoa aparece como o ícone Pessoal num círculo. Nunca um personagem.

- 01 · Dia livre
- 02 · Tudo feito
- 03 · Lembretes urgentes
- 04 · Fim do dia
- 05 · Lembrete com local
- 06 · Chegou no local
- 07 · Reunião chegando
- 08 · Ação pendente
- 09 · Lembrete atrasado · novo
- 10 · Acontecendo agora · novo
- 11 · Retomar nota · novo
- 12 · Sem internet · novo

## Padrões de fundo

Ficam no fundo preto do cabeçalho: Primeiro uso, Início, Calendário, Perfil e widgets. Um padrão por vez. Agenda, Notas e nota aberta em tela cheia ficam sem. São três: estrelas, geométrico e pontos.

## Movimento

Os tempos e as curvas têm nome em `app/lib/base/movimento.dart`. Nenhuma tela inventa os seus.

| Nome | Valor | Pra quê |
| --- | --- | --- |
| apertar | 0,1 s | Toque |
| reconhecer | 0,15 s | Cor de um trecho, fade curto |
| concluir | 0,2 s | Check, risco, chave |
| troca | 0,3 s | Pedaço que abre, fecha ou muda de tamanho |
| passo | 0,36 s | Texto que vira outro, passo pro lado |
| tela | 0,44 s | Tela, dia e frase do cabeçalho |
| chegada | 0,56 s | Busca virando tela |
| Curva entra | .2, 0, 0, 1 | Quem chega ou muda de tamanho |
| Curva sai | easeInCubic | Quem vai embora |
| Curva anda | easeInOutCubicEmphasized | Coisa grande atravessando a tela |
| Curva salta | easeOutBack | Só pro check |

O jeito de cada animação. Mola é rigidez / amortecimento. O protótipo da página Fluxo usa estes mesmos valores nas trocas de tela.

| Momento | O que acontece | Mola ou tempo | Vibração |
| --- | --- | --- | --- |
| Abrir painel | Lembrete, editar e telas do Perfil sobem de baixo. A tela de trás encolhe pra 90% e aparece 12 acima. | 260 / 32 | Sem |
| Fechar painel | Desce junto com o dedo. Fecha se passar de um terço da altura ou se o puxão for rápido. | 260 / 32, na velocidade do dedo | Sem |
| Expandir a agenda | Puxar o painel do Início leva até a tela cheia. O cabeçalho preto some e o título vira Sáb, 19 dez. | 300 / 34 | Sem |
| Alternar agenda e notas | O fundo preto desliza de um ícone pro outro. A semana sai e os filtros entram no mesmo lugar, e a busca desliza até a altura nova. A lista velha sai pra um lado e a nova chega em onda. | 300 / 34 | Sem |
| Criar lembrete rápido | O painel sobe colado no teclado, no mesmo tempo dele. | Tempo do teclado do iOS | Sem |
| Reconhecer dia e hora | O trecho ganha a cor enquanto a pessoa digita: dia azul, hora laranja. | Fade de 0,15 s | Sem |
| Concluir | O check se desenha e a linha é riscada. O aviso com Desfazer fica 4 segundos. | 0,2 s | Sucesso |
| Ícone de concluído | Vai pra preto e branco. Desfazer traz a cor de volta. | 0,3 s | Sem |
| Trocar de dia | A lista velha desliza pra fora junto com a data e a nova entra em onda, do lado pra onde o dia andou. O título e a semana andam junto. | 0,44 s | Sem |
| Frase do cabeçalho | Mudou o assunto, cada linha sobe e some, e a nova vem de baixo, uma depois da outra. Mudou só o número ou o nome, a pílula troca o texto. | 0,44 s | Sem |
| Abrir o app | O nome com o ícone sobre o preto. Quando os dados e a foto estão prontos, a frase chega linha por linha e a folha sobe até o meio, com a barra logo atrás. | 0,9 s | Sem |
| Excluir | A linha some com fade e as de baixo sobem. | 300 / 34 | Aviso |
| Abrir o menu da nota | Cresce a partir do botão e volta pra ele. | 380, ratio 0,8 | Sem |
| Abrir nota | O card cresce até virar a nota. No protótipo ela entra pela direita, porque o Figma não faz essa troca bem. | 260 / 32 | Sem |
| Passos do primeiro uso | Ao tocar em Começar, o painel branco sobe de baixo e o progresso, o voltar e o título aparecem em cima com fade. Do passo 2 em diante, a tela anda pro lado. | 220 / 30 no primeiro, 260 / 32 nos outros | Sem |
| Sincronizar | A nuvem troca de ícone com fade. Nunca fica girando. | Fade de 0,2 s | Sem |
| Apertar um botão | Encolhe pra 97% no toque e volta ao soltar. | 0,1 s | Sem |

Vibra pouco e fraco, só quando algo muda de verdade: concluir, excluir, ligar uma chave, marcar um item, fixar e começar a arrastar. Abrir painel, trocar de aba e tocar em botão não vibram.

Existem dois tipos de folha, e elas não se misturam:

- **Parte da tela:** Início, notas, Perfil e Calendário. Rolar ou puxar pra cima leva a folha até o alto, e o fundo preto vira a cor dela.
- **Por cima da tela:** todo painel que abre e fecha, alto ou baixo, como Novidades, Lembrete e Categorias. Fica do tamanho em que abriu. Rolar só rola a lista. Puxar pra baixo fecha. A única exceção é criar lembrete, que tem a etapa rápida e a completa no mesmo painel.

No Perfil, a folha sobe junto com a rolagem até o alto da tela, e o fundo preto vira a cor dela. Se a pessoa solta no meio, a folha vai pro lado mais perto. Se tudo cabe na tela cheia, a lista não rola.

### Por que cada direção

A direção do movimento diz onde a tela mora. Se veio de baixo, volta pra baixo. Se veio do lado, volta pro lado.

| Movimento | Por que assim | Onde acontece no Fluxo | Como ligar no código |
| --- | --- | --- | --- |
| Sobe de baixo | É uma tarefa rápida por cima do que a pessoa já via. A tela de trás continua ali, então ela sabe que não saiu do lugar. O dedo já está embaixo e puxa pra fechar. | Lembrete aberto, Editar, Criar rápido, Modelos, Adicionar foto e as telas do Perfil. | Folha do sistema, com a tela de trás a 90%. O gesto de puxar controla a posição e entrega a velocidade pra mola. |
| Cresce no lugar | É a mesma tela com mais espaço, não outra tela. O painel sobe e o que já estava nele continua no mesmo ponto. | Início para Agenda, Início de notas para Notas, Criar rápido para Dia aberto. | O mesmo painel muda de altura visível por posição. Nada é recriado. |
| Entra pelo lado | É um nível mais fundo: da lista pra dentro de uma nota. Voltar é puxar da borda esquerda, como em todo app de iPhone. | Card para Nota aberta, Modelos para nota nova. | No app, o card cresce até virar a nota. Se não der, entra pela direita. |
| Anda em passos | O primeiro toque abre o app: o painel sobe e o topo se monta, como uma cortina ao contrário. Depois vira fila com começo e fim, então cada passo anda pro lado e o fundo fica parado. | Os sete passos do Primeiro uso. | Só o conteúdo anda. A barra de progresso cresce no mesmo tempo. |
| Troca no lugar | São dois lados da mesma coisa. A tela fica no lugar, só o miolo muda. | Alternador entre Agenda e Notas, Calendário, Busca e Perfil. | O fundo preto do alternador desliza. Busca e filtros vão pro lugar novo e a lista troca em onda. |
| Quase nada | É a ação que mais se repete no dia. Se demorar, irrita na terceira vez. | Concluir, Desfazer. | 0,2 s, sem mola. A pessoa pode marcar várias seguidas sem esperar. |
| Fade seco | A conta saiu e não tem pra onde voltar. Sem direção de propósito. | Sair da conta para Boas-vindas. | Fade de 0,25 s e a pilha de telas é zerada. |

## Desempenho

| Tema | Regra |
| --- | --- |
| Interromper | Toda animação aceita um toque no meio. Nada trava a tela. |
| O que animar | Só posição, escala e opacidade. Nunca altura, sombra ou desfoque quadro a quadro. |
| Sem quique nos painéis | Se passar do ponto, abre um vão embaixo da tela. |
| Parado é parado | Sem animação em repetição. O padrão de fundo é imagem fixa. |
| Reduzir movimento | Com o ajuste do iPhone ligado, subir, deslizar e encolher viram fade de 0,2 s. |
| Abrir | Mostra na hora o que está salvo no telefone. A sincronização vem depois, sem tela de espera. |
| Salvar | Grava no telefone meio segundo depois da última tecla. Pro Drive vai tudo junto, em lote. |
| Avisos de hora | Ficam agendados no iOS. Tocam com o app fechado e sem internet. |
| Avisos de local | Usam a região do iOS, que acorda o app só na chegada. Nunca GPS ligado direto. |
| Fotos | A lista usa miniatura. A foto inteira só carrega ao abrir a nota. |
| Listas | Só monta o que está na tela, mais uma folga pequena. |
| Clima | Busca no máximo uma vez por hora, com o app aberto. |
| Widgets | Atualizam quando um lembrete muda e na virada do dia. |

## Economia de bateria

Liga sozinho com a economia de bateria do celular e desliga junto, na hora. Sem pop-up.

| O que | Normal | Economia |
| --- | --- | --- |
| Lembretes de hora e local | Tocam na hora | Iguais. Isso nunca muda |
| Salvar no telefone | Meio segundo depois de digitar | Igual |
| Painéis e telas | Mola | Vêm do mesmo lado, com a mesma mola. A tela de trás só escurece, sem encolher. A nota entra pela direita |
| Botão, check, lista e alternador | Animados | Iguais, em 70% do tempo |
| Ícone vivo | Animados | Parados |
| Taxa da tela | Até 120 Hz | 60 Hz. O celular já limita |
| Botões sobre foto | Vidro com desfoque de 40 | Preto a 80%, sem desfoque |
| Padrão de fundo | Aparece | Igual. É imagem parada, não gasta |
| Sincronizar com o Drive | Alguns segundos depois de editar | Ao abrir, ao sair e no Sincronizar agora |
| Enviar fotos | Logo depois da nota | Espera Wi-Fi ou carregador |
| Clima | Uma vez por hora | Mostra o último que buscou |
| Widgets | A cada mudança | Só o próximo lembrete e a virada do dia |
| Vibração | Só quando algo muda | Só ao concluir e excluir |
| O que a pessoa vê | Nuvem com check | Nuvem parada com o texto Só neste aparelho |
| Pra programar | PowerManager.isPowerSaveMode | Ouvir ACTION_POWER_SAVE_MODE_CHANGED |

## Marca

Duas folhas: a laranja é a nota, a azul atrás é o lembrete que espera a hora. Marca provisória, em teste no app. O vão entre as folhas é vazio, então funciona em qualquer fundo. Dentro do app o ícone acompanha o tema. O símbolo nunca vai dentro de uma caixa ao lado do nome.
