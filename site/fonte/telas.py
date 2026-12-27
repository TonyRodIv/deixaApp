import io
def open(p,m='r'):return io.open(p,m,encoding='utf-8',newline='\n' if 'w' in m else None)
import glob,json,base64,re
D='telas-figma/'
def ler(f):
    s=open(f).read().strip()
    try:
        if s[0] in '"{': 
            v=json.loads(s);return json.loads(v) if isinstance(v,str) else v
    except Exception: pass
    s=s.strip('"');n,z=s.split('|',1);b=base64.b64decode(z+'='*(-len(z)%4));C=[b[i]*256+b[i+1] for i in range(0,len(b)-1,2)]
    T=[chr(i) for i in range(128)];p=T[C[0]];o=[p]
    for c in C[1:]:
        if c<len(T):e=T[c]
        elif c==len(T):e=p+p[0]
        else:break
        o.append(e)
        if len(T)<65536:T.append(p+e[0])
        p=e
    return json.loads(''.join(o)[:int(n)])
Tl={}
for f in glob.glob(D+'toolu_*.txt'):
    s=open(f).read(120)
    if not(re.match(r'"?\d+\|A',s) or '"P"' in s or '\\"P\\"' in s):continue
    try:d=ler(f)
    except Exception as e:print(f,e);continue
    for k,v in d['T'].items():Tl[k]=(v,d['P'])
print(sorted(Tl))
# versão escura de cada tela: a mesma árvore, com as cores lidas do tema escuro do Figma
import copy
ES=json.load(open('escuro.json'))['T'];ES.update(json.load(open('escurow.json')));perd=[]
def escurece(n,D,k,p=''):
    d=D.get(p)
    if d:
        if 'c' in d:n['c']=d['c']
        if 's' in d:
            if n['t']!='TE':perd.append(k+p)
            elif len(d['s'])==len(n['s']):
                for a,b in zip(n['s'],d['s']):
                    if b:a[3]=b
            else:
                for a in n['s']:a[3]=d['s'][0]
        if 'f' in d:
            v=[x if not(isinstance(x,list) and x[0]=='I') else next(y for y in n['f'] if isinstance(y,list) and y[0]=='I') for x in d['f']]
            if v:n['f']=v
            else:n.pop('f',0)
        if 'w' in d and d['w']:
            if 'l' in n:n['l'][0]=d['w']
            elif 'q' in n:n['q'][0]=d['w']
            elif 'w' in n:n['w'][0]=d['w']
            else:perd.append(k+p+' traço')
        if 'o' in d:n['o']=d['o']
    for i,c in enumerate(n.get('h',[])):escurece(c,D,k,f'{p}.{i}')
def quem(n):
    if n['t']=='TE':
        for q in n['s']:q[0]=q[0].replace('Gabriel','Alice').replace('gabriel@','alice@')
    for c in n.get('h',[]):
        quem(c)
        # Alice é mais curto que Gabriel: a pílula do nome encolhe junto
        if n.get('n','').startswith('Pílula') and c['t']=='TE' and c['s'][0][0]=='Alice':
            d=round(31*c['s'][0][1]/28,1)
            for x in(n,c):x['b'][2]=round(x['b'][2]-d,1)
for k in list(Tl):
    if ES.get(k) or 'Gabriel' in json.dumps(Tl[k][0]):
        v,P=Tl[k];v=copy.deepcopy(v);escurece(v,ES.get(k,{}),k);quem(v);Tl['e_'+k]=(v,list(P))
print('escuras',len([k for k in Tl if k[:2]=='e_']),'perdidos',perd[:12],len(perd))
# imagens
for a,n in(('*','gatos'),):pass
import subprocess
# a nota com capa conta a mesma história da nota com foto
def troca(n,p=''):
    if n['t']=='TE':
        x=n['s'][0][0];m={'Pasta no Drive':'Pasta privada','Numa pasta só sua':'Numa pasta privada','O app cria a pasta Deixa no seu Drive':'O app só acessa ela, nada mais do Drive'}
        if x in m:n['s'][0][0]=m[x];n['z']='W'
        elif x=='Deixa' and 'Pasta' in p:n['s'][0][0]='Só do Deixa';n['b'][0]-=44;n['b'][2]=85;print('drive ok')
    for c in n.get('h',[]):troca(c,p+n.get('n',''))
