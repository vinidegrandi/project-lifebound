"""O Dragão das Cinzas: escamas de carvão, asas rasgadas e brasa na garganta.

Guarda o tributo do reino: ouro, um cofre, cobranças lacradas com cera, presas
nas escamas, e a lista do que se deve, na garra.
"""
import math
import random

import numpy as np

from boss_base import bez, esmaga, giro, iguais, normal, some, tubo
from gerar_arte import CONTORNO, COURO, OSSO, OURO, anda
from monstro_base import BRASA, CERA, FERRUGEM, FUNDO, LAMINA, MADEIRA, PERGAMINHO, QUADRO, Boneco, carta, r4

ESCAMA = r4("17151f", "2f2b38", "514a58", "8d8288")
ESCAMA_T = r4("100e17", "211e29", "38333f", "5c545f")
VENTRE = r4("3a2626", "6a4338", "a06a4c", "d29a68")
PELE = r4("2a0e16", "4e1a20", "7c2c28", "ac4a34")
PELE_T = r4("1c0a12", "36121a", "561f22", "78322a")
CHIFRE = r4("2a222a", "574b4e", "92827a", "cfc0a6")


def asa(t, ombro, abre, bate, tras, semente):
    """`abre` de 0 a 1 e `bate` em graus."""
    s = random.Random(semente)
    pele, osso = (PELE_T, ESCAMA_T) if tras else (PELE, ESCAMA)
    g = giro(ombro[0], ombro[1], bate)
    e = .72 + .28 * abre
    antes = t.px.copy()

    def p(x, y):
        return g(x * e, y * e)

    punho = p(22, -66)
    pontas = [p(70, -100), p(108, -66), p(112, -22), p(84, 14)]
    raiz = p(20, 14)
    fim = pontas + [raiz]
    for i in range(4):
        a, b = fim[i], fim[i + 1]
        # A barra curva para dentro, com rasgos
        m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        barra = [a]
        for k in range(1, 9):
            f = k / 9
            x, y = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
            q = .24 * math.sin(f * math.pi) + s.uniform(-.045, .045)
            barra.append((x + (punho[0] - x) * q, y + (punho[1] - y) * q))
        t.poligono([punho] + barra + [b], pele, .4 if i % 2 else .1)
        for _ in range(2):  # veias
            f = s.uniform(.25, .75)
            v = (a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f)
            for k in range(8, 34):
                u = k / 48
                t.ponto(punho[0] + (v[0] - punho[0]) * u + math.sin(k * .4), punho[1] + (v[1] - punho[1]) * u, pele[0])
        if i in (1, 2):  # buraco
            f = s.uniform(.4, .6)
            v = (punho[0] + (m[0] - punho[0]) * .52, punho[1] + (m[1] - punho[1]) * .52)
            buraco(t, antes, v, 5 + 2 * i, 3 + i)
    for q in pontas:
        t.membro(punho, q, 3, 1.2, osso)
        t.membro(q, (q[0] + 5, q[1] - 2), 1.6, .4, CHIFRE)
    t.membro(ombro, punho, 8, 4.4, osso)
    t.elipse(punho, 5, 5, osso)
    t.membro(punho, (punho[0] - 7, punho[1] - 13), 2.8, .6, CHIFRE)


def buraco(t, antes, c, rx, ry):
    """Um rasgo na membrana: mostra o que havia atrás da asa."""
    m = ((t.xx - c[0]) / rx + (t.yy - c[1]) * .06) ** 2 + ((t.yy - c[1]) / ry) ** 2 < 1
    t.px[m] = antes[m]


