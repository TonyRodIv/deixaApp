// Entende dia, hora e repetição numa frase em português. Devolve as partes achadas e a data calculada
const DS=['domingo','segunda','terça','quarta','quinta','sexta','sábado'],MS=['janeiro','fevereiro','março','abril','maio','junho','julho','agosto','setembro','outubro','novembro','dezembro'];
function lerFrase(txt,agora=new Date){
const lim=[...txt].map(c=>{const b=c.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'');return b.length===c.length?b:c}).join('');let s=lim;const M=[];
// pega o primeiro trecho que casa; o que vem no grupo p (às, na, em) não é pintado
const pega=(re,tipo)=>{const m=re.exec(s);if(!m)return null;const p=(m.groups?.p||'').length,i=m.index+p,n=m[0].length-p;M.push([i,n,tipo]);s=s.slice(0,m.index)+'\u0001'.repeat(m[0].length)+s.slice(m.index+m[0].length);return m};
const NU={um:1,uma:1,dois:2,duas:2,tres:3,quatro:4,cinco:5,seis:6,sete:7,oito:8,nove:9,dez:10,onze:11,doze:12,quinze:15,vinte:20,trinta:30},nq='(\\d{1,3}|'+Object.keys(NU).sort((a,b)=>b.length-a.length).join('|')+')',num=v=>NU[v]??+v;
const SD='(domingo|segunda|terca|quarta|quinta|sexta|sabado)(?:[- ]feira)?',id=v=>['dom','seg','ter','qua','qui','sex','sab'].indexOf(v.slice(0,3)),ME='(janeiro|fevereiro|marco|abril|maio|junho|julho|agosto|setembro|outubro|novembro|dezembro|jan|fev|mar|abr|mai|jun|jul|ago|set|out|nov|dez)',im=v=>['jan','fev','mar','abr','mai','jun','jul','ago','set','out','nov','dez'].indexOf(v.slice(0,3)),I='(?<![\\w])',F='(?![\\w])',R=x=>new RegExp(I+x+F);
const hoje=new Date(agora.getFullYear(),agora.getMonth(),agora.getDate()),mais=n=>new Date(hoje.getFullYear(),hoje.getMonth(),hoje.getDate()+n),valida=(a,b,c)=>{const d=new Date(a,b,c);return d.getMonth()===b&&d.getDate()===c?d:null},prox=(d,sem)=>{let n=(d-hoje.getDay()+7)%7;return{n,d:mais(n)}};
let dia=null,h=null,mi=0,rep='',per='',exato=null,m,semanaDia=-1,aprox=false;
// repetição
if(m=pega(R('(?:de )?segunda a sexta|(?:em |nos )?dias? (?:de semana|uteis)|todo dia util'),'r'))rep='de segunda a sexta';
else if(m=pega(R('tod[oa]s? (?:os |as )?'+SD.replace('domingo','domingos?').replace('|sabado','|sabados?').replace(/(segunda|terca|quarta|quinta|sexta)/g,'$1s?')),'r')){semanaDia=id(m[1]);rep=([0,6].includes(semanaDia)?'todo ':'toda ')+DS[semanaDia]}
else if(m=pega(R('(?:todos os dias|todo (?:santo )?dia|diariamente|toda (manha|tarde|noite))(?! \\d)'),'r')){rep='todo dia';if(m[1])per=m[1]}
else if(m=pega(R('(?:todo mes|mensalmente|todo dia '+nq+')'),'r')){rep=m[1]?'todo dia '+num(m[1]):'todo mês'}
else if(pega(R('(?:toda semana|semanalmente)'),'r'))rep='toda semana';else if(pega(R('(?:todo ano|anualmente)'),'r'))rep='todo ano';
else if(m=pega(R('(?:a |de )?cada '+nq+' (hora|dia|semana)s?'),'r')){const n=num(m[1]);rep=`a cada ${n} ${m[2]}${n>1?'s':''}`}
// daqui a pouco
if(m=pega(R('(?<p>em |daqui (?:a |ha )?|dentro de |daqui)?meia hora'),'h'))exato=new Date(+agora+18e5);
else if(m=pega(new RegExp(I+'(?<p>em |daqui (?:a |ha )?|dentro de )'+nq+'\\s?(minutos?|mins?|horas?|hrs?|h)(?: e (meia|\\d{1,2}))?'+F),'h'))exato=new Date(+agora+(m[3][0]==='m'?num(m[2])*6e4:num(m[2])*36e5+(m[4]?(m[4]==='meia'?30:+m[4])*6e4:0)));
// dias relativos e datas
if(m=pega(new RegExp(I+'(?<p>em |daqui (?:a |ha )?|dentro de )'+nq+' (dia|semana|mes|mese)s?'+F),'')){const n=num(m[2]);dia=m[3][0]==='d'?mais(n):m[3][0]==='s'?mais(7*n):new Date(hoje.getFullYear(),hoje.getMonth()+n,Math.min(hoje.getDate(),new Date(hoje.getFullYear(),hoje.getMonth()+n+1,0).getDate()))}
else if(pega(R('depois de amanha'),''))dia=mais(2);else if(pega(R('(?:amanha|amnha|amanh)'),''))dia=mais(1);else if(pega(R('(?:hoje|hj)'),''))dia=mais(0);
else if(m=pega(R('(?<p>n[oa] |pr[oa] |ate )?(?:dia )?(\\d{1,2}|primeiro)[o°]? de '+ME+'(?: de (\\d{4}))?'),'')){const d=m[2]==='primeiro'?1:+m[2],k=im(m[3]);let a=m[4]?+m[4]:hoje.getFullYear();dia=valida(a,k,d);if(dia&&dia<hoje&&!m[4])dia=valida(a+1,k,d)}
else if(m=pega(R('(?<p>dia |em )?(\\d{1,2})/(\\d{1,2})(?:/(\\d{4}|\\d{2}))?'),'')){let a=m[4]?+m[4]+(m[4].length===2?2000:0):hoje.getFullYear();dia=valida(a,+m[3]-1,+m[2]);if(dia&&dia<hoje&&!m[4])dia=valida(a+1,+m[3]-1,+m[2])}
else if(m=pega(R('(?<p>n[oa] |pr[oa] |ate )?dia (\\d{1,2}|primeiro)(?: do (?:mes que vem|proximo mes))?(?!\\s?h|:)'),'')){const d=m[2]==='primeiro'?1:+m[2];for(let k=/mes/.test(m[0])?1:0;k<4&&!dia;k++){const q=valida(hoje.getFullYear(),(hoje.getMonth()+k)%12,d);const r=q&&new Date(hoje.getFullYear(),hoje.getMonth()+k,d);if(r&&r>=hoje)dia=r}}
else if(semanaDia<0&&(m=pega(R('(?<p>n[oa] |nest[ae] |ness[ae] |est[ae] |ess[ae] |pr[oa] |ate )?(?:proxim[oa] )?'+SD+'(?: (?:que vem|da (?:semana que vem|proxima semana|outra semana)|da semana))?'),''))){const w=id(m[2]),t=prox(w);const seg=(8-hoje.getDay())%7||7;semanaDia=-2;if(/da (semana que|proxima|outra)/.test(m[0]))dia=mais(seg+(w+6)%7);else{dia=t.d;if(/proxim|que vem/.test(m[0])&&t.n===0)dia=mais(7);if(t.n===0&&!/proxim|que vem/.test(m[0]))semanaDia=-3}}
else if(pega(R('(?<p>n[oa] )?(?:semana que vem|proxima semana|outra semana)'),'')){dia=mais((8-hoje.getDay())%7||7);aprox='semana'}
else if(pega(R('(?<p>n[oa] )?(?:proximo )?(?:fim de semana|fds|final de semana)(?: que vem)?'),''))dia=prox(6).d;
else if(pega(R('(?<p>n[oa] )?(?:fim|final) do mes'),''))dia=new Date(hoje.getFullYear(),hoje.getMonth()+1,0);
else if(pega(R('(?<p>n[oa] )?(?:mes que vem|proximo mes)'),''))dia=new Date(hoje.getFullYear(),hoje.getMonth()+1,1);
else if(pega(R('(?<p>n[oa] )?(?:ano que vem|proximo ano)'),''))dia=new Date(hoje.getFullYear()+1,0,1);
else if(pega(R('(?<p>n[oa] )?natal'),'')){dia=valida(hoje.getFullYear(),11,25);if(dia<hoje)dia=valida(hoje.getFullYear()+1,11,25)}
// horas
const PH='(?<p>(?:la )?(?:pel[ao]s|as|a|umas|ate as|das|depois das) )?',PD='(?: (?:da|de|a) (manha|tarde|noite|madrugada))?',HW='(uma|duas|tres|quatro|cinco|seis|sete|oito|nove|dez|onze|doze)';
if(!exato){
if(m=pega(R(PH.replace('<p>','<p>')+'meio[- ]dia( e meia)?'),'h')){h=12;mi=m[2]?30:0}else if(m=pega(R(PH+'meia[- ]noite( e meia)?'),'h')){h=0;mi=m[2]?30:0;per='zero'}
else if(m=pega(R(PH+'([01]?\\d|2[0-4])(?::([0-5]\\d)(?:\\s?h(?:rs|oras)?)?|\\s?(?:h|hrs|hs)\\s?([0-5]\\d)?(?:\\s?min)?|\\s?horas?)(?: e (meia|quinze|\\d{2}))?'+PD),'h')){h=+m[2];mi=+(m[3]||m[4]||0)||(m[5]?{meia:30,quinze:15}[m[5]]??+m[5]:0);if(m[6])per=m[6]}
else if(m=pega(R(PH+'(\\d{1,2})\\s?(am|pm)'),'h')){h=+m[2]%12+(m[3]==='pm'?12:0);per='zero'}
else if(m=pega(R(PH+'(1[0-2]|\\d|'+HW.slice(1,-1)+')(?: e (meia|quinze))? (?:da|de) (manha|tarde|noite|madrugada)'),'h')){h=num(m[2]);mi=m[3]?{meia:30,quinze:15}[m[3]]:0;per=m[4]}
else if(m=pega(R('(?<p>(?:la )?(?:pelas|as|ate as) )(2[0-3]|1?\\d|'+HW.slice(1,-1)+')(?: e (meia|quinze|\\d{2}))?'+(/[àÀ]s /.test(txt)?'':'(?=\\s*(?:$|[,.;!?\u0001]|(?:d[aeo]|n[ao]|pr[ao]|para|com|em) ))')),'h')){h=num(m[2]);mi=m[3]?{meia:30,quinze:15}[m[3]]??+m[3]:0;if(h>=1&&h<=6)per=per||'tarde'}
else if(m=pega(R('(\\d|1[0-2]) e meia'),'h')){h=+m[1];mi=30;if(h<=6)per=per||'tarde'}
if(m=pega(R('(?<p>de |a |pela |na |no )?(fim da tarde|final da tarde|depois do almoco|hora do almoco|almoco|manhazinha|manha cedo|bem cedo|cedinho|cedo|manha|tarde|noite|madrugada)'),'h')){const k=m[2];if(h===null){M[M.length-1][2]='h';const H={'fim da tarde':17,'final da tarde':17,'depois do almoco':14,'hora do almoco':12,almoco:12,tarde:15,noite:20,madrugada:5}[k];if(k==='almoco'&&!/(?:no|na hora do) almoco/.test(m[0]))M.pop();else{h=H??(/cedo|cedinho|zinha/.test(k)?8:9);per='zero';aprox=aprox||'hora'}}else per=per==='zero'?per:/tarde|almoco/.test(k)?'tarde':/noite/.test(k)?'noite':'manha'}
if(h===null&&per&&per!=='zero'){h={manha:9,tarde:15,noite:20}[per];per='zero'}
if(h===24)h=0;if(h!==null&&h<12&&(per==='tarde'||per==='noite'&&h>=5))h+=12;if(h===12&&per==='noite')h=0}
// junta tudo
let q=null,passou=false;if(exato)q=exato;else{if(!dia&&h!==null&&!rep){dia=mais(0);if(+dia+h*36e5+mi*6e4<=+agora)dia=mais(1)}else if(semanaDia===-3&&h!==null&&+dia+h*36e5+mi*6e4<=+agora)dia=mais(7);else if(dia&&+dia===+hoje&&h!==null&&!rep&&+dia+h*36e5+mi*6e4<=+agora)passou=true;if(dia)q=new Date(dia.getFullYear(),dia.getMonth(),dia.getDate(),h||0,mi)}
const nd=q&&Math.round((new Date(q.getFullYear(),q.getMonth(),q.getDate())-hoje)/864e5),nome=q&&(nd===0?'hoje':nd===1?'amanhã':nd>1&&nd<7&&aprox!=='semana'?DS[q.getDay()]:`${DS[q.getDay()]}, ${q.getDate()===1?'1º':q.getDate()} de ${MS[q.getMonth()]}${q.getFullYear()!==hoje.getFullYear()&&nd>300?' de '+q.getFullYear():''}`);
if(exato){h=q.getHours();mi=q.getMinutes()}const hora=h===null?'':h===12&&!mi?'meio-dia':h===0&&!mi?'meia-noite':h+'h'+(mi?String(mi).padStart(2,'0'):'');
return{M:M.sort((a,b)=>a[0]-b[0]),dia:rep?'':nome||'',rep,hora,art:hora==='meio-dia'?'ao':hora==='meia-noite'||h===1?'à':'às',passou,vazio:!M.length}}
