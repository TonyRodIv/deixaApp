eval(require('fs').readFileSync('entende.js','utf8')+';globalThis.L=lerFrase');const A=new Date(2026,11,22,14,0);// terça
const C=`ligar para toninho proxima semana as 20h|segunda, 28 de dezembro às 20h
Buscar o bolo sábado 16h|sábado às 16h
dentista terça 14:30|hoje às 14h30
dentista terça 9h|terça, 29 de dezembro às 9h
remédio 8h|amanhã às 8h
remédio 20h|hoje às 20h
tomar remédio todo dia às 8 da manhã|todo dia às 8h
ligar amanhã à noite|amanhã às 20h
almoço domingo meio-dia|domingo ao meio-dia
aula dia 5 às 1h|terça, 5 de janeiro à 1h
voo depois de amanhã às 07:00|quinta às 7h
renovar cnh 15 de janeiro 10h|sexta, 15 de janeiro às 10h
reunião 03/02 às 15h30|quarta, 3 de fevereiro às 15h30
tirar o lixo daqui a 20 min|hoje às 14h20
tirar o bolo em meia hora|hoje às 14h30
ligar daqui a 2 horas|hoje às 16h
pagar aluguel todo dia 10|todo dia 10
academia toda segunda 7h|toda segunda às 7h
missa todo domingo às 10|todo domingo às 10h
ligar às 3|hoje às 15h
ligar às oito e meia da noite|hoje às 20h30
acordar 6h da manhã|amanhã às 6h
comprar pão|
comprar 2 pães|
reunião segunda que vem de manhã|segunda às 9h
prova sexta da semana que vem 13h|sexta, 1º de janeiro às 13h
viagem mês que vem|sexta, 1º de janeiro
churrasco fim de semana|sábado
hoje 9h acordar|PASSOU
festa hj 22h|hoje às 22h
ter uma ideia amanhã|amanhã
passear daqui a 3 dias|sexta
consulta em duas semanas às 9h|terça, 5 de janeiro às 9h
beber água a cada 2 horas|a cada 2 horas
ponto de segunda a sexta às 8h|de segunda a sexta às 8h
dormir meia-noite|amanhã à meia-noite
buscar a Lara 5 da tarde|hoje às 17h
ver a segunda temporada amanhã 21h|amanhã às 21h
almoço com a Bia quinta 12h|quinta ao meio-dia
ceia natal 23h|sexta às 23h
lavar o carro cedo|amanhã às 8h
31/02 pagar|
médico as 10h45 quarta-feira|amanhã às 10h45
ligar pra mãe amanhã 8 da noite|amanhã às 20h
2027 planos|
passar na farmácia no fim da tarde|hoje às 17h
marcar as 2 fotos amanhã|amanhã`;let e=0;for(const l of C.split('\n')){const[t,q]=l.split('|'),x=L(t,A),r=x.passou?'PASSOU':[(x.rep||x.dia),x.hora&&x.art+' '+x.hora].filter(Boolean).join(' ');if(r!==q){e++;console.log('✗',t,'→',r,'| esperado',q)}}console.log(e+' erros de',C.split('\n').length);console.log(L('ligar para toninho proxima semana as 20h',A).M.map(m=>'ligar para toninho proxima semana as 20h'.substr(m[0],m[1])))
