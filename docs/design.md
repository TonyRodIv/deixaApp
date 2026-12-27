# Regras de design do app

Texto tirado da página Documentação do Figma em 22/12/2026. Se o Figma mudar, vale o Figma.

## Princípios

- Cor, raio e opacidade vêm de variável. Valores fixos não são permitidos.
- Todo componente funciona em Claro e Noturno. O tema muda pelo modo da variável, sem cópias do componente.
- Todo canto arredondado usa a suavização do iOS: 60% (Corner smoothing no Figma).
- Lucide é usado apenas em botão, input e na nuvem da nota. Ícones preenchidos, apenas em Concluir, Editar e Excluir. Os demais ícones são duotone, inclusive nas pílulas sobre noir.
- Botões vizinhos com a mesma função formam um grupo conectado.
- Uma ação principal por painel, em accent/primary. A criação fica apenas no botão + da barra: lembrete na agenda, nota em Notas.

## Mapa das telas

| Tela | Finalidade | Estrutura |
| --- | --- | --- |
| Primeiro uso | Configurar o app no primeiro acesso | 7 passos. Toda permissão pode ser concedida depois |
| Início | Ver o dia e o próximo lembrete | Topo noir com resumo + painel com a agenda |
| Início/Notas | Ver as fixadas e as recentes | Topo noir com 2 fixadas + painel com grade |
| Agenda | Ver a semana e marcar lembretes | Tela cheia: semana, busca e lista. O item concluído fica riscado e exibe Desfazer |
| Calendário | Ver o mês e escolher um dia | Topo noir com o mês e um ponto por lembrete pendente, até 3, na cor do ícone a 60% + painel com a lista do dia |
| Notas | Encontrar uma nota | Tela cheia: filtros, busca e grade de 188 |
| Nota aberta | Ler e escrever | Com ou sem capa. Sincronia no topo, formatação e Me lembrar no rodapé |
| Busca | Encontrar nota ou lembrete | Campo ativo, resultados por tipo e teclado. Sem resultados, oferece a criação |
| Evento do celular | Consultar um compromisso, feriado ou data | Painel alto, somente leitura. No rodapé, quando há link, Entrar agora (reunião), Abrir formulário ou Abrir link e as opções de criar lembrete ou nota |
| Escolher no mapa | Marcar um ponto exato | Painel alto. O mapa ocupa quase todo o painel, com o marcador fixo no centro, o endereço embaixo e o botão no rodapé |
| Lembrete aberto | Consultar e agir | Dados em duas colunas. Somente leitura e ações. Se estiver atrasado, o dia dá lugar a um aviso e Adiar passa a ser Remarcar |
| Editar lembrete | Mudar os campos | Campos fechados que expandem um por vez |
| Nova nota | Começar em branco ou por modelo | 10 modelos que abrem uma nota com seções prontas. Lista de compras e Mala de viagem já vêm com itens |
| Perfil | Ajustes e conta | Topo noir com a pessoa + painel de ajustes. O texto da versão abre Sobre |
| Ajustes do Perfil | Editar, resumo, categorias, Drive | Painel alto por item. Sair é um painel curto que pede confirmação |
| Widgets | Ver e criar sem abrir o app | 6 famílias, e cada uma troca de formato quando a pessoa redimensiona. |

### Widgets

Linhas × colunas: 1×2, 1×4, 2×2, 2×4 e 4×4. Raio 28. O container interno fica a 10 da borda, com raio 18. O tamanho define o formato: a partir de três colunas, vale o formato de quatro. Claro e escuro seguem a Aparência do app. Em Sistema, o widget acompanha o tema do celular.

Notas e Agenda têm configuração opcional. No tamanho 2×2, Notas exibe a foto quando a nota tem uma, e o texto quando não tem. Em 2×4 e 4×4, a foto ocupa o widget apenas quando a nota foi escolhida. Sem escolha, exibem a primeira nota da lista ou o próximo lembrete. A escolha vale para cada widget separadamente. A nota escolhida vem primeiro nos tamanhos com mais de uma. O lembrete escolhido aparece em 1×2, 1×4 e 2×2: depois de concluído, permanece riscado até o fim do dia e dá lugar ao próximo. Lembretes que se repetem avançam para a data seguinte. Se o item for excluído, o widget volta ao padrão. A escolha abre em um painel alto sobre preto, com busca, a opção padrão no início e a atual marcada.

A contagem é a mesma do Início: apenas os lembretes pendentes de hoje.

| Família | 1×2 | 1×4 | 2×2 | 2×4 | 4×4 |
| --- | --- | --- | --- | --- | --- |
| Seu resumo | O próximo horário | Dia, total e próximo | Dia, total e próximo | A frase do cabeçalho do app | Frase, data e criar |
| Agenda | Próximo lembrete | Próximo, com concluir | Próximo, com concluir | Lista de hoje | Dia inteiro |
| Seu dia | Quantos faltam | Quantos faltam e o progresso | Progresso | Progresso | Dia inteiro |
| Calendário | Data de hoje | Semana | Mês, apenas números | Semana e o próximo | Mês e o próximo |
| Notas | A primeira nota | A primeira nota | Uma nota | Duas notas | Até quatro notas |
| Nota com foto | Indisponível | Indisponível | Foto | Foto | Foto |
| Criar | Lembrete e nota | Lembrete e nota | Um acima do outro | Indisponível | Indisponível |

## Criar lembrete

| Etapa | O que acontece |
| --- | --- |
| 1 · Rápido | A pessoa digita uma frase. O dia e a hora reconhecidos são destacados no texto. A seta leva à confirmação. |
| 2 · Expandido | O mesmo painel cresce conforme o gesto. A frase permanece no lugar, os atalhos são ocultados e os campos aparecem recolhidos. Basta um gesto curto ou um toque na alça. Arrastar para baixo recolhe o painel e reabre o teclado. Tocar em um campo abre somente ele, e a escolha do dia o fecha. |
| 3 · Confirmar | A frase completa aparece em pílulas sobre noir. Tocar em uma pílula altera somente aquela parte. |

### Quando avisa

- Todo lembrete avisa na hora marcada. Não é uma opção.
- Avisar antes é um aviso a mais: Não, 10 min, 1 hora, 1 dia ou Personalizado, em minutos, horas ou dias, até 30 dias. O padrão é 10 min. Se esse momento já passou, vale somente o da hora.
- O aviso antes é uma notificação comum. A tela cheia aparece somente na hora.
- Cada lembrete define como avisa: Notificação ou Tela cheia. O interruptor do Perfil define o padrão dos novos. Um lembrete que nunca teve essa escolha segue o Perfil.
- Ao escolher Tela cheia, o app verifica as permissões e solicita as que faltam. Sem elas, a escolha não muda.
- A hora muda de 5 em 5 min pelas setas. Tocar na hora ou nos minutos permite digitar o número exato. Ao completar a hora, o cursor passa para os minutos.

