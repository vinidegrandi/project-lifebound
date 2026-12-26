"""O Urso Ancestral: dormiu tantos invernos que a floresta cresceu em cima dele.

O manto de musgo faz as vezes de cobertor, e as pálpebras pesam. As lanças e as
correntes são de quem já tentou acordá-lo.
"""
import math
import random

from boss_base import bez, esmaga, some as desfaz
from gerar_arte import CONTORNO, OSSO, anda, cor
from monstro_base import BRASA, CARNE, FERRUGEM, FUNDO, LAMINA, MADEIRA, MUSGO, QUADRO, Boneco, r4

PELO = r4("201a20", "3e302e", "65503f", "967a58")
PELO_T = r4("171319", "2b2224", "473832", "6a5442")
FOCINHO = r4("4a3a30", "7c6448", "ab8c62", "d6ba88")
NARIZ = r4("0d0a10", "1c161c", "383038", "746874")
FOLHA = r4("172b24", "264a30", "447038", "78a04a")
COGUMELO = r4("5a1c1c", "9a3a28", "cc6a3c", "f0ae70")
TALO = r4("8a7a64", "baa888", "e2d4b0", "fff4d4")
GARRA = r4("3a3238", "7c6c62", "b8a68c", "ece0c2")


def cogumelos(t, x, y, k=1):
    for dx, h, r in ((-6, 6, 4), (1, 10, 6), (8, 5, 3.4)):
        dx, h, r = dx * k, h * k, r * k
        t.membro((x + dx, y), (x + dx, y - h), 1.6 * k, 1.3 * k, TALO)
        t.poligono([(x + dx - r, y - h), (x + dx - r * .7, y - h - r * .7), (x + dx, y - h - r), (x + dx + r * .7, y - h - r * .7),
                    (x + dx + r, y - h)], COGUMELO, .5)
        t.ponto(x + dx - 1, y - h - r * .5, TALO[3])