for k in('sinc','conta','e_sinc','e_conta'):troca(Tl[k][0])
import copy
# busca por palavra parecida
BM={'briefing':'médico','Atualizar o briefing':'Consulta com a doutora Lia','15:30':'14:00','Briefing do site':'Exames de rotina','Páginas, prazos e quem aprova.':'Levar os resultados do ano passado.'}
def achar(n,nome):
    if n.get('n','')==nome:return n
    for c in n.get('h',[]):
        r=achar(c,nome)
        if r:return r
for E in('','e_'):
    bt,bp=Tl[E+'busca'];ft,fp=Tl[E+'feito'];pes=copy.deepcopy(achar(ft,'Pasta · Pessoal'));print('pessoal',bool(pes))
    def rei(n):
        for k in('p',):
            if k in n:
                nv=[]
                for i in n[k]:bp.append(fp[i]);nv.append(len(bp)-1)
                n[k]=nv
        if 'l' in n:
            nv=[]
            for i in n['l'][2]:bp.append(fp[i]);nv.append(len(bp)-1)
            n['l'][2]=nv
        for c in n.get('h',[]):rei(c)
    rei(pes)
    def bus(n):
        if n['t']=='TE' and n['s'][0][0] in BM:n['s'][0][0]=BM[n['s'][0][0]]
        if n.get('n')=='Cursor':n['b'][0]=122
        if re.search('Projetos$',n.get('n','')) and n['b'][2]==24:n['h']=copy.deepcopy(pes['h']);n['n']='Pessoal';print('ícone');return
        for c in n.get('h',[]):bus(c)
    bus(bt)
for E in('','e_'):
    for n in list(Tl[E+'capa'][0]['h']):
        if n['t']=='TE':
            if n['s'][0][1]>20:n['s'][0][0]='Fim de tarde na praia';n['b'][3]=38
            else:
                n['b'][1]-=38;n['b'][3]=60;n['s'][0][0]='Fomos ver o mar antes de escurecer. O quiosque ainda estava aberto, como sempre.'
                q=copy.deepcopy(n);q['b'][1]+=76;q['b'][3]=30;q['s'][0][0]='Voltar lá na lua cheia e levar a câmera boa.';Tl[E+'capa'][0]['h'].append(q)
# ícones duotone: o desenho vem de docs/icones, e o de cada lembrete segue o texto dele, como no app
TROCA_TEXTO={'Organizar ideias do projeto':'Pagar a conta de luz','Organizar ideias':'Pagar a luz','Planejar a próxima semana':'Buscar o bolo da Lara','Enviar feedback do design':'Jantar na casa da vó','Separar fotos pro site':'Tirar o lixo'}
POR_TEXTO={'agenda':'Revisar notas da semana|Revisão semanal|Reservar a sala de sexta','dinheiro':'Pagar a conta de luz|Pagar a luz|Pagar o condomínio','aniversario':'Buscar o bolo da Lara|Ideias pra festa da Lara','comida':'Jantar na casa da vó|Separar receitas|Testar a receita de pão|Salvar a receita','lixo':'Tirar o lixo','treino':'Correr no parque','leitura':'Escolher a capa do livro','saude':'Marcar o dentista|Consulta com a doutora Lia|Vacina dos gatos|Exames de rotina','documento':'Mandar o contrato|Pegar o crachá novo|Enviar a nota fiscal|Imprimir os contratos','checklist':'Revisar o texto da Bia','viagem':'Guardar fotos da viagem|Comprar as passagens','reuniao':'Reunião com Ana e Bruno','projetos':'Fechar o cronograma|Comentar o projeto da Bia','estudo':'Avaliar o curso de inglês','foto':'Separar fotos do evento','carro':'Levar o carro na oficina','pessoal':'Buscar as crianças','planta':'Regar as plantas','presente':'Pensar no presente do pai','onibus':'Ler no ônibus','local':'Guardar o endereço','telefone':'Ligar pra Ana'}
POR_TEXTO={t:i for i,l in POR_TEXTO.items() for t in l.split('|')}
NOME_ICONE={'Pessoal':'pessoal','Projetos':'projetos','Ideias':'ideias','Agenda':'agenda','Feedback':'feedback','Leitura':'leitura','Referências':'referencias','Nota':'nota','Hora':'hora','Lembrete':'lembrete','Manhã':'manha','Tarde':'tarde','Noite':'noite'}
DT=json.load(open('duotone.json'))['icones']
def desenho(i,modo,lado,P):
    h=[];c=DT[i][modo][1:].upper()
    for d,o,w in DT[i]['camadas']:
        P.append(d);n={'t':'VE','b':[0,0,lado,lado]}
        if w:n['l']=[c,w,[len(P)-1],'R']
        else:n['p']=[len(P)-1];n['f']=[c]
        if o<1:n['o']=o if modo=='claro' else {.3:.36,.5:.56}[o]
        h.append(n)
    return h
