// ---- telas do app montadas em HTML, a partir da estrutura do Figma
let TL=null;const PERFIL='1b8654';
const pegaTelas=(()=>{let p;return()=>p||(p=new Promise((ok,no)=>{const s=document.createElement('script');s.src='telas.js';s.onload=ok;s.onerror=no;document.head.append(s)}).then(async()=>{const b=Uint8Array.from(atob(window.TELASZ),c=>c.charCodeAt(0));TL=JSON.parse(await new Response(new Blob([b]).stream().pipeThrough(new DecompressionStream('gzip'))).text());delete window.TELASZ;
// telas iniciais com os widgets de cada tamanho
const novo=o=>TL.N.push(o)-1,S=novo({t:'S',c:'111111',x:'9:41'}),H=novo({t:'H',c:'111111'});
const SE=novo({t:'S',c:'ffffff',x:'9:41'}),HE=novo({t:'H',c:'ffffff'});
const E1=(w,x,y,e)=>[(e&&TL.R['e_'+w]||TL.R[w])[0],28+x,84+y];for(const[k,q]of Object.entries({
m1:[['c1',0,0],['b2',0,200],['b3',200,200],['a2',0,400],['a4',0,500],['b5',200,400],['c2',0,600]],
m2:[['b4',0,0],['b5',200,0],['c3',0,200],['b2',0,400],['a3',200,400],['a1',200,500],['c4',0,600]],
m3:[['c4',0,0],['a1',0,200],['a3',0,300],['b3',200,200],['c1',0,400],['b2',0,600],['b4',200,600]]})){TL.R[k]=[novo({w:440,h:956,f:'#8ac2ff',k:[...q.map(v=>E1(...v)),[S,0,0],[H,0,0]]}),0,0];TL.R['e_'+k]=[novo({w:440,h:956,f:'#00264f',k:[...q.map(v=>E1(...v,1)),[SE,0,0],[HE,0,0]]}),0,0]}
// telas feitas de fotos do app: cada faixa entra sozinha. [faixas], cor do fundo e, se houver, painel [y, cor]
// a barra de status é branca nas telas escuras e em cima da foto do gato, nos dois temas
const clr=['ffffff','141414'],APP={notas:[[0,142,210,272,452,634,956],clr,0],mercado:[[0,122,222,386,514,606,840,956],['ebf9ee','152a1a'],0],padaria:[[0,122,222,318,458,550,840,956],['f7eefc','271829'],0],
gatinhos:[[0,336,380,422,464,492,520,548,840,956],['ebf9ee','152a1a'],0],lembrete:[[0,70],['000000','000000'],[70,clr,[70,178,282,386,506,610,840,956]]],
mes:[[0,124,198,246,294,342,407],['050505','050505'],[407,clr,[407,476,529,582,636,689,742,795,846,956]]],natal:[[0,124,198,246,294,342,407],['050505','050505'],[407,clr,[407,476,529,582,636,689,846,956]]],
feriado:[[0,70],['000000','000000'],[70,clr,[70,170,240,496,840,956]]],sinc:[[0,70],['000000','000000'],[70,clr,[70,158,240,346,462,692,840,956]]]};
for(const n in APP)for(const e of[0,1]){const[fx,f,p]=APP[n],src=`img/app-${n==='sinc'?'sincronizacao':n}${e?'-escuro':''}.webp`,corta=(q,y0)=>q.slice(1).map((y,i)=>[novo({w:440,h:y-q[i],p:[src,q[i]],n:'Faixa'}),0,q[i]-y0]),k=corta(fx,0);if(p)k.push([novo({w:440,h:956-p[0],f:'#'+p[1][e],r:[42,42,0,0],c:1,n:'Folha',k:corta(p[2],p[0])}),0,p[0]]);TL.R[(e?'e_':'')+n]=[novo({w:440,h:956,f:'#'+f[e],foto:src,k:[...k,[e||p||n==='gatinhos'?SE:S,0,0],[e?HE:H,0,0]]}),0,0]}
// o app mostra a hora do compromisso, não a de sair
for(const o of TL.N)if(o.s)for(const q of o.s){if(q[0]==='Saia às')q[0]='É às';else if(q[0]==='13:40')q[0]='14:00'}
for(const o of TL.N)if(o.k?.some(c=>TL.N[c[0]].s?.[0][0]==='É às'))for(const c of o.k)if(!TL.N[c[0]].s)c[1]-=43;
// só o topo de cada tela, pro cartão que se reveza
for(const E of['','e_'])for(const k of['livre','reuniao','urgente','local','feito','atraso','offline']){const r=TL.N[TL.R[E+k][0]].k,t=r.find(c=>/Caso/.test(TL.N[c[0]].n||''));TL.R[E+'t_'+k]=[novo({w:440,h:396,f:'#050505',n:'Topo',k:[r[0],...TL.N[t[0]].k]}),0,0]}
}))})();
const chega=n=>{const s=TL.N[raiz(n)[0]].foto;if(!s)return;const i=new Image;i.src=s;return i.decode().catch(()=>{})};
const raiz=n=>noite&&TL.R['e_'+n]||TL.R[n],CELS=[],tecla=()=>noite?[{background:'#3a3a3c'},{background:'#6c6c70'},{background:'#3a3a3c'}]:[{background:'#fff'},{background:'#a9a9a4'},{background:'#fff'}];
const NS='http://www.w3.org/2000/svg',svgEl=(w,h,x)=>{const s=document.createElementNS(NS,'svg');s.setAttribute('viewBox',`0 0 ${w||1} ${h||1}`);s.style.cssText=`position:absolute;left:0;top:0;width:${w}px;height:${h}px;overflow:visible`;s.innerHTML=x;return s};
function faz(id,x,y,ax=0,ay=0){const o=TL.N[id],e=document.createElement('div'),s=e.style;e._o=o;e._id=id;e._x=ax+x;e._y=ay+y;s.cssText='position:absolute';
if(o.t==='S'){s.cssText+=';left:0;top:0;width:440px;height:62px;color:#'+o.c;e.innerHTML=BARRA.replaceAll('#111','currentColor').replace('9:41',o.x||'9:41');return e}
if(o.t==='H'){s.cssText+=`;left:148px;top:943px;width:144px;height:5px;border-radius:3px;background:#${o.c}`;return e}
s.left=x+'px';s.top=y+'px';s.width=o.w+'px';s.height=o.h+'px';if(o.m)s.transform=`matrix(${o.m.join()},0,0)`,s.transformOrigin='0 0';if(o.o)s.opacity=o.o;
if(o.p){s.background=`url(${o.p[0]}) 0 ${-o.p[1]}px/440px 956px no-repeat`;return e}
if(o.v){e.append(svgEl(o.w,o.h,o.v));return e}
if(o.s){s.whiteSpace=o.z==='W'?'pre':'pre-wrap';if(o.z==='W')s.width='max-content',o.a[0]!=='L'&&(s.width=o.w+'px',s.overflow='visible',s.display='flex',s.justifyContent=o.a[0]==='C'?'center':'flex-end');else s.width=o.w+1+'px';s.textAlign={L:'left',C:'center',R:'right'}[o.a[0]];const d=document.createElement('div');for(const[t,z,p,c,r,l,k,sf]of o.s){const q=document.createElement('span');q.textContent=t;q.style.cssText=`font-size:${z}px;font-weight:${p};color:${c};letter-spacing:${k}px;${l?`line-height:${l}px;`:''}${r?'text-decoration:line-through;':''}${sf?'font-family:-apple-system,system-ui,sans-serif;':''}`;d.append(q)}const u=o.s[0];d.style.cssText=`font-size:${u[1]}px;line-height:${u[5]?u[5]+'px':'normal'}`;if(o.a[1]==='C'){s.display='flex';s.flexDirection='column';s.justifyContent='center'}e.append(d);return e}
if(o.f)s.background=o.f;if(painel(o)&&/^#|^rgb\(/.test(o.f))chao=o.f;if(o.r)s.borderRadius=o.r.map(v=>v+'px').join(' ');if(o.c)s.overflow='hidden';if(o.b)s.boxShadow=`inset 0 0 0 ${o.b[1]}px ${o.b[0]}`;
if(o.i){const[h,t,m]=o.i;s.backgroundImage=`url(${h===PERFIL?`img/avatar${noite?'-escuro':''}.webp`:`img/${h}.webp`})`;if(t==='C'&&m&&h!==PERFIL)s.backgroundSize=`${o.w/m[0]}px ${o.h/m[4]}px`,s.backgroundPosition=`${-m[2]*o.w/m[0]}px ${-m[5]*o.h/m[4]}px`;else s.backgroundSize='cover',s.backgroundPosition='center'}
if(o.e)for(const f of o.e){if(f[0]==='D')s.boxShadow=`${f[1]}px ${f[2]}px ${f[3]}px rgba(${[0,2,4].map(i=>parseInt(f[4].slice(i,i+2),16))},${f[5]})`;else if(f[0]==='B'){if(f[2]){const b=document.createElement('div');b.style.cssText=`position:absolute;inset:0;background:linear-gradient(transparent,color-mix(in srgb,${chao} 70%,transparent) 30%,${chao} 62%)`;e.append(b)}else s.backdropFilter=s.webkitBackdropFilter=`blur(${f[1]/2}px)`}}
if(o.g)e.append(svgEl(o.w,o.h,o.g));if(o.q)e.append(svgEl(o.w,o.h,o.q));for(const c of o.k||[])e.append(faz(c[0],c[1],c[2],e._x,e._y));return e}
// a cor do último painel desenhado: a barra de baixo some nela, em fade
let chao='#fff';
const painel=o=>o.f&&o.w>=430&&o.h>150&&!/Teclado|Scrim|Fundo|Topo/.test(o.n||'');
// desce pelas caixas sem desenho próprio até achar o que se mexe sozinho
function pecas(r){const U=[],P=[];const d=(e,raiz)=>{for(const c of e.children){const o=c._o;if(!o)continue;if(o.t)continue;if(painel(o)){P.push(c);d(c);continue}const nua=!(o.p||o.f||o.i||o.g||o.q||o.b||o.v||o.s||o.e);if(nua&&o.k&&!o.m&&!/Alternador|Tela anterior|Dia e per|Dia e ícone|Toolbar compacta|Dias da semana|^Lembrete|^Tarefa|^Semana \d|^Barra inferior/.test(o.n||'')){if(o.h<300)c.style.overflow='visible';d(c)}else U.push(c)}};d(r);return{U,P}}
const SUA='cubic-bezier(.45,.05,.15,1)',EA='cubic-bezier(.2,.9,.25,1)',EP='cubic-bezier(.3,1.45,.5,1)',dorme=t=>new Promise(r=>setTimeout(r,t));
const vai=(e,k,d,a=0,z=EA)=>e.animate(k,{duration:d,delay:a,easing:z,fill:'backwards'});
class Cel{constructor(h,calmo){this.h=h;this.calmo=calmo;this.a=null;this.n=0;this.nome='';CELS.push(this);const c=this.c=document.createElement('div');c.className='cel';h.prepend(c);new ResizeObserver(()=>this.mede()).observe(h);this.mede()}
mede(){this.c.style.transform=`scale(${this.h.clientWidth/440})`}
limpa(){this.n++;this.c.replaceChildren();this.a=null;this.nome=''}
async vai(nome,dir=1){if(nome==='natal'&&parado())nome='feriado';if(nome===this.nome)return;const n=++this.n;this.nome=nome;const im=chega(nome);if(im){await im;if(n!==this.n)return}const[id]=raiz(nome),B=faz(id,0,0),A=this.a;this.a=B;const cor=TL.N[id].f||'#fff';B.style.background='none';B.style.overflow='hidden';
if(parado()||!this.h.offsetWidth){this.c.style.background=cor;this.c.replaceChildren(B);return}
const b=pecas(B),a=A?pecas(A):{U:[],P:[]};for(const e of[...this.c.children])if(e!==A)e.remove();
// o que existe nas duas telas fica ou desliza; o resto sai e entra
const par=new Map,uso=new Set;for(const u of b.U){let m=null,md=1e9;for(const v of a.U)if(v._id===u._id&&!uso.has(v)){const q=Math.hypot(v._x-u._x,v._y-u._y);if(q<md)md=q,m=v}if(m&&md<420)par.set(u,m),uso.add(m)}
for(const u of b.U)if(!par.has(u)&&u.textContent.trim().length>2){const v=a.U.find(v=>!uso.has(v)&&v.textContent===u.textContent&&Math.abs(v._o.w-u._o.w)<40&&Math.abs(v._o.h-u._o.h)<30);if(v)par.set(u,v),uso.add(v)}
// widgets: os que ficam deslizam enquanto os outros se dissolvem, sem tela vazia no meio
if(A&&/^m\d/.test(nome)&&/^m\d/.test(this.ant||'')){this.ant=nome;for(const v of a.U)if(uso.has(v))v.style.visibility='hidden';else v.animate([{},{opacity:0,transform:'scale(.95)'}],{duration:460,easing:'ease-in-out',fill:'forwards'});this.c.append(B);let i=0;for(const u of b.U){const w=par.get(u);if(w){u.style.zIndex=2;vai(u,[{transform:`translate(${w._x-u._x}px,${w._y-u._y}px)`},{transform:'none'}],1050,0,SUA)}else vai(u,[{opacity:0,transform:'scale(.95)'},{opacity:1,transform:'none'}],760,240+i++*50,SUA)}await dorme(1100);if(n!==this.n)return;A.remove();return VIDA[nome]?.({ok:()=>n===this.n}).catch(()=>{})}
this.ant=nome;// a mesma foto em dois tamanhos: ela cresce de um lugar pro outro
let fa=null,fb=null;if(A){fb=b.U.find(u=>u._o.i&&u._o.w>180&&!par.has(u));fa=fb&&a.U.find(v=>v._o.i&&v._o.w>180&&v._o.i[0]===fb._o.i[0]&&!uso.has(v));if(fa){uso.add(fa);for(const[u,v]of[...par])if(Math.hypot(u._x-v._x,u._y-v._y)>1)par.delete(u),uso.delete(v)}else fb=null}
const pa=a.P[0],pb=b.P[0];if(A){let i=0;const saem=a.U.filter(u=>!uso.has(u));for(const u of saem)u.animate([{},{opacity:0,transform:`${u._o.m?getComputedStyle(u).transform:''} translateY(${-6*dir}px) scale(.985)`}],{duration:150,delay:Math.min(60,i++*5),easing:'ease-in',fill:'forwards'});if(pa&&!pb)pa.animate([{},{transform:'translateY(100%)'}],{duration:300,easing:'cubic-bezier(.5,0,.9,.4)',fill:'forwards'});await dorme(pa&&!pb?230:150);if(n!==this.n)return}
this.c.style.transition=A?'background-color .45s':'none';this.c.style.background=cor;this.c.replaceChildren(B);const at=A?0:180;
if(pb)vai(pb,[{transform:`translateY(${pa?pa._y-pb._y:956-pb._y}px)`},{transform:'none'}],pa?560:720,at);
const ord=b.U.sort((p,q)=>p._y-q._y||p._x-q._x),passo=Math.min(17,380/ord.length);let i=0;for(const u of ord){const m=par.get(u),o=u._o;if(u===fb){const G=(e,x,y)=>{const s=e.style;return{left:x+'px',top:y+'px',width:s.width,height:s.height,backgroundSize:s.backgroundSize,backgroundPosition:s.backgroundPosition,borderRadius:s.borderRadius||'0px'}};const px=parseFloat(u.style.left),py=parseFloat(u.style.top);let e=u;for(let q=u.parentNode;q&&q!==B;q=q.parentNode)q.style.overflow='visible';e.animate([G(fa,fa._x-u._x+px,fa._y-u._y+py),G(u,px,py)],{duration:820,easing:SUA,fill:'backwards'});continue}if(m){const dx=m._x-u._x,dy=m._y-u._y;if(Math.abs(dx)+Math.abs(dy)>1)vai(u,[{transform:`translate(${dx}px,${dy}px)`},{transform:'none'}],560);continue}
const t=at+20+(fb&&u._y<820?430:0)+i++*passo,base=o.m?`matrix(${o.m.join()},0,0) `:'',nm=o.n||'';
if(/Teclado/.test(nm))vai(u,[{transform:'translateY(110%)'},{transform:'none'}],520,at);
else if(/Scrim|Tela anterior|Fundo/.test(nm)||(o.v&&o.w>300))vai(u,[{opacity:0},{opacity:o.o||1}],420,at);
else if(o.i&&o.w>90)vai(u,[{opacity:0,transform:'translateY(26px) scale(.94)'},{opacity:1,transform:'none'}],720,t);
else if(o.f&&/Widget|Card|App/.test(nm))vai(u,[{opacity:0,transform:base+'scale(.6)'},{opacity:1,offset:.45},{opacity:1,transform:base||'none'}],620,t,EP);
else vai(u,[{opacity:0,transform:base+`translateY(${u._y>780&&!/^(Lembrete|Tarefa|Semana \d)/.test(nm)?44:20}px)`},{opacity:1,transform:base||'none'}],560,t)}
setTimeout(()=>{if(n===this.n)iconesDaTela(B)},A?620:900);if(this.calmo){B.getAnimations({subtree:true}).forEach(x=>x.playbackRate=.72);return}return this.vive(n,B)}
async vive(n,B){const V=VIDA[this.nome];if(V){const c={r:B,ok:()=>n===this.n,cel:this,acha:(x,q)=>[...B.querySelectorAll('div')].filter(e=>e._o&&(q?e._o.s&&x.test(e.textContent):x.test(e._o.n||'')))};try{await V(c)}catch(e){if(e!=='fim')console.error(e)}}}
// mudou o tema: a mesma tela, no outro tom, sem chegar de novo
repinta(){if(!this.nome)return;const n=++this.n,[id]=raiz(this.nome),B=faz(id,0,0),cor=TL.N[id].f||'#fff';B.style.background='none';B.style.overflow='hidden';this.c.getAnimations().forEach(a=>a.cancel());this.c.style.transition='none';this.c.style.background=cor;this.c.replaceChildren(B);this.a=B;if(!this.calmo&&!parado()&&this.h.offsetWidth)this.vive(n,B)}}
const esp=async(c,t)=>{await dorme(t);if(!c.ok())throw'fim'};
const sacode=(e,a=5)=>e.animate([0,-a,a,-a*.7,a*.6,0].map(x=>({transform:`translateX(${x}px)`})),{duration:480,easing:'ease-in-out'}),pula=(e,s=1.12)=>e.animate([{transform:'none'},{transform:`scale(${s})`},{transform:'none'}],{duration:420,easing:EA});
// o que acontece depois que cada tela chega
const roda3=async c=>{await esp(c,3400);if(vm.open&&qual==='widgets'&&!tocou)troca((mod+1)%3)};
const VIDA={
async criar(c){const T=c.acha(/^Texto digitado/)[0],[t,...ch]=T.children,sp=t.querySelector('span'),f=sp.textContent;sp.textContent='';ch.forEach(e=>e.style.visibility='hidden');t.style.width='max-content';const cu=document.createElement('i');cu.className='cu';t.firstChild.append(cu);await esp(c,620);
const tec=l=>{const k=c.acha(new RegExp('^Tecla · '+l+'$'))[0];if(k)k.animate(tecla(),{duration:190})};for(const l of f){sp.textContent+=l;tec(l===' '?'espaço':l.toLowerCase());await esp(c,58)}cu.remove();for(const e of ch){await esp(c,170);e.style.visibility='';vai(e,[{opacity:0,transform:'scale(.6)'},{opacity:1,transform:'none'}],480,0,EP)}},
async busca(c){const e=c.acha(/^médico$/,1)[0],cu=c.acha(/^Cursor/)[0];if(!e)return;const sp=e.querySelector('span'),f='médico',x=cu?parseFloat(cu.style.left):0,res=[...c.r.children].filter(k=>k._o&&!k._o.t&&k._y>130&&k._y<640);sp.textContent='';res.forEach(r=>r.style.visibility='hidden');if(cu)cu.style.left='68px';await esp(c,560);for(let i=0;i<f.length;i++){sp.textContent+=f[i];if(cu)cu.style.left=68+(x-68)*(i+1)/f.length+'px';const k=c.acha(new RegExp('^Tecla · '+f[i].normalize('NFD')[0]+'$'))[0];if(k)k.animate(tecla(),{duration:190});await esp(c,74)}res.forEach((r,i)=>{r.style.visibility='';vai(r,[{opacity:0,transform:'translateY(22px)'},{opacity:1,transform:'none'}],520,i*70)})},
async dia(c){await esp(c,900);const s=c.acha(/^20$/,1)[0];if(s)pula(s.parentNode,1.25)},
async alarme(c){const P=c.acha(/^Pulso/)[0];if(!P)return;const s=svgEl(60,60,'<circle cx="30" cy="30" r="30" fill="none" stroke="#ffce8a" stroke-width="2.500"><animate attributeName="r" values="30;40" dur="1.400s" calcMode="spline" keyTimes="0;1" keySplines="0 0 .2 1" repeatCount="indefinite"/><animate attributeName="opacity" values=".9;0" dur="1.400s" repeatCount="indefinite"/></circle>');P.append(s);await esp(c,700);const b=c.acha(/bell-ring/)[0];if(b)for(let i=0;i<4;i++){b.animate([0,-14,12,-9,6,0].map(g=>({transform:`rotate(${g}deg)`})),{duration:620});await esp(c,1500)}},
async feito(c){const k=c.acha(/^Caixa de sele/);k.forEach(e=>e.style.visibility='hidden');await esp(c,520);for(const e of k){e.style.visibility='';vai(e,[{transform:'scale(.2)'},{transform:'none'}],420,0,EP);await esp(c,110)}},
async urgente(c){await esp(c,1000);const p=c.acha(/2 urgentes/)[0];if(p)sacode(p)},async atraso(c){await esp(c,1000);const p=c.acha(/^Levar o carro$/,1)[0]?.parentNode;if(p)sacode(p)},
async local(c){await esp(c,900);const p=c.acha(/Escrit/)[0];if(p)pula(p)},
async reuniao(c){const e=c.acha(/^15 min$/,1)[0];if(!e)return;const s=e.querySelector('span');s.textContent='17 min';for(const v of['16 min','15 min']){await esp(c,1100);s.textContent=v;vai(e,[{opacity:0,transform:'translateY(10px)'},{opacity:1,transform:'none'}],320)}},

async offline(c){await esp(c,900);const h=c.acha(/^Há 14 h$/,1)[0]?.parentNode,r=c.acha(/^Botão · Tentar/)[0]?.firstElementChild;if(h)pula(h,1.08);await esp(c,1100);if(r)r.animate([{transform:'none'},{transform:'rotate(360deg)'}],{duration:900,easing:SUA})},
// o dedo toca no Natal da lista e o painel do feriado sobe
async natal(c){await Promise.all([chega('feriado'),esp(c,1100)]);if(!c.ok())return;const d=document.createElement('div');d.style.cssText='position:absolute;left:216px;top:474px;width:56px;height:56px;border-radius:50%;background:rgba(120,120,128,.5);box-shadow:0 0 0 2px rgba(255,255,255,.7);z-index:3';c.r.append(d);
d.animate([{opacity:0,transform:'translateY(90px) scale(1.25)'},{opacity:1,transform:'none',offset:.6},{opacity:1,transform:'scale(.78)',offset:.8},{opacity:0,transform:'scale(1.15)'}],{duration:1000,easing:SUA,fill:'both'});await esp(c,820);
const B=faz(raiz('feriado')[0],0,0),f=[...B.children].find(e=>e._o.n==='Folha');B.style.background='none';B.style.overflow='hidden';const v=document.createElement('div');v.style.cssText='position:absolute;inset:0;background:#000';B.prepend(v);c.r.append(B);for(const e of B.children)if(e!==f&&!e._o?.t)vai(e,[{opacity:0},{opacity:1}],480);
vai(f,[{transform:'translateY(886px)'},{transform:'none'}],720);await esp(c,1000);v.remove();c.cel.c.style.background='#000';c.cel.c.replaceChildren(B);c.cel.a=B},
async calendario(c){await esp(c,500);const d=[...c.r.querySelectorAll('div')].filter(e=>e._o&&e._o.w<=6&&e._o.h<=6&&e._y<420);d.forEach((e,i)=>vai(e,[{transform:'scale(0)'},{transform:'none'}],420,i*45,EP))},
async m1(c){await roda3(c)},async m2(c){await roda3(c)},async m3(c){await roda3(c)},
async importar(c){await esp(c,3000);c.cel.vai('exportar',1)},async exportar(c){await esp(c,3400);c.cel.vai('importar',-1)}};
// widgets do cartão: 2x4 e 2x2, às vezes dois 1x2, nunca 4x4
const COMP=[[['c1',0,0],['b2',0,200],['b5',200,200]],[['b3',0,0],['b4',200,0],['c2',0,200]],[['c3',0,0],['b5',0,200],['a1',200,200],['a4',200,300]],[['b2',0,0],['b3',200,0],['c4',0,200]],[['c1',0,0],['a2',0,200],['a3',0,300],['b4',200,200]]];let wq=null,wi=0,wt=0;
function pinta(){const h=$('wg');if(!h||!TL)return;const k=h.clientWidth/384;h.firstChild.style.transform=`scale(${k})`}
function trocaW(){const h=$('wg').firstChild,ant=[...h.children],nv=COMP[wi++%COMP.length],fica=new Set;nv.forEach(([w,x,y],i)=>{const v=ant.find(e=>e._w===w);if(v){fica.add(v);const dx=v._x-x,dy=v._y-y;v._x=x;v._y=y;v.style.left=x+'px';v.style.top=y+'px';if((dx||dy)&&!parado())vai(v,[{transform:`translate(${dx}px,${dy}px)`},{transform:'none'}],1050,0,SUA);v.style.zIndex=2}else{const e=faz(raiz(w)[0],x,y);e._w=w;h.append(e);e.style.zIndex=1;if(!parado())vai(e,[{opacity:0,transform:'scale(.95)'},{opacity:1,transform:'none'}],760,(ant.length?260:0)+i*60,SUA)}});
for(const e of ant)if(!fica.has(e))parado()?e.remove():e.animate([{},{opacity:0,transform:'scale(.95)'}],{duration:460,easing:'ease-in-out',fill:'forwards'}).onfinish=()=>e.remove()}
new IntersectionObserver((es,o)=>{if(es.some(e=>e.isIntersecting)){o.disconnect();pegaTelas().then(()=>{pinta();new ResizeObserver(pinta).observe($('wg'));$('wg').classList.add('pr');cartoes()}).catch(()=>{})}},{rootMargin:'1200px'}).observe($('bento'));
setInterval(()=>{const k=$('kwid').classList;if(!TL||!k.contains('vi')||document.hidden||vm.open)return;if(!wt||(k.contains('ja')&&!parado()&&++wt>17)){wt=1;trocaW()}},200);
// o topo do app se revezando: o cartão fica, o que está escrito nele troca
const TOPOS=['livre','reuniao','urgente','local','feito','atraso','offline'];let tcel=null,ti=0,tt=0;
setInterval(()=>{const k=$('ktopo').classList;if(!TL||!k.contains('vi')||document.hidden||vm.open)return;if(!tcel){tcel=new Cel($('giro'));tcel.vai('t_'+TOPOS[0]);$('giro').classList.add('pr');return}if(!k.contains('ja')||parado())return;if(++tt>12){tt=0;tcel.vai('t_'+TOPOS[ti=(ti+1)%TOPOS.length])}},200);
// os celulares dos cartões chegam como no modal, só que com calma e sem repetir
const TC=[['calendario','app-mes'],['chegou','tocas'],['notas','app-notas'],['notas','app-gatinhos'],['lista','app-lembrete'],['dados','sinc']];
function cartoes(){{const t=$('kd').querySelector('.tela'),i=kdi;kcel=new Cel(t,true);kcel.c.style.background='#050505';t.classList.add('pr');kdZera();if(i>=0)kdMostra(i)}for(const[c,i]of TC){const k=document.querySelector(`[data-m=${c}]`).closest('.k'),t=k.querySelector(`.tela>img[src^="img/${i}."]`)?.parentNode;if(!t)continue;const nome=i==='tocas'?'alarme':i==='sinc'?'exportar':i.replace('app-',''),x=new Cel(t,true),fundo=()=>x.c.style.background=TL.N[raiz(nome)[0]].f;x.fundo=fundo;fundo();t.classList.add('pr');const ver=()=>{const l=k.classList;if(l.contains('vi')){if(!x.nome)x.vai(nome)}else if(!l.contains('on')&&x.nome){x.limpa();fundo()}};new MutationObserver(ver).observe(k,{attributes:true,attributeFilter:['class']});ver()}}
// cartão do amanhã às 9h: cada parte da frase entra quando a palavra é digitada
let kcel=null,kdi=-1,kG=null;
function kdZera(){kdi=-1;if(!kcel)return;const B=faz(raiz('confere')[0],0,0);B.style.background='none';B.style.overflow='hidden';kcel.limpa();kcel.c.append(B);const{U,P}=pecas(B),p=P[0];kG=[[],[],[],[],[]];let f=0;for(const u of U.sort((a,b)=>a._y-b._y||a._x-b._x)){const n=u._o.n||'',t=u.textContent;let g=-1;if(p.contains(u))g=4;else if(/Data$/.test(n))g=1;else if(t==='às')g=2;else if(/Hora$/.test(n))f=g=3;else if(u._y>160)g=f?3:0;if(g>=0){kG[g].push(u);u.style.visibility='hidden'}}kG.p=p;p.style.visibility='hidden'}
function kdMostra(i){const de=kdi+1;kdi=i;if(!kcel||!kG)return;for(let g=de;g<=i;g++)kG[g].forEach((u,j)=>{u.style.visibility='visible';if(!parado())vai(u,[{opacity:0,transform:'translateY(18px)'},{opacity:1,transform:'none'}],620,j*110)});if(i===3){const p=kG.p,at=parado()?0:420;p.style.visibility='visible';if(!parado())vai(p,[{transform:`translateY(${956-p._y}px)`},{transform:'none'}],820,at);kG[4].forEach((u,j)=>{u.style.visibility='visible';if(!parado())vai(u,[{opacity:0,transform:'translateY(18px)'},{opacity:1,transform:'none'}],620,at+240+j*70)})}}

function repintaTudo(){if(ABT)montaAbertura();for(const c of CELS)if(c!==kcel)c.nome?c.repinta():c.fundo?.();if(kcel){const i=kdi;kdZera();if(i>=0){kdMostra(i);kcel.c.getAnimations({subtree:true}).forEach(a=>a.finish())}}const h=$('wg').firstChild;if(h.children.length){h.replaceChildren();wi=(wi+COMP.length-1)%COMP.length;trocaW();h.getAnimations({subtree:true}).forEach(a=>a.finish())}}