def cabeca(t, c, ang, abre, fechado=False, brilho=0):
    E = 1.24
    g = giro(c[0], c[1], ang)

    def p(x, y):
        return g(x * E, y * E)

    g0 = giro(*p(4, 3), ang - abre)

    def q0(x, y):
        return g0(x * E, y * E)

    # Chifres: dois compridos, um deles partido, e uma gola de espinhos
    for dy, fim in ((3, .62), (0, 1)):
        pts = bez(p(5, -8 + dy), p(20, -14 + dy), p(38, -14 + dy), p(48, -30 + dy), 14)
        tubo(t, pts[:int(14 * fim) + 1], 5.6, 1 if fim == 1 else 3, CHIFRE)
    for x, y, a, b in ((8, 0, 27, -3), (8, 4, 25, 7), (6, 8, 18, 16)):
        t.poligono([p(x, y - 4), p(a, b), p(x, y + 4)], CHIFRE, .4 if y else .9)
    # Queixo
    for x, a in ((-6, 9), (-14, 8), (-21, 7)):
        t.poligono([q0(x - 2, 6), q0(x + 3, 6), q0(x + 4, 6 + a)], CHIFRE, .5)
    t.membro(q0(1, 2), q0(-26, 4), 8, 4.2, ESCAMA)
    if abre > 8:
        t.poligono([p(4, 0), p(-27, 4), q0(-25, 0), q0(-2, 1)], r4("4a0e14", "8a2018", "d8501c", "ffb040"), .4)
        t.elipse(q0(-6, -4), 10, 6, BRASA)
        if brilho:
            t.elipse(q0(-10, -5), 12 * brilho, 8 * brilho, BRASA)
        for x, a in ((-24, 7), (-18, 5), (-12, 6), (-6, 4)):
            t.poligono([q0(x - 2, .8), q0(x + 2, .8), q0(x - .6, -a)], OSSO, .9)
    t.membro(p(-4, -2), p(-28, 0), 11.5, 7, ESCAMA)
    t.elipse(p(1, -4), 16, 13, ESCAMA, math.radians(ang))
    t.elipse(p(-29, -4), 5, 4.4, ESCAMA, math.radians(ang))
    t.poligono([p(-30, -7), p(-27, -14), p(-23, -7)], CHIFRE, .5)
    for x, a in ((-29, 7), (-23, 5), (-17, 7), (-11, 4), (-5, 5)):
        t.poligono([p(x - 1.9, 4), p(x + 2.1, 4), p(x - .4, 4 + a)], OSSO, .9)
    for k in (0, 1):
        t.ponto(*p(-30 + k, -5), CONTORNO)
    # Sobrancelha e olho em brasa
    for i in range(4):
        x = -16 + i * 6
        t.poligono([p(x - 2, -10 - i * .5), p(x + 4, -11 - i * .5), p(x + 5, -16 - i)], CHIFRE, .5)
    t.poligono([p(-15, -5), p(-3, -10), p(-2, -4), p(-9, -2)], FUNDO)
    if fechado:
        for k in range(8):
            t.ponto(*p(-12 + k, -4.6 - k * .3), BRASA[0])
        return
    for k in range(8):
        t.ponto(*p(-12 + k, -5 - k * .3), BRASA[1])
        t.ponto(*p(-12 + k, -4.2 - k * .3), BRASA[2 if 1 < k < 6 else 1])
    t.ponto(*p(-8, -5.5), CONTORNO)
    t.ponto(*p(-8, -4.5), CONTORNO)


def pende(t, c, ang):
    """Uma cobrança presa por cima, com o lacre."""
    g = giro(c[0], c[1], ang)
    t.poligono([g(-6, 0), g(6, 0), g(6, 13), g(2, 15), g(-1, 13), g(-6, 14)], PERGAMINHO, .9)
    for v in (3, 5, 7):
        for u in range(-4, 4 - v % 3):
            t.ponto(*g(u, v), PERGAMINHO[0])
    t.elipse(g(2, 11), 2.6, 2.6, CERA)
    t.membro(g(0, -4), g(0, 2), 1.2, .8, FERRUGEM)


def tesouro(t):
    s = random.Random(5)
    # Cofre do reino, meio enterrado
    t.poligono([(76, -24), (112, -24), (112, 0), (76, 0)], COURO, .4)
    t.poligono([(74, -24), (78, -34), (110, -34), (114, -24)], COURO, .9)
    for x in (80, 94, 108):
        t.membro((x, -33), (x, -1), 1.6, 1.6, FERRUGEM)
    t.elipse((94, -21), 4, 4, OURO)
    t.ponto(94, -21, OURO[0])
    t.ponto(94, -20, OURO[0])
    for y, larga, n in ((-9, 48, 11), (-5, 64, 15), (-1.5, 78, 20)):
        for i in range(n):
            x = 16 - larga + 2 * larga * i / (n - 1) + s.uniform(-2, 2)
            t.elipse((x, y + s.uniform(-1.5, 1)), 5.4, 2.7, OURO, s.uniform(-.4, .4))
    for x, y in ((-38, -6), (26, -12), (70, -6)):
        t.elipse((x, y), 4.2, 4.6, OURO)
        for k in (-1, 0, 1):
            t.ponto(x, y + k, OURO[0])
    for x, y in ((-20, -7), (88, -5)):
        t.elipse((x, y), 5.4, 5, OSSO)
        t.poligono([(x - 5, y + 2), (x + 1, y + 2), (x, y + 6), (x - 4, y + 6)], OSSO, .4)
        for ex in (-3, 1):
            t.elipse((x + ex, y), 1.2, 1.4, FUNDO)
    carta(t, (60, -5), -14, 9, 4)


