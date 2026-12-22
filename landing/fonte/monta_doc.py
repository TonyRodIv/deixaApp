# Gera ../site/docs/index.html. O índice e os textos próprios estão em doc.md, os exemplares em doc_pecas.html.
# O resto é lido na hora: docs/design.md, docs/tokens.json, docs/icones/, docs/marca/ e o README da landing.
import re,json,os,shutil,html,unicodedata
from comum import open,svg,curto,duo
import duotone
R='../../';S='../site/docs/';E=html.escape
TK=duotone.TK;PAL=TK['paleta'];LAND=TK['landing']
cor=lambda v:PAL[v[1:-1]] if v[0]=='{' else v
val=lambda v:v if isinstance(v,str) else v['valor']
slug=lambda t:re.sub(r'[^a-z0-9]+','-',unicodedata.normalize('NFD',t.lower()).encode('ascii','ignore').decode()).strip('-')

# ---- o que não vai pro público. Uma frase com um destes termos sai; se for a primeira do item, sai o item
INTERNO=re.compile(r'Figma|protótipo|página Fluxo|provisóri|_segundaCor|\b[\w/-]+\.(?:dart|py|md|json)\b|\b(?:docs|app|landing)/')
TROCAS=[(' (Corner smoothing no Figma)',''),('TUDO MAIÚSCULO','tudo em maiúsculas'),('Onde acontece no Fluxo','Onde acontece'),(', em `gestoDe`, no `icone_vivo.dart`',''),('têm nome em `app/lib/base/movimento.dart`','têm nome'),
 ('Proposta. Quando','Quando'),(' Os quatro últimos são novos.',''),(', como em todo app de iPhone',''),(', como uma cortina ao contrário',''),('o Modo Pouca Energia do iPhone','o modo de pouca energia do celular'),('o ajuste do iPhone','o ajuste do celular'),('Veja Widgets, abaixo','Veja Widgets, logo abaixo')]
OMITE={'Ainda falta definir','Ícones','Ícones/Como criar um novo','Componentes','Estados da nota'}
fora={}
def publica(t):
    fs=re.split(r'(?<=[.!?])\s+(?=[A-ZÀ-Ú"])',t);bons=[f for f in fs if not INTERNO.search(f)]
    if len(bons)<len(fs):fora.update((f,0) for f in fs if f not in bons)
    return '' if INTERNO.search(fs[0]) else ' '.join(bons)

# ---- markdown: título, parágrafo, lista e tabela
def pedacos(txt):
    """[(tipo, conteúdo)] com tipo p, ul, ol, tab ou @peça"""
    B=[];L=txt.strip('\n').split('\n')
    while L:
        l=L.pop(0)
        if not l.strip():continue
        if l[0]=='@':
            b=[]
            while L and L[0].strip():b.append(L.pop(0))
            B.append((l,b));continue
        if l[0]=='|':
            b=[l]
            while L and L[0][:1]=='|':b.append(L.pop(0))
            B.append(('tab',[[c.strip() for c in x.strip('|').split('|')] for x in b if not re.match(r'\| ?-',x)]));continue
        t,m=next(((t,m) for t,p in(('ul',r'- (.*)'),('ol',r'\d+\. (.*)')) if (m:=re.match(p,l))),('p',None))
        if t!='p' and B and B[-1][0]==t:B[-1][1].append(m[1])
        else:B.append((t,[m[1] if m else l]))
    return B
def le(caminho,trocas=()):
    t=open(R+caminho).read()
    for a,b in trocas:
        if a not in t:print('aviso: troca que não serve mais:',a)
        t=t.replace(a,b)
    D={};pai=k=''
    for l in t.split('\n'):
        if m:=re.match(r'(##+) (.*)',l):k=m[2];pai=k;D.setdefault(k,'')
        elif m:=re.match(r'\*\*([^*]+)\*\*$',l):k=pai+'/'+m[1];D.setdefault(k,'')
        elif k:D[k]+=l+'\n'
    return D
