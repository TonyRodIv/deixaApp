# O que monta.py e monta_doc.py usam em comum: ler e escrever em UTF-8, ícones Lucide e ícones duotone.
import io,re
def open(p,m='r'):return io.open(p,m,encoding='utf-8',newline='\n' if 'w' in m else None)
def lu(n):return re.sub(r'\s+',' ',re.search(r'<svg[^>]*>(.*?)</svg>',open('icones/'+n+'.svg').read(),re.S)[1]).strip()
def svg(n):return'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'+lu(n)+'</svg>'
# {claro, noturno, camadas, gesto} vira a lista curta que duotone.js lê. O quinto item, só nas datas comemorativas, é a segunda cor
g0=lambda v:int(v) if isinstance(v,float) and v==int(v) else v
def curto(I):return{n:[i['claro'],i['noturno'],[[d,g0(o),g0(w)] for d,o,w in i['camadas']],[[c,q,p and [g0(x) for x in p],g0(a),g0(b),g0(f)] for c,q,p,a,b,f in i['gesto']]]+([i['cor2']] if 'cor2' in i else []) for n,i in I.items()}
def duo(D,n):
    c,e,k,_,*s=D[n];s=s[0] if s else None
    cl=lambda i,o:' '.join([['c1','c2'][o==.5]]*(o<1)+['s2']*bool(s and i in s[2]))
    return f'<svg class="dt" data-ic="{n}" viewBox="0 0 24 24" fill="none" style="--c:{c};--n:{e}'+(f';--c2:{s[0]};--n2:{s[1]}' if s else '')+'" aria-hidden="true">'+''.join('<path'+(f' class="{cl(i,o)}"' if cl(i,o) else '')+f' d="{d}" '+(f'stroke="currentColor" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"' if w else 'fill="currentColor"')+'/>' for i,(d,o,w) in enumerate(k))+'</svg>'
