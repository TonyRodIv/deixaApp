import io
def open(p,m='r'):return io.open(p,m,encoding='utf-8',newline='\n' if 'w' in m else None)
import re,json
B='icones/'
def lu(n):return re.sub(r'\s+',' ',re.search(r'<svg[^>]*>(.*?)</svg>',open(B+n+'.svg').read(),re.S)[1]).strip()
def svg(n):return'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'+lu(n)+'</svg>'
import sys
SEC='sec' in sys.argv
h=open('viva.html').read()
# ---- ícones duotone: desenho e movimento vêm de duotone.json
D=json.load(open('duotone.json'));cz=lambda o:json.dumps(o,ensure_ascii=False,separators=(',',':'))
g0=lambda v:int(v) if isinstance(v,float) and v==int(v) else v
DTS={n:[i['claro'],i['noturno'],[[d,g0(o),g0(w)] for d,o,w in i['camadas']],[[c,q,p and [g0(x) for x in p],g0(a),g0(b),g0(f)] for c,q,p,a,b,f in i['gesto']]] for n,i in D['icones'].items()}
def duo(n):
    c,e,k,_=DTS[n];return f'<svg class="dt" data-ic="{n}" viewBox="0 0 24 24" fill="none" style="--c:{c};--n:{e}" aria-hidden="true">'+''.join('<path'+('' if o==1 else ' class="c2"' if o==.5 else ' class="c1"')+f' d="{d}" '+(f'stroke="currentColor" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"' if w else 'fill="currentColor"')+'/>' for d,o,w in k)+'</svg>'
h=re.sub(r'\{\{(\w+)\}\}',lambda m:duo(m[1]),h)
def tr(a,b,n=1):
    global h
    assert h.count(a)>=1,a[:80]
    h=h.replace(a,b) if n==0 else h.replace(a,b,n)
# ---- espaço da barra sempre reservado
tr('html{-webkit-text-size-adjust:100%}','html{-webkit-text-size-adjust:100%;scrollbar-gutter:stable}')
# ---- pulso centrado no sino
tr('.tela .pulso{position:absolute;left:6.4%;top:8.7%;width:11.8%;aspect-ratio:1;border-radius:50%;border:3px solid #ffce8a;opacity:0}','.tela .pulso{position:absolute;inset:0;width:100%;height:100%;display:none}.tela .toca,.tela>img{z-index:0}.toque .pulso{display:block}.k:not(.ja) .pulso{display:none}')
tr(re.search(r'\.toque \.pulso\{animation.*?100%\{transform:scale\(1\.4\);opacity:0\}\}',h)[0],'')
P='<svg class="pulso" viewBox="0 0 880 1912" preserveAspectRatio="none" fill="none" stroke="#ffce8a" stroke-width="5" aria-hidden="true"><circle cx="108" cy="216" r="60"><animate attributeName="r" values="60;80" dur="1.4s" calcMode="spline" keyTimes="0;1" keySplines="0 0 .2 1" repeatCount="indefinite"/><animate attributeName="opacity" values=".9;0" dur="1.4s" repeatCount="indefinite"/></circle></svg>'
print('pulsos',len(re.findall(r'<i class="?pulso"?></i>',h)));h=re.sub(r'<i class="?pulso"?></i>',P,h)
# ---- css do modal
a=h.index('/* modal dos modelos */');b=h.index('.k.peq svg{transform:scale(.3)')
h=h[:a]+open('modal.css').read()+h[b:]
tr('@media(prefers-reduced-motion:reduce)',open('mob.css').read()+('' if SEC else open('cards.css').read())+'@media(prefers-reduced-motion:reduce)')
# ---- cartões
ex=lambda m,n:f'<button class="ex" data-m="{m}" aria-haspopup="dialog" aria-label="Abrir: {n}">{svg("maximize-2")}</button>'
arts=re.findall(r'<article.*?</article>',h,re.S);assert len(arts)==11 or len(arts)==11,len(arts)
chave=[('Antes de salvar','confere'),('16 widgets','widgets'),('Notas do seu jeito','notas'),('Foto dentro','foto'),('Modelos prontos','modelos'),('Chegou, avisou','chegou'),('Junto com','calendario'),('Sem internet','offline'),('Sem conta','conta'),('No seu Drive','drive'),('Claro e escuro','tema')]
for ar in arts:
    k,m=next((k,m) for k,m in chave if k in ar)
    n=re.search(r'<h3[^>]*?(?:aria-label="([^"]+)")?>(.*?)</h3>',ar);nome=n[1] or n[2]
    h=h.replace(ar,ar.replace('</article>',ex(m,nome)+'</article>'))