FONTES={'design':le('docs/design.md',TROCAS),'landing':le('landing/README.md')};usados=set()
def puxa(nome):
    f,_,n=nome.rpartition(': ') if nome.startswith('landing: ') else ('design','',nome)
    n,_,parte=n.partition('#');assert n in FONTES[f],f'{n!r} não existe em {f}';usados.add(n)
    B=[]
    for t,c in pedacos(FONTES[f][n]):
        if t in('p','ul','ol'):c=[p for x in c if (p:=publica(x))]
        if t=='tab':c=[[publica(x) if x else '' for x in l] for l in c]
        if t=='ul':c=[x for x in c if not re.match(r'\d\d · ',x)]
        if c:B.append((t,c))
    if parte=='sem tabela':B=[b for b in B if b[0]!='tab']
    elif parte:
        q=next(i for i,(t,_) in enumerate(B) if t=='tab')+1;B=B[:q-1] if parte=='1' else B[q:]
    return B

def hexa(h):return f'<button class="hx" data-cor="{h.lower()}" style="--s:{h.lower()}"><i></i>{h.lower()}</button>'
def linha(t):
    t=E(t,quote=False);t=re.sub(r'`([^`]+)`',r'<code>\1</code>',t);t=re.sub(r'\*\*([^*]+)\*\*',r'<b>\1</b>',t)
    return re.sub(r'#[0-9A-Fa-f]{6}\b',lambda m:hexa(m[0]),t)
def tabela(L,classe=''):
    c,*ls=L
    return f'<div class="tb-r {classe}"><table role="table"><thead role="rowgroup"><tr role="row">'+''.join(f'<th role="columnheader" scope="col">{linha(x)}</th>' for x in c)+'</tr></thead><tbody role="rowgroup">'+''.join('<tr role="row">'+''.join(f'<{"th scope=row role=rowheader" if i==0 else "td role=cell"} data-th="{E(re.sub("<[^>]+>","",c[i]))}">{x if x[:1]=="<" else linha(x)}</{"th" if i==0 else "td"}>' for i,x in enumerate(l))+'</tr>' for l in ls)+'</tbody></table></div>'
def corpo(B):
    o=''
    for t,c in B:
        if t[0]=='@':n,*a=t[1:].split();o+=PECA[n](a,c)
        elif t=='tab':o+=tabela(c)
        elif t=='p':o+=''.join(f'<p>{linha(x)}</p>' for x in c)
        else:o+=f'<{t}>'+''.join(f'<li>{linha(x)}</li>' for x in c)+f'</{t}>'
    return o

# ---- ícones
IC=duotone.junta();DT=curto(IC['icones']);INFO={i['id']:i for i in json.load(open('doc_icones.json'))}
NOMES=dict(re.findall(r"Duotone\.(\w+) => '([^']+)'",open(R+'app/lib/base/icones/nomes.dart').read()))
for n in DT:
    if n not in INFO:print('aviso: falta descrever em doc_icones.json:',n);INFO[n]={'nome':NOMES.get(n,n),'exemplos':'','gesto':''}
ORDEM=sorted(DT,key=lambda n:slug(INFO[n]['nome']))
d=lambda n:duo(DT,n)
tons=lambda n:' / '.join(duotone.nome_tom(m,n).strip('{}') for m in('claro','noturno'))
par=lambda n:f'<span class="par2"><i class="claro">{d(n)}</i><i class="noturno">{d(n)}</i></span>'
def cheio(n):
    s=open(R+f'docs/icones/preenchidos/{n}.svg').read();return '<svg class="ch" viewBox="0 0 26 26" fill="none" aria-hidden="true">'+''.join(re.sub(r' id="[^"]*"| (?:fill|stroke)="[^"]*"','',t).replace('<path','<path class="'+('fu' if 'stroke=' in t else '')+'"') for t in re.findall(r'<path[^>]*>',s))+'</svg>'
PIN='<svg viewBox="0 0 13 13" fill="none" stroke="currentColor" stroke-linecap="round" aria-hidden="true"><path stroke="none" fill="currentColor" d="M5.14 1.9H7.85L7.42 4.72 8.99 6.29C9.13 6.42 9.21 6.61 9.21 6.8V7.05H3.79V6.8C3.79 6.61 3.87 6.42 4.01 6.29L5.58 4.72Z"/><path stroke-width="1.08" d="M4.6 1.9H8.39"/><path stroke-width="1.25" d="M6.5 7.04V11.1"/></svg>'
CLIMA=re.sub(r'<svg','<svg class="clima" aria-hidden="true"',open('padroes/clima.svg').read().strip(),count=1)