def urso(sobe=0, tronco=0, cab=(0, 0), braco_f=(-52, -16, -8), braco_t=(-62, -14, 0), pes=(0, 0), ergue=(0, 0),
         olhos="sono", boca=0, manto=0, achata=1, some=0, vira=0):
    """Ângulos em graus: 0 = para baixo, negativo = para a frente dele. Cada braço
    tem o do ombro, o do cotovelo e o das garras. `sobe` levanta o corpo,
    `tronco` inclina (negativo = para a frente), `boca` abre em graus e `vira`
    gira a cabeça.
    """
    sorte = random.Random(4)  # o mesmo pelo em todo quadro
    t = Boneco(*QUADRO)
    corpo = dict(dy=-sobe, ang=tronco, eixo=(16, -18))

    def pelo(cx, cy, rx, ry, a0, a1, n, rampa, alt=8):
        """Tufos em volta de uma elipse, de a0 a a1 graus."""
        for i in range(n):
            a = math.radians(a0 + (a1 - a0) * i / (n - 1))
            x, y = cx + math.cos(a) * rx, cy + math.sin(a) * ry
            c = alt + sorte.random() * 5
            t.membro((x - math.cos(a) * 3, y - math.sin(a) * 3), (x + math.cos(a) * c * .7, y + math.sin(a) * c * .5 + c * .6), 4, .6, rampa)

    def fios(cx, cy, rx, ry, n, rampa):
        for _ in range(n):
            a, r = sorte.uniform(0, math.tau), math.sqrt(sorte.random()) * .82
            x, y = cx + math.cos(a) * rx * r, cy + math.sin(a) * ry * r
            for k in range(5):
                t.ponto(x + k * .4, y + k, rampa[0 if k > 2 else 3 if sorte.random() < .3 else 1])

    def braco(ombro, a, rampa, frente):
        l1, l2, r1, r2, r3 = (40, 36, 18, 15, 12) if frente else (40, 36, 15, 13, 10)
        cot = anda(ombro, a[0], l1)
        m = anda(cot, a[1], l2)
        t.membro(ombro, cot, r1, r2, rampa)
        t.membro(cot, m, r2, r3, rampa)
        for i in range(9):  # franja embaixo do braço
            k = i / 8
            o, d, r = (ombro, cot, r1) if k < .5 else (cot, m, r2)
            u = k * 2 if k < .5 else k * 2 - 1
            x, y = o[0] + (d[0] - o[0]) * u + r * .5, o[1] + (d[1] - o[1]) * u + r * .55
            t.membro((x, y), (x + 2, y + 9 + sorte.random() * 4), 3.6, .6, rampa)
        for i in range(-2, 3):
            g = a[2] + i * 15
            o = anda(anda(m, a[2] + 90, i * 4.6), a[2], 6)
            k = anda(o, g, 9)
            t.membro(o, k, 3.4, 2.6, GARRA)
            t.membro(k, anda(k, g - 24, 9), 2.6, .5, GARRA)
        t.elipse(anda(m, a[2], 2), 14 if frente else 12, 11 if frente else 9, rampa)
        # Grilhão partido
        q = anda(cot, a[1], l2 * .72)
        lado = (anda(q, a[1] + 90, r3 + 1.4), anda(q, a[1] - 90, r3 + 1.4))
        t.membro(*lado, 3.2, 3.2, FERRUGEM)
        x, y = lado[0] if lado[0][1] > lado[1][1] else lado[1]
        for i in range(4 if frente else 2):
            t.elipse((x + 1 + i * .8 + manto * .1 * i, y + 4 + i * 4.4), 2.6 if i % 2 else 1.7, 1.8 if i % 2 else 2.8, FERRUGEM)

    with t.junto(**corpo):
        ombro_t, ombro_f = t.p((2, -86)), t.p((4, -78))
        # Lanças de quem tentou antes, fincadas nas costas
        for x, y, a, c in ((42, -100, 152, 54), (56, -74, 128, 40), (24, -112, 172, 40)):
            f = anda((x, y), a, c)
            t.membro((x, y), f, 1.5, 1.5, MADEIRA)
            if c != 40 or x > 50:
                t.membro(f, anda(f, a, 2), 2, 1.6, FERRUGEM)
            else:  # partida
                t.membro(f, anda(f, a + 40, 4), 1, .3, MADEIRA)
    braco(ombro_t, braco_t, PELO_T, False)
    # Pernas
    for x, anda_x, alto, rampa in ((42, pes[1], ergue[1], PELO_T), (-4, pes[0], ergue[0], PELO)):
        x += anda_x
        t.elipse((x, -20 - alto - sobe * .4), 24, 22 + sobe * .4, rampa)
        t.elipse((x - 9, -7 - alto), 18, 8, rampa)
        for i in range(4):
            t.membro((x - 22 + i * 7, -5 - alto), (x - 29 + i * 7, -.8 - alto), 2.6, .6, GARRA)
    with t.junto(**corpo):
        # Corpo: um morro de pelo
        t.elipse((18, -58), 47, 48, PELO)
        t.elipse((14, -88), 41, 32, PELO)
        pelo(18, -56, 45, 45, -20, 70, 9, PELO)
        pelo(18, -56, 40, 44, 100, 165, 7, PELO)
        fios(6, -56, 36, 40, 46, PELO)
        # O manto de musgo e folhas, que cobre as costas
        m = manto
        borda = [(-6, -104), (2, -92), (12, -96), (20, -80), (28, -84), (36, -62), (44, -66), (50, -40), (58 + m * .4, -44),
                 (68 + m, -20)]
        fora = [(78 + m, -26), (76 + m * .6, -52), (68 + m * .3, -80), (54, -106), (34, -120), (10, -122), (-4, -114)]
        t.poligono(borda + fora, FOLHA, .4)
        t.poligono([(50, -40), (58 + m * .4, -44), (68 + m, -20), (78 + m, -26), (76 + m * .6, -52), (68 + m * .3, -80), (60, -70)], FOLHA, -.4)
        for i, (x, y) in enumerate(borda):  # raízes e folhas penduradas
            for d in (-3, 2):
                t.membro((x + d, y - 1), (x + d + 1 + m * .2, y + 8 + sorte.random() * 7), 2.6, .5, MUSGO if (i + d) % 2 else FOLHA)
        for x, y, r in ((6, -114, 9), (26, -114, 10), (46, -104, 9), (60, -84, 8), (68, -58, 7), (36, -98, 6), (50, -72, 6), (16, -103, 5),
                        (71 + m * .8, -34, 5)):
            t.elipse((x, y), r, r * .62, MUSGO)
            for _ in range(5):
                t.ponto(x + sorte.uniform(-r, r) * .8, y + sorte.uniform(-r, r) * .4, MUSGO[3])
        cogumelos(t, 34, -115, 1.15)
        cogumelos(t, 62, -86, .9)
        t.tubo(bez((56, -108), (60, -118), (54, -124), (58, -134), 8), 2, 1, MADEIRA)  # uma muda de árvore
        for a, c in ((150, 8), (205, 9), (240, 7), (110, 7)):
            t.elipse(anda((58, -132), a, c * .7), 4, 3, MUSGO)
        # Machado enterrado, com o cabo para fora
        t.membro((22, -66), (40, -54), 1.8, 1.8, MADEIRA)
        t.poligono([(16, -76), (26, -72), (20, -58), (9, -61)], LAMINA, .1)
        for k in range(4):
            t.ponto(12 + k * 2, -58 + k % 2, CARNE[1])
    # Cabeça
    with t.junto(**corpo):
        c = t.p((-26, -112))
    c = (c[0] + cab[0], c[1] + cab[1])
    with t.junto(c[0], c[1], vira):
        # Juba e orelhas
        t.elipse((18, 8), 26, 25, PELO)
        pelo(16, 10, 24, 23, 40, 130, 8, PELO, 9)
        t.elipse((15, -20), 8, 8.4, PELO_T)
        t.elipse((-6, -21), 8, 8.4, PELO)
        t.elipse((-7, -20), 4, 4.6, CARNE)
        # Queixo
        with t.junto(ang=-boca, eixo=(4, 10)):
            t.membro((2, 12), (-27, 15), 8, 5, FOCINHO)
            if boca > 6:
                t.poligono([(2, 6), (-28, 11), (-28, 14), (2, 14)], CARNE, -.3)
                t.membro((-4, 9), (-20, 11), 2.4, 1.6, CARNE)
            for x, h in ((-28, 9), (-20, 5), (-13, 6)):
                t.poligono([(x - 2, 12), (x + 2.4, 12), (x - .4, 12 - h)], OSSO, .6)
        if boca > 14:
            t.poligono([(3, 6), (-29, 7), (-24, 12 + boca * .22), (2, 12)], CARNE, -.6)
        t.elipse((0, -3), 23, 20, PELO)
        fios(2, -6, 20, 14, 14, PELO)
        # Focinho
        t.membro((-10, 3), (-30, 6), 12, 7.6, FOCINHO)
        t.membro((-8, -6), (-29, 0), 7, 5, PELO)
        t.elipse((-36, 0), 5.4, 4.8, NARIZ)
        t.ponto(-39, 1, CONTORNO)
        for x, h in ((-32, 10), (-24, 6), (-16, 7), (-9, 5)):
            t.poligono([(x - 2.2, 11), (x + 2.4, 11), (x - .2, 11 + h)], OSSO, .9)
        for k in range(26):
            t.ponto(-34 + k, 11 + (k > 18) * (18 - k) * .5, CONTORNO)
        # Olho: a pálpebra pesa
        for ex, ey, r in ((-14, -6, 5), (5, -7, 4.4)):
            t.elipse((ex, ey), r + 1.6, r, FUNDO)
            if olhos == "fechado" or olhos == "dor":
                for k in range(-4, 5):
                    t.ponto(ex + k, ey + (abs(k) * .5 if olhos == "dor" else 2 - abs(k) * .3), PELO[3])
                continue
            t.elipse((ex, ey), r - .6, r - 1.2, BRASA)
            t.pontos(((ex - 1, ey), (ex - 1, ey + 1)), CONTORNO)
            cai = 4.4 if olhos == "sono" else 1
            t.poligono([(ex - r - 1, ey - r), (ex + r + 1, ey - r), (ex + r + 1, ey - r + cai + (0 if olhos == "sono" else 0)),
                        (ex - r - 1, ey - r + cai + (0 if olhos == "sono" else 2 * (ex < 0)))], PELO_T, .4)
        t.membro((-21, -13), (-7, -13 if olhos == "sono" else -10), 2.6, 2.2, PELO)
        t.membro((0, -13 if olhos == "sono" else -11), (12, -14), 2.6, 2.2, PELO)
        # Cicatriz e musgo na testa
        for k in range(12):
            t.pontos(((-12 + k * .7, -18 + k), (-11 + k * .7, -18 + k)), CARNE[2])
        t.elipse((4, -21), 8, 3.4, MUSGO)
        for x in (-1, 4, 9):
            t.membro((x, -20), (x + 1, -14 + x % 3), 1.6, .5, MUSGO)
    # Braço da frente
    braco(ombro_f, braco_f, PELO, True)
    t.elipse((ombro_f[0] + 4, ombro_f[1] - 9), 11, 5, MUSGO)
    for i in range(4):
        t.membro((ombro_f[0] - 3 + i * 4, ombro_f[1] - 8), (ombro_f[0] - 3 + i * 4.2, ombro_f[1] + 1 + i % 2 * 4), 2, .5, MUSGO)
    return desfaz(esmaga(t.fecha(), achata), some)