A={re.search(r'data-m="(\w+)"',x)[1]:x for x in re.findall(r'<article.*?</article>',h,re.S)}
fone=lambda i,a:f'<div class="ap"><div class="fone"><div class="tela"><img src="img/{i}.webp" alt="{a}"></div><img class="mold" src="img/moldura.webp" alt=""></div></div>'
A['chegou']=A['chegou'].replace('"k gr s4 cre"','"k gr s4 cre" style="--a:.1s"')
A['chegou']=A['chegou'].replace('img/tocac.webp','img/tocas.webp')
A['modelos']=re.sub(r' style="--a:[^"]*"','',A['modelos'],1)
i=A['foto'].index('<div class="ap">');j=A['foto'].index('<button class="ex"');foto=A['foto'][i:j].replace('class="ap"','class="ap ap2"')
W='<article class="k gr s4 lar" id="kwid" style="--a:.1s"><h3>Seu dia na tela inicial</h3><p>São 16 widgets. Veja o que vem e conclua sem abrir o app.</p><div class="wg" id="wg" role="img" aria-label="Widgets do app se alternando"><div></div></div>'+ex('widgets','Seu dia na tela inicial')+'</article>'
NT='<article class="k s8 azu duo" style="--a:.1s"><div class="tx"><h3>Notas do seu jeito</h3><p>Fixe as importantes, junte fotos e ache tudo com uma busca que entende sinônimos.</p></div>'+fone('notas','Tela de notas')+foto+ex('notas','Notas do seu jeito')+'</article>'
DD='<article class="k gr s4 ros"><h3>Suas notas são suas</h3><p>Use sem conta, guarde no seu Drive ou leve pra outro app.</p>'+fone('sinc','Tela de sincronização com o Drive')+ex('dados','Suas notas são suas')+'</article>'
TP='<article class="k gr s8 ver" id="ktopo" style="--a:.1s"><div class="tx"><h3>O app muda com o seu dia</h3><p>Dia livre, reunião chegando, tudo feito. Você abre e já sabe o que importa.</p></div><div class="giro" id="giro" role="img" aria-label="Exemplos do começo do app"><img src="img/c4.webp" alt=""></div>'+ex('topo','O app muda com o seu dia')+'</article>'
g=h.index('<article');f=h.rindex('</article>')+10
h=h[:g]+'\n'.join([A['confere'],W,A['modelos'],NT,A['calendario'],A['chegou'],DD,TP])+h[f:]
DV=[('Preciso criar conta?','Não. É baixar, abrir e escrever. Se quiser guardar as notas no Google Drive, aí sim você entra com o Google.'),('Sem internet ele ainda me avisa?','Avisa. Os lembretes tocam do próprio celular, com ou sem conexão.'),('Onde ficam as minhas notas?','No seu celular. Se você conectar o Google Drive, elas também ficam guardadas lá, e voltam quando você trocar de aparelho.'),('O app consegue ver meus arquivos do Drive?','Não. Ele guarda as notas numa pasta privada, só dele, e só tem acesso a ela. Suas fotos, documentos e o resto do Drive ficam fora do alcance.'),('Ele muda alguma coisa no meu calendário?','Não. O app só lê os compromissos pra mostrar junto dos lembretes.'),('Já uso outro app de notas. Vou perder tudo?','Não. Dá pra trazer do Google Keep, de Markdown ou de texto. E se um dia quiser sair, você exporta tudo.')]
duv='<section class="sec duv" id="duvidas" data-f="#f2f2f0"><h2>Dúvidas</h2><dl>'+''.join(f'<div style="--i:{i}"><dt>{q}</dt><dd>{r}</dd></div>' for i,(q,r) in enumerate(DV))+'</dl></section>\n'
i=h.index('<section class="fim"');h=h[:i]+duv+h[i:]
# ---- dialog
sino=re.search(r'<article class="k peq s3"[^>]*>(<svg.*?</svg>)',open('viva.html').read(),re.S)[1]
topo='<svg viewBox="0 0 440 62"><text x="71" y="38" font-size="17.5" font-weight="600" fill="#111">9:41</text><g fill="#111"><rect x="308" y="34" width="3" height="6" rx="1"/><rect x="313.500" y="31" width="3" height="9" rx="1"/><rect x="319" y="28.500" width="3" height="11.500" rx="1"/><rect x="324.500" y="26" width="3" height="14" rx="1"/><rect x="363" y="26" width="25" height="14" rx="4.500"/><path d="M389.500 30.500v5c1.300-.4 1.800-1.400 1.800-2.500s-.5-2.100-1.800-2.500z"/></g><g transform="translate(334.500 22.500) scale(.9)" fill="none" stroke="#111" stroke-width="2.600" stroke-linecap="round"><path d="M3.500 9.500a12.500 12.500 0 0 1 17 0M7 13.500a7.500 7.500 0 0 1 10 0"/><circle cx="12" cy="17.300" r="1" fill="#111"/></g></svg>'
topo_=topo.replace('font-weight="600"','font-weight="600" font-family="-apple-system,system-ui,sans-serif"')
nota=f'<div class="nota" id="nota" hidden><div class="no"><div class="sb" aria-hidden="true">{topo}</div><div class="vb" aria-hidden="true"><span class="bq">{svg("arrow-left")}</span><span class="cat">{svg("cloud-check")}<b id="ncat"></b></span><span class="par"><i class="fx">{svg("pin")}</i><i>{svg("ellipsis")}</i></span></div><div class="vt" id="vt" aria-live="polite"></div><div class="tb" aria-hidden="true"><span class="tri"><i>{svg("bold")}</i><i>{svg("list")}</i><i>{svg("image")}</i></span><span class="ml">{svg("bell-plus")}Me lembrar</span></div><u></u></div></div>'
dlg=f'<dialog class="vm" id="vm" aria-labelledby="vh"><button class="vx" id="vx" aria-label="Fechar"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M18 6L6 18M6 6l12 12"/></svg></button><div class="ve"><div><h2 id="vh"></h2><p id="vp" aria-live="polite"></p></div><div class="vl" id="vl"><i id="vi"></i></div></div><div class="va" id="va"><div class="fone"><div class="tela" id="vs">{nota}</div><img class="mold" src="img/moldura.webp" alt=""></div></div></dialog>\n'
a=h.index('<dialog class="vm"');b=h.index('<script>',a);h=h[:a]+dlg+h[b:]
# ---- digitação mais rápida
tr('setTimeout(()=>n===dg&&kd.classList.add(\'abriu\'),450)','setTimeout(()=>n===dg&&kd.classList.add(\'abriu\'),160)')
tr('return setTimeout(v,c?420:120)}setTimeout(v,85)};setTimeout(v,900)}','return setTimeout(v,c?190:40)}setTimeout(v,42)};setTimeout(v,380)}')
a=h.index("const filas=[];");b=h.index("P.push({y:fundo,pausa:1.2})")
h=h[:a]+"const oy=e=>{let y=0;for(;e;e=e.offsetParent)y+=e.offsetTop;return y},filas=[];document.querySelectorAll('.k,.sec').forEach(k=>{const t=oy(k),f=filas.find(q=>Math.abs(q.t-t)<8);if(f)f.h=Math.max(f.h,k.offsetHeight);else filas.push({t,h:k.offsetHeight,k})});\nfor(const f of filas){const c=f.k.classList,y=f.t-TOPO-Math.max(c.contains('sec')?0:12,(vh-TOPO-f.h)/2);P.push({y,pausa:{kd:3,ktopo:4.4,duvidas:2}[f.k.id]||(c.contains('peq')?(m?.15:.9):m?1.2:1.7)})}\n"+h[b:]
tr("for(const s of [$('bento'),$('fim')])","for(const s of document.querySelectorAll('.sec,#bento,#fim'))")
# ---- celular: texto e mockup juntos
tr("sai(p,so){const f=$('s1'),ff=m?Math.min(W*.76,(H-TOPO-252)/R):Math.min(410,(H-TOPO-24)/R),","sai(p,so){const f=$('s1'),ff=m?G.f2:Math.min(410,(H-TOPO-24)/R),sE=m?G.f1/G.f2:1,")
tr("y1=m?H-ff*R/2+10:TOPO+(H-TOPO)/2;","y1=m?G.y1:TOPO+(H-TOPO)/2;")
tr("s=Math.pow(s0,1-e),k=(s0-s)/(s0-1);","s=Math.pow(s0,1-e)*Math.pow(sE,e),k=(s0-s)/(s0-sE);")
tr("poe(f,k.ff,mx(k.x,0,e),k.y,k.s,","poe(f,k.ff,mx(k.x,0,e),m?mx(k.y,G.y2,e):k.y,m?mx(k.s,1,e):k.s,")
tr("let auto=0;const ESP","let G={};function junta(){for(const e of [$('st'),...document.querySelectorAll('.lado')])e.style.top='';if(!m)return;const VAO=28,FIM=20,area=H-TOPO,ht=$('st').firstElementChild.offsetHeight,hl=Math.max($('me').offsetHeight,$('m2').offsetHeight),cabe=t=>Math.min(W*.8,(area-8-t-VAO-FIM)/R),f1=cabe(ht),f2=cabe(hl),t1=TOPO+Math.max(8,(area-ht-VAO-f1*R)/2),t2=TOPO+Math.max(8,(area-hl-VAO-f2*R)/2);$('st').style.top=t1+'px';document.querySelectorAll('.lado').forEach(e=>e.style.top=t2+'px');G={f1,f2,y1:t1+ht+VAO+f1*R/2,y2:t2+hl+VAO+f2*R/2}}\nlet auto=0;const ESP")
tr("cena().style.height=parado()?'':cena()._h;sujo=true}","cena().style.height=parado()?'':cena()._h;junta();sujo=true}")
# ---- js do modal
a=h.index('// Modelos: ');b=h.index('abre();document.fonts')
js=open('modal.js').read().replace('/*MOTOR*/',open('motor.js').read()).replace('BARRA','`'+topo_+'`').replace('/*SINO*/',json.dumps(sino)[1:-1].replace("\\\"",'"'))
js=re.sub(r"L\('([\w-]+)'\)",lambda q:json.dumps(svg(q[1])),js)
h=h[:a]+js+h[b:]
for x in ('.wd img{opacity:1;transform:none}','.revela{transform:none;opacity:1}','.cb{transform:none}'):tr('.k.on '+x,'')
tr(re.search(r'\.k\.cre\.on \.fone \.tela,\.k\.cre\.on \.fone \.mold\{[^}]*\}',h)[0],'')
a=h.index('const ob=new IntersectionObserver');b=h.index("document.querySelectorAll('.k').forEach(k=>ob.observe(k));")
h=h.replace("document.querySelectorAll('.k').forEach(k=>ob.observe(k));","document.querySelectorAll('.k,.sec').forEach(k=>ob.observe(k));");h=h[:a]+"const ob=new IntersectionObserver(es=>es.forEach(e=>{const k=e.target,c=k.classList,r=e.intersectionRatio,ve=Math.max(r,e.intersectionRect.height/innerHeight*.85);if(r>=.18)c.add('on');c.toggle('ja',ve>=.5);if(ve>=.55&&!c.contains('vi')){c.add('vi');if(k.id==='kd')digita()}if(!e.isIntersecting&&e.boundingClientRect.top>0){c.remove('on','vi');if(k.id==='kd'){dg++;$('dig').innerHTML='';k.classList.remove('abriu')}}}),{threshold:[...Array(21)].map((_,i)=>i/20)});"+h[b:]
a=h.index('<section class="fim"');b=h.index('</section>',a)+10
h=h[:a]+"""<section class="fim" id="fim" data-f="#ffce8a"><h2>Pode esquecer.</h2><p class="sub">Escreva aqui embaixo, do seu jeito, e veja o que ele entende. No app, o aviso toca na hora.</p><div class="campo"><div class="esp" id="esp" aria-hidden="true"></div><input id="tq" type="text" maxlength="60" autocomplete="off" spellcheck="false" aria-label="Escreva um lembrete para testar" placeholder="Ligar pra Ana amanhã 9h"><i class="ico" id="ico" aria-hidden="true"></i></div><div class="resp" id="resp" aria-live="off"></div><span class="bt" id="baixa">Em breve</span></section>"""+h[b:]
a=h.index('<footer');b=h.index('</footer>')+9;ft=h[a:b];sv=re.findall(r'<svg.*?</svg>',ft,re.S)[1]
print('marca',re.findall(r'viewBox="[^"]+"',sv),len(re.findall('<path',sv)),re.findall(r'fill="[^"]+"',sv))
sv=re.sub(r'<svg [^>]*?viewBox="([^"]+)"[^>]*>',r'<svg class="mg" viewBox="\1" role="img" aria-label="Deixa">',sv,1);sv=re.sub(r'<path(\s+)(?=[^>]*fill="#ff9500")',r'<path class="pg" ',sv,1)
h=h[:a]+'<footer class="rd" id="rd"><div class="rl"><p>Você escreve. Deixa que eu lembro.</p><nav- role="navigation" aria-label="Rodapé"><a href="#bento">O que ele faz</a><a href="#duvidas">Dúvidas</a><a href="#cena">Voltar ao começo</a></nav-></div>'+sv+'</footer>'+h[b:]
tr('@media(prefers-reduced-motion:reduce)',open('fim.css').read()+'@media(prefers-reduced-motion:reduce)')
x=h.index("if(fi.top<innerHeight){const q=");y=h.index('rotate(${(1-q)*22}deg)`}',x)+len('rotate(${(1-q)*22}deg)`}');h=h[:x]+h[y:]
h=h.replace("document.querySelectorAll('.k,.sec').forEach(k=>ob.observe(k));","document.querySelectorAll('.k,.sec,.rd').forEach(k=>ob.observe(k));")
i=h.index('abre();document.fonts');h=h[:i]+open('duotone.js').read().replace('/*DUOTONE*/',cz(DTS)).replace('/*PISTAS*/',cz(D['pistas']))+open('fim.js').read().replace('/*ENTENDE*/',open('entende.js').read())+h[i:]
# cartão do amanhã às 9h: a tela se monta junto com a digitação
tr("const ver=v=>tp.style.clipPath=`inset(0 0 ${v}% 0)`;","const ver=v=>tp.style.clipPath=`inset(0 0 ${v}% 0)`;kdZera();")
tr("const mostra=i=>{ver([72.2,66.1,66.1,40][i]);","const mostra=i=>{ver([72.2,66.1,66.1,40][i]);kdMostra(i);")
tr("if(parado()){kd.classList.add('abriu');","if(parado()){kdMostra(3);kd.classList.add('abriu');")
# rolagem automática: para no final antes do rodapé
tr("P.push({y:fundo,pausa:1.2})","{const f=$('fim'),fh=f.offsetHeight;P.push({y:oy(f)-(fh<=vh-TOPO?TOPO+(vh-TOPO-fh)/2:Math.max(0,(vh-fh)/2)),d:1.7,pausa:5.4})}P.push({y:fundo,d:1.9,pausa:1.6})")
# modo noturno e dúvidas que abrem
def Li(n):
    t=open(f'icones/{n}.svg').read();t=re.sub(r'<!--.*?-->','',t,flags=re.S);return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'+' '.join(re.search(r'<svg[^>]*>(.*)</svg>',t,re.S)[1].split())+'</svg>'