# ---- exemplares
def dias():
    cel=''.join(f'<button data-d="{n}" aria-label="{n} de dezembro"'+(' disabled' if n<19 else '')+(' class="hj"' if n==19 else '')+f' aria-pressed="{"true" if n==20 else "false"}"'+(' style="grid-column:3"' if n==1 else '')+f'>{n}</button>' for n in range(1,32))
    return f'<div class="mes"><b>dezembro de 2026</b><span class="gc par"><button aria-label="Mês anterior">{svg("chevron-left")}</button><button aria-label="Próximo mês">{svg("chevron-right")}</button></span></div><div class="sem" aria-hidden="true">'+''.join(f'<span>{x}</span>' for x in 'dom seg ter qua qui sex sáb'.split())+f'</div><div class="dias" role="group" aria-label="Dias de dezembro">{cel}</div>'
def hora():return f'<div data-hora><div class="pas"><button data-passo="-15" aria-label="15 minutos antes">{svg("minus")}</button><output>09:00</output><button data-passo="15" aria-label="15 minutos depois">{svg("plus")}</button></div><div class="gc" data-um role="group" aria-label="Atalhos de hora">'+''.join(f'<button aria-pressed="{"true" if i==0 else "false"}">{h}</button>' for i,h in enumerate('09:00 14:00 18:00 20:00'.split()))+'</div></div>'
def campos(ab):
    at='<div class="gc" data-um role="group" aria-label="Atalhos de dia">'+''.join(f'<button data-vai="{n}" aria-pressed="{"true" if n==20 else "false"}">{t}</button>' for t,n in(('Hoje',19),('Amanhã',20),('Segunda',21),('Em 7 dias',26)))+'</div>'
    dentro={'dia':f'<div class="ab-in" data-dia>{at}{dias()}</div>','hora':f'<div class="ab-in">{hora()}</div>'}
    L=[('dia','calendar','Dia','Amanhã'),('hora','clock','Hora','09:00'),('','bell','Avisar','10 min antes'),('','repeat','Repetir','Nunca'),('','map-pin','Local','Nenhum'),('','file','Nota ligada','Nenhuma')]
    return '<div class="cps">'+''.join(f'<div class="cp{" ab" if k and k==ab else ""}"><button'+(f' aria-expanded="{"true" if k==ab else "false"}"' if k else '')+f'>{svg(i)}<b>{r}</b><span'+(' class="nd"' if v[:2] in('Nu','Ne') else '')+f'>{v}</span>{svg("chevron-down")}</button>'+(f'<div class="ab-fora">{dentro[k]}</div>' if k else '')+'</div>' for k,i,r,v in L)+'</div>'
def teclado():
    t=lambda x,c='':f'<i{c and f" class={c}"}>{x}</i>'
    fs=[''.join(map(t,'qwertyuiop')),''.join(map(t,'asdfghjkl')),t(svg('arrow-big-up'),'l1')+''.join(map(t,'zxcvbnm'))+t(svg('delete'),'l1'),t('123','l2')+t('','l3')+t(svg('corner-down-left'),'l2')]
    return '<div class="tec" role="img" aria-label="Teclado em português">'+''.join(f'<div>{f}</div>' for f in fs)+f'<div class="fim-t">{svg("smile")}{svg("mic")}</div></div>'
MODELO={}
for b in re.split(r'^=== ',open('doc_pecas.html').read(),flags=re.M)[1:]:
    c,_,h=b.partition('\n');n,_,r=c.partition('|');MODELO[n.strip()]=(r.strip(),h.strip())
def exemplar(n,modo='claro'):
    foto,nome,tema=('../img/coruja.webp','Gabriel','Claro') if modo=='claro' else('../img/coelho.webp','Antony','Escuro')
    h=MODELO[n][1].replace('{eu}',eu(foto,nome)).replace('{foto}',foto).replace('{nome}',nome).replace('{tema}',tema).replace('{pin}',PIN).replace('{d:praia}',CLIMA)
    h=h.replace('{dias}',dias()).replace('{hora}',hora()).replace('{teclado}',teclado())
    h=re.sub(r'\{campos:(\w*)\}',lambda m:campos(m[1]),h)
    return re.sub(r'\{([idp]):([\w-]+)\}',lambda m:{'i':svg,'d':d,'p':cheio}[m[1]](m[2]),h)
eu=lambda foto,nome:f'<span class="pl eu"><img src="{foto}" alt="" loading="lazy">{nome}</span>'
vistos=set()
def dois(a,_):
    vistos.update(a);pn=lambda m,t:f'<div class="pn {m}" role="group" aria-label="{t}"><b class="pn-t">{t}</b>'+''.join(f'<div class="ex"><span class="ex-t">{MODELO[n][0]}</span>{exemplar(n,m)}</div>' for n in a)+'</div>'
    return f'<div class="dois">{pn("claro","Claro")}{pn("noturno","Noturno")}</div>'