## Prioridade do cabeçalho do Início

Quando mais de um caso se aplica, é exibido apenas o primeiro da lista:

1. Reunião começando em até 15 min ou em andamento
2. Chegada em um local com lembrete, nas últimas 2 horas
3. Próximo lembrete com local, a até 2 horas
4. Mais de 12 horas sem sincronizar
5. Lembrete atrasado
6. Dois ou mais lembretes na próxima hora
7. Outro compromisso em andamento
8. E-mail para enviar em até 2 horas
9. Resumo do dia

Tocar na contagem do cabeçalho expande a agenda já filtrada: Próxima hora, Pra hoje ou Atrasados. As opções aparecem embaixo da busca, e Tudo desfaz o filtro. Recolher a agenda, trocar de dia ou sair da tela também desfaz.

## Barra inferior e topo das listas

- A área da barra não rola nem expande o painel. Somente os botões dela respondem ao toque.
- As demais listas usam o mesmo tratamento, em `RolagemSuave`: o conteúdo some aos poucos nas duas pontas, com blur progressivo por trás. O efeito só aparece na ponta em que ainda há conteúdo. Vale para painéis altos, painéis com lista, escolha de ícone, modelos, busca, primeiro uso e a coluna do Perfil no tablet.
- O cabeçalho faz parte do efeito, da alça ao título. O conteúdo passa por trás dele, e o título não tem fundo próprio. Isso vale para todos os painéis, por `ListaComTopo`, e para os cabeçalhos do Início, do Calendário, do Perfil e da nota aberta.
- Fade e blur têm a mesma medida e a mesma curva em todas as telas: crescem juntos em 72 (`FaixaSuave.subida`), dos quais 40 ficam fora do cabeçalho ou do rodapé. No Início e nas notas, que terminam na busca, os 72 ficam fora, e a cor já está em 98% na borda dela. A curva começa e termina devagar, sem degrau (`Esfumado.curva`, igual à do shader). O blur chega a 20. A cor chega a 98% nas duas pontas.
- O fade nunca aparece sem blur, exceto na economia de bateria e em celulares sem suporte. Nesses casos, a cor chega a 100%, um pouco antes, na mesma curva suave.
- Não usam o efeito: listas horizontais, menus suspensos, campos de texto e telas de foto.
- Atrás da barra inferior há um único blur progressivo: forte na base e zero no topo. Começa 12 acima dos botões. O fundo acompanha na mesma curva, de 98% a 0.
- Na economia de bateria não há blur, e o fundo chega a 100%, um pouco antes.
- Na agenda, nas notas e no calendário, a lista passa por trás do cabeçalho e desaparece antes de chegar ao topo da busca. O esfumado desce 40 além do cabeçalho e só aparece depois que a pessoa rola.

## Lembrete em tela cheia

- É escolhida em cada lembrete. O padrão, o toque e a vibração ficam em Perfil, Avisos, e continuam visíveis com o interruptor desligado. Exige a permissão de tela cheia do Android.
- Usa a tela Tocando, na versão Simples. O som se repete por até 1 minuto, no volume do alarme, inclusive com o celular no silencioso. Durante uma ligação, somente vibra. Sem resposta, o som para e o aviso permanece na lista.
- O sino balança e solta anéis, e o relógio dá uma volta, a cada 2,2 s, até a pessoa responder. Com pouca bateria ou movimento reduzido, a tela fica parada.
- Com o celular em uso em outro app, o Android mostra somente o aviso no topo.
- É marcada como despertador no Android, para não atrasar quando o celular fica parado por muito tempo. O ícone de alarme do sistema aparece enquanto há um lembrete assim marcado.
- Há cinco toques próprios, o alarme do celular e os sons do aparelho. Tocar em um deles reproduz a prévia.

## Mapa do local

- Aparece no lembrete aberto e no campo Local quando a pessoa escolhe um endereço. Só com o nome escrito, não há mapa.
- Com um endereço, há três opções: Ao chegar, Ao sair e Não avisar. O padrão é Ao chegar. O aviso de local vale somente no dia do lembrete.
- Abaixo do campo há duas opções: Local atual e Escolher no mapa. A permissão de localização é solicitada somente ao tocar em uma delas e vale apenas durante o uso.
- Com a permissão, a busca mostra primeiro os lugares próximos.
- Em Escolher no mapa, a pessoa arrasta e aproxima o mapa, e o marcador permanece no centro. O endereço aparece ao soltar. Sem endereço, o ponto é salvo do mesmo jeito.
- No lembrete aberto, mede 136 de altura, com raio 24, e mostra cerca de 600 m de largura. O lugar fica no centro, com o marcador laranja.
- Tem somente quadras, ruas, áreas verdes, água e os nomes que cabem. Usa as cores do tema, inclusive no noturno.
- Tocar abre a rota no app de mapas do celular.
- Os dados são do OpenStreetMap, pelo OpenFreeMap. O crédito no canto é obrigatório.
- O pedido contém apenas a região, com cerca de 2 km de lado. O endereço exato não é enviado ao serviço do mapa. Para virar texto, o ponto é enviado ao serviço de endereços do Android. O mapa fica guardado no celular por 90 dias e abre sem internet.
- Sem internet e sem mapa guardado, o espaço mostra o marcador e o aviso.

## Atualização

- Com o app fechado, uma verificação a cada 12 horas procura versão nova. Quando encontra, envia uma única notificação por versão, que abre Sobre o Deixa. Não há notificação com os avisos desligados.
- Durante a instalação, uma tela cheia mostra a marca, o título, uma barra sem fim e um cartão no fim da tela.
- O cartão tem imagem de 72, título de uma linha e texto de duas. Mostra a novidade da versão somente quando ela é relevante. Nos demais casos, mostra uma dica de uso.
- Ajustes pequenos são resumidos como Melhorias visuais.

## Cores por tema