def espada(t, a, ang, comp, larg, rampa):
    """Fincada com a ponta em `a`."""
    b = anda(a, ang, comp)
    t.membro(a, b, .6, larg, rampa)
    t.membro(anda(b, ang + 90, larg * 3), anda(b, ang - 90, larg * 3), 1.6, 1.6, FERRUGEM)
    c = anda(b, ang, 9)
    t.membro(b, c, 1.6, 1.6, COURO)
    t.elipse(anda(c, ang, 2), 2.4, 2.4, FERRUGEM)


def fogo(t, a, b, larg, fase=0):
    """O sopro: fogo em camadas, com fagulhas em volta."""
    s = random.Random(fase)
    pts = iguais(bez(a, (a[0] + (b[0] - a[0]) * .3, a[1] + (b[1] - a[1]) * .15),
                     (a[0] + (b[0] - a[0]) * .7, a[1] + (b[1] - a[1]) * .75), b, 24), 2)
    n = len(pts) - 1
    onda = [s.uniform(0, 6) for _ in range(3)]
    yy, xx = t.yy, t.xx

    def raio(k, m):
        """Cresce até a ponta, com línguas nas beiradas."""
        lingua = math.sin(k * 15 + onda[0]) * .2 + math.sin(k * 27 + onda[1]) * .12
        return max(.5, (3 + larg * k ** .8) * m * (1 + lingua * k))

    for cor_, m in zip(BRASA, (1, .74, .48, .24)):
        mask = np.zeros((t.h, t.w), bool)
        for i, (x, y) in enumerate(pts):
            k = i / n
            if k > .55 + .45 * m:
                break
            r = raio(k, m)
            mask |= (xx - x) ** 2 + ((yy - y) * 1.08) ** 2 <= r * r
        t.px[mask, :3] = cor_
        t.px[mask, 3] = 255
    # Línguas soltas
    dx, dy = b[0] - a[0], b[1] - a[1]
    d = math.hypot(dx, dy)
    for _ in range(9):
        k = s.uniform(.35, 1)
        lado = s.choice((-1, 1)) * (raio(k, 1) + s.uniform(1, 6))
        x, y = a[0] + dx * k - dy / d * lado, a[1] + dy * k + dx / d * lado
        mask = (xx - x) ** 2 + (yy - y) ** 2 <= s.uniform(1, 6)
        t.px[mask] = (*s.choice(BRASA[:3]), 255)