def peca(a,_):vistos.add(a[0]);return f'<div class="so claro-auto">{exemplar(a[0])}</div>'
def pilula(m):
    c,i,t=m[1].split(' ',2);return f'<span class="pl duo {c}">{d(i)}{E(t)}</span>'
def topo(dia,data,ic,frases,botao=''):
    fr=''.join('<p>'+re.sub(r'\[([^\]]+)\]',pilula,E(f)).replace('@eu',eu('../img/coruja.webp','Gabriel'))+'</p>' for f in frases)
    return f'<div class="data"><b>{dia}</b>{ic}<span>{data} de dezembro<br>2026</span></div><div class="fr">{fr}</div>{botao}'
def casos(_,L):
    T=dict(re.findall(r'^- (\d\d) · (.*?)(?: · novo)?$',FONTES['design']['Casos do cabeçalho'],re.M));o='';Ns=[]
    for l in L:
        n,dia,data,ic,*fr,b=[x.strip() for x in l.split(' | ')];i,_,t=b.partition(' ');Ns.append(n)
        o+=f'<figure><figcaption>{n} · {T[n]}</figcaption><div class="u"><div class="noir caso">'+topo(dia,data,d(ic),fr,f'<span class="bt-c">{svg(i)}{t}</span>')+'</div></div></figure>'
    assert Ns==list(T),'os casos do cabeçalho mudaram em design.md';return f'<div class="casos">{o}</div>'
def padroes(_,__):
    ag=[('14:00','pessoal','Revisar notas da semana'),('15:30','projetos','Atualizar o briefing'),('17:00','ideias','Organizar ideias do projeto'),('18:30','agenda','Planejar a próxima semana'),('19:30','feedback','Enviar feedback do design'),('20:15','leitura','Ler 20 páginas antes de dormir'),('21:00','referencias','Separar fotos pro site')]
    frase=topo('Sáb','19',CLIMA,['Boa tarde, @eu','Hoje são @7','O próximo é às @14']).replace('@7',f'<span class="pl">{svg("list-checks")}7 lembretes</span>').replace('@14',f'<span class="pl laranja">{svg("clock")}14:00</span>')
    tela='<div class="tl-p claro"><i class="alca"></i><div class="tl-c"><b>Agenda de hoje</b><span class="gc alt"><i class="corre"></i><u>'+svg('list-checks')+'</u><u>'+svg('file-text')+f'</u></span></div><div class="bus">{svg("search")}<span>Buscar notas e lembretes</span></div>'+''.join(f'<div class="ita"><span>{h}</span>{d(i)}<b>{t}</b><i class="cx"></i></div>' for h,i,t in ag)+f'<div class="lin sep"><i class="rdo">{svg("calendar-days")}</i><i class="mais">{svg("plus")}</i><i class="rdo eu"><img src="../img/coruja.webp" alt="" loading="lazy"></i></div></div>'
    return '<div class="pads">'+''.join(f'<figure><figcaption>{t}</figcaption><div class="u"><div class="noir so-p" style="--pad:url(padroes/{a}.svg)"></div></div><div class="u"><div class="noir tl" style="--pad:url(padroes/{a}.svg)" role="img" aria-label="Início com o padrão {t.lower()}"><div class="st"><b>9:41</b></div>{frase}{tela}</div></div></figure>' for t,a in(('Estrelas','estrelas'),('Geométrico','geometrico'),('Pontos','pontos')))+'</div>'

# ---- fundamentos
def raios(_,__):
    O=dict((l[0],l[2]) for l in next(c for t,c in pedacos(FONTES['design']['Raios, cantos e espaços']) if t=='tab')[1:])
    return '<div class="raios">'+''.join(f'<div><i style="border-radius:{TK["numeros"][k]}px"></i><b>{k} · {TK["numeros"][k]}</b><span>{o}</span></div>' for k,o in O.items())+'</div>'
