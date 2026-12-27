const $=i=>document.getElementById(i),$$=(s,e=document)=>[...e.querySelectorAll(s)],cl=v=>Math.min(1,Math.max(0,v)),parado=()=>matchMedia('(prefers-reduced-motion:reduce)').matches,raiz=document.documentElement,nav=$('nav');
/*DUO*/
// tema: a mesma chave e a mesma troca em círculo do site
let noite=raiz.classList.contains('noite');
const poeTema=()=>{raiz.classList.toggle('noite',noite);$('lua').setAttribute('aria-label',noite?'Usar modo claro':'Usar modo noturno');document.querySelector('meta[name=theme-color]').content=getComputedStyle(raiz).getPropertyValue('--l-fundo-abertura').trim()};poeTema();
matchMedia('(prefers-color-scheme:dark)').addEventListener('change',e=>{let t;try{t=localStorage.getItem('deixa-tema')}catch(e){}if(t||e.matches===noite)return;noite=e.matches;raiz.classList.add('troca');poeTema();void raiz.offsetWidth;requestAnimationFrame(()=>raiz.classList.remove('troca'))});
$('lua').onclick=()=>{const faz=()=>{raiz.classList.add('troca');noite=!noite;try{localStorage.setItem('deixa-tema',noite?'noite':'claro')}catch(e){}poeTema();void raiz.offsetWidth},fim=()=>raiz.classList.remove('troca');if(!document.startViewTransition||parado()){faz();requestAnimationFrame(fim);return}
const r=$('lua').getBoundingClientRect(),x=r.left+22,y=r.top+22,R=Math.hypot(Math.max(x,innerWidth-x),Math.max(y,innerHeight-y)),v=document.startViewTransition(faz);v.ready.then(()=>raiz.animate({clipPath:[`circle(0 at ${x}px ${y}px)`,`circle(${R}px at ${x}px ${y}px)`]},{duration:620,easing:'cubic-bezier(.45,.05,.15,1)',pseudoElement:'::view-transition-new(root)'})).catch(()=>{});v.finished.finally(fim)};
// índice acompanha a rolagem
const secs=$$('.sc'),links=$$('#ind a');let atual;const marca=()=>{const fim=innerHeight+scrollY>=raiz.scrollHeight-4,s=fim?secs.at(-1):secs.filter(s=>s.getBoundingClientRect().top<innerHeight*.35).at(-1)||secs[0];if(s===atual)return;atual=s;for(const a of links)if(a.hash==='#'+s.id){a.setAttribute('aria-current','true');const I=$('ind');if(I.scrollWidth>I.clientWidth)I.scrollTo({left:a.offsetLeft-40,behavior:parado()?'auto':'smooth'})}else a.removeAttribute('aria-current')};addEventListener('scroll',marca,{passive:true});addEventListener('resize',marca);marca();
// aviso curto e copiar
let tAvi;const avisa=t=>{$('avi').textContent=t;$('avi').classList.add('v');clearTimeout(tAvi);tAvi=setTimeout(()=>$('avi').classList.remove('v'),1600)},copia=async(t,o)=>{try{await navigator.clipboard.writeText(t);avisa(o)}catch(e){avisa('Não foi possível copiar')}};
// ícones: busca, movimento e teste de frase
const lisa=t=>t.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,''),NOMES=/*NOMES*/,ics=$$('.ic').map(b=>[b,lisa(b.dataset.t)]),mexe=(e,a=0)=>$$('.dt',e).forEach(g=>anima(g,a));
$('acha').oninput=()=>{const q=lisa($('acha').value.trim());let n=0;for(const[b,t]of ics){b.hidden=!t.includes(q);n+=!b.hidden}$('conta').textContent=n===1?'1 ícone':n+' ícones';$('nada').hidden=n>0};
// grade: 6 ou 4 por linha, e no celular 4 ou 2. A escolha fica guardada
const poeG=g=>{$('ics').classList.toggle('maior',g);$('gde').classList.toggle('ab',g);$('gde').setAttribute('aria-label',g?'Diminuir os ícones':'Aumentar os ícones')};let gr=null;try{gr=localStorage.getItem('deixa-grade')}catch(e){}poeG(gr?gr==='1':innerWidth<900);
$('gde').onclick=()=>{const g=!$('ics').classList.contains('maior');poeG(g);try{localStorage.setItem('deixa-grade',g?'1':'0')}catch(e){}};
$('todos').onclick=()=>{let i=0;for(const[b]of ics){const r=b.getBoundingClientRect();if(!b.hidden&&r.bottom>0&&r.top<innerHeight)mexe(b,i++*40)}};
addEventListener('pointerover',e=>{if(e.pointerType!=='mouse')return;const b=e.target.closest?.('.ic,.mods button,.grade figure,.fam>div,.casos figure');if(b&&!b.contains(e.relatedTarget))mexe(b)});
const testa=()=>{const t=$('frase').value.trim()||$('frase').placeholder,n=iconeDo(t);if($('saiu').dataset.n===n)return;$('saiu').dataset.n=n;$('saiu').innerHTML=duo(n)+NOMES[n];mexe($('saiu'))};$('frase').oninput=testa;$$('.sug button').forEach(b=>b.onclick=()=>{$('frase').value=b.textContent;$('saiu').dataset.n='';testa()});testa();
// exemplares: um ouvido só pra tudo que se toca
const dois=n=>String(n).padStart(2,'0'),MES='janeiro fevereiro março abril maio junho julho agosto setembro outubro novembro dezembro'.split(' '),DEZ=2026*12+11,
// c._m é o mês à vista e c._s o dia escolhido. Começa em dezembro de 2026, com hoje no dia 19
poeMes=(c,t)=>{const a=t/12|0,m=t%12,[sm,sd]=c._s||[DEZ,20];c._m=t;c.querySelector('.mes b').textContent=MES[m]+' de '+a;c.querySelector('[data-mes]').disabled=t<=DEZ;const g=c.querySelector('.dias');g.setAttribute('aria-label','Dias de '+MES[m]);g.innerHTML=Array.from({length:new Date(a,m+1,0).getDate()},(_,i)=>{const n=i+1,h=t===DEZ;return`<button data-d="${n}" aria-label="${n} de ${MES[m]}"${h&&n<19?' disabled':''}${h&&n===19?' class="hj"':''} aria-pressed="${sm===t&&sd===n}"${i?'':` style="grid-column:${new Date(a,m,1).getDay()+1}"`}>${n}</button>`}).join('')},
poeDia=(c,n,t)=>{c._s=[t,n];poeMes(c,t);$$('[data-vai]',c).forEach(b=>b.setAttribute('aria-pressed',t===DEZ&&+b.dataset.vai===n));const cp=c.closest('.cp');if(cp){cp.querySelector('span').textContent=t===DEZ&&{19:'Hoje',20:'Amanhã'}[n]||n+' de '+MES[t%12];abre(cp,false)}},
poeHora=(c,h)=>{c.querySelector('output').textContent=h;$$('[data-um] button',c).forEach(b=>b.setAttribute('aria-pressed',b.textContent===h));const cp=c.closest('.cp');if(cp)cp.querySelector('span').textContent=h},
abre=(cp,v)=>{for(const o of cp.parentNode.children){const a=o===cp&&v;o.classList.toggle('ab',a);o.firstElementChild.hasAttribute('aria-expanded')&&o.firstElementChild.setAttribute('aria-expanded',a)}};
addEventListener('click',e=>{const b=e.target.closest('button');if(!b)return;const D=b.dataset,c=b.parentNode;
if(b.matches('.ic,.mods button'))mexe(b);
if(D.cor)copia(D.cor,D.cor+' copiado');
if('copia'in D){const m=c.parentNode.querySelector('.mk');m?copia(m.textContent,'Trecho copiado'):copia(c.querySelector('code').textContent,'Código copiado')}
if(D.diz)avisa(D.diz);
if(D.marca)b.setAttribute('aria-pressed',b.closest('.sel').querySelector('.mk').classList.toggle(D.marca));
if('roda'in D){const L=[...b.children],i=(L.findIndex(x=>!x.hidden)+1)%L.length;L.forEach((x,j)=>x.hidden=j!==i);c.dataset.n=i}
if(D.pad)$('pad-t').style.setProperty('--pad',`url(padroes/${D.pad}.svg)`);
if('barra'in D){const e=b.closest('.edt'),v=e.classList.toggle('ab');e.querySelector(v?'.fecha':'.ed-c button').focus({preventScroll:true})}
if(D.bloco){const e=b.closest('.blo');$$('[data-bloco]',e).forEach(o=>o.setAttribute('aria-pressed',o===b));[...e.querySelector('.blv').children].forEach((x,i)=>x.hidden=i!=D.bloco)}
if('liga'in D)b.setAttribute('aria-pressed',b.getAttribute('aria-pressed')!=='true');
if(/checkbox|switch/.test(b.getAttribute('role')))b.setAttribute('aria-checked',b.getAttribute('aria-checked')!=='true');
if(b.hasAttribute('aria-expanded')&&c.matches('.cp'))abre(c,!c.classList.contains('ab'));
if(D.mes){const x=b.closest('[data-dia]');poeMes(x,(x._m||DEZ)+ +D.mes)}
if(D.d||D.vai){const x=b.closest('[data-dia]');poeDia(x,+(D.d||D.vai),D.vai?DEZ:x._m||DEZ)}
else if(D.passo){const h=b.closest('[data-hora]'),[x,y]=h.querySelector('output').textContent.split(':').map(Number),m=(x*60+y+ +D.passo+1440)%1440;poeHora(h,dois(m/60|0)+':'+dois(m%60))}
else if('um'in c.dataset){const h=b.closest('[data-hora]');if(b.closest('[data-vale]')){const x=b.closest('.cp');x.querySelector('span').textContent=b.textContent;x.querySelector('span').classList.toggle('nd',b.textContent==='Nunca');abre(x,false)}if(h)poeHora(h,b.textContent);else for(const o of c.querySelectorAll('button'))o.setAttribute('aria-pressed',o===b)}
if(b.matches('.ver'))mostra(b);if(D.demo)DEMO[D.demo](b)});
// movimento: os tempos e as curvas de verdade
const CURVAS=/*CURVAS*/,[MOLA,MOLA_MS]=/*MOLA*/,vai=(e,k,d,z,a=0)=>parado()?null:e.animate(k,{duration:d,easing:z,delay:a,fill:'backwards'}),espera=t=>new Promise(r=>setTimeout(r,parado()?0:t));
function mostra(b){const i=b.firstElementChild,x=b.clientWidth-44,v=b._v=!b._v,k=['none',`translateX(${x}px)`];if(!v)k.reverse();i.getAnimations().forEach(a=>a.cancel());i.style.transform=k[1];vai(i,{transform:k},+b.dataset.ms||440,CURVAS[b.dataset.c||'entra'])}
const linhas=L=>L.map(([h,i,t])=>`<div class="ita"><span>${h}</span>${duo(i)}<b>${t}</b></div>`).join(''),pil=(c,i,t)=>`<span class="pl duo ${c}">${duo(i)}${t}</span>`,
DIAS=[['sexta',[['09:00','telefone','Ligar pra Ana'],['14:30','saude','Dentista'],['19:00','treino','Academia']]],['sábado',[['10:00','compras','Mercado'],['16:00','aniversario','Buscar o bolo']]],['domingo',[['11:00','comida','Almoço de família'],['18:00','planta','Regar as plantas'],['20:30','filme','Cinema']]]],
FRASES=[['Seu dia está '+pil('verde','feito','Livre'),'O próximo é '+pil('neutra','agenda','Segunda')],['Falta só '+pil('neutra','planta','Plantas'),'É às '+pil('laranja','hora','21:00')],['Reunião '+pil('neutra','reuniao','com Ana e mais 1'),'Começa em '+pil('laranja','hora','15 min')]],poeFrase=i=>$('d-frase').querySelector('.fr').innerHTML=FRASES[i].map(f=>`<p>${f}</p>`).join('');let nd=0,nf=0,vez=0;poeFrase(0);
const DEMO={'d-painel'(b){const p=$('d-painel'),v=!p.classList.contains('ab'),t=p.querySelector('.tr'),f=p.querySelector('.fo'),de=[t,f].map(e=>getComputedStyle(e).transform);[t,f].forEach(e=>e.getAnimations().forEach(a=>a.cancel()));p.classList.toggle('ab',v);b.textContent=v?'Fechar':'Abrir';[t,f].forEach((e,i)=>vai(e,{transform:[de[i],getComputedStyle(e).transform]},MOLA_MS,MOLA))},
async'd-dia'(){const l=$('d-dia').querySelector('.lst'),T=$('d-dia').querySelector('.dd b'),n=++vez;nd=(nd+1)%3;[...l.children,T].forEach(e=>e.getAnimations().forEach(a=>a.finish()));if(!parado()){[...l.children,T].forEach(e=>e.animate({opacity:[1,0],transform:['none','translateX(-24px)']},{duration:120,easing:CURVAS.sai,fill:'forwards'}));await espera(120);if(n!==vez)return}T.getAnimations().forEach(a=>a.cancel());T.textContent='Agenda de '+DIAS[nd][0];l.innerHTML=linhas(DIAS[nd][1]);[T,...l.children].forEach((e,i)=>vai(e,{opacity:[0,1],transform:['translateX(40px)','none']},440,CURVAS.entra,i*40))},
async'd-frase'(){const f=$('d-frase').querySelector('.fr');nf=(nf+1)%FRASES.length;const i=nf;if(!parado()){[...f.children].forEach((e,j)=>e.animate({opacity:[1,0],transform:['none','translateY(-18px)']},{duration:200,delay:j*40,easing:CURVAS.sai,fill:'forwards'}));await espera(240);if(i!==nf)return}poeFrase(i);[...f.children].forEach((e,j)=>vai(e,{opacity:[0,1],transform:['translateY(22px)','none']},440,CURVAS.entra,j*70))}};
/*ROLAGEM*/
