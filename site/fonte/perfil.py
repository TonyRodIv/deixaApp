# Troca a foto de perfil em todos os mockups, de uma vez.
# 1. Troque perfil/claro.webp e perfil/escuro.webp (qualquer tamanho, com o rosto no meio)
# 2. python perfil.py
from PIL import Image,ImageChops,ImageDraw,ImageStat
IMG='../publico/img/'
def redonda(arq,lado):
    i=Image.open(arq).convert('RGBA');m=min(i.size);x,y=(i.width-m)//2,(i.height-m)//2
    i=i.crop((x,y,x+m,y+m)).resize((lado,lado),Image.LANCZOS);c=Image.new('L',(lado*4,lado*4),0);ImageDraw.Draw(c).ellipse((0,0,lado*4-1,lado*4-1),fill=255)
    i.putalpha(ImageChops.multiply(i.getchannel('A'),c.resize((lado,lado),Image.LANCZOS)));return i
# onde a foto está impressa: imagem, temas e [esquerda, topo, tamanho]
C,E=('','claro'),('-escuro','escuro')
ONDE=[('inicio',(C,E),[(552,534,120),(1104,2628,144)]),('frase',(C,E),[(960,24,240)]),('c4',(C,),[(364,232,80)]),('sinc',(C,),[(38,254,90)]),
      ('app-notas',(C,E),[(589,1392,77)]),('app-mes',(C,E),[(589,1392,77)]),('app-natal',(C,E),[(589,1392,77)]),('app-tablet',(C,E),[(31,975,63)])]
def aplica():
    for fim,t in(C,E):
        r=redonda(f'perfil/{t}.webp',480);s=f'{IMG}avatar{fim}.webp'
        # compara no meio da foto e ignora a diferença pequena da compressão
        meio=lambda a:a.convert('RGB').resize((480,480)).crop((80,80,400,400)).resize((24,24),Image.BOX)
        if sum(ImageStat.Stat(ImageChops.difference(meio(r),meio(Image.open(s).convert('RGBA')))).mean)>6:r.save(s,quality=88,method=6);print('trocou em',s)
    for n,temas,lugares in ONDE:
        for fim,t in temas:
            s=f'{IMG}{n}{fim}.webp';i=Image.open(s).convert('RGBA');mudou=False
            for x,y,d in lugares:
                # já é essa foto: não mexe, pra não perder qualidade à toa
                r=redonda(f'perfil/{t}.webp',d);k=int(d*.16);meio=lambda a:a.convert('RGB').resize((24,24),Image.BOX)
                if sum(ImageStat.Stat(ImageChops.difference(meio(i.crop((x+k,y+k,x+d-k,y+d-k))),meio(r.crop((k,k,d-k,d-k))))).mean)<25:continue
                i.alpha_composite(r,(x,y));mudou=True
            if mudou:(i if i.getextrema()[3][0]<255 else i.convert('RGB')).save(s,quality=90,method=6);print('trocou em',s)
if __name__=='__main__':aplica()