| Token | Claro | Noturno | Uso |
| --- | --- | --- | --- |
| bg/canvas | #F3F3F1 | #0C0C0C | Fundo geral |
| bg/atras | #000000 | #000000 | Atrás dos painéis altos |
| surface/card | #FFFFFF | #141414 | Painel e cartão |
| surface/noir | #050505 | #050505 | Topo do Início, Calendário e Perfil |
| surface/container | #E6E6E3 | #1B1B1B | Botão, input, item de grupo |
| surface/container-high | #D8D8D4 | #292929 | Um nível acima do container |
| text/primary | #111111 | #F5F5F5 | Título e corpo de nota |
| text/secondary | #636360 | #9A9A9A | Apoio, data, legenda |
| accent/primary | #111111 | #F5F5F5 | Ação principal, item ativo |
| accent/on-primary | #FFFFFF | #0C0C0C | Texto sobre o accent |
| feedback/danger-container | #FFC2BF | #6B1914 | Fundo de excluir |
| feedback/on-danger | #8C201A | #FFA5A0 | Texto e ícone de excluir |

O topo de Início, Calendário, Perfil e das telas no mesmo estilo usa surface/noir, quase preto e igual nos dois temas. No noturno, isso também separa o topo do painel.

## Raios, cantos e espaços

| Raio | Valor | Onde |
| --- | --- | --- |
| radius/sm | 8 | Canto interno |
| radius/md | 12 | Botão pequeno |
| radius/lg | 18 | Canto externo de lista e de todo bloco cinza: dados, texto, vínculo, espaço no Drive |
| radius/xl | 24 | Bloco e mapa |
| radius/2xl | 28 | Botão largo |
| radius/max | 32 | Limite |

- O topo do painel usa 42, para acompanhar a curva da tela do celular. É a única exceção ao limite de 32.
- A suavização é sempre de 60%, a curva contínua do iOS. Aplica-se a todo canto com raio: tela, painel, card, botão, campo, tecla e imagem.
- No Figma: ícone de canto > Corner smoothing > iOS. Todo componente novo deve usar esse ajuste.
- No código: style .continuous no SwiftUI. Não se aplica a raio 0 nem a vetor de ícone.
- Escala 4, 8, 12, 16, 24.
- Margem lateral da tela: 24. Espaço da grade: 12. Espaço do grupo conectado: 2.
- Área de toque: 44 ou mais. A toolbar usa 46, busca 48 e botão largo 56. Os filtros têm 34 de altura visual e precisam de área de toque estendida.

## Tipografia

Os valores estão em `tokens.json`.

- No máximo três estilos por card ou linha.
- A hierarquia é definida primeiro pelo peso e pela cor, depois pelo tamanho.
- Texto de leitura usa text/primary. text/secondary é reservado ao texto de apoio.
- Apenas a inicial maiúscula. Textos inteiros em maiúsculas não são usados, nem nos dias da semana.
- Horas no formato 09:00. Datas como 19 de dezembro, ou 19 dez em espaço curto.
- Títulos quebram em até duas linhas. Em card, a descrição corta na segunda. No cabeçalho, as notas fixadas exibem apenas uma linha.

## Ícones

São 78 duotone, em `docs/icones/`. No app, a escolha do ícone é organizada em 10 categorias, e cada ícone pertence a uma só. No Figma, ficam na página Documentação, seção Ícones.

**Camadas**

| Camada | Claro | Noturno | Descrição |
| --- | --- | --- | --- |
| Base | 30% | 36% | Silhueta preenchida, sem contorno |
| Apoio | 50% | 56% | Traço 1,5 ou forma secundária. Opcional |
| Detalhe | 100% | 100% | Elemento que identifica o ícone. Traço 2 ou forma preenchida |

**Regras**

- Quadro de 24, área útil de 20. Antes de desenhar, escolha a forma: quadrado 18×18, retrato 13 a 14×19, paisagem 18×13,5 ou círculo 19.
- Cada ícone usa uma cor, com um tom no claro e outro no noturno.
- Datas comemorativas são a exceção e usam duas cores: a principal na forma e a segunda apenas no detalhe. A lista fica em `_segundaCor`, no `gera_base.dart`.
- Nenhuma parte transparente aparece por baixo de outra. Cada parte termina reta na borda da vizinha, e somente a ponta livre é arredondada. São permitidos traços e brilhos inteiramente contidos na Base.
- Espaços e recortes têm no mínimo 1 px no tamanho 24, de preferência 1,5.
- O brilho fica sempre no canto superior esquerdo.
- No SVG, use apenas M, L, H, V, C e Z, em coordenadas absolutas.

**Movimento**

- Cada camada tem um movimento próprio, em `gestoDe`, no `icone_vivo.dart`. Por exemplo: a tampa do lixo abre, a chama do bolo oscila e o ponteiro do relógio gira.
- Ao abrir o app, os ícones do cabeçalho se movem uma vez, assim que a abertura termina. Como ninguém os tocou, o gesto é menor que o normal e um pouco mais lento: o sino oscila até cerca de 10 graus e o relógio acelera e freia aos poucos, em 1,1 segundo.
- O movimento ocorre uma única vez em estados vazios, no lembrete recém-criado e nas opções do primeiro uso. Ícones em listas não se movem.
- A entrada e o movimento duram 1,4 s no total. Tocar em uma opção repete apenas o movimento, em 1 s.
- Camadas transparentes vizinhas se movem juntas, para que não haja sobreposição visível.
- Na economia de bateria ou com "reduzir movimento", o ícone aparece estático.
- O site usa os mesmos movimentos. Após uma alteração, execute `site/fonte/duotone.py`.

**Como criar um novo**

1. Verifique se algum ícone existente atende à necessidade.
2. Desenhe Base e Detalhe. Inclua Apoio somente se o ícone não estiver claro.
3. Teste em 24 px, nos dois temas, ao lado dos outros. Se o peso visual for maior que o dos demais, remova uma parte.
4. No Figma, crie a variável `categoria/nome` e o componente `Duotone/Nome`.
5. Salve o SVG em `docs/icones/`, inclua a cor em `docs/tokens.json` e execute `dart run tool/gera_base.dart` dentro de `app/`.
6. Em `app/lib/base/icones/`, inclua as palavras em `icone_do_texto.dart`, o nome em `nomes.dart` e o gesto em `icone_vivo.dart`.

**Escolha automática**

- O app analisa as palavras do título. O grupo mais específico tem prioridade.
- Quando nenhuma palavra é reconhecida, usa o ícone Geral, um papel com um sino. O ícone Lembrete é reservado a avisos e destaques na nota.

## Componentes

### Grupo conectado