def textos(n):return [q[0] for q in n['s']] if n['t']=='TE' else [x for c in n.get('h',[]) for x in textos(c)]
usados={}
def icones(n,P,pais):
    if n['t']=='TE':
        for q in n['s']:q[0]=TROCA_TEXTO.get(q[0],q[0])
        return
    for c in n.get('h',[]):icones(c,P,pais+[n])
    velho=NOME_ICONE.get(n.get('n','').replace('Duotone/',''));b=n.get('b')
    if not velho or n['t']!='IN' or not b or abs(b[2]-b[3])>1 or not 18<=b[2]<=70:return
    if any('ic' in c for c in n['h']):return
    ts=next((t for a in reversed(pais[-4:]) if (t:=textos(a))),[]);ts=[t for t in ts if not re.match(r'\d\d:\d\d$',t)][:1]
    novo=POR_TEXTO.get(TROCA_TEXTO.get(ts[0],ts[0]),velho) if ts else velho
    cs=json.dumps(n['h']).upper();tem=[m for m in('claro','noturno') if DT[velho][m][1:].upper() in cs]
    if len(tem)!=1:print('sem tema certo',velho,ts,tem)
    modo=tem[0] if tem else 'claro'
    n['h']=desenho(novo,modo,b[2],P);n['ic']=(novo,b[2]/24);usados[novo,modo]=usados.get((novo,modo),0)+1
for v,P in Tl.values():icones(v,P,[])
print('ícones',sorted(usados.items()))
# pílulas sobre preto: duotone na cor do texto, com as medidas do app (PilulaNoir). Pra texto de 28: 8 antes do ícone, 32 de ícone, 6 até o texto e 12 no fim
NA_PILULA={'check':'feito','cal':'agenda','warn':'aviso','clock':'hora','rel':'hora','pin':'local','map-pin':'local','user':'pessoal','ppl':'reuniao','wifi-off':'internet','lista':'lembrete','rep':'repetir'}
NOIR={'1c1c1e','ffce8a','8ac2ff','a2e5b3','a0dbe5','ffa5a0'}
def tinta(i,c,escuro,lado,P,b):
    h=[]
    for d,o,w in DT[i]['camadas']:
        P.append(d);n={'t':'VE','b':[0,0,24,24]}
        if w:n['l']=[c,w,[len(P)-1],'R']
        else:n['p']=[len(P)-1];n['f']=[c]
        if o<1:n['o']={.3:.36,.5:.56}.get(o,o) if escuro and i!='lembrete' else o
        h.append(n)
    return{'t':'FR','n':'Duotone na pílula','b':b,'esc':lado/24,'h':h}