def quadros():
    q = []
    for i in range(6):  # 0-5 parado, quase dormindo
        s = math.sin(i / 6 * math.tau)
        q.append(urso(sobe=1.2 * s, cab=(0, 1.4 - 1.4 * s if i != 4 else 5), olhos="fechado" if i == 4 else "sono", boca=2 + 2 * s,
                      braco_f=(-52 - s, -16 + 2 * s, -8), braco_t=(-62 + s, -14, 0), manto=1.5 * s))
    for i in range(6):  # 6-11 andando
        f = i / 6 * math.tau
        s, c = math.sin(f), math.cos(f)
        q.append(urso(sobe=2 * abs(c), tronco=-3 + 2 * s, pes=(9 * s, -9 * s), ergue=(6 * max(0, c), 6 * max(0, -c)),
                      cab=(-2, 1.5 * abs(s)), braco_f=(-52 + 14 * s, -16 + 20 * s, -8 + 12 * s), braco_t=(-62 - 14 * s, -20 - 12 * s, 0),
                      manto=4 * s))
    # 12-17 patada: a garra da frente sobe e varre para a frente
    q.append(urso(tronco=6, braco_f=(-100, -164, -180), braco_t=(-56, -10, 0), olhos="bravo", boca=8, manto=-3, vira=4))
    q.append(urso(sobe=2, tronco=9, braco_f=(-104, -160, -180), braco_t=(-50, -6, 0), olhos="bravo", boca=26, manto=-5, vira=8))
    q.append(urso(tronco=-13, cab=(-3, 3), braco_f=(-84, -66, -46), braco_t=(-70, -20, 0), olhos="bravo", boca=30, manto=9, vira=-4))
    q.append(urso(tronco=-15, cab=(-3, 4), braco_f=(-66, -30, 0), braco_t=(-74, -24, 0), olhos="bravo", boca=24, manto=7, vira=-5))
    q.append(urso(tronco=-10, cab=(-2, 3), braco_f=(-60, -20, 0), braco_t=(-68, -20, 0), olhos="bravo", boca=10, manto=4))
    q.append(urso(tronco=-4, braco_f=(-54, -17, -6), braco_t=(-64, -16, 0), boca=4, manto=1))
    # 18-19 leva golpe
    q.append(urso(sobe=1, tronco=8, cab=(5, -1), braco_f=(-74, -60, -40), braco_t=(-80, -50, -30), olhos="dor", boca=24, manto=-6, vira=12))
    q.append(urso(tronco=4, cab=(2, 0), braco_f=(-60, -34, -20), braco_t=(-70, -30, -14), olhos="dor", boca=12, manto=-2, vira=6))
    # 20-26 a Queda do Gigante: ergue-se com um urro, salta e cai de barriga
    q.append(urso(sobe=3, tronco=8, cab=(2, -2), braco_f=(-104, -146, -150), braco_t=(-116, -150, -156), olhos="fechado", boca=22, vira=14))
    q.append(urso(sobe=6, tronco=13, cab=(3, -4), braco_f=(-100, -154, -160), braco_t=(-118, -166, -170), olhos="bravo", boca=36, achata=1.03,
                  vira=20))
    q.append(urso(sobe=-2, tronco=-4, cab=(-1, 4), braco_f=(-40, -10, 0), braco_t=(-54, -14, 0), olhos="bravo", boca=6, achata=.88, manto=4))
    q.append(urso(sobe=4, tronco=-12, cab=(-4, -2), braco_f=(-106, -122, -110), braco_t=(-116, -130, -120), pes=(4, 6), olhos="bravo", boca=34,
                  manto=12, achata=1.04))
    q.append(urso(sobe=-3, tronco=-16, cab=(-7, 6), braco_f=(-72, -60, -52), braco_t=(-80, -70, -60), olhos="fechado", boca=16, achata=.6,
                  manto=10))
    q.append(urso(sobe=-3, tronco=-14, cab=(-6, 6), braco_f=(-66, -44, -30), braco_t=(-76, -50, -36), olhos="fechado", boca=8, achata=.72,
                  manto=6))
    q.append(urso(sobe=-1, tronco=-7, cab=(-3, 4), braco_f=(-58, -26, -14), braco_t=(-68, -24, -8), achata=.9, manto=2))
    # 27-32 volta a dormir, desta vez para sempre
    q.append(urso(tronco=8, cab=(5, 0), braco_f=(-80, -70, -50), braco_t=(-90, -70, -50), olhos="dor", boca=30, vira=14))
    q.append(urso(tronco=2, cab=(0, 8), braco_f=(-40, -8, 0), braco_t=(-52, -10, 0), olhos="fechado", boca=8, achata=.9, vira=-6))
    for k, some in ((.72, 0), (.6, 0), (.58, .4), (.58, .8)):
        q.append(urso(sobe=-3, tronco=-10, cab=(-8, 12), braco_f=(-56, -34, -20), braco_t=(-66, -40, -20), olhos="fechado", boca=4, achata=k,
                      some=some, vira=-8))
    return q