- Baseado no Material 3. Espaço de 2 entre os itens.
- Cantos das pontas em radius/lg (18). Cantos internos em radius/sm (8).
- O item ativo usa accent/primary e fica com os quatro cantos em radius/lg.
- Aplica-se na horizontal, na vertical e em grade. Agrupe somente ações da mesma família.
- Alternador de agenda e notas: dois ícones de 50×46, sempre à direita do título. O ícone de lista representa a agenda e o de folha, as notas. O de calendário é usado somente na barra, para o mês.
- Barra de baixo: o botão da esquerda é o Calendário no Início e a casa no Calendário e no Perfil. Os dois ícones são text/secondary, e o botão tem uma borda de 1 em text/primary a 4%. A foto sempre representa o Perfil e não muda quando ele está aberto. Nesse caso, tocar nela retorna à tela anterior, no estado em que estava.
- Título da tela expandida, em 40 Bold: na agenda, dia, número e mês em uma linha (Sáb, 19 dez). Em Notas, apenas o nome da tela, sem contagem.

### Editor de texto

| Peça | Regra |
| --- | --- |
| Toolbar compacta | Rodapé da nota: negrito, inserir bloco e imagem. O negrito abre a toolbar completa, que se expande para o lado a partir dele |
| Toolbar completa | 8 ações, precedidas por um X que retorna à compacta. O botão de negrito se transforma no X, e os demais botões são empurrados para a direita. Ao fechar, o movimento é inverso. O botão voltar do celular tem o mesmo efeito |
| Menu de seleção | Aparece sobre o texto selecionado, em accent/primary |
| Inserir bloco | Grade 3×3 conectada |
| Checklist | Caixa de 26 com borda quando vazia, texto riscado quando concluída |
| Callout | Ícone duotone, título em SemiBold |
| Código | Google Sans Code 14 |

### Nota aberta

- O corpo usa text/primary. O cinza é reservado ao texto de apoio.
- A capa é imagem, sem degradê. Tem 300 de altura, e o painel arredondado se sobrepõe a ela. Status bar clara nos dois temas.
- Foto no texto: raio 24, legenda em 14 e vão de 4 entre fotos. No lembrete, a foto fica entre os dados e o local. Na lista, a foto tem margem; a capa ocupa toda a largura.
- Elementos sobre foto (botão, pílula e pin) usam o efeito de vidro: neutral/950 a 40% + estilo Vidro/Sobre foto, com desfoque 40.
- A nota é salva automaticamente, sem botão. No topo, Nota/Sincronia exibe um ícone e um texto curto: No seu Drive, Falta enviar ou Só neste aparelho. O nome da categoria não aparece ali.
- No rodapé, Botão/Me lembrar (150×56) vincula um lembrete à nota. Os estados estão logo abaixo.

### Ícone e categoria na nota nova

- À esquerda do título fica um quadrado tracejado de 28, com um + no centro, que abre Ícone ou capa. Ele é ocultado quando há capa e volta a aparecer quando a capa é removida e não há ícone nem categoria.
- A nota em branco é criada sem categoria. Se houver um filtro ativo, recebe a categoria do filtro. Cada modelo tem uma categoria definida.
- A etiqueta "Categoria" fica abaixo do título, em cinza e com a largura do próprio texto. Se nada for escolhido, é ocultada após 20 segundos, em 700 ms, e o texto da nota sobe. A contagem é adiada enquanto a pessoa digita ou mantém um painel aberto. Depois disso, a categoria fica disponível em Mais opções.
- Quando escolhida, a etiqueta permanece visível, com ícone, nome e fundo na família da cor do ícone, tom 50 no claro e 900 a 60% no noturno. O texto é da mesma família: 200 no noturno e 700 no claro, onde um tom mais claro não teria contraste. Se a nota não tem ícone, o da categoria aparece ao lado do título.
- No painel, cada categoria mostra o próprio ícone à esquerda do nome.
- O painel termina com Sem categoria e Nova categoria. O termo usado é sempre "categoria", nunca pasta ou filtro.

### Tema da nota

- Cada nota tem uma cor e um fundo. O padrão é sem cor e liso.
- Em nota colorida, os ícones usam a família da cor da nota, no tom 700 no claro e 400 no noturno. A regra vale para o ícone da nota, do card, do lembrete vinculado, da categoria e do pino. A etiqueta da categoria usa a cor de caixa da nota. Somente a nota sem cor mantém a cor própria de cada ícone.
- Cores, nesta ordem: Sem cor, Amarelo, Laranja, Vermelho, Verde, Menta, Azul e Roxo.

| Parte | Claro | Noturno |
| --- | --- | --- |
| Folha | tom 50 | tom 900 a 35% sobre surface/card |
| Caixa: código, botões do topo, barra de formatação | tom 100 | tom 900 a 60% sobre surface/card |
| Amostra de cor no menu | tom 200 | tom 800 |
| Apoio dentro da caixa | neutral/700 em vermelho, azul e roxo | neutral/400 em amarelo, laranja, verde e menta |

- Todo texto tem contraste de 4,5 ou mais, e o pino tem 3. Dia, hora, link e pino são ajustados na folha colorida até atingir esse valor. Um teste automático verifica todas as cores.
- Fundos: liso, pontos, linhas e quadriculado. Em text/primary: pontos a 7% no claro e 9% no noturno, linhas a 4,5% e 5,5%, quadriculado a 3,5% e 4,5%. Intervalo de 32 e ponto de 2,5. O fundo cobre a folha inteira, acompanha a rolagem e fica atrás de título, foto e caixa. Próximo ao topo da tela, desaparece gradualmente atrás dos botões. Apenas a área visível é desenhada.
- A nota tem uma linha só, de 32, com ou sem desenho no fundo. Texto, lista e checklist ocupam uma linha, e título, código e foto fecham em múltiplos dela. Por isso as linhas, a grade e os pontos têm o mesmo intervalo na folha toda, e ativar um fundo não desloca nada. Com fonte ampliada, o intervalo aumenta na mesma proporção.
- O card da nota usa a cor, sem o desenho. No banco de dados e no arquivo exportado, é gravado como um único texto, por exemplo `azul/pontos`.

### Menu suspenso

- Abre a partir do botão ⋯, no canto superior direito, e retorna ao mesmo ponto, com a mola de forma. O botão fica em accent/primary enquanto ele está aberto. Tocar fora do menu ou usar o voltar o fecha. A tela anterior não escurece.
- Largura 264, raio 24, surface/card, borda border/subtle e margem interna de 8.
- No início, três botões com ícone e nome: Tema (64), Ícone ou capa (largura restante) e Categoria (76). No fim, Excluir nota, com a lixeira preenchida em feedback/on-danger.
- Tema abre no próprio menu, que aumenta de tamanho. A nota muda imediatamente, sem precisar salvar.

### Capa e corte

