# Junta o desenho, a cor, o movimento e as palavras de cada ícone duotone do app em duotone.json.
# Rode só quando um ícone mudar. telas.py e monta.py leem o .json, não o app.
import io,json,re,glob,os
R='../../';ler=lambda p:io.open(R+p,encoding='utf-8').read()
TK=json.loads(ler('docs/tokens.json'))
EMPRESTA={'manha':'hora','tarde':'hora','noite':'projetos'}  # usam a cor de outro
def tom(modo,i):
    v=TK['temas'][modo]['categoria/'+EMPRESTA.get(i,i)];v=v if isinstance(v,str) else v['valor']
    return (TK['paleta'][v[1:-1]] if v[0]=='{' else v).lower()
num=lambda s:re.sub(r'-?\d*\.?\d+',lambda m:f'{float(m[0]):.2f}'.rstrip('0').rstrip('.'),s)
vivo=ler('app/lib/base/icones/icone_vivo.dart');I={}
for f in sorted(glob.glob(R+'docs/icones/*.svg')):
    n=os.path.basename(f)[:-4];K=[]
    for tag in re.findall('<(?!svg|/)[^>]+>',io.open(f,encoding='utf-8').read()):
        assert tag.startswith('<path'),f'{n}: só <path>, veio {tag[:30]}'
        a=dict(re.findall(r' ([\w-]+)="([^"]*)"',tag));K.append([num(a['d']),float(a.get('opacity',1)),float(a['stroke-width']) if 'stroke' in a else 0])
    m=re.search(rf'Duotone\.{n} => const \[(.*?)\],\n(?=  Duotone\.|\}};)',vivo,re.S);assert m,n+' sem movimento';G=[]
    for c,g,r in re.findall(r'Passo\(\s*\[([^\]]*)\],\s*Gesto\.(\w+)((?:,\s*\w+: (?:Offset\([^)]*\)|[-\d.]+))*),?\s*\)',m[1]):
        p=dict(re.findall(r'(\w+): (Offset\([^)]*\)|[-\d.]+)',r));v=re.findall(r'-?[\d.]+',p.get('pivo',''))
        G.append([[int(x) for x in c.split(',') if x.strip()],g,[float(x) for x in v] or None,float(p.get('de',0)),float(p.get('ate',1)),float(p.get('forca',1))])
    assert len(G)==m[1].count('Passo('),n;I[n]={'claro':tom('claro',n),'noturno':tom('noturno',n),'camadas':K,'gesto':G}
P=[]
for n,l in re.findall(r"^  '(\w+)': \[(.*)\],$",ler('app/lib/base/icones/icone_do_texto.dart'),re.M):
    P.append([n,r'\b(?:'+'|'.join(p[:-1]+r'\b' if p[-1]=='$' else p for p in re.findall(r"r?'([^']*)'",l))+')'])
io.open('duotone.json','w',encoding='utf-8',newline='\n').write('{"icones":{\n'+',\n'.join(json.dumps(k)+':'+json.dumps(v,ensure_ascii=False,separators=(',',':')) for k,v in I.items())+'},\n"pistas":'+json.dumps(P,ensure_ascii=False,separators=(',',':'))+'}\n')
print(len(I),'ícones',len(P),'grupos de palavras')