def cantos(_,__):
    # a curva contínua do iOS: o canto começa antes e termina depois do arco
    def q(r,s,l=120):
        from math import sin,cos,tan,radians,sqrt
        p=min((1+s)*r,l/2);A=90*(1-s);arc=sin(radians(A/2))*r*sqrt(2);al=(90-A)/2;c3=r*tan(radians(al/2));b=45*s;c=c3*cos(radians(b));dd=c*tan(radians(b));bb=(p-arc-c-dd)/3;a=2*bb
        k=lambda *v:' '.join(f'{x:.2f}' for x in v)
        return f'M{k(l-p,0)}c{k(a,0,a+bb,0,a+bb+c,dd)}a{k(r,r)} 0 0 1 {k(arc,arc)}c{k(dd,c,dd,bb+c,dd,a+bb+c)}L{k(l,l-p)}c{k(0,a,0,a+bb,-dd,a+bb+c)}a{k(r,r)} 0 0 1 {k(-arc,arc)}c{k(-c,dd,-bb-c,dd,-a-bb-c,dd)}L{k(p,l)}c{k(-a,0,-a-bb,0,-a-bb-c,-dd)}a{k(r,r)} 0 0 1 {k(-arc,-arc)}c{k(-dd,-c,-dd,-bb-c,-dd,-a-bb-c)}L{k(0,p)}c{k(0,-a,0,-a-bb,dd,-a-bb-c)}a{k(r,r)} 0 0 1 {k(arc,-arc)}c{k(c,-dd,bb+c,-dd,a+bb+c,-dd)}Z'
    return '<div class="cant">'+''.join(f'<figure><svg viewBox="0 0 120 120" aria-hidden="true"><path d="{q(36,s)}"/></svg><figcaption>{t}</figcaption></figure>' for s,t in((0,'Sem · 0%'),(.6,'Com · 60%')))+f'<figure><svg viewBox="78 -2 44 44" aria-hidden="true"><path class="c60" d="{q(36,.6)}"/><path class="c0" d="{q(36,0)}"/></svg><figcaption>O canto de perto. A linha é sem suavização</figcaption></figure></div>'
def familia(_,__):return '<div class="fami"><b aria-hidden="true">Aa</b><dl>'+''.join(f'<div><dt style="font-weight:{p}">{n}</dt><dd>{u}</dd></div>' for n,p,u in(('Bold',700,'Dia, título de tela e de painel'),('SemiBold',600,'Título de nota, item, botão'),('Medium',500,'Corpo e apoio')))+'</dl></div>'
def escala(_,L):
    X={a:(b,c) for a,b,c in(l.split(' | ') for l in L)};P={'Bold':700,'SemiBold':600,'Medium':500,'Regular':400};o=''
    for t in TK['texto']:
        if t['fonte']!='Google Sans Flex':continue
        e,u=X.pop(t['nome']);o+=f'<div><p style="font-size:{t["tamanho"]}px;font-weight:{P[t["peso"]]};line-height:{t["linha_pct"]/100:g};letter-spacing:{t["espaco_letra_pct"]/100:g}em">{e}</p><div><b>{t["nome"]}</b><span>{t["peso"]} {t["tamanho"]} · linha {t["linha_pct"]:g}%</span><span>{u}</span></div></div>'
    assert not X,X;return f'<div class="esc-t">{o}</div>'
def paleta(_,__):
    lum=lambda h:sum(k*((c/12.92) if c<=.03928 else ((c+.055)/1.055)**2.4) for k,c in zip((.2126,.7152,.0722),(int(h[i:i+2],16)/255 for i in(1,3,5))))
    G={}
    for k,h in PAL.items():G.setdefault(k.split('/')[0],[]).append((k,h))
    def tom(k,h):
        l=lum(h);v=[('preto',(l+.05)/.05,'#000'),('branco',1.05/(l+.05),'#fff')];s=lambda r:'AAA' if r>=7 else 'AA' if r>=4.5 else 'não'
        return f'<button class="tom" data-cor="{h}" aria-label="{k}, {h}. Copiar"><span style="background:{h}">'+''.join(f'<i style="color:{c}">{f"{r:.1f}".replace(".",",")} {s(r)}</i>' for n,r,c in v)+f'</span><b>{k}</b><small>{h}</small><small>rgb({", ".join(str(int(h[i:i+2],16)) for i in(1,3,5))})</small></button>'
    PT=dict(red='Vermelho',orange='Laranja',yellow='Amarelo',green='Verde',mint='Menta',teal='Verde-azulado',cyan='Ciano',blue='Azul',indigo='Índigo',purple='Roxo',neutral='Neutro')
    return '<div class="palt">'+''.join(f'<details{" open" if i<1 else ""}><summary><b>{PT[g]}</b><span class="fita" aria-hidden="true">'+''.join(f'<i style="background:{h}"></i>' for _,h in t)+f'</span>{svg("chevron-down")}</summary><div class="tons">'+''.join(tom(*x) for x in t)+'</div></details>' for i,(g,t) in enumerate(G.items()))+'</div>'