- Manter um card de nota pressionado abre um menu ao lado dele com Fixar ou Desafixar nota e Excluir nota, sem abrir a nota. A exclusão é imediata, e o aviso oferece Desfazer.
- Manter a capa pressionada abre um painel com Trocar e Ajustar lado a lado e, abaixo, Remover capa. A remoção é imediata, e o aviso oferece Desfazer.
- O corte permite arrastar, aproximar, girar 90° e escolher o formato. A foto de perfil é quadrada, com guia circular. A capa tem formato fixo. Fotos de nota e de lembrete podem ser horizontais, quadradas ou verticais.
- O corte abre logo após a escolha da foto de perfil ou de capa. Nas demais fotos, abre em Ajustar.
- O corte gera um novo arquivo. O original é excluído do celular somente quando não está mais em uso.
- No checklist, o item com o cursor exibe um X, que o exclui por inteiro. O cursor passa ao item vizinho, o que permite excluir vários em sequência.

### Cartão de novidades no Perfil

- É exibido após uma atualização. Tocar em qualquer parte do cartão abre as Novidades.
- O X aparece após 20 segundos, em um espaço já reservado. A contagem ocorre somente com o Perfil aberto e o app em primeiro plano. Com leitor de tela, o X está disponível desde o início.
- Abrir as Novidades ou tocar no X remove o cartão definitivamente.

### Estados da nota

**Sincronia, no topo**

| Situação | Ação necessária |
| --- | --- |
| Tudo está na nuvem | Nenhuma. É o estado normal |
| A última alteração está sendo enviada | Nenhuma. O aviso desaparece ao concluir |
| Sem internet ou falha no envio | Nenhuma. A escrita pode continuar, e o envio ocorre quando a conexão voltar |

**Me lembrar, no rodapé**

| Situação | Resultado do toque |
| --- | --- |
| O texto não tem dia nem hora | Abre a escolha de dia e hora |
| A pessoa escreveu um dia ou uma hora | Cria o lembrete imediatamente. O app nunca cria sem o toque |
| A nota já tem lembrete | Abre o lembrete para editar ou excluir |

O texto reconhecido aparece como sugestão no botão, com o dia em azul e a hora em laranja.

### Lembretes

- Consultar e editar são telas separadas. No calendário, os dias passados ficam esmaecidos.
- Excluir usa as cores de feedback/danger e é sempre a última opção. O painel alto fica sobre preto (bg/atras), com a tela anterior 12 acima, reduzida a 90%, com sua cor ou foto.
- No lembrete e no evento abertos, o título começa em Destaque/Pílula, com até três linhas. Nos primeiros 64 de rolagem ele diminui até o estilo do título dos painéis, em uma linha, e o cabeçalho encolhe junto.
- O lembrete aberto mostra os dados em duas colunas, sempre lado a lado, com o valor em cima e o nome embaixo. A ordem segue a importância: Horário e Data, tipo de alerta e aviso antes, anotação, local, Repetição e Categoria.
- O texto de um dado ocupa uma única linha, sem quebra. Quando não cabe, desliza na horizontal, sempre para o mesmo lado, e recomeça sem salto. Com Reduzir movimento ligado, termina em reticências.
- Datas nos dados são abreviadas: "Sáb, 26 dez". Quando o ano é diferente do atual, usam o formato "04/01/2027".
- Quando o local é um aplicativo, como Discord ou Google Meet, ele não é tratado como endereço: usa o ícone do aplicativo instalado ou o duotone de computador, aparece por último e não tem Ver rota. O cabeçalho do Início segue a mesma regra e não exibe botão.
- A anotação é um texto livre do próprio lembrete. Tem seção própria, sem cortes, e os endereços de internet abrem com um toque.
- No campo Nota, é possível criar uma nota simples, com título e texto. Ela fica conectada ao lembrete e aparece em Notas.
- Dados e vínculos usam duotone em um quadro sem fundo, com borda de 1 em border/subtle. Os campos de edição usam Lucide.
- As cores têm significado: azul para dia, laranja para hora e amarelo para aviso. A regra vale para o texto reconhecido, o relógio e o sino. O destaque avança 4 de cada lado da palavra, e o espaço vizinho cresce junto para que ela não encoste na outra.

### Cards e pílulas

- Card de nota: 188 de largura, raio 24, com capa ou ícone duotone, nunca ambos. A escolha é feita em Mais opções > Ícone ou capa, e uma opção substitui a outra. Sem escolha, é usado o ícone da categoria.
- Nota fixada mostra o pin de 22 no canto superior direito.
- Pílulas do resumo: 48 de altura, texto 28, sempre sobre noir. O texto é cortado em 18 letras, com reticências. A linha pode encolher até o texto ficar com 24, nunca menos.

### Nota aberta

- Enter cria a linha seguinte. Tocar no espaço vazio abaixo do texto tem o mesmo efeito, ou posiciona o cursor na última linha, se ela estiver vazia.
- A linha do cursor permanece visível entre os botões do topo e a barra inferior, inclusive durante a abertura do teclado.

### Calendário

- O calendário do celular é acessado somente para leitura. O evento aberto omite o que estiver vazio e segue esta ordem: início e término, cada um com o próprio ícone, local físico com Ver rota, anfitrião, pessoas, descrição, alerta e repetição, calendário e aplicativo da reunião e, por último, o e-mail que recebeu o evento. Em eventos de mais de um dia, o início e o término mostram a data em cima e a hora embaixo. Os feriados do Brasil são fornecidos pelo app, ficam ativos por padrão e têm ícones próprios.
- São lidos apenas o mês atual, os dois seguintes e o anterior. A partir do dia 25, o anterior deixa de ser lido. Os demais meses são carregados quando a pessoa os abre no calendário. A busca considera somente os meses carregados.
- O ícone de cada evento do celular é definido por palavras do título. Sem correspondência, usa-se o ícone de agenda.
- Adicionar foto exibe a câmera e as 6 fotos mais recentes em uma lista horizontal. O acesso às fotos é solicitado ao abrir o painel. Sem acesso, um botão permite concedê-lo, e a galeria do sistema continua disponível.
- Um ponto de 9 no canto da foto da barra avisa que há versão nova para ver ou instalar: preto no claro, branco no noturno. Some ao abrir ou dispensar as Novidades.
- A Aparência começa no claro. Escuro e Sistema são escolha da pessoa, no Perfil.
- O Perfil termina com a seção Sobre (uma linha, Sobre o Deixa, com o número da versão) e um botão largo: Sair ou, com o exemplo ligado, Sair do exemplo. Dentro dela ficam Verificar atualizações e Novidades desta versão.
- Sair abre o painel Sair do Deixa?, com a foto de perfil e os botões Sair e Continuar aqui. Sair remove notas, lembretes, fotos e ajustes do celular e reinicia o primeiro uso. O texto informa a quantidade. Quando tudo já está no Drive, avisa que o conteúdo continua lá. Caso contrário, orienta a sincronizar ou exportar uma cópia antes.
- Dados de exemplo fica escondido em Sobre e aparece após quatro toques no número da versão. Preenche o app com notas e lembretes fictícios mantidos apenas na memória. Avisos e widgets continuam com os dados reais, e o modo continua após fechar o app, até a pessoa tocar em Sair do exemplo, no fim do Perfil. Abrir um aviso ou widget só pausa o modo, porque os dois usam os dados reais, e ele volta na próxima abertura.
- Datas repetidas aparecem uma única vez. O mesmo aniversário em calendários diferentes também, com o nome mais bem escrito e a inicial maiúscula. No mesmo calendário, dois nomes são tratados como duas pessoas. Com os feriados do app ativos, os do celular são ocultados.
- O título diz "Agenda de sexta" nos dias próximos. Nos demais, exibe apenas a data: "30 de janeiro de 26".

