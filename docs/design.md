# Regras de design do app

Texto tirado da página Documentação do Figma em 22/12/2026. Se o Figma mudar, vale o Figma.

## Regras de ouro

- Cor, raio e opacidade vêm de variável. Valor solto no arquivo é erro.
- Todo componente funciona em Claro e Noturno. O tema troca pelo modo da variável, não por uma cópia pintada à mão.
- Todo canto arredondado usa a suavização do iOS: 60% (Corner smoothing no Figma).
- Lucide só em botão, input, pílula e na nuvem da nota. Preenchido só em Concluir, Editar e Excluir. O resto é duotone.
- Botões vizinhos com a mesma função formam um grupo conectado.
- Uma ação principal por painel, em accent/primary. Criar mora só no + da barra: lembrete na agenda, nota nas notas.

## Mapa das telas

| Tela | Pra que serve | Como é montada |
| --- | --- | --- |
| Primeiro uso | Configurar na primeira vez | 7 passos. Tudo que pede permissão pode ficar pra depois |
| Início | Ver o dia e o próximo lembrete | Topo noir com resumo + painel com a agenda |
| Início/Notas | Ver as fixadas e as recentes | Topo noir com 2 fixadas + painel com grade |
| Agenda | Ver a semana e marcar lembretes | Tela cheia: semana, busca e lista. Concluído risca e mostra Desfazer |
| Calendário | Ver o mês e pular de dia | Topo noir com o mês e pontos na cor da categoria + painel com a lista do dia |
| Notas | Achar uma nota | Tela cheia: filtros, busca e grade de 188 |
| Nota aberta | Ler e escrever | Com ou sem capa. Sincronia no topo, formatação e Me lembrar no rodapé |
| Busca | Achar nota ou lembrete | Campo ativo, resultados por tipo e teclado. Sem resultado, oferece criar |
| Lembrete aberto | Consultar e agir | Só leitura e ações. Atrasado troca o dia por aviso e Adiar por Remarcar |
| Editar lembrete | Mudar os campos | Campos fechados que expandem um por vez |
| Nova nota | Começar em branco ou por modelo | 6 modelos que abrem uma nota com seções prontas |
| Perfil | Ajustes e conta | Topo noir com a pessoa + painel de ajustes. Sobre abre no texto da versão |
| Ajustes do Perfil | Editar, resumo, categorias, Drive | Painel alto por item. Sair é um painel curto que pede confirmação |
| Widgets | Ver e criar sem abrir o app | 1×2, 2×2, 2×4 e 4×4. Raio 28. Container de dentro flutua a 10 da borda, com raio 18 |

## Criar lembrete

| Etapa | O que acontece |
| --- | --- |
| 1 · Rápido | Digita uma frase. Dia e hora reconhecidos ficam marcados no texto. A seta vai direto pra confirmação. |
| 2 · Expandido | Puxar pra cima mostra os campos fechados. Tocar em um abre só ele, e escolher o dia já fecha. |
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

## Componentes

### Grupo conectado

- Baseado no Material 3. Vão de 2 entre os itens.
- Cantos das pontas em radius/lg (18). Cantos internos em radius/sm (8).
- O item ativo usa accent/primary e fica com os quatro cantos em radius/lg.
- Vale na horizontal, na vertical e em grade. Só agrupe ações da mesma família.
- Alternador de agenda e notas: dois ícones de 50×46, sempre à direita do título. Lista é agenda, folha é notas. Calendário é só pro mês, na barra.
- Título da tela expandida, em 40 Bold: na agenda, dia, número e mês numa linha (Sáb, 19 dez). Em notas, só Notas, sem contagem.

### Editor de texto

| Peça | Regra |
| --- | --- |
| Toolbar compacta | Rodapé da nota: negrito, lista e imagem |
| Toolbar completa | 8 ações. Aparece quando a pessoa está formatando |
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
- A nota salva sozinha, sem botão. No topo, Nota/Sincronia diz se ela já está na nuvem, está subindo ou só neste aparelho.
- No rodapé, Botão/Me lembrar (150×56) liga um lembrete à nota. Os estados estão logo abaixo.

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

- Card de nota: 188 de largura, raio 24, com capa ou com ícone duotone. Nunca os dois.
- Nota fixada mostra o pin de 22 no canto superior direito.
- Pílulas do resumo: 48 de altura, texto 28, sempre sobre noir.

### Ainda falta definir

- Calendário do telefone: só ler ou também criar eventos.
- Conflito: a mesma nota editada em dois aparelhos.
- Compartilhar nota e lembrete com outras pessoas.
- Pessoas convidadas: como aceitar e recusar um lembrete.
- Pasta, filtro ou categoria: hoje os três nomes aparecem.

### Casos do cabeçalho

A frase muda conforme o momento. Sempre sobre noir, no Claro e no Noturno. Os quatro últimos são novos.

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

O jeito de cada animação. Mola é rigidez / amortecimento. O protótipo da página Fluxo usa estes mesmos valores nas trocas de tela.