# ---- ícones: biblioteca, teste, grade
def biblioteca(_,__):
    b=lambda n,i:f'<button class="ic" data-n="{n}" data-t="{E(" ".join([n,i["nome"],i["exemplos"],i["gesto"]]))}">{par(n)}<b>{i["nome"]}</b><small>{tons(n)}</small>'+(f'<span>{i["exemplos"]}</span>' if i['exemplos'] else '')+(f'<em>{i["gesto"]}</em>' if i['gesto'] else '')+'</button>'
    return f'<div class="acha"><label>{svg("search")}<input type="search" id="acha" autocomplete="off" placeholder="Buscar por nome ou palavra" aria-label="Buscar ícone por nome ou palavra"></label><button class="bt-d" id="todos">Animar os que aparecem</button><output id="conta" aria-live="polite">{len(DT)} ícones</output></div><div class="ics" id="ics">'+''.join(b(n,INFO[n]) for n in ORDEM)+'</div><p class="nada" id="nada" hidden>Nenhum ícone com essa palavra.</p>'
def testador(_,__):return '<div class="teste"><input id="frase" type="text" maxlength="60" autocomplete="off" aria-label="Escreva um lembrete pra ver o ícone" placeholder="Levar o gato no veterinário"><div id="saiu" aria-live="polite"></div></div><div class="sug" role="group" aria-label="Exemplos">'+''.join(f'<button>{x}</button>' for x in('Remédio do gato','Comprar panetone pro Natal','Ligar pra vó','Pagar o boleto','Regar as plantas','Revisar isso aí'))+'</div>'
def grade(_,__):
    g='<g class="gr1">'+''.join(f'<path d="M{i} 0V24M0 {i}H24"/>' for i in range(0,25,2))+'</g><path class="gr2" d="M2 2H22V22H2Z"/>'
    return '<div class="grade">'+''.join(f'<figure><div>{d(n)}<svg viewBox="-.5 -.5 25 25" fill="none" aria-hidden="true">{g}</svg></div><figcaption>{t}</figcaption></figure>' for n,t in(('agenda','Quadrado · 18×18'),('referencias','Retrato · 13 a 14×19'),('projetos','Paisagem · 18×13,5'),('hora','Círculo · 19')))+'</div>'
def camadas(_,__):
    s=d('agenda');ps=re.findall(r'<path[^>]*/>',s);a=s[:s.index('<path')];g=lambda c:a.replace('data-ic="agenda"','')+''.join(p for p in ps if c(p))+'</svg>'
    return '<div class="grade cam">'+''.join(f'<figure><div>{x}</div><figcaption>{t}</figcaption></figure>' for x,t in((g(lambda p:'c1' in p),'Base'),(g(lambda p:'c2' in p),'Apoio'),(g(lambda p:'class' not in p),'Detalhe'),(s,'As três juntas')))+'</div>'
def cores_icones(_,__):return tabela([['Ícone','Nome','Tom no claro','Tom no noturno','Uso']]+[[par(n),i['nome'],*tons(n).split(' / '),i['uso']] for n,i in INFO.items() if 'uso' in i])
def cores_landing(_,__):return tabela([['Onde','Claro','Noturno']]+[[k.replace('/',': '),v['claro'],v['noturno']] for k,v in LAND.items()],'tl2')

# ---- movimento
CURVA={'entra':'cubic-bezier(.2,0,0,1)','sai':'cubic-bezier(.55,.055,.675,.19)','salta':'cubic-bezier(.175,.885,.32,1.275)'}
def bez(p,q,x):
    a,b=0,1
    for _ in range(40):
        s=(a+b)/2;X=3*(1-s)**2*s*p[0]+3*(1-s)*s*s*q[0]+s**3
        if X<x:a=s
        else:b=s
    return 3*(1-s)**2*s*p[1]+3*(1-s)*s*s*q[1]+s**3
def anda(t):  # easeInOutCubicEmphasized do Flutter: duas curvas que se encontram em (.166666, .4)
    mx,my=.166666,.4
    if t<mx:return bez((.05/mx,0),(.133333/mx,.06/my),t/mx)*my
    return bez(((.208333-mx)/(1-mx),(.82-my)/(1-my)),((.25-mx)/(1-mx),1),(t-mx)/(1-mx))*(1-my)+my