a=h.index('id="duvidas"');b=h.index('</section>',a);MAIS=Li('plus');q=[0]
def dv(m):
    q[0]+=1;return f'<dt><button aria-expanded="false" aria-controls="dv{q[0]}">{m[1]}{MAIS}</button></dt><dd id="dv{q[0]}"><p>{m[2]}</p></dd>'
h=h[:a]+re.sub(r'<dt>(.*?)</dt><dd>(.*?)</dd>',dv,h[a:b])+h[b:];print('dúvidas',q[0])
tr('</style></head>',open('noite.css').read()+open('rolagem.css').read()+open('formas.css').read()+open('rotulos.css').read()+open('duotone.css').read()+'</style><script>try{if(localStorage.getItem("deixa-tema")==="noite")document.documentElement.classList.add("noite")}catch(e){}</script></head>')
a=h.index('<button',h.index('class="ac"'));LUA=Li('moon').replace('<svg','<svg class="lu"',1)+Li('sun').replace('<svg','<svg class="so"',1);b=h.index('</button>',h.index('id="roda"'))+9
h=h[:b]+'<button class="roda lua" id="lua" aria-label="Usar modo noturno" title="Usar modo noturno">'+LUA+'</button>'+h[b:]
tr("if(cor!==nav._c){","cor=cf(cor);if(cor!==nav._c){");tr("const es=cor==='#0c0c0c';","const es=escuraCor(cor);")
a=h.index('<div class="ac"');h=h[:a]+'<button class="men" id="men" aria-label="Abrir menu" aria-expanded="false" aria-controls="ac"><i></i><i></i></button>'+h[a:].replace('<div class="ac"','<div class="ac" id="ac"',1)
i=h.index('abre();document.fonts');h=h[:i]+open('noite.js').read()+open('rolagem.js').read()+open('rotulos.js').read()+h[i:]
open('secoes.html' if SEC else '../site/index.html','w').write(h)
