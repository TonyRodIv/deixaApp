<!-- O índice da documentação. Vira ../site/docs/index.html com `python monta_doc.py`.
"## Título <- Nome" puxa o texto de docs/design.md. "<- landing: Nome" puxa do README da landing. "@peça" é um exemplar.
Só escreva aqui o que não existe nesses dois arquivos. -->

# Fundamentos

O que é o Deixa, quais telas existem e as regras que valem pra tudo.

## Regras de ouro <- Regras de ouro

## Mapa das telas <- Mapa das telas

## Widgets <- Widgets

## Criar lembrete <- Criar lembrete

## Prioridade do cabeçalho <- Prioridade do cabeçalho do Início

## Cores por tema <- Cores por tema

Toque num código pra copiar.

## Raios, cantos e espaços

@raios

<- Raios, cantos e espaços#sem tabela

### Suavização de cantos

@cantos

## Tipografia

Uma família e onze estilos, mais um só pra código.

@familia

### Escala

@escala
Display/Dia | Sáb | Cabeçalho com data
Título/Tela | Notas | Título de Notas e Perfil
Título/Nota | Férias de janeiro na praia | Nota aberta e frase do resumo
Destaque/Pílula | 7 lembretes | Pílulas do resumo, título do lembrete
Título/Painel | Agenda de hoje | Cabeçalho de painel
Campo/Principal | Ligar pra Ana | Campo de título e valor de dado
Corpo/Nota | Ir de carro na sexta cedo, antes do trânsito. A pousada aceita os gatos. | Texto da nota
Item/Título | Revisar notas da semana | Lista, card e linha
Botão/Rótulo | Salvar alterações | Botão, chip e pílula pequena
Apoio/Texto | Avisa quando você chegar | Legenda e detalhe
Apoio/Mínimo | Hoje · 16:40 | Data em card e dia da semana. Menor que isso, não

### Google Sans Code

@peca codigo-solto

Só no bloco de código da nota. Estilo Código/Bloco, 14.

### Regras <- Tipografia

## Paleta

Tons de 50 a 900. Use pelas variáveis de tema. A paleta direta é só pra criar tokens e ilustrar. O contraste aparece com texto preto e com texto branco: AA serve pra texto comum, AAA é o mais confortável.

@paleta

# Ícones

Quando usar cada família e como desenhar um duotone novo no mesmo padrão. São @n_icones@ duotone, e o app escolhe pelo que a pessoa escreveu.

## Biblioteca

Passe o mouse, toque ou use o Enter pra ver o movimento. A cor da esquerda é a do claro e a da direita, a do noturno.

@biblioteca

## Teste uma frase

@testador

## Como o app escolhe <- Ícones/Como o app escolhe

- Não importa acento nem letra maiúscula.
- O mais específico vence: "Remédio do gato" fica com Remédio.
- Quem troca o ícone à mão fica com ele, mesmo se mudar o título. "Automático" devolve a escolha pro app.

## Quando o ícone se move <- Ícones/Movimento

- Entra por camada: Base, Apoio e Detalhe, com a mola 380 / 0,8. Traço se desenha, forma cheia cresce. Depois cada camada faz o movimento dela.

## Lucide ou duotone?

| Família | Use em | Não use em |
| --- | --- | --- |
| Lucide | Botão, input, pílula e nuvem de sincronia. Sempre o desenho oficial do Lucide, traço 2. À mão, só o duotone | Categoria, informação ou card |
| Preenchido | Concluir, Editar e Excluir no lembrete aberto. 26, forma cheia | Qualquer outro botão |
| Duotone | Categoria, dado do lembrete, card, modelo, vínculo e callout | Dentro de botão, input ou pílula. Sobre foto de capa |

@peca familias

## Grade e formas-chave

@grade

- Quadro 24×24, inspirado na lógica do Keyline Icons. O desenho é nosso, feito à mão.
- A linha tracejada é a área útil de 20×20. Sobra pequena só pra corrigir o peso óptico.
- Escolha uma forma-chave antes de desenhar. Canto da base: 3,4.

## Três camadas <- Ícones/Camadas

@camadas

- A profundidade vem da opacidade, que fica na camada e segue a variável `icone/opacidade`.
- Pontas e junções arredondadas. Pequenas correções ópticas são bem-vindas, contorno preto não.

## Ao desenhar <- Ícones/Regras

## Cores no claro e no noturno

A diferença é leve de propósito: o noturno sobe um tom, só pra manter o contraste. A exceção é Lembrete, com Base a 50% porque amarelo some no branco.

@cores_icones

## Como criar um novo

1. Veja se um dos que existem já resolve.
2. Escolha a forma-chave e desenhe a Base.
3. Acrescente um Detalhe que explique o ícone. Apoio só se faltar leitura.
4. Crie a variável `categoria/nome`, com um tom no claro e o tom vizinho no noturno.
5. Nomeie as camadas Base, Apoio e Detalhe. O componente se chama Duotone/Nome.
6. Teste em 24 px, nos dois temas, ao lado dos outros. Se ficar mais pesado que os vizinhos, tire uma parte.

## Pin e alça do painel

@peca pins

# Componentes

Como as peças se comportam. As de lembrete e de nota têm seção própria, logo abaixo. Boa parte dos exemplos funciona, pode tocar.

## Grupo conectado <- Grupo conectado

@dois tres-botoes avisar

## Casos do cabeçalho <- Casos do cabeçalho