CURVA['anda']='linear('+','.join(f'{anda(i/40):.3f}' for i in range(41))+')'
def mola(k,c,n=48):  # massa 1. Devolve a curva e quanto dura até parar
    from math import exp,sqrt,cos,sin
    w=sqrt(k);z=c/(2*w);T=6.5/(z*w);wd=w*sqrt(max(1e-9,1-z*z));f=lambda t:1-exp(-z*w*t)*(cos(wd*t)+z*w/wd*sin(wd*t))
    return 'linear('+','.join(f'{f(T*i/n):.3f}' for i in range(n))+',1)',round(T*1000)
def movimento(_,__):
    c,*L=next(x for t,x in puxa('Movimento') if t=='tab');o=[c+['Ver']]
    for n,v,p in L:
        k=n.replace('Curva ','')
        if n[:5]=='Curva':assert k in CURVA,k;a=f'data-c="{k}"'
        else:a=f'data-ms="{round(float(re.match(r"[\d,]+",v)[0].replace(",","."))*1000)}"'
        o.append([n,v,p,f'<button class="ver" {a} aria-label="Ver {n}"><i></i></button>'])
    return tabela(o,'mov')
def demos(_,__):
    ls=lambda *x:''.join(f'<div class="ita"><span>{h}</span>{d(i)}<b>{t}</b></div>' for h,i,t in x)
    return '<div class="demos">'+''.join(f'<figure><figcaption><b>{t}</b><span>{s}</span></figcaption><div class="pal claro" id="{i}">{h}</div><button class="bt-d" data-demo="{i}">{b}</button></figure>' for i,t,s,b,h in(
     ('d-painel','Abrir painel','Sobe de baixo, com a tela de trás menor','Abrir',f'<div class="tr"><b>Agenda de hoje</b>{ls(("14:00","pessoal","Revisar notas"),("15:30","projetos","Atualizar o briefing"))}</div><div class="fo"><i class="alca"></i><b>Atualizar o briefing</b><span>15:30 · 19 de dezembro</span></div>'),
     ('d-dia','Trocar de dia','A lista entra do lado pra onde o dia andou','Próximo dia','<div class="dd"><b>Agenda de sexta</b></div><div class="lst">'+ls(('09:00','telefone','Ligar pra Ana'),('14:30','saude','Dentista'),('19:00','treino','Academia'))+'</div>'),
     ('d-frase','Frase do cabeçalho','Cada linha sobe e a nova vem de baixo','Mudar o assunto','<div class="noir"><div class="fr"></div></div>')))+'</div><p class="calmo">Seu aparelho está com “reduzir movimento” ligado, então aqui tudo troca sem animação.</p>'
def marca(_,__):
    f=lambda a,t,c='':f'<figure class="{c}"><figcaption>{t}</figcaption><img src="marca/{a}.svg" alt="{t}"></figure>'
    return '<div class="mrc">'+f('icone_do_app_claro','Ícone no claro')+f('icone_do_app_escuro','Ícone no escuro')+f('simbolo','Símbolo solto')+f('logo_no_claro','Logo no claro','lg1')+f('logo_no_escuro','Logo no escuro','lg1 esc')+'</div>'
PECA={f.__name__:f for f in(dois,peca,casos,padroes,raios,cantos,familia,escala,paleta,biblioteca,testador,grade,camadas,cores_icones,cores_landing,movimento,demos,marca)}

# ---- monta: # é seção, ## é cartão, ### é subtítulo dentro do cartão
T=re.sub(r'<!--.*?-->','',open('doc.md').read(),flags=re.S).replace('@n_icones@',str(len(DT)))
SEC=[];corpo_h=''
for n,s in enumerate(re.split(r'^# ',T,flags=re.M)[1:],1):
    nome,_,s=s.partition('\n');i=slug(nome);SEC.append((i,nome));lead,*cs=re.split(r'^## ',s,flags=re.M)
    def monta(t):
        o=''
        for p in re.split(r'^(<- .*)$',t,flags=re.M):o+=corpo(puxa(p[3:].strip()) if p[:3]=='<- ' else pedacos(p))
        return o
    L=f'<header><h2>{nome}</h2>'
    m=re.match(r'\s*<- (.+)',lead);solto=''
    if m or not cs:solto=monta(lead)
    else:L+=corpo(pedacos(lead))
    o=''
    for c in cs:
        cab,_,b=c.partition('\n');t,_,f=cab.partition(' <- ');o+=f'<section class="ct" id="{i}-{slug(t)}"><h3>{t}</h3>'+(corpo(puxa(f)) if f else '')
        for j,x in enumerate(re.split(r'^### ',b,flags=re.M)):
            if j:cab,_,x=x.partition('\n');t,_,f=cab.partition(' <- ');o+=f'<h4>{t}</h4>'+(corpo(puxa(f)) if f else '')
            o+=monta(x)
        o+='</section>'
    corpo_h+=f'<section class="sc" id="{i}">{L}</header>'+(f'<div class="ct">{solto}</div>' if solto else '')+o+'</section>'

