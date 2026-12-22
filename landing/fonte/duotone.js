// ícones duotone animados: cada camada tem o seu movimento, igual ao do app (icone_vivo.dart)
const DT=/*DUOTONE*/,PISTAS=/*PISTAS*/.map(([n,r])=>[n,new RegExp(r)]);
const iconeDo=t=>{t=t.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'');return PISTAS.find(p=>p[1].test(t))?.[0]||'geral'};
const curva=(a,b,c,d)=>x=>{if(x<=0)return 0;if(x>=1)return 1;let l=0,h=1,s=x;const f=(p,q,s)=>3*(1-s)*(1-s)*s*p+3*(1-s)*s*s*q+s*s*s;for(let i=0;i<22;i++){f(a,c,s)<x?l=s:h=s;s=(l+h)/2}return f(b,d,s)};
const cIO=curva(.645,.045,.355,1),cVolta=curva(.175,.885,.32,1.275),cIn=curva(.55,.055,.675,.19),cOut=curva(.215,.61,.355,1),PI=Math.PI,sen=Math.sin;
const GESTOS={balanca:(t,f)=>({r:.26*f*sen(t*PI*5)*(1-t)**1.6}),gira:(t,f)=>({r:2*PI*f*cIO(t)}),pulsa:(t,f)=>({e:1+.16*f*sen(PI*t)}),bate:(t,f)=>({e:1+.14*f*sen(2*PI*t)**2*(1-t*.5)}),
pula:(t,f)=>({y:f*(t<.62?-2.6*sen(PI*t/.62):-.7*sen(PI*(t-.62)/.38))}),estica:t=>({e:Math.max(.001,cIO(t)),h:1}),nasce:(t,f)=>({e:1,h:1-.45*f*(1-cVolta(t))}),vira:(t,f)=>({e:Math.max(.001,Math.abs(Math.cos(2*PI*f*cIO(t)))),h:1}),abre:(t,f)=>({r:.36*f*sen(PI*t)}),
empurra:(t,f,p)=>({x:p[0]*f*sen(PI*t),y:p[1]*f*sen(PI*t)}),decola:t=>{const x=t<=0||t>=1?0:t<.5?26*cIn(t*2):-26*(1-cOut(t*2-1));return{x,y:-x}},chega:t=>({x:-24*(1-cVolta(t))})};
// g é o ícone já na tela: um <svg> da página ou o grupo dele dentro de uma tela do app
// calmo: gesto menor e um pouco mais lento, pro que se mexe sem ninguém tocar. Igual ao do app
const CALMOS={balanca:(t,f)=>({r:.2*f*sen(t*PI*3)*sen(PI*Math.sqrt(t))*(1-t*.5)}),gira:(t,f)=>({r:PI*f*(1-Math.cos(PI*t))}),pulsa:(t,f)=>({e:1+.08*f*sen(PI*t)})};
function anima(g,atraso=0,calmo=false){const D=DT[g?.dataset.ic];if(!D||parado()||g._mexe)return;const N=calmo?64:45,dur=calmo?1100:980,fim=[];g._mexe=1;
if(D[3].some(p=>/decola|chega/.test(p[1])))(g.ownerSVGElement||g).style.overflow='hidden';
[...g.children].forEach((e,n)=>{const ps=D[3].filter(p=>!p[0].length||p[0].includes(n));if(!ps.length)return;const b=e.getBBox(),op=+getComputedStyle(e).opacity,traco=e.matches('path')?e:e.firstElementChild,risca=ps.some(p=>p[1]==='risca'),pisca=ps.some(p=>p[1]==='pisca'),L=risca&&traco.getTotalLength()/(traco.getAttribute('d').match(/M/g).length)*1.4,Q=[],T=[];
for(let i=0;i<=N;i++){const g=i/N;let m=new DOMMatrix,r=1,k=1;for(const[c,q,pv,de,ate,f]of ps){const t=cl((g-de)/(ate-de));if(q==='risca'){r=cIO(t);continue}if(q==='pisca'){k=1-.7*Math.abs(sen(2*PI*t));continue}const p=pv||(c.length?[b.x+b.width/2,b.y+b.height/2]:[12,12]),v=(calmo&&CALMOS[q]||GESTOS[q])(t,f,p);if(v.x||v.y)m=m.translate(v.x||0,v.y||0);if(v.r)m=m.translate(...p).rotate(v.r*180/PI).translate(-p[0],-p[1]);if(v.e!==undefined)m=m.translate(...p).scale(v.e,v.h??v.e).translate(-p[0],-p[1])}
const o={transform:`matrix(${[m.a,m.b,m.c,m.d,m.e,m.f].map(v=>+v.toFixed(4))})`};if(risca||pisca)o.opacity=op*k*(risca&&r<=.001?0:1);Q.push(o);T.push({strokeDashoffset:L*(1-r)})}
e.style.transformOrigin='0 0';e.style.transformBox='view-box';fim.push(e.animate(Q,{duration:dur,delay:atraso}).finished);
if(risca){const s=traco.style,a=traco.animate(T,{duration:dur,delay:atraso});setTimeout(()=>{if(a.playState==='running')s.strokeDasharray=`${L} 999`},atraso);fim.push(a.finished);const tira=()=>s.strokeDasharray='';a.finished.then(tira,tira)}});
Promise.allSettled(fim).then(()=>g._mexe=0)}
// o ícone solto da página, na cor do tema
const duo=n=>{const[c,e,k,,s]=DT[n];return`<svg class="dt" data-ic="${n}" viewBox="0 0 24 24" fill="none" style="--c:${c};--n:${e}${s?`;--c2:${s[0]};--n2:${s[1]}`:''}" aria-hidden="true">${k.map(([d,o,w],i)=>`<path class="${o<1?o===.5?'c2':'c1':''}${s?.[2].includes(i)?' s2':''}" d="${d}" ${w?`stroke="currentColor" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"`:'fill="currentColor"'}/>`).join('')}</svg>`};
// nas telas: uma vez, quando a tela chega, de cima pra baixo
function iconesDaTela(B){let i=0;for(const g of B.querySelectorAll('[data-ic]')){let e=g.closest('div'),fundo=0;for(;e&&e!==B;e=e.parentNode)if(/Tela anterior|Fundo/.test(e._o?.n||''))fundo=1;if(!fundo)anima(g,80*i++)}}
// na página: só com o mouse em cima ou no toque. No modal quem chama é troca(), quando a caixa branca chega
addEventListener('pointerover',e=>{const b=e.target.closest?.('.mo button,.campo');if(b&&!b.contains(e.relatedTarget))anima(b.querySelector('.dt'))});
