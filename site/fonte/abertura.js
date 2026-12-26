// a abertura: as telas do primeiro celular em peças, presas à rolagem. Até carregarem, ficam as fotos
let ABT=null;
function montaAbertura(){const t=$('s1').querySelector('.tela');t.querySelector('.abt')?.remove();const c=document.createElement('div');c.className='cel abt';
const nome=e=>e._o?.n||'',filho=(e,x)=>[...e.children].find(k=>x.test(nome(k))),todos=(e,x)=>[...e.querySelectorAll('div')].filter(k=>k._o&&x.test(nome(k)));
const I=faz(raiz('criar')[0],0,0),fundo=filho(I,/^Fundo/),folha=filho(fundo,/^Painel/),barra=filho(fundo,/^Barra/),veu=filho(I,/^Scrim/),cria=filho(I,/^Painel/),tec=filho(I,/^Teclado/),fim=I.lastElementChild;
// o topo continua sendo a foto, que casa com a frase grande do começo
for(const k of[...fundo.children])if(k!==folha&&k!==barra)k.remove();for(const k of[...I.children])if(k._o?.t==='S')k.remove();I.style.background=fundo.style.background='none';I.style.overflow=fundo.style.overflow='hidden';
const lista=[...todos(folha,/^Conteúdo/)[0].children].flatMap(k=>/^Lista/.test(nome(k))?[...k.children]:[k]);
const txt=todos(cria,/^Texto digitado/)[0],[fr,...pil]=txt.children,sp=fr.querySelector('span'),frase=sp.textContent,letras=[...frase].map(l=>{const s=document.createElement('i');s.style.fontStyle='normal';s.textContent=l;return s});sp.replaceChildren(...letras);
const cu=document.createElement('i');cu.className='cu';cu.style.cssText='position:absolute;top:4px;left:0;margin:0';txt.append(cu);
const teclas=letras.map(l=>todos(tec,new RegExp('^Tecla · '+(l.textContent===' '?'espaço':l.textContent.toLowerCase())+'$'))[0]);
const dica=[...cria.children].find(k=>k._o?.s),acoes=[...filho(cria,/^Ações/).children],ir=acoes.at(-1);
const A=faz(raiz('alarme')[0],0,0),tr=(de,x)=>{for(const s of A.querySelectorAll('span,text'))if(s.textContent.includes(de))s.textContent=x};tr('Atualizar','Ligar\npra Ana');tr('15:30','09:00');
const chip=filho(A,/^Chip/),det=filho(A,/^Detalhes/),lug=filho(det,/^Local/),pes=filho(det,/^Pessoa/);chip.style.width=chip._o.w+18+'px';lug.remove();pes.style.left='0px';A.style.overflow='hidden';
const sino=filho(A,/bell-ring/),bts=[...A.children].filter(k=>/^Botão/.test(nome(k))),rot=[...A.children].filter(k=>k._o?.s);sino.classList.add('badala');
const chegam=[[[...A.children].filter(k=>/^(Pulso|Sino|Lucide)/.test(nome(k))),0,1],[[rot[0]],0,1],[[rot[1]],34,1],[[chip],0,.7],[[det],26,1],...bts.map(b=>[[b,...rot.slice(2).filter(r=>r._y>b._y&&r._y<b._y+b._o.h)],60,1])];
c.append(I,A);t.querySelector('.toca').after(c);const mede=()=>c.style.transform=`scale(${t.clientWidth/440})`;mede();new ResizeObserver(mede).observe(t);t.classList.add('montada');
// só escreve no elemento quando o valor muda
const poeE=(e,o,y=0,s=1)=>{const k=o.toFixed(3)+'|'+y.toFixed(1)+'|'+s.toFixed(3);if(e._k===k)return;e._k=k;e.style.opacity=o;e.style.translate=`0 ${y.toFixed(1)}px`;e.style.scale=s};
let larg=null;ABT={
// a agenda sobe e cada linha chega depois da outra
sobe(p){poeE(folha,1,586*(1-ou(sg(p,.26,.56))));lista.forEach((e,i)=>{const k=ou(sg(p,.36+i*.035,.58+i*.035));poeE(e,k,70*(1-k))});poeE(barra,1,110*(1-ou(sg(p,.5,.68))))},
// a folha de criar sobe, a frase é digitada e o dia e a hora aparecem marcados
conta(p,t){const q=ou(sg(p,.42,.5));poeE(veu,.6*q);poeE(cria,1,500*(1-q));poeE(tec,1,320*(1-ou(sg(p,.42,.48))));
const n=sg(p,.46,.54)*letras.length;letras.forEach((l,i)=>{const v=i<n?1:0;if(l._v!==v){l._v=v;l.style.opacity=v}});teclas.forEach(k=>k&&(k._b=0));const ia=Math.ceil(n)-1;if(n>0&&n<letras.length&&teclas[ia])teclas[ia]._b=1;for(const k of new Set(teclas))if(k&&k._c!==k._b){k._c=k._b;k.style.filter=k._b?'brightness(.72)':''}
if(!larg&&fr.offsetWidth)larg=letras.map(l=>l.offsetLeft+l.offsetWidth);const cx=larg&&n>0?larg[Math.min(letras.length,Math.ceil(n))-1]+2:0;if(cu._x!==cx){cu._x=cx;cu.style.left=cx+'px'}const mc=q>.9&&p<.55;if(cu._m!==mc){cu._m=mc;cu.style.visibility=mc?'visible':'hidden'}
pil.forEach((e,i)=>{const k=sg(p,.545+i*.045,.585+i*.045);poeE(e,cl(k*2),0,k<1?.6+.4*ou(k)+.14*Math.sin(k*Math.PI):1)});const h=ou(sg(p,.62,.67));poeE(dica,h,10*(1-h));acoes.forEach((e,i)=>{if(e===ir)return;const k=ou(sg(p,.44+i*.015,.52+i*.015));poeE(e,k,18*(1-k))});poeE(ir,1,0,1-.14*Math.sin(Math.PI*sg(p,.71,.75)));
// o alarme toma a tela e as partes entram em ordem
if(A._t!==t){A._t=t;A.style.opacity=t;A.style.visibility=t<.005?'hidden':'visible'}chegam.forEach(([g,y,s],i)=>{const k=ou(sg(p,.775+i*.011,.83+i*.011));for(const e of g)poeE(e,k,y*(1-k),s+(1-s)*k)});if(p>.93)poeE(bts[0],1,0,1-.05*Math.sin(Math.PI*sg(p,.94,.98)))}};sujo=true}
// carrega depois que a primeira animação passa, ou assim que a pessoa rola
{let ja=false;const vai1=()=>{if(ja)return;ja=true;removeEventListener('scroll',vai1);pegaTelas().then(montaAbertura).catch(()=>{})};addEventListener('scroll',vai1,{passive:true});setTimeout(vai1,1800)}