# ---- conferências: nada de design.md some calado, e as cores do texto são as dos tokens
if s:=set(FONTES['design'])-usados-OMITE:raise SystemExit(f'design.md tem parte nova sem lugar em doc.md: {sorted(s)}')
if s:=set(MODELO)-vistos:raise SystemExit(f'exemplar sem uso: {s}')
for l in re.findall(r'^\| ([\w/-]+) \| (#\w{6}) \| (#\w{6}) \|',FONTES['design']['Cores por tema'],re.M):
    v=[cor(val(TK['temas'][m][l[0]])).lower() for m in('claro','noturno')];assert v==[l[1].lower(),l[2].lower()],f'{l[0]}: design.md {l[1:]}, tokens {v}'
v=open('viva.html').read();LOGO=re.search(r'<nav id="nav"><a class="lg"[^>]*>(.*?)</a>',v,re.S)[1]
var=lambda m:''.join(f'--{slug(k)}:{cor(val(x)).lower()};' for k,x in TK['temas'][m].items() if not k.startswith('categoria/'))
lan=lambda m:''.join(f'--l-{slug(k)}:{x[m]};' for k,x in LAND.items())
pal=''.join(f'--{slug(k)}:{h};' for k,h in PAL.items())
css=f':root{{{pal}{lan("claro")}}}.noite{{{lan("noturno")}}}.claro,.claro-auto{{{var("claro")}}}.noturno,.noite .claro-auto{{{var("noturno")}}}\n'+open('rolagem.css').read()+open('duotone.css').read().split('.campo .ico')[0]+open('doc.css').read()
mp,mpd=mola(260,32)
cz=lambda o:json.dumps(o,ensure_ascii=False,separators=(',',':'))
js=open('duotone.js').read().replace('/*DUOTONE*/',cz(DT)).replace('/*PISTAS*/',cz(IC['pistas']))
js=js[:js.index('// nas telas:')]
js=open('doc.js').read().replace('/*DUO*/',js).replace('/*ROLAGEM*/',open('rolagem.js').read().replace('if(rod)para();','')).replace('/*CURVAS*/',cz(CURVA)).replace('/*MOLA*/',cz([mp,mpd])).replace('/*NOMES*/',cz({n:INFO[n]['nome'] for n in DT}))
corpo_h=corpo_h.replace('</ul><ul>','')
h=open('doc.html').read()
for a,b in(('CSS',css),('JS',js),('LOGO',LOGO),('LUA',svg('moon').replace('<svg','<svg class="lu"',1)+svg('sun').replace('<svg','<svg class="so"',1)),('VOLTA',svg('arrow-left')),('INDICE',''.join(f'<a href="#{i}">{n}</a>' for i,n in SEC)),('CORPO',corpo_h)):
    assert f'<!--{a}-->' in h,a;h=h.replace(f'<!--{a}-->',b)
ruim=re.findall(r'.{30}(?:iPhone|figma\.com|[A-Z]:\\|localhost|provisóri).{20}|.{30}\{[idp]:.{20}',re.sub(r'<style>.*?</style>','',h,flags=re.S));assert not ruim,ruim
os.makedirs(S,exist_ok=True)
for p,o in(('padroes','padroes/'),('marca',R+'docs/marca/')):
    os.makedirs(S+p,exist_ok=True)
    for a in os.listdir(o):
        if a!='clima.svg':shutil.copyfile(o+a,f'{S}{p}/{a}')
open(S+'index.html','w').write(h)
print(f'{len(SEC)} seções, {len(DT)} ícones, {len(h)//1024} KB. Ficou de fora, por ser interno:');print(*('  - '+x for x in fora),sep='\n')