feitas={}
def pilulas(n,P,k):
    hs=n.get('h',[]);f=n.get('f');nm=n.get('n','')
    if f and isinstance(f[0],str) and f[0] in NOIR and len(hs)==2 and hs[1]['t']=='TE' and re.match(r'Lucide · |Badge · ',hs[0].get('n','')) and re.match(r'Pílula|Destaque|Chip/Frase|Local$|Pessoa$',nm):
        q,t=hs;s=t['s'][0];alto=n['b'][3]
        i='lembrete' if 'Tarefas' in nm else 'hora' if nm[:8]=='Destaque' else NA_PILULA[q['n'][9:]]
        if k in('atraso','e_atraso'):  # um lembrete só fala o nome dele, e a hora é que fica vermelha
            if i=='aviso':i='carro';s[0]='Levar o carro';t['b'][2]=LEVAR;n['f']=['1c1c1e'];s[3]='ffffff'
            elif i=='hora':n['f']=['ffa5a0'];s[3]='6b1914'
        if k in('offline','e_offline') and i=='internet':  # só aparece depois de 12 horas sem sincronizar
            i='hora';s[0]='Há 14 h';t['b'][2]=90;n['b'][0]=SEM_SINC+8;n['f']=['ffce8a'];s[3]='6b3f00'
        if nm in('Local','Pessoa'):l=22;x=13
        else:
            e=s[1]/28;l=32*e;x=8*e;t['b'][0]=round(46*e,2);n['b'][2]=round(t['b'][2]+58*e,2)
        hs[0]=tinta(i,s[3],n['f'][0]=='1c1c1e',l,P,[round(x,2),round((alto-l)/2,2),round(l,2),round(l,2)]);feitas[i]=feitas.get(i,0)+1
        return
    if k in('atraso','e_atraso') and n['t']=='TE' and n['s'][0][0]=='Levar o carro na oficina':n['s'][0][0]='Levar o carro'
    if k in('offline','e_offline') and n['t']=='TE' and n['s'][0][0]=='Você está':n['s'][0][0]='Sem sincronizar';n['b'][2]=SEM_SINC
    for c in hs:pilulas(c,P,k)
    # a linha e a frase crescem se a pílula nova for mais larga
    if nm in('Linha','Frase'):n['b'][2]=max(n['b'][2],*(c['b'][0]+c['b'][2] for c in hs))
LEVAR=168;SEM_SINC=235
# barra de baixo: fora do Início, o botão da esquerda é a casinha, neutro. No topo da nota, só ícone e "Sincronizado"
CASA=re.findall(r'<path d="([^"]+)"',open('icones/home.svg').read())
def dentro(n,nome):
    if n.get('n')==nome:yield n
    for c in n.get('h',[]):yield from dentro(c,nome)
for k in('calendario','e_calendario'):
    v,P=Tl[k];b,=dentro(v,'Botão · Calendário');c='f5f5f5' if k[0]=='e' else '111111';h=[]
    for d in CASA:P.append(d);h.append({'t':'VE','b':[0,0,24,24],'l':[c,2,[len(P)-1],'R']})
    b.update(n='Botão · Início',f=['1c1c1e' if k[0]=='e' else 'f2f2f0'],r=[18]*4,h=[{'t':'FR','n':'Lucide · home','b':[14,14,20,20],'esc':20/24,'h':h}])
SINC=88
for k in('capa','e_capa','foto','e_foto'):
    for s in dentro(Tl[k][0],'Nota/Sincronia'):
        t=s['h'][1];assert 'sincronizada' in t['s'][0][0];t['s'][0][0]='Sincronizado';t['b'][2]=SINC;s['b'][2]=24+SINC
        if 'foto' in k:s['b'][0]=(440-s['b'][2])/2
    for p in dentro(Tl[k][0],'Pílula · Sincronia'):p['b'][2]=38+SINC;p['b'][0]=(440-p['b'][2])/2
for k,(v,P) in Tl.items():pilulas(v,P,k)
# as frases do topo, iguais às do app: [texto novo, largura]
FRASE={'livre':{'Próximo só':('O próximo é',179)},'local':{'Próximo no':('Próximo em',177)},'feito':{'Hoje foram':('Você concluiu',205),'7 feitos':('7 hoje',75),'Planejar amanhã':('Ver amanhã',115)},'atraso':{'Passou':('Faltou',92)}}
def frases(n,T):
    hs=n.get('h',[])
    for c in hs:frases(c,T)
    if len(hs)==2 and hs[1]['t']=='TE' and hs[1]['s'][0][0] in T:
        t=hs[1];v,l=T[t['s'][0][0]];n['b'][2]+=l-t['b'][2];t['s'][0][0]=v;t['b'][2]=l
    if n.get('n')=='Linha' and hs[0]['t']=='TE' and hs[0]['s'][0][0] in T:
        t=hs[0];v,l=T[t['s'][0][0]];t['s'][0][0]=v;t['b'][2]=l;hs[1]['b'][0]=l+8
    if n.get('n') in('Linha','Frase'):n['b'][2]=max(n['b'][2],*(c['b'][0]+c['b'][2] for c in hs))