@casos
01 | Dom | 20 | manha | Bom dia, @eu | Seu dia está [verde feito Livre] | Próximo só [neutra agenda Segunda] | calendar Ver a semana
02 | Sáb | 19 | noite | Boa noite, @eu | Hoje foram [verde feito 7 feitos] | O próximo é [azul agenda Amanhã] | calendar Planejar amanhã
03 | Seg | 21 | manha | Bom dia, @eu | Você tem [vermelha aviso 2 urgentes] | Comece às [laranja hora 08:30] | play Focar agora
04 | Sex | 18 | noite | Boa noite, @eu | Falta só [neutra planta Plantas] | Ele é às [laranja hora 21:00] | arrow-right Ver lembrete
05 | Qui | 17 | tarde | Boa tarde, @eu | Próximo no [agua local Escritório] | Saia às [laranja hora 13:40] | navigation Ver rota
06 | Qua | 16 | tarde | Boa tarde, @eu | Chegou no [agua local Mercado] | Pra comprar [neutra checklist 3 itens] | list Abrir lista
07 | Ter | 15 | tarde | Boa tarde, @eu | Reunião com [neutra reuniao Ana + 2] | Começa em [laranja hora 15 min] | video Entrar agora
08 | Sex | 18 | tarde | Boa tarde, @eu | Falta enviar [azul email E-mail] | Prazo até [laranja hora 18:00] | mail Abrir e-mail
09 | Seg | 21 | manha | Bom dia, @eu | Passou [neutra carro Levar o carro] | Era às [vermelha hora 10:00] | refresh-cw Remarcar
10 | Qua | 16 | tarde | Boa tarde, @eu | Agora é [roxa reuniao Reunião] | Termina às [laranja hora 15:00] | file Abrir notas
11 | Dom | 20 | noite | Boa noite, @eu | Parou em [neutra presente Presentes] | Mexeu nela [neutra hora Ontem] | arrow-right Continuar nota
12 | Qui | 17 | manha | Bom dia, @eu | Você está [neutra internet Offline] | Tudo salvo [verde feito No celular] | refresh-cw Tentar de novo

## Peças das telas

As peças que se repetem de tela em tela.

@dois alternador botoes-barra filtros busca barra cabecalho-data pilulas item-agenda cards linha-ajuste

### Em reserva

Ainda não aparecem nas telas.

@dois composer navegacao

## Cards e pílulas <- Cards e pílulas

## Calendário <- Calendário

# Lembretes

Consultar, editar e escolher dia e hora.

## Regras dos lembretes <- Lembretes

## Consultar

O painel aberto: ações, dados, local, vínculos e confirmação.

@dois cabecalho-painel acoes dados mapa vinculos contagem botoes-largos confirmacao

## Campos e dia

Os campos ficam fechados e abrem um por vez. Escolher o dia já fecha.

@dois campos-fechados campos-dia

## Hora e aviso

A hora anda de 15 em 15 minutos e tem quatro atalhos. Tocar no número abre o seletor do sistema.

@dois campos-hora partes hora avisar

# Notas

O que aparece na nota além do texto, e as barras do editor.

## Nota aberta <- Nota aberta

## Modelos e teclado

@dois modelos teclado

## Estados da nota

### Sincronia, no topo <- Estados da nota/Sincronia, no topo

@dois sincronia

### Me lembrar, no rodapé <- Estados da nota/Me lembrar, no rodapé

@dois me-lembrar reconhecido

## Editor de texto <- Editor de texto

@dois cabecalho-nota toolbar tres-botoes menu-selecao inserir-bloco checklist citacao callout codigo

# Padrões de fundo

<- Padrões de fundo

@padroes

# Movimento e bateria

Como o app se move, como ele roda e o que muda quando a bateria está acabando.

## Tempos e curvas

<- Movimento#1

@movimento

## Veja funcionando

@demos

## Como o app se move

<- Movimento#2

## Por que cada direção <- Por que cada direção

## Como o app roda <- Desempenho

## Economia de bateria <- Economia de bateria

# Marca

<- Marca

@marca

# Landing

A página do Deixa na internet: a ordem das partes, as cores e as medidas.

## Como a página é montada

A ordem das partes e o que cada uma faz. Vale pro claro e pro noturno.

| Parte | O que faz |
| --- | --- |
| Barra do topo | Marca, rodar sozinha, tema e Em breve. Só um Em breve aparece por vez |
| Barra no celular | Marca e menu. Ao abrir, a marca sai e os mesmos botões entram na linha. O X fecha |
| Abertura | Presa à rolagem, em três momentos: começo, você escreve e ele toca |
| Cartões | Oito cartões em grade de 12 colunas. Cada um abre um modal |
| Dúvidas | Seis perguntas. Abre uma por vez e a anterior fecha |
| Final | Um campo pra pessoa escrever e ver o que o app entende |
| Rodapé | Frase, quatro links e a marca grande |
| Tema | Abre no claro. O botão troca tudo, telas dos celulares inclusive, e a escolha fica guardada |
| Foto de perfil | No claro, Gabriel com a coruja. No noturno, Antony com o coelho |
| Modais | Fecham no X, no Esc ou clicando fora. As setas do teclado trocam de aba |
| Celulares | São montados em HTML, não são fotos. Cada parte entra e sai sozinha e o tema troca na hora |

## Cores nos dois temas

@cores_landing

## Textos e medidas <- landing: Tipografia, espaço e tamanhos
