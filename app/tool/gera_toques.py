"""Gera os toques do lembrete em tela cheia, em res/raw. Precisa do ffmpeg.

Cada um dura poucos segundos e recomeça sem emenda. Rode dentro de app/:
python tool/gera_toques.py
"""
import array, math, os, subprocess, tempfile

TAXA = 44100
PASTA = 'android/app/src/main/res/raw'
nota = lambda n: 440 * 2 ** ((n - 69) / 12)

# Parciais de cada instrumento: (múltiplo, força, quanto dura em segundos).
SINO = [(1, 1, 1.6), (2, .5, 1.1), (3.01, .28, .7), (5.4, .12, .35)]
MARIMBA = [(1, 1, .45), (3.93, .35, .12), (9.2, .1, .05)]
CRISTAL = [(1, 1, 1.3), (2.76, .35, .7), (5.4, .2, .35)]
SUAVE = [(1, 1, 1.4), (2, .22, .9), (3, .08, .5)]
BIPE = [(1, 1, .3), (2, .2, .2)]


def toca(som, t, n, timbre, forca=1, ataque=.004):
    f0, i0 = nota(n), int(t * TAXA)
    for k in range(int(TAXA * max(d for _, _, d in timbre) * 4)):
        x = k / TAXA
        v = sum(a * math.exp(-x / d) * math.sin(2 * math.pi * f0 * m * x) for m, a, d in timbre)
        # O fim de uma nota cai no começo do toque: a repetição não estala.
        som[(i0 + k) % len(som)] += forca * min(1, x / ataque) * v


TOQUES = {
    'sino': (3.6, SINO, [(0, 76), (.32, 79), (.64, 84), (1.5, 76), (1.82, 79), (2.14, 88)]),
    'marimba': (3.2, MARIMBA, [(i * .2, n) for i, n in enumerate(
        [72, 76, 79, 84, 79, 76, 74, 77, 81, 86, 81, 77])]),
    'cristal': (4.0, CRISTAL, [(0, 88), (.25, 91), (.5, 95), (1.25, 93), (2, 88), (2.25, 91), (2.5, 96)]),
    'manha': (4.8, SUAVE, [(0, 60), (0, 67), (.4, 72), (.8, 76), (1.2, 79),
                           (2.4, 65), (2.4, 69), (2.8, 72), (3.2, 77), (3.6, 81)]),
    'pulso': (2.0, BIPE, [(0, 81), (.16, 81), (.32, 88), (1, 81), (1.16, 81), (1.32, 88)]),
}

for nome, (dura, timbre, notas) in TOQUES.items():
    som = [0.0] * int(dura * TAXA)
    for t, n in notas:
        toca(som, t, n, timbre, ataque=.03 if nome == 'manha' else .004)
    pico = max(map(abs, som))
    pcm = array.array('h', (int(v / pico * 27000) for v in som))
    with tempfile.NamedTemporaryFile(suffix='.raw', delete=False) as f:
        f.write(pcm.tobytes())
    subprocess.run(['ffmpeg', '-y', '-v', 'error', '-f', 's16le', '-ar', str(TAXA), '-ac', '1', '-i', f.name,
                    '-c:a', 'libvorbis', '-q:a', '4', f'{PASTA}/toque_{nome}.ogg'], check=True)
    os.unlink(f.name)
    print(nome, os.path.getsize(f'{PASTA}/toque_{nome}.ogg') // 1024, 'KB')