### Ainda falta definir

- Compartilhar nota e lembrete com outras pessoas.
- Pessoas convidadas: como aceitar e recusar um lembrete.
- Pasta, filtro ou categoria: hoje os três nomes aparecem.

### Sincronização

- O topo da tela mostra a foto, o nome e o e-mail da conta Google. A foto e o nome aparecem também no Perfil, quando a pessoa não escolheu outros.
- Em seguida vêm o estado do Google Drive, o espaço em uso e os ajustes: Sincronizar sozinho, Só no Wi-Fi e Incluir fotos.
- As ações são Trocar de conta, Desconectar do Drive, Exportar, Apagar do Drive e Apagar do Drive e do celular. Só as duas últimas usam feedback/danger, porque desconectar não apaga nada.
- Sincronizar agora é um botão largo, sempre visível.
- O envio ocorre 8 segundos após a última alteração, ao abrir o app e ao sair dele.
- Quando a mesma nota muda em dois aparelhos, as duas versões são guardadas até a escolha. A nota, o Perfil e a tela Sincronização avisam. O painel Qual versão fica? mostra o que mudou e sugere a mais recente.
- Em lembretes e categorias, vale a alteração mais recente. Os concluídos dos dois aparelhos são somados. Um item excluído em um aparelho e editado no outro é mantido.

### Casos do cabeçalho

A frase varia conforme a situação. O fundo é noir nos dois temas.

- Com um lembrete, a pílula exibe o nome e o ícone dele. Com dois ou mais, exibe a quantidade. A foto do lembrete nunca aparece na pílula.
- Nota em "Parou em": a pílula exibe o ícone da nota ou uma miniatura circular da capa.
- O ícone dentro da pílula é duotone, na cor do texto. Com texto de 28, o ícone tem 32 e é centralizado na altura.
- A pílula com o nome da pessoa exibe apenas o primeiro nome.
- Sem foto, a pessoa é representada pelo ícone Pessoal em um círculo.

- 01 · Dia livre
- 02 · Tudo feito
- 03 · Lembretes urgentes
- 04 · Fim do dia
- 05 · Lembrete com local
- 06 · Chegada ao local
- 07 · Reunião próxima
- 08 · Ação pendente
- 09 · Lembrete atrasado · novo
- 10 · Acontecendo agora · novo
- 11 · Retomar nota · novo
- 12 · Sem sincronizar · novo

O caso 12 aparece somente após 12 horas sem sincronizar, quando o app não consegue fazer isso sozinho. Exibe há quanto tempo foi a última vez e confirma que tudo está salvo no celular. O botão é Tentar de novo ou, quando o acesso ao Drive foi perdido, Entrar de novo. Depois de uma tentativa sem sucesso, o caso só volta a aparecer 12 horas mais tarde.

## Padrões de fundo

São três padrões: estrelas, geométrico e pontos. Aparecem no fundo preto do cabeçalho em Primeiro uso, Início, Calendário, Perfil e widgets, um por vez. Agenda, Notas e nota aberta em tela cheia não usam padrão.

O de estrelas tem 468 de altura e desaparece aos poucos, até 430.

## Avisos do Perfil

- Aparecem acima das opções, um por vez. Quando há mais de um, o próximo fica visível na borda, e a pessoa passa com o dedo. Não há troca automática.
- Com mais de um, os pontos abaixo do cartão indicam a quantidade e a posição. O ponto atual tem 18 × 6 e os demais, 6 × 6, com 6 entre eles e 10 até o cartão. Eles acompanham o dedo.
- A ordem é: nota com duas versões, atualização disponível e novidades da versão.

## Curiosidade do feriado

- O painel do feriado mostra um cartão Você sabia?, com um fato conferido sobre a data.
- O fato muda uma vez por dia e somente depois de visto. Se a pessoa não abrir o painel, encontra o mesmo na próxima vez.

## Telas grandes

No celular, com o menor lado abaixo de 600, a tela fica sempre em pé. O tablet gira.

O layout depende do tamanho da janela, nunca do aparelho. Os limites estão em `lib/base/janela.dart` e seguem as classes de largura do Android.

| Janela | Layout |
| --- | --- |
| Até 719 de largura, ou celular deitado | Uma coluna, igual ao celular |
| Em pé, a partir de 720 × 600 | Uma coluna: contexto em cima, conteúdo embaixo e navegação vertical na esquerda. O item aberto cobre os dois e só a navegação continua à vista |
| Deitado, a partir de 840 × 480 | Contexto na esquerda, conteúdo na direita e navegação vertical |

**Divisão das colunas, só deitado**

- A área preta apresenta o contexto: saudação, semana, mês ou perfil. O painel da direita apresenta o conteúdo.
- Ao abrir um item, a lista passa para a esquerda e o item ocupa a direita. O item aberto fica marcado na lista.
- O Perfil abre na esquerda. A direita mantém o que estava aberto e só muda quando um ajuste é tocado.
- Sem item aberto, a esquerda recebe conteúdo de apoio: notas fixadas e o dia seguinte na Agenda, os próximos dias no Calendário e a agenda de hoje em Notas.
- Com uma nota aberta, as notas fixadas saem do cabeçalho, porque já aparecem na lista.

**Nota aberta**