def dragao(cab=(-50, -130, -8, 26), peito=-3, sobe=0, abre=1, bate=(0, 0), rabo=0, fechado=False, brilho=0, sopro=None):
    t = Boneco(*QUADRO)

    def p(x, y):
        return x + peito * (y / -80), y - sobe

    asa(t, p(18, -88), abre, bate[1] - 11, True, 3)
    espada(t, (-66, -1), 190, 30, 2.4, LAMINA)  # de quem tentou antes
    r = bez(p(44, -26), (92, 6), (140 + rabo * .3, -4), (126 + rabo, -50), 18)
    tubo(t, r, 17, 3, ESCAMA)
    for i in range(2, 18, 2):
        nx, ny = normal(r, i)
        k = 15 - i * .7
        t.poligono([(r[i][0] + nx * k, r[i][1] + ny * k), (r[i][0] + nx * (k + 9), r[i][1] + ny * (k + 9)),
                    (r[min(18, i + 1)][0] + nx * (k - 2), r[min(18, i + 1)][1] + ny * (k - 2))], CHIFRE, .5)
    x, y = r[-1]
    for a in (150, 185, 215):
        t.membro((x, y + 2), anda((x, y), a, 17), 2.4, .5, CHIFRE)
    t.elipse(p(42, -30), 21, 24, ESCAMA_T)
    c = bez(p(34, -34), p(24, -56), p(8, -62), p(-2, -82), 14)
    tubo(t, c, 31, 24, ESCAMA)
    x, y, a, b = cab
    n = bez(p(0, -82), p(10, -122), (x + 44, y + 2), (x + 8, y + 2), 18)
    for i in range(1, 17, 2):
        nx, ny = normal(n, i)
        k = -(18 - i * .4)
        t.poligono([(n[i - 1][0] + nx * k * .6, n[i - 1][1] + ny * k * .6),
                    (n[i][0] + nx * (k - 12) + 3, n[i][1] + ny * (k - 12)),
                    (n[i + 1][0] + nx * k * .6, n[i + 1][1] + ny * k * .6)], CHIFRE, .5)
    tubo(t, n, 21, 11.5, ESCAMA)
    linha = c[3:12] + n[3:17]
    for _ in range(3):
        linha = [linha[0]] + [tuple((linha[i - 1][e] + 2 * linha[i][e] + linha[i + 1][e]) / 4 for e in (0, 1))
                              for i in range(1, len(linha) - 1)] + [linha[-1]]
    linha = iguais(linha, 5)
    for i in range(1, len(linha) - 1):
        nx, ny = normal(linha, i)
        r_ = 27 - 15.5 * i / (len(linha) - 1)
        q = linha[i]
        o, f = (q[0] + nx * r_ * .84, q[1] + ny * r_ * .84), (q[0] + nx * r_ * .2, q[1] + ny * r_ * .2)
        t.membro(o, f, 3.4, 3, VENTRE)
        if i > 4:  # o fogo sobe pela garganta, entre as placas
            for k in range(9):
                u = k / 8
                t.ponto(o[0] + (f[0] - o[0]) * u, o[1] + (f[1] - o[1]) * u + 3, BRASA[min(3, (1 if i % 2 else 2) + (brilho > .8)) if 1 < k < 7 else 0])
    s = random.Random(9)
    for _ in range(34):
        u = s.choice(c[2:]) if s.random() < .6 else s.choice(n[2:14])
        q = (u[0] + s.uniform(3, 18), u[1] + s.uniform(-9, 11))
        for k in (-2, -1, 0, 1, 2):
            t.ponto(q[0] + k, q[1] + (2 - abs(k)) // 2, ESCAMA[3 if s.random() < .12 else 1])
    asa(t, p(14, -88), abre, bate[0] - 4, False, 7)
    # Lança partida no ombro
    b = p(26, -72)
    t.membro(b, anda(b, 140, 26), 1.3, 1.3, MADEIRA)
    tesouro(t)
    # Cobranças espetadas nos espinhos e nas escamas
    for i, a in ((5, 14), (11, -10)):
        nx, ny = normal(n, i)
        pende(t, (n[i][0] - nx * 25, n[i][1] - ny * 25), a)
    pende(t, p(30, -66), 8)
    for x0, rampa in ((44, ESCAMA), (6, ESCAMA)):
        t.elipse(p(x0 + 2, -30), 17, 21, rampa)
        for i, j in ((-6, -9), (3, -11), (-9, 0), (1, -2), (9, -4), (-4, 7), (6, 6)):
            q = p(x0 + 2 + i, -30 + j)
            for k in (-2, -1, 0, 1, 2):
                t.ponto(q[0] + k, q[1] + (2 - abs(k)) // 2, rampa[1 if j < 0 else 0])
        t.membro((x0 - 2, -14), (x0 - 11, -7), 7.4, 6, rampa)
        for i in range(3):
            a0 = (x0 - 19 + i * 7, -6)
            t.membro(a0, (a0[0] - 8, -1.4), 3, .7, CHIFRE)
    # Braço da frente, com as garras abertas
    o = p(-12, -74)
    cot = (o[0] - 9, o[1] + 20)
    mao = (cot[0] - 22, cot[1] - 6)
    t.membro(o, cot, 8.5, 6, ESCAMA)
    t.poligono([(cot[0] + 2, cot[1] - 2), (cot[0] + 10, cot[1] + 10), (cot[0] - 3, cot[1] + 5)], CHIFRE, .5)
    t.membro(cot, mao, 6, 4.4, ESCAMA)
    for a in (-100, -72, -44, -12):
        k = anda(mao, a, 9)
        t.membro(mao, k, 2.6, 2, ESCAMA)
        t.membro(k, anda(k, a + 40, 8), 2, .5, CHIFRE)
    # A lista do que se deve, desenrolada até o chão
    a0 = (mao[0] - 8, mao[1] + 7)
    n = max(2, round((-8 - a0[1]) / 5.6))
    rolo = [(a0[0] + 5 * math.sin(k * .62) + rabo * .1 * k / n, a0[1] + k * 5.6) for k in range(n + 1)]
    for k in range(n):
        (xa, ya), (xb, yb) = rolo[k], rolo[k + 1]
        t.poligono([(xa - 8, ya), (xa + 8, ya), (xb + 8, yb + .6), (xb - 8, yb + .6)], PERGAMINHO, .9 if k % 5 < 3 else .4)
        for v in (1, 3):
            for u in range(-6, 3 + k % 3):
                t.ponto(xa + (xb - xa) * v / 5.6 + u, ya + v + .6, PERGAMINHO[1 if u < 1 else 0])
    t.membro((rolo[-1][0] - 8, rolo[-1][1]), (rolo[-1][0] + 8, rolo[-1][1]), 2.2, 2.2, PERGAMINHO)
    t.elipse((rolo[-2][0] + 4, rolo[-2][1]), 4, 4, CERA)
    t.membro((a0[0] - 9, a0[1]), (a0[0] + 9, a0[1]), 2, 2, PERGAMINHO)
    for k in (-7, -1, 5):
        t.membro((mao[0] - 7 + k, mao[1] + 1), (mao[0] - 9 + k, mao[1] + 9), 2, .6, CHIFRE)
    if sopro:
        fogo(t, giro(x, y, a)(-34, 6), *sopro)
    cabeca(t, (x, y), a, cab[3], fechado, brilho)
    return t.fecha()


def quadros():
    q = []
    for i in range(6):  # 0-5 parado, com a brasa subindo pela garganta
        f = i / 6 * math.tau

        def s(d):
            return math.sin(f + d)

        q.append(dragao(cab=(-50 + 2 * s(1), -130 + 2 * s(.4), -8 + 2 * s(2), 24 + 4 * s(1)), peito=-3 + 1.2 * s(0),
                        sobe=1.2 * s(0), bate=(3 * s(.6), 3 * s(.2)), rabo=5 * s(2), fechado=i == 4))
    # 6-11 mordida: recolhe o pescoço e avança
    q.append(dragao(cab=(-26, -140, 16, 4), peito=6, sobe=1, bate=(-5, -4)))
    q.append(dragao(cab=(-86, -92, -26, 38), peito=-10, bate=(9, 7)))
    q.append(dragao(cab=(-104, -52, -30, 12), peito=-16, sobe=-1, bate=(14, 11)))
    q.append(dragao(cab=(-102, -54, -28, 8), peito=-15, sobe=-1, bate=(12, 9)))
    q.append(dragao(cab=(-82, -96, -10, 6), peito=-9, bate=(6, 5)))
    q.append(dragao(cab=(-54, -126, 2, 6), peito=-3, bate=(2, 1)))
    # 12-13 leva golpe
    q.append(dragao(cab=(-28, -138, 24, 32), peito=9, sobe=1, bate=(-6, -4), rabo=6, fechado=True))
    q.append(dragao(cab=(-38, -134, 12, 14), peito=4, bate=(-3, -2), rabo=3, fechado=True))
    # 14-23 Sopro de Cinzas: enche o peito, sopra e a chama não para quieta
    q.append(dragao(cab=(-38, -138, 10, 3), peito=5, sobe=2, bate=(-6, -4)))
    q.append(dragao(cab=(-22, -146, 22, 3), peito=10, sobe=2, bate=(-7, -5), fechado=True))
    q.append(dragao(cab=(-18, -148, 26, 12), peito=12, sobe=2, bate=(-9, -7), brilho=.6))
    q.append(dragao(cab=(-46, -126, -8, 36), peito=-4, bate=(8, 6), brilho=1, sopro=((-104, -62), 7, 1)))
    for i in range(4):
        j = i % 2
        q.append(dragao(cab=(-52 - j, -116 + j, -22 + 2 * j, 40), peito=-8, sobe=-1, bate=(12 - 3 * j, 9 - 3 * j),
                        brilho=1.05, sopro=((-134 + 3 * j, -20), 17 + j * 2, 10 + i)))
    q.append(dragao(cab=(-52, -118, -14, 22), peito=-6, bate=(6, 5), brilho=.5))
    q.append(dragao(cab=(-46, -128, 0, 6), peito=-2, bate=(2, 1), fechado=True))
    # 24-29 cai em cima do próprio ouro
    q.append(dragao(cab=(-22, -142, 34, 38), peito=12, sobe=2, bate=(-8, -6), rabo=8, fechado=True))
    q.append(dragao(cab=(-66, -108, -18, 20), peito=-8, sobe=-2, abre=.7, bate=(20, 16), fechado=True))
    q.append(esmaga(dragao(cab=(-92, -52, -26, 10), peito=-16, sobe=-5, abre=.5, bate=(34, 28), fechado=True), .92))
    chao = esmaga(dragao(cab=(-96, -26, -6, 4), peito=-20, sobe=-8, abre=.4, bate=(44, 36), fechado=True), .82)
    q += [chao, some(chao, .4), some(chao, .8)]
    return q
