<!-- O índice da documentação. Vira ../publico/docs/index.html com `python monta_doc.py`.
"## Título <- Nome" puxa o texto de docs/design.md. "<- site: Nome" puxa do README do site. "@peça" é um exemplar.
Só escreva aqui o que não existe nesses dois arquivos. -->

# Fundamentos

O que é o Deixa, quais telas existem e os princípios que se aplicam a todas elas.

## Princípios <- Princípios

## Mapa das telas <- Mapa das telas

## Widgets <- Widgets

## Cores por tema <- Cores por tema

Toque em um código para copiar.

## Raios, cantos e espaços

@raios

<- Raios, cantos e espaços#sem tabela

### Suavização de cantos

@cantos

## Tipografia

Uma família com onze estilos, além de um exclusivo para código.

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
Apoio/Mínimo | Hoje · 16:40 | Data em card e dia da semana. É o menor tamanho permitido

### Regras <- Tipografia

## Paleta

Tons de 50 a 900. Use as cores pelas variáveis de tema. A paleta direta é reservada à criação de tokens e a ilustrações. O contraste é indicado com texto preto e com texto branco: AA atende a textos comuns, e AAA oferece a melhor leitura.

@paleta

# Ícones

Quando usar cada família e como criar um duotone no mesmo padrão. São @n_icones@ ícones duotone, escolhidos pelo app a partir do texto digitado.

## Biblioteca

Passe o mouse, toque ou pressione Enter para ver o movimento. A cor à esquerda é a do tema claro, e a da direita, a do noturno. O botão da grade aumenta os ícones.

@biblioteca

## Escolha automática do ícone

@testador

<- Ícones/Escolha automática

- Acentos e letras maiúsculas não interferem no resultado.
- O termo mais específico tem prioridade: "Remédio do gato" recebe o ícone Remédio.
- O ícone escolhido manualmente é mantido, mesmo que o título mude. A opção "Automático" restaura a escolha do app.

## Movimento dos ícones <- Ícones/Movimento

- A entrada ocorre por camada, na ordem Base, Apoio e Detalhe, com a mola 380 / 0,8. Traços são desenhados, e formas preenchidas crescem. Em seguida, cada camada executa o próprio movimento.

## Uso de cada família

| Família | Use em | Não use em |
| --- | --- | --- |
| Lucide | Botão, input e nuvem de sincronia. Sempre o desenho oficial do Lucide, traço 2 | Pílula, categoria, informação ou card |
| Preenchido | Concluir, Editar e Excluir no lembrete aberto. Tamanho 26, forma preenchida | Qualquer outro botão |
| Duotone | Categoria, dado do lembrete, pílula, card, modelo, vínculo e callout. Na pílula, usa a cor do texto dela | Dentro de botão ou input. Sobre foto de capa |

@peca familias

## Como criar um ícone

@grade

- A linha tracejada é a área útil. Pequenas ultrapassagens são aceitas para ajuste do peso óptico.
- Os desenhos são próprios, inspirados na lógica do Keyline Icons. Canto da base: 3,4.

### Três camadas <- Ícones/Camadas

@camadas

- A profundidade vem da opacidade, que fica na camada e segue a variável `icone/opacidade`.
- Pontas e junções arredondadas. Pequenas correções ópticas são permitidas; contorno preto, não.
- O noturno usa um tom mais claro, para manter o contraste. No ícone Lembrete, a Base usa 50%, pois o amarelo tem pouco contraste sobre o branco.

### Regras <- Ícones/Regras

### Passo a passo

1. Verifique se algum ícone existente atende à necessidade.
2. Escolha a forma-chave e desenhe a Base.
3. Acrescente um Detalhe que identifique o ícone. Inclua Apoio somente se ele não estiver claro.
4. Crie a variável `categoria/nome`, com um tom no claro e o tom vizinho no noturno.
5. Nomeie as camadas Base, Apoio e Detalhe. O componente se chama Duotone/Nome.
6. Teste em 24 px, nos dois temas, ao lado dos outros. Se o peso visual for maior que o dos demais, remova uma parte.

# Componentes

Comportamento de cada componente. Os de lembrete e de nota têm seção própria. Os exemplos são interativos: cada botão funciona ou informa sua ação no app.

## Grupo conectado <- Grupo conectado

@dois alternador avisar

## Casos do cabeçalho <- Casos do cabeçalho