| Momento | O que acontece | Mola ou tempo | Vibração |
| --- | --- | --- | --- |
| Abrir painel | Lembrete, editar e telas do Perfil sobem de baixo. A tela de trás encolhe pra 90% e aparece 12 acima. | 260 / 32 | Leve |
| Fechar painel | Desce junto com o dedo. Fecha se passar de um terço da altura ou se o puxão for rápido. | 260 / 32, na velocidade do dedo | Sem |
| Expandir a agenda | Puxar o painel do Início leva até a tela cheia. O cabeçalho preto some e o título vira Sáb, 19 dez. | 300 / 34 | Leve ao encaixar |
| Alternar agenda e notas | O fundo preto desliza de um ícone pro outro. A lista troca com fade. | 300 / 34 | Seleção |
| Criar lembrete rápido | O painel sobe colado no teclado, no mesmo tempo dele. | Tempo do teclado do iOS | Sem |
| Reconhecer dia e hora | O trecho ganha a cor enquanto a pessoa digita: dia azul, hora laranja. | Fade de 0,15 s | Leve |
| Concluir | O check se desenha e a linha é riscada. O aviso com Desfazer fica 4 segundos. | 0,2 s | Sucesso |
| Excluir | A linha some com fade e as de baixo sobem. | 300 / 34 | Aviso |
| Abrir nota | O card cresce até virar a nota. No protótipo ela entra pela direita, porque o Figma não faz essa troca bem. | 260 / 32 | Sem |
| Passos do primeiro uso | Ao tocar em Começar, o painel branco sobe de baixo e o progresso, o voltar e o título aparecem em cima com fade. Do passo 2 em diante, a tela anda pro lado. | 220 / 30 no primeiro, 260 / 32 nos outros | Leve |
| Sincronizar | A nuvem troca de ícone com fade. Nunca fica girando. | Fade de 0,2 s | Sem |
| Apertar um botão | Encolhe pra 97% no toque e volta ao soltar. | 0,1 s | Sem |

### Por que cada direção

A direção do movimento diz onde a tela mora. Se veio de baixo, volta pra baixo. Se veio do lado, volta pro lado.

| Movimento | Por que assim | Onde acontece no Fluxo | Como ligar no código |
| --- | --- | --- | --- |
| Sobe de baixo | É uma tarefa rápida por cima do que a pessoa já via. A tela de trás continua ali, então ela sabe que não saiu do lugar. O dedo já está embaixo e puxa pra fechar. | Lembrete aberto, Editar, Criar rápido, Modelos, Adicionar foto e as telas do Perfil. | Folha do sistema, com a tela de trás a 90%. O gesto de puxar controla a posição e entrega a velocidade pra mola. |
| Cresce no lugar | É a mesma tela com mais espaço, não outra tela. O painel sobe e o que já estava nele continua no mesmo ponto. | Início para Agenda, Início de notas para Notas, Criar rápido para Dia aberto. | O mesmo painel muda de altura visível por posição. Nada é recriado. |
| Entra pelo lado | É um nível mais fundo: da lista pra dentro de uma nota. Voltar é puxar da borda esquerda, como em todo app de iPhone. | Card para Nota aberta, Modelos para nota nova. | No app, o card cresce até virar a nota. Se não der, entra pela direita. |
| Anda em passos | O primeiro toque abre o app: o painel sobe e o topo se monta, como uma cortina ao contrário. Depois vira fila com começo e fim, então cada passo anda pro lado e o fundo fica parado. | Os sete passos do Primeiro uso. | Só o conteúdo anda. A barra de progresso cresce no mesmo tempo. |
| Troca no lugar | São dois lados da mesma coisa. Andar pro lado daria a ideia de níveis diferentes. | Alternador entre Agenda e Notas, Calendário, Busca e Perfil. | O fundo preto do alternador desliza. O conteúdo troca com fade. |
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

Liga sozinho com o Modo Pouca Energia do iPhone e desliga junto com ele. Sem pop-up.

| O que | Normal | Economia |
| --- | --- | --- |
| Lembretes de hora e local | Tocam na hora | Iguais. Isso nunca muda |
| Salvar no telefone | Meio segundo depois de digitar | Igual |
| Painéis e telas | Mola | Fade de 0,2 s, sem encolher a tela de trás |
| Botão, check e alternador | Animados | Trocam direto |
| Taxa da tela | Até 120 Hz | 60 Hz. O iOS já limita |
| Botões sobre foto | Vidro com desfoque de 40 | Preto a 80%, sem desfoque |
| Padrão de fundo | Aparece | Some, fica só o preto |
| Sincronizar com o Drive | Alguns segundos depois de editar | Ao abrir, ao sair e no Sincronizar agora |
| Enviar fotos | Logo depois da nota | Espera Wi-Fi ou carregador |
| Clima | Uma vez por hora | Mostra o último que buscou |
| Widgets | A cada mudança | Só o próximo lembrete e a virada do dia |
| Vibração | Em todos os momentos da tabela | Só ao concluir e excluir |
| O que a pessoa vê | Nuvem com check | Nuvem parada com o texto Sincroniza ao sair |
| Pra programar | ProcessInfo.isLowPowerModeEnabled | Ouvir NSProcessInfoPowerStateDidChange e trocar na hora |

## Marca

Duas folhas: a laranja é a nota, a azul atrás é o lembrete que espera a hora. Marca provisória, em teste no app. O vão entre as folhas é vazio, então funciona em qualquer fundo. Dentro do app o ícone acompanha o tema. O símbolo nunca vai dentro de uma caixa ao lado do nome.