- As ferramentas de texto ficam na vertical, na lateral esquerda. Um botão abaixo delas troca o lado, e a escolha é salva.
- A nota pode ocupar a janela inteira. Voltar desfaz uma etapa por vez: formatos, tela inteira e nota.
- O texto tem no máximo 680 de largura.

**Folhas e telas de uma única tarefa**

- As folhas não ficam presas à borda inferior: aparecem no centro, com 560 de largura.
- No computador, a alça dá lugar a um botão que abre e fecha o painel de criar.
- Confirmação e lembrete tocando seguem a mesma regra.
- O primeiro uso tem layout próprio: progresso e Voltar no topo, título no rodapé da coluna e escolhas no painel, com até 640 de largura. Em pé, o título fica acima do painel.
- O tablet pequeno em pé usa as telas do celular, com as folhas no centro e as ferramentas da nota na lateral.

**Movimento e desempenho**

- O conteúdo do painel é medido uma única vez, já no tamanho final. Durante a animação, mudam apenas a posição e o recorte.
- A tela que abre na direita usa fade e um deslocamento de 4% da largura.
- A lista da esquerda só existe enquanto está visível.

**Teclado e mouse**

- Esc volta, Ctrl+N cria e Ctrl+F busca.
- Tudo que pode ser tocado muda o cursor, e as listas também rolam arrastando com o mouse.

## Movimento

Os tempos e as curvas têm nome em `app/lib/base/movimento.dart`. Todas as telas usam esses valores.

| Nome | Valor | Uso |
| --- | --- | --- |
| apertar | 0,1 s | Toque |
| reconhecer | 0,15 s | Cor de um trecho, fade curto |
| concluir | 0,2 s | Check, risco, chave |
| troca | 0,3 s | Área que abre, fecha ou muda de tamanho |
| passo | 0,36 s | Troca de texto, avanço lateral |
| tela | 0,44 s | Tela, dia e frase do cabeçalho |
| chegada | 0,56 s | Transição da busca para tela cheia |
| Curva entra | Mola, amortecimento .8 | Elemento que entra ou muda de tamanho |
| Curva fecha | A mesma mola, na volta | Área que fecha |
| Curva sai | easeInCubic | Elemento que some no lugar, só com fade |
| Curva anda | Mola, amortecimento .86 | Elemento grande que cruza a tela |
| Curva salta | easeOutBack | Somente no check |

A tabela descreve cada animação. Os valores de mola indicam rigidez / amortecimento. O protótipo da página Fluxo usa estes mesmos valores nas trocas de tela.

| Momento | O que acontece | Mola ou tempo | Vibração |
| --- | --- | --- | --- |
| Abrir painel | Lembrete, editar e telas do Perfil sobem a partir da base. A tela anterior é reduzida a 90% e aparece 12 acima. O painel passa menos de 1% do ponto e volta. | 300 / 29 | Sem |
| Fechar painel | O painel acompanha o gesto. Fecha ao passar de um terço da altura ou com um gesto rápido. | 260 / 32, na velocidade do gesto | Sem |
| Expandir a agenda | Arrastar o painel do Início leva à tela cheia. Ao soltar, ele segue em mola, na velocidade do gesto. O cabeçalho preto é ocultado, e o título passa a ser Sáb, 19 dez. | 300 / 34 | Sem |
| Alternar agenda e notas | O fundo preto desliza de um ícone ao outro. Os filtros substituem a semana, e a busca se ajusta à nova altura. A lista anterior sai para um lado, e a nova entra item por item. | 300 / 34 | Sem |
| Criar lembrete rápido | O painel sobe junto com o teclado, no mesmo tempo. | Tempo do teclado do iOS | Sem |
| Reconhecer dia e hora | O trecho recebe a cor durante a digitação: dia azul, hora laranja. | Fade de 0,15 s | Sem |
| Concluir | O check é desenhado, e o texto é riscado. O aviso com Desfazer permanece por 4 segundos. | 0,2 s | Sucesso |
| Ícone de concluído | Passa a preto e branco. Desfazer restaura a cor. | 0,3 s | Sem |
| Trocar de dia | A lista anterior sai junto com a data, e a nova entra item por item, conforme o sentido da mudança. O título e a semana acompanham o movimento. | 0,44 s | Sem |
| Frase do cabeçalho | Quando o assunto muda, cada linha sobe e desaparece, e as novas entram de baixo, em sequência. Quando muda apenas o número ou o nome, só o texto da pílula é trocado. | 0,44 s | Sem |
| Abrir o app | O nome e o ícone aparecem sobre fundo preto. Com os dados e a foto carregados, a frase entra linha por linha, e o painel sobe até o meio da tela, seguido pela barra. Ao final, os ícones do cabeçalho se movem uma vez. | 0,9 s | Sem |
| Excluir | A linha desaparece com fade, e as seguintes sobem. | 300 / 34 | Aviso |
| Abrir o menu da nota | Cresce a partir do botão e retorna a ele. | 380, ratio 0,8 | Sem |
| Abrir nota | O card se expande até ocupar a tela. No protótipo ela entra pela direita, porque o Figma não faz essa troca bem. | 300 / 29 | Sem |
| Passos do primeiro uso | Ao tocar em Começar, o painel branco sobe, e o progresso, o voltar e o título aparecem no topo com fade. A partir do passo 2, a tela avança lateralmente. | 220 / 30 no primeiro, 260 / 32 nos outros | Sem |
| Trocar o tema | A tela anterior desaparece sobre a nova em um único fade. Todos os elementos mudam juntos. | Fade de 0,3 s | Sem |
| Sincronizar | O ícone da nuvem é trocado com fade, sem rotação contínua. | Fade de 0,2 s | Sem |
| Apertar um botão | É reduzido a 97% durante o toque e volta ao tamanho original ao soltar. | 0,1 s | Sem |

A vibração é leve e ocorre apenas quando há uma alteração: criar, concluir, excluir, escolher uma opção, ativar uma chave, marcar um item, fixar, iniciar um arraste e terminar uma sincronização pedida. Abrir painel, trocar de aba e tocar em botões não vibram.

Há dois tipos de painel, com comportamentos distintos:

- **Parte da tela:** Início, notas, Perfil e Calendário. Rolar ou arrastar para cima leva o painel ao topo, e o fundo preto assume a cor dele.
- **Por cima da tela:** todo painel que abre e fecha, como Novidades, Lembrete e Categorias. Arrastar para baixo fecha o painel. Na lista, só fecha o gesto que começa com ela no início e desce 40% do painel, ou um movimento rápido de pelo menos 90. O painel alto mantém o tamanho em que abriu. O painel com lista abre com 72% da altura e cresce até o topo quando a lista rola. Criar lembrete reúne a etapa rápida e a completa no mesmo painel.

