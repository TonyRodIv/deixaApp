// barra de rolagem da página. O modal não rola. Só com mouse: no toque a do sistema já flutua
if(matchMedia('(hover:hover) and (pointer:fine)').matches&&!matchMedia('(forced-colors:active)').matches){
const raizR=document.documentElement;raizR.classList.add('rola');
const barra=(pai,el,ouve,area)=>{const b=document.createElement('div');b.className='rb';b.hidden=true;b.setAttribute('aria-hidden','true');pai.append(b);let y0=0,s0=0,alt=0,vao=0,tm;
const poe=()=>{b.hidden=true;const tot=el.scrollHeight,vis=el.clientHeight,a=area();b.hidden=tot-vis<2||!vis;if(b.hidden)return;alt=Math.max(36,a.h*vis/tot);vao=a.h-alt;b.style.height=alt+'px';b.style.transform=`translate(${a.x-16}px,${a.y+vao*Math.min(1,Math.max(0,el.scrollTop/(tot-vis)))}px)`};
ouve.addEventListener('scroll',()=>{poe();b.classList.add('mexe');clearTimeout(tm);tm=setTimeout(()=>b.classList.remove('mexe'),700)},{passive:true});
b.onpointerdown=e=>{if(e.button)return;e.preventDefault();if(rod)para();b.setPointerCapture(e.pointerId);y0=e.clientY;s0=el.scrollTop;b.classList.add('pega')};
b.onpointermove=e=>{if(b.classList.contains('pega')&&vao>0)el.scrollTop=s0+(e.clientY-y0)*(el.scrollHeight-el.clientHeight)/vao};
b.onlostpointercapture=()=>b.classList.remove('pega');addEventListener('resize',poe);return poe};
const pg=barra(document.body,raizR,window,()=>{const t=nav.offsetHeight+6;return{x:raizR.clientWidth,y:t,h:innerHeight-t-6}});new ResizeObserver(pg).observe(document.body);}