for k,T in FRASE.items():frases(Tl[k][0],T);frases(Tl['e_'+k][0],T)
# as estrelas do topo descem mais, com o mesmo fade no fim: o desenho é o do app
ESTRELAS,=re.findall(r'<path[^>]* d="([^"]+)"',open('../../app/assets/padroes/estrelas.svg').read());desceu=0
for k,(v,P) in Tl.items():
    for n in v.get('h',[]):
        if n['t']=='VE' and n['b'][2:]==[448,312]:n['b'][3]=468;P[n['p'][0]]='!'+ESTRELAS;n['f'][0][3]=[0,.3319,.695,-.2947,0,.6474];desceu+=1
print('estrelas',desceu)
print('pílulas',sorted(feitas.items()))
def grupo(n):
    for c in n.get('h',[]):
        if n['t']=='GR' and 'b' in c:c['b'][0]=round(c['b'][0]-n['_a'][0],2);c['b'][1]=round(c['b'][1]-n['_a'][1],2)
    for c in n.get('h',[]):
        if c['t']=='GR':c['_a']=[c['b'][0]+(n['_a'][0] if n['t']=='GR' else 0),c['b'][1]+(n['_a'][1] if n['t']=='GR' else 0)]
        grupo(c)
for v,_ in Tl.values():grupo(v)
N=[];NI={}
def cor(c):
    if '/' not in c:return'#'+c
    h,a=c.split('/');return'rgba(%d,%d,%d,%s)'%(int(h[:2],16),int(h[2:4],16),int(h[4:],16),a)
gid=[0]
GR={}
def grad(g):
    k=json.dumps(g)
    if k in GR:return GR[k]
    GR[k]=grad_(g);return GR[k]
def grad_(g):
    _,t,st,m,op=g;a,b,tx,c,d,ty=m;det=a*d-b*c;ia,ib,ic,id_=d/det,-b/det,-c/det,a/det;itx=-(ia*tx+ib*ty);ity=-(ic*tx+id_*ty);gid[0]+=1;i=f'fg{gid[0]}'
    s=''.join(f'<stop offset="{p}" stop-color="#{h}" stop-opacity="{round(o*op,3)}"/>' for p,h,o in st);M=' '.join(str(round(v,4)) for v in(ia,ic,ib,id_,itx,ity))
    return i,(f'<radialGradient id="{i}" cx=".5" cy=".5" r=".5" gradientTransform="matrix({M})">{s}</radialGradient>' if t=='R' else f'<linearGradient id="{i}" x1="0" y1=".5" x2="1" y2=".5" gradientTransform="matrix({M})">{s}</linearGradient>')
def pt(P,ids):
    for i in ids:
        d=P[i];yield (d[1:],' fill-rule="evenodd"') if d[0]=='!' else (d,'')
def vet(n,P):  # svg interno
    o='';f=n.get('f')
    if f:
        c=f[-1];
        if isinstance(c,list):
            if c[0]!='G':return None
            i,df=grad(c);o+=df;c=f'url(#{i})'
        else:c=cor(c)
        if n.get('r')=='c':o+=f'<ellipse cx="{n["b"][2]/2:g}" cy="{n["b"][3]/2:g}" rx="{n["b"][2]/2:g}" ry="{n["b"][3]/2:g}" fill="{c}"/>'
        elif 'p' in n:o+=''.join(f'<path d="{d}" fill="{c}"{e}/>' for d,e in pt(P,n['p']))
    if 'l' in n:o+=''.join(f'<path d="{d}" fill="none" stroke="{cor(n["l"][0])}" stroke-width="{n["l"][1]:g}" stroke-linecap="{"round" if n["l"][3]=="R" else "butt"}" stroke-linejoin="round"/>' for d,e in pt(P,n['l'][2]))
    if 'q' in n:o+=''.join(f'<path d="{d}" fill="{cor(n["q"][0])}"{e}/>' for d,e in pt(P,n['q'][1]))
    return o
def puro(n):
    if n['t'] in('S','H','TE') or n.get('k') or n.get('e'):return False
    if n['t'] in('FR','IN','CO','RE','GR'):
        if any(k in n for k in'fwqr'):return False
        return bool(n.get('h')) and all(puro(c) for c in n['h'])
    return not any(isinstance(f,list) and f[0]=='I' for f in n.get('f',[]))
