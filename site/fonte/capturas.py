# Fotos do app de verdade viram as imagens dos celulares e do tablet.
# Antes, em app/: TELAS=<pasta> flutter test tool/capturas_test.dart
# Depois, aqui: python capturas.py <pasta>
import sys,os
from PIL import Image
de=sys.argv[1]
# as notas dos cartões também servem de reserva enquanto as telas carregam
for n,w in {'notas':704,'mercado':704,'gatinhos':704,'padaria':704,'lembrete':704,'mes':704,'natal':704,'feriado':704,'sincronizacao':704,'tablet':1560}.items():
    for fim in('','-escuro'):
        i=Image.open(os.path.join(de,n+fim+'.png')).convert('RGB');i=i.resize((w,round(i.height*w/i.width)),Image.LANCZOS)
        s=f'../publico/img/app-{n}{fim}.webp';i.save(s,quality=84,method=6);print(s,i.size,os.path.getsize(s)//1024,'KB')

# as fotos saem com o bonequinho do app. Aqui entra a foto de perfil
import perfil;perfil.aplica()