@casos
01 | Dom | 20 | manha | Bom dia, @eu | Seu dia está [verde feito Livre] | O próximo é [neutra agenda Segunda] | calendar Ver a semana
02 | Sáb | 19 | noite | Boa noite, @eu | Você concluiu [verde feito 7 hoje] | O próximo é [azul agenda Amanhã] | calendar Ver amanhã
03 | Seg | 21 | manha | Bom dia, @eu | Daqui a pouco [vermelha aviso 3 lembretes] | O próximo é às [laranja hora 08:30] | play Ver lembrete
04 | Sex | 18 | noite | Boa noite, @eu | Falta só [neutra planta Plantas] | É às [laranja hora 21:00] | arrow-right Ver lembrete
05 | Qui | 17 | tarde | Boa tarde, @eu | Próximo em [agua local Escritório] | É às [laranja hora 13:40] | navigation Ver rota
06 | Qua | 16 | tarde | Boa tarde, @eu | Chegou em [agua local Mercado] | Pra fazer [neutra compras Comprar pão] | file Abrir nota
07 | Ter | 15 | tarde | Boa tarde, @eu | Reunião [neutra reuniao com Ana e mais 1] | Começa em [laranja hora 15 min] | video Entrar agora
08 | Sex | 18 | tarde | Boa tarde, @eu | Falta [neutra email Enviar e-mail] | Prazo até [laranja hora 18:00] | mail Abrir e-mail
09 | Seg | 21 | manha | Bom dia, @eu | Faltou [neutra carro Levar o carro] | Era às [vermelha hora 10:00] | calendar Remarcar
10 | Qua | 16 | tarde | Boa tarde, @eu | Agora é [neutra reuniao Reunião] | Termina às [laranja hora 15:00] | calendar Ver compromisso
11 | Dom | 20 | noite | Boa noite, @eu | Parou em [neutra presente Presentes] | Mexeu nela [neutra hora Ontem] | arrow-right Continuar nota
12 | Qui | 17 | manha | Bom dia, @eu | Sem sincronizar [laranja hora Há 14 h] | Tudo salvo [verde feito No celular] | refresh-cw Tentar de novo

### Ordem de prioridade <- Prioridade do cabeçalho do Início

## Fundo do cabeçalho

<- Padrões de fundo

@padroes

## Componentes recorrentes

Componentes usados em mais de uma tela.

@dois filtros busca barra cards pilulas linha-ajuste

### Cards e pílulas <- Cards e pílulas

## Barra inferior e topo das listas <- Barra inferior e topo das listas

# Lembretes

Consulta, criação e edição de lembretes.

## Agenda e calendário

@dois cabecalho-data item-agenda

<- Calendário

## Lembrete aberto

@dois acoes dados mapa vinculos contagem

### Regras <- Lembretes

### Curiosidade do feriado <- Curiosidade do feriado

## Lembrete em tela cheia <- Lembrete em tela cheia

## Mapa do local <- Mapa do local

## Criar e editar

<- Criar lembrete

@dois cabecalho-painel campos botoes-largos confirmacao

### Quando avisa <- Quando avisa

# Notas

Nota aberta, barras e blocos do editor.

## Nota aberta <- Nota aberta

@dois cabecalho-nota me-lembrar

### Sincronia, no topo <- Estados da nota/Sincronia, no topo

### Me lembrar, no rodapé <- Estados da nota/Me lembrar, no rodapé

### Ícone e categoria na nota nova <- Ícone e categoria na nota nova

### Tema da nota <- Tema da nota

### Menu Mais opções <- Menu suspenso

### Capa e corte <- Capa e corte

### Aviso de versão nova <- Cartão de novidades no Perfil

### Avisos do Perfil <- Avisos do Perfil

### Atualização <- Atualização

### Sincronização <- Sincronização

## Editor de texto <- Editor de texto

@dois barra-texto menu-selecao blocos callout

## Modelos

@dois modelos

# Telas grandes

Tablet e computador.

## Layouts <- Telas grandes

### Divisão das colunas, só deitado <- Telas grandes/Divisão das colunas, só deitado

### Nota aberta <- Telas grandes/Nota aberta

### Folhas e telas de uma única tarefa <- Telas grandes/Folhas e telas de uma única tarefa

### Movimento e desempenho <- Telas grandes/Movimento e desempenho

### Teclado e mouse <- Telas grandes/Teclado e mouse

# Movimento e bateria

Animações, desempenho e ajustes na economia de bateria.

## Tempos e curvas

<- Movimento#1

@movimento

## Animações

@demos

<- Movimento#2

## Direção do movimento <- Direção do movimento

## Desempenho e bateria <- Desempenho

### Economia de bateria <- Economia de bateria

# Marca

<- Marca

@marca

# Site

Estrutura, cores e medidas da página do Deixa na internet.

## Estrutura da página

Partes da página, em ordem, e a função de cada uma. A estrutura é a mesma nos dois temas.

| Parte | Função |
| --- | --- |
| Barra do topo | Marca, botão de reprodução automática e botão de tema |
| Barra no celular | Marca e menu. Ao abrir, os botões substituem a marca na mesma linha. O X fecha o menu |
| Abertura | Acompanha a rolagem, em três momentos: apresentação, escrita do lembrete e alerta |
| Cartões | Oito cartões em grade de 12 colunas. Cada um abre um modal |
| Dúvidas | Seis perguntas. Apenas uma fica aberta por vez |
| Final | Campo de teste, que mostra o que o app reconhece no texto |
| Rodapé | Frase, quatro links e a marca grande |
| Tema | O site abre no tema do aparelho. O botão altera a página inteira, inclusive as telas dos celulares, e a escolha é salva |
| Foto de perfil | No claro, Gabriel. No noturno, Alice |
| Modais | Fecham com o X, com Esc ou com um clique fora. As setas do teclado alternam as abas |
| Celulares | São construídos em HTML, sem imagens. Cada parte é animada separadamente e acompanha o tema |

## Cores nos dois temas

@cores_site

## Textos e medidas <- site: Tipografia, espaço e tamanhos