No Perfil, o painel sobe com a rolagem até o topo da tela, e o fundo preto assume a cor dele. Quando a foto e o nome saem da tela, o título Configurações aparece fixo no alto, no mesmo estilo do título dos painéis. Se o gesto terminar no meio, o painel vai para a posição mais próxima. Se todo o conteúdo couber na tela cheia, a lista não rola.

### Direção do movimento

A direção indica a posição da tela na navegação. A tela sai sempre pelo mesmo lado em que entrou.

| Movimento | Motivo | Onde acontece no Fluxo | Implementação |
| --- | --- | --- | --- |
| Sobe a partir da base | É uma tarefa rápida, sobreposta à tela atual. A tela anterior continua visível, o que preserva o contexto. O gesto de fechar fica ao alcance do dedo. | Lembrete aberto, Editar, Criar rápido, Modelos, Adicionar foto e as telas do Perfil. | Painel sobreposto, com a tela anterior a 90%. O gesto controla a posição e transfere a velocidade à mola. |
| Expande no lugar | É a mesma tela com mais espaço. O painel sobe, e o conteúdo existente permanece no mesmo ponto. | Início para Agenda, Início de notas para Notas, Criar rápido para Dia aberto. | O mesmo painel muda de altura visível por posição. Nada é recriado. |
| Entra pela lateral | É um nível abaixo na navegação: da lista para uma nota. O retorno é feito a partir da borda da tela, como no restante do celular. | Card para Nota aberta, Modelos para nota nova. | No app, o card se expande até ocupar a tela. Quando isso não é possível, a nota entra pela direita. |
| Avança em passos | No primeiro toque, o painel sobe e o topo é exibido. Os passos seguintes formam uma sequência com início e fim, por isso avançam lateralmente, com o fundo fixo. | Os sete passos do Primeiro uso. | Somente o conteúdo se move. A barra de progresso avança no mesmo tempo. |
| Troca no lugar | São duas visões do mesmo espaço. A tela permanece, e somente o conteúdo muda. | Alternador entre Agenda e Notas, Calendário, Busca e Perfil. | O fundo preto do alternador desliza. Busca e filtros se reposicionam, e a lista é trocada item por item. |
| Movimento mínimo | É a ação mais repetida do dia e precisa ser imediata. | Concluir, Desfazer. | 0,2 s, sem mola. É possível concluir vários itens em sequência, sem espera. |
| Fade | A conta foi desconectada e não há tela anterior. A ausência de direção é intencional. | Sair da conta para Boas-vindas. | Fade de 0,25 s e o histórico de telas é limpo. |

## Desempenho

| Tema | Regra |
| --- | --- |
| Interromper | Toda animação pode ser interrompida por um toque. Nenhuma bloqueia a tela. |
| O que animar | Apenas posição, escala e opacidade. Altura, sombra e desfoque não são animados quadro a quadro. O desfoque das pontas só aparece nos últimos 10% do caminho do painel, crescendo com ele. A tela de trás é exibida como imagem. |
| Painéis sem oscilação | Ultrapassar a posição final deixaria um espaço vazio na base da tela. |
| Tela em repouso | Não há animação em repetição, exceto o texto que não cabe na linha. O padrão de fundo é uma imagem fixa. |
| Reduzir movimento | Com o ajuste do celular ligado, os movimentos são substituídos por um fade de 0,2 s. |
| Primeiro toque | Com a tela parada, o Android reduz o processador. No toque, o app pede desempenho ao sistema por 0,7 s (`Embalo.kt`), exceto na economia de bateria. |
| Quadros atrasados | Quando um quadro demora mais de 34 ms, a animação avança só 17 ms, por até três quadros seguidos. Trabalho pesado em segundo plano espera a animação terminar. |
| Abrir | Exibe imediatamente o conteúdo salvo no celular. A sincronização ocorre em seguida, sem tela de espera. |
| Salvar | Grava no celular meio segundo após a última tecla. O envio ao Drive é feito em lote. |
| Avisos de hora | São agendados no sistema. Tocam com o app fechado e sem internet. |
| Avisos de local | Usam a detecção de região do sistema, que aciona o app somente na chegada ou na saída. O GPS não fica ativo continuamente. |
| Fotos | A lista usa miniatura. A foto completa é carregada somente ao abrir a nota. |
| Listas | Apenas os itens visíveis são montados, com uma pequena margem. |
| Clima | É consultado no máximo uma vez por hora, com o app aberto. |
| Widgets | São atualizados quando um lembrete muda e na mudança do dia. |

## Economia de bateria

O modo acompanha automaticamente a economia de bateria do celular, sem exibir avisos.

| Item | Normal | Economia |
| --- | --- | --- |
| Lembretes de hora e local | Tocam no horário | Sem alteração |
| Salvar no celular | Meio segundo após a digitação | Sem alteração |
| Painéis | Mola | Sobem em linha reta, em cerca de 0,25 s, e continuam seguindo o dedo. A tela anterior escurece, sem reduzir |
| Telas e notas | Mola | Fade de 0,2 s |
| Troca de lista, dia e cabeçalho | Animada | Imediata |
| Botão, check, lista e alternador | Animados | Animados, em 50% do tempo |
| Ícones animados | Com movimento | Estáticos |
| Taxa da tela | Até 120 Hz | 60 Hz, limite do próprio celular |
| Botões sobre foto | Vidro com desfoque de 40 | Preto a 80%, sem desfoque |
| Padrão de fundo | Visível | Sem alteração. É uma imagem fixa |
| Sincronizar com o Drive | Alguns segundos depois de editar | Ao abrir, ao sair e em Sincronizar agora |
| Enviar fotos | Logo após a nota | Aguarda Wi-Fi ou carregador |
| Clima | Uma vez por hora | Exibe a última consulta |
| Widgets | A cada alteração | Apenas o próximo lembrete e a mudança do dia |
| Vibração | Quando há uma alteração | Somente ao concluir e excluir |
| Indicação na tela | Nuvem com check | Nuvem com o texto Só neste aparelho |
| Implementação | PowerManager.isPowerSaveMode | Observar ACTION_POWER_SAVE_MODE_CHANGED |

## Marca

O símbolo tem duas folhas: a laranja representa a nota, e a azul, atrás, o lembrete. Marca provisória, em teste no app. O espaço entre as folhas é transparente, o que permite o uso em qualquer fundo. Dentro do app o ícone acompanha o tema. Ao lado do nome, o símbolo nunca é aplicado dentro de uma caixa.
