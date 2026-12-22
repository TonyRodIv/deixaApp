# As cores das notas, iguais às do app (app/lib/funcoes/notas/tema_nota.dart), viram CSS.
import re
from comum import open
T=dict(re.findall(r'static const (\w+) = Color\(0xFF(\w{6})\)',open('../../app/lib/base/tema/tokens.g.dart').read()))
rgb=lambda c:[int(c[i:i+2],16) for i in(0,2,4)]
mist=lambda a,b,q:'#'+''.join(f'{round(x*q+y*(1-q)):02x}' for x,y in zip(rgb(a),rgb(b)))
CORES=[('nenhuma','Sem cor',''),('amarelo','Amarela','yellow'),('laranja','Laranja','orange'),('vermelho','Vermelha','red'),('verde','Verde','green'),('menta','Menta','mint'),('azul','Azul','blue'),('roxo','Roxa','purple')]
FUNDOS=[('liso','Liso'),('pontos','Pontos'),('linhas','Linhas'),('quadriculado','Quadriculado')]
def css():
    # --fo folha, --cx caixa, --ic ícone, --bo bolinha, --fm fundo do modal
    o=''
    for n,_,f in CORES:
        if not f:v=('#ffffff','#e6e6e3','','#ffffff','#e2e2de');e=('#141414','#262626','','#141414','#26262a')
        else:
            p=lambda t:T[f+str(t)]
            v=('#'+p(50),'#'+p(100),'#'+p(700),'#'+p(200),'#'+p(100));e=(mist(p(900),'141414',.35),mist(p(900),'141414',.6),'#'+p(400),'#'+p(800),mist(p(900),'141414',.8))
        for w,q in(('',v),('.noite ',e)):
            o+=f'{w}[data-cor={n}]'+'{'+f'--fo:{q[0]};--cx:{q[1]};--bo:{q[3]};--fm:{q[4]}'+(f';--ic:{q[2]}' if q[2] else '')+'}'
    return o+'\n'
def escolhas():
    b=''.join(f'<button type="button" data-cor="{n}" aria-label="Cor {r.lower()}" title="{r}"></button>'.replace('Cor sem cor','Sem cor') for n,r,_ in CORES)
    f=''.join(f'<button type="button" class="papel" data-fundo="{n}" aria-label="Fundo {r.lower()}" title="{r}"></button>' for n,r in FUNDOS)
    return f'<div class="es" id="es" hidden><div role="group" aria-label="Cor da nota" id="eco">{b}</div><div role="group" aria-label="Fundo da nota" id="efu">{f}</div></div>'