def junta(n,P,raiz=True):
    s=''.join(junta(c,P,False) for c in n['h']) if n['t'] in('FR','IN','CO','GR') else vet(n,P)
    if 'ic' in n:s=f'<g data-ic="{n["ic"][0]}" transform="scale({n["ic"][1]:.4g})">{s}</g>'
    if 'esc' in n:s=f'<g transform="scale({n["esc"]:.4g})">{s}</g>'
    if n.get('o'):s=f'<g opacity="{n["o"]}">{s}</g>'
    if raiz:return s
    x,y=n['b'][:2];m=n.get('m')
    if m:return f'<g transform="matrix({m[0]} {m[1]} {m[2]} {m[3]} {x} {y})">{s}</g>'
    return f'<g transform="translate({x:g} {y:g})">{s}</g>' if x or y else s
def pool(o):
    k=json.dumps(o,ensure_ascii=False,sort_keys=True)
    if k not in NI:NI[k]=len(N);N.append(o)
    return NI[k]
def no(n,P):
    if n['t'] in('S','H'):return[pool({'t':n['t'],'c':n['c'],'x':n.get('x','')}),0,0]
    x,y,w,h=n['b'];o={'w':w,'h':h};
    for a in('n','m','o','c'):
        if a in n:o[a]=n[a]
    if puro(n):o['v']=junta(n,P);o.pop('c',0);return[pool(o),x,y]
    if n['t']=='TE':
        o['a']=n['a'];o['z']=n['z'];o['s']=[[s[0],s[1],{'Bold':700,'SemiBold':600,'Semibold':600,'Medium':500,'Regular':400}.get(s[2][1:],500),cor(s[3]) if isinstance(s[3],str) else '#111',s[4],s[5],s[6],1 if s[2][0]=='S' else 0] for s in n['s']];return[pool(o),x,y]
    f=n.get('f',[]);cs=[c for c in f if isinstance(c,str)];
    if cs:o['f']=cor(cs[-1])
    for c in f:
        if isinstance(c,list):
            if c[0]=='I':o['i']=[c[1],c[2],c[3]]
            else:i,df=grad(c);o['g']=f'{df}<rect width="{w}" height="{h}" fill="url(#{i})"/>'
    if 'w' in n:o['b']=[cor(n['w'][0]),n['w'][1],n['w'][2]]
    if 'q' in n:o['q']=''.join(f'<path d="{d}" fill="{cor(n["q"][0])}"{e}/>' for d,e in pt(P,n['q'][1]))
    if 'r' in n:o['r']=n['r'] if n['r']!='c' else [999]*4
    if 'e' in n:o['e']=n['e']
    if n.get('h'):o['k']=[no(c,P) for c in n['h']]
    return[pool(o),x,y]
# a foto de cada nota segue o assunto dela. As fotos ficam em fotos/ e o crédito, no README
def textos(n):return (''.join(s[0] for s in n.get('s',[]))+' '+' '.join(textos(c) for c in n.get('h',[]))).strip()
def fotos(n,pais=()):
    if n.get('s') and 'O preto quase' in n['s'][0][0]:n['s'][0][0]='O mar logo depois das seis.'
    for c in n.get('f',[]):
        if isinstance(c,list) and c[0]=='I' and c[1].startswith('d7a9'):
            t=next((t for t in map(textos,(n,*pais[::-1])) if len(t)>5),'')
            c[1:4]=['mesa' if 'Revisão semanal' in t else 'quadro' if 'Planejamento' in t else 'praia','F',None]
    for c in n.get('h',[]):fotos(c,(*pais,n))
for v,_ in Tl.values():fotos(v)
R={k:no(v,P) for k,(v,P) in Tl.items()}
hashes=set(o['i'][0] for o in N if 'i' in o);print(hashes)
js='window.TELAS='+json.dumps({'N':N,'R':R},ensure_ascii=False,separators=(',',':'))+';'
import gzip
open('../publico/telas.js','w').write('window.TELASZ="'+base64.b64encode(gzip.compress(js[13:-1].encode(),9)).decode()+'"');print(len(js),len(N))
