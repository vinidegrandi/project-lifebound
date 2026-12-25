"""O Dragão dos Boletos: asas de papel, ouro debaixo dos pés e juros na boca."""
import math
import random

import numpy as np

from boss_base import bez, esmaga, giro, iguais, normal, pedestal, quadro, some, tubo
from gerar_arte import OSSO, OURO, cor

ESCAMA = [cor(c) for c in ("4a1020", "861f2c", "c0392f", "ee7a4a")]
ESCAMA_T = [cor(c) for c in ("360c1c", "621726", "8f2a2c", "b8503a")]
VENTRE = [cor(c) for c in ("a07a4c", "d6b47c", "f4e0b0", "fff8e0")]
PAPEL = [cor(c) for c in ("9a8a78", "d2c4a4", "f2e8cc", "fffaea")]
PAPEL_T = [cor(c) for c in ("6a5e62", "98897e", "c0b296", "dccfae")]
TINTA = cor("3a3044")
CARIMBO = cor("c8283a")
FOGO = [cor(c) for c in ("c8321c", "f47a1c", "ffc83c", "fff6b0")]
COURO = [cor(c) for c in ("3a2018", "6a3c24", "9a6236", "c89054")]
CHIFRE = [cor(c) for c in ("3a2a34", "6a5058", "a88c84", "e0cdb4")]
VIDRO = [cor(c) for c in ("5aa0a8", "a4e0d8", "e8fff4", "ffffff")]


def folha(t, a, b, c, d, rampa, luz, sorte, carimbo=False):
    """Um boleto de quatro cantos: linhas, código de barras e, às vezes, carimbo."""
    t.poligono([a, b, c, d], rampa, luz)

    def q(u, v):
        x = (a[0] * (1 - u) + b[0] * u) * (1 - v) + (d[0] * (1 - u) + c[0] * u) * v
        y = (a[1] * (1 - u) + b[1] * u) * (1 - v) + (d[1] * (1 - u) + c[1] * u) * v
        return x, y

    apagada = rampa[0]
    for v in (.16, .28, .4, .52):
        ate = .55 + sorte.random() * .3
        for k in range(40):
            u = .14 + k / 40 * (ate - .1)
            t.ponto(*q(u, v), apagada)
    # Código de barras
    u = .14
    while u < .86:
        larga = sorte.choice((.018, .018, .045))
        for m in range(int(larga / .018) or 1):
            for k in range(16):
                t.ponto(*q(u + m * .018, .66 + k / 16 * .22), TINTA)
        u += larga + sorte.choice((.035, .05))
    if carimbo:
        for k in range(60):
            f = k / 60 * math.tau
            x, y = q(.58, .3)
            t.ponto(x + math.cos(f) * 8, y + math.sin(f) * 5 - math.cos(f) * 2, CARIMBO)
        for k in range(-5, 6):
            x, y = q(.58, .3)
            t.ponto(x + k, y - k * .28, CARIMBO)
            t.ponto(x + k, y - k * .28 + 1, CARIMBO)


def asa(t, ombro, abre, bate, tras, semente):
    """`abre` de 0 a 1 e `bate` em graus."""
    sorte = random.Random(semente)
    rampa, osso = (PAPEL_T, ESCAMA_T) if tras else (PAPEL, ESCAMA)
    g = giro(ombro[0], ombro[1], bate)
    e = .72 + .28 * abre

    def p(x, y):
        return g(x * e, y * e)

    punho = p(26, -62)
    pontas = [p(74, -92), p(104, -58), p(104, -16), p(74, 14)]
    raizes = [punho, p(33, -48), p(30, -32), p(22, -16), p(8, 2)]
    # Uma fileira de folhas presas em cada vão, de baixo para cima
    for i in (3, 2, 1, 0):
        a, b = raizes[i], pontas[i]
        c = pontas[i + 1] if i < 3 else p(40, 26)
        d = raizes[i + 1]
        # Duas folhas por vão, com a barra irregular
        m1 = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        m2 = ((d[0] + c[0]) / 2, (d[1] + c[1]) / 2 + 4)
        fora = ((b[0] + c[0]) / 2 + 1, (b[1] + c[1]) / 2)
        folha(t, m1, b, (c[0] - (c[0] - fora[0]) * .15, c[1] - (c[1] - fora[1]) * .15), m2, rampa,
              .5 if i % 2 else .9, sorte, not tras and i == 1)
        folha(t, a, (m1[0] + 3, m1[1]), (m2[0] + 3, m2[1] + 3), d, rampa, .9 if i % 2 else .5, sorte)
    # Ossos por cima
    for q in pontas:
        t.membro(punho, q, 2.6, 1.2, osso)
        t.membro(q, (q[0] + 4, q[1] - 1), 1.6, .5, OSSO)
    t.membro(ombro, punho, 6.5, 4, osso)
    t.elipse(punho, 4.6, 4.6, osso)
    t.membro(punho, (punho[0] - 6, punho[1] - 10), 2.6, .7, OSSO)


def moedas(t):
    sorte = random.Random(5)
    for fila, (y, larga, n) in enumerate(((-9, 40, 9), (-5, 56, 13), (-1.5, 68, 17))):
        for i in range(n):
            x = 14 - larga + 2 * larga * i / (n - 1) + sorte.uniform(-2, 2)
            t.elipse((x, y + sorte.uniform(-1.5, 1)), 5.4, 2.7, OURO, sorte.uniform(-.4, .4))
    for x, y in ((-34, -5), (6, -11), (62, -5)):
        t.elipse((x, y), 4.2, 4.6, OURO)
        t.ponto(x, y - 1, OURO[0])
        t.ponto(x, y, OURO[0])
        t.ponto(x, y + 1, OURO[0])


def cabeca(t, c, ang, abre, fechado=False, brilho=0):
    E = 1.2
    g = giro(c[0], c[1], ang)

    def p(x, y):
        return g(x * E, y * E)

    g0 = giro(*p(4, 3), ang - abre)

    def q0(x, y):
        return g0(x * E, y * E)

    # Chifres
    for dx, dy, r in ((0, 2, ESCAMA_T), (0, 0, None)):
        pts = bez(p(6 + dx, -8 + dy), p(20, -14 + dy), p(28, -20 + dy), p(35 + dx, -32 + dy), 10)
        tubo(t, pts, 5, 1, CHIFRE)
    t.poligono([p(6, -2), p(24, -4), p(12, 5)], ESCAMA, .3)
    t.poligono([p(5, 2), p(20, 6), p(6, 9)], ESCAMA, -.1)
    # Queixo com barbicha
    t.poligono([q0(-14, 6), q0(-19, 16), q0(-22, 5)], CHIFRE, .5)
    t.membro(q0(1, 2), q0(-25, 4), 8, 4.4, ESCAMA)
    if abre > 6:
        t.poligono([p(3, 0), p(-25, 4), q0(-24, 0), q0(-2, 1)], [cor(c) for c in ("3a0f1c", "5c1a2a", "8d2836", "c84850")], .1)
        if brilho:
            t.elipse(q0(-9, -4), 9 * brilho, 5 * brilho, FOGO)
        for x in (-22, -16, -10):
            t.poligono([q0(x - 1.8, .6), q0(x + 1.8, .6), q0(x - .6, -5)], OSSO, .9)
    t.membro(p(-4, -2), p(-27, 0), 11.5, 7.4, ESCAMA)
    t.elipse(p(1, -4), 16, 13, ESCAMA, math.radians(ang))
    t.elipse(p(-28, -4), 5, 4, ESCAMA, math.radians(ang))
    for x in (-27, -20, -12):
        t.poligono([p(x - 1.8, 4), p(x + 2, 4), p(x - .4, 10 if x == -27 else 8)], OSSO, .9)
    for k in (0, 1):
        t.ponto(*p(-29 + k, -5), ESCAMA_T[0])
    # Pincenê de contador
    o = p(-7, -5)
    t.elipse(o, 6.4, 5.4, OURO)
    t.elipse(o, 4.8, 3.8, VIDRO)
    if fechado:
        for k in range(-3, 4):
            t.ponto(o[0] + k, o[1], TINTA)
    else:
        for j in (-1, 0, 1, 2):
            t.ponto(o[0] - 1, o[1] + j, TINTA)
            t.ponto(o[0], o[1] + j, TINTA)
    for k in range(-7, 5):
        t.ponto(*p(-7 + k, -11 + (k + 3) * -.25), ESCAMA_T[0])
        t.ponto(*p(-7 + k, -10 + (k + 3) * -.25), ESCAMA_T[0])
    for k in range(11):  # cordinha
        t.ponto(o[0] + 6 + k, o[1] + 1 + 4 * math.sin(k / 10 * math.pi), OURO[3])


def chama(t, a, b, larg, fase=0):
    """O sopro: fogo em camadas, com boletos voando no meio."""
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

    for cor_, m in zip(FOGO, (1, .74, .48, .24)):
        mask = np.zeros((t.h, t.w), bool)
        for i, (x, y) in enumerate(pts):
            k = i / n
            if k > .55 + .45 * m:
                break
            r = raio(k, m)
            mask |= (xx - x) ** 2 + ((yy - y) * 1.08) ** 2 <= r * r
        t.px[mask, :3] = cor_
        t.px[mask, 3] = 255
    # Línguas soltas e boletos em chamas
    dx, dy = b[0] - a[0], b[1] - a[1]
    d = math.hypot(dx, dy)
    for _ in range(9):
        k = s.uniform(.35, 1)
        lado = s.choice((-1, 1)) * (raio(k, 1) + s.uniform(1, 6))
        x, y = a[0] + dx * k - dy / d * lado, a[1] + dy * k + dx / d * lado
        mask = (xx - x) ** 2 + (yy - y) ** 2 <= s.uniform(1, 6)
        t.px[mask] = (*s.choice(FOGO[:3]), 255)
    if larg > 10:
        for k in (.34 + fase % 3 * .1, .72 + fase % 2 * .1):
            x, y = a[0] + dx * k, a[1] + dy * k
            g = giro(x, y, s.uniform(-50, 50))
            t.poligono([g(-6, -4), g(6, -4), g(6, 4), g(-6, 4)], PAPEL, .9)
            for u in (-4, -2, 1, 3):
                t.membro(g(u, 0), g(u, 2), .5, .5, [TINTA] * 4)


def dragao(cab=(-44, -128, 4, 6), peito=0, sobe=0, abre=1, bate=(0, 0), rabo=0, fechado=False, brilho=0,
           sopro=None, patas=(0, 0)):
    t = quadro()

    def p(x, y):
        return x + peito * (y / -80), y - sobe

    asa(t, p(20, -92), abre, bate[1] - 14, True, 3)
    # Rabo por trás do ouro, com um lacre na ponta
    r = bez(p(44, -26), (92, 4), (136 + rabo * .3, -8), (124 + rabo, -48), 18)
    tubo(t, r, 16, 3.5, ESCAMA)
    for i in range(3, 18, 2):
        nx, ny = normal(r, i)
        k = 14 - i * .6
        t.poligono([(r[i][0] + nx * k, r[i][1] + ny * k), (r[i][0] + nx * (k + 6), r[i][1] + ny * (k + 6)),
                    (r[min(18, i + 1)][0] + nx * (k - 2), r[min(18, i + 1)][1] + ny * (k - 2))], CHIFRE, .5)
    x, y = r[-1]
    t.poligono([(x, y - 1), (x + 9, y - 12), (x + 1, y - 22), (x - 9, y - 11)], ESCAMA, .5)
    # Pernas de trás
    t.elipse(p(42, -30), 21, 24, ESCAMA_T)
    # Corpo
    c = bez(p(34, -34), p(24, -56), p(8, -62), p(-2, -82), 14)
    tubo(t, c, 31, 23, ESCAMA)
    # Pescoço
    x, y, a, b = cab
    n = bez(p(0, -82), p(8, -118), (x + 40, y + 4), (x + 8, y + 2), 18)
    for i in range(2, 16, 2):
        nx, ny = normal(n, i)
        k = -(17 - i * .4)
        t.poligono([(n[i - 1][0] + nx * k * .6, n[i - 1][1] + ny * k * .6), (n[i][0] + nx * (k - 8), n[i][1] + ny * (k - 8)),
                    (n[i + 1][0] + nx * k * .6, n[i + 1][1] + ny * k * .6)], CHIFRE, .5)
    tubo(t, n, 20, 11, ESCAMA)
    # Ventre de placas, da barriga ao queixo
    linha = c[3:12] + n[3:17]
    for _ in range(3):  # alisa a emenda do peito com o pescoço
        linha = [linha[0]] + [tuple((linha[i - 1][e] + 2 * linha[i][e] + linha[i + 1][e]) / 4 for e in (0, 1))
                              for i in range(1, len(linha) - 1)] + [linha[-1]]
    linha = iguais(linha, 5)
    for i in range(1, len(linha) - 1):
        nx, ny = normal(linha, i)
        r_ = 27 - 15.5 * i / (len(linha) - 1)
        q = linha[i]
        t.membro((q[0] + nx * r_ * .84, q[1] + ny * r_ * .84), (q[0] + nx * r_ * .2, q[1] + ny * r_ * .2), 3.4, 3, VENTRE)
    # Escamas
    s = random.Random(9)
    for _ in range(26):
        u = s.choice(c[2:]) if s.random() < .6 else s.choice(n[2:14])
        q = (u[0] + s.uniform(3, 17), u[1] + s.uniform(-8, 10))
        for d in (-2, -1, 0, 1, 2):
            t.ponto(q[0] + d, q[1] + (2 - abs(d)) // 2, ESCAMA[1])
    asa(t, p(14, -88), abre, bate[0], False, 7)
    # Perna da frente e braço curto
    moedas(t)
    for x0, y0, ramp in ((44, patas[1], ESCAMA), (6, patas[0], ESCAMA)):
        t.elipse(p(x0 + 2, -30 - y0), 16, 20, ramp)
        for i, j in ((-6, -9), (3, -11), (-9, 0), (1, -2), (9, -4), (-4, 7), (6, 6)):
            q = p(x0 + 2 + i, -30 - y0 + j)
            for d in (-2, -1, 0, 1, 2):
                t.ponto(q[0] + d, q[1] + (2 - abs(d)) // 2, ESCAMA[1 if j < 0 else 0])
        t.membro((x0 - 2, -14 - y0), (x0 - 10, -7 - y0), 7, 6, ramp)
        for i in range(3):
            a0 = (x0 - 17 + i * 7, -6 - y0)
            t.membro(a0, (a0[0] - 6, -2.4 - y0), 2.8, .8, OSSO)
    o = p(-12, -74)
    cot = (o[0] - 6, o[1] + 17)
    mao = (cot[0] - 18, cot[1] - 5)
    t.membro(o, cot, 7, 5.5, ESCAMA)
    t.membro(cot, mao, 5.5, 4, ESCAMA)
    # Saco de moedas na garra
    x, y = mao[0] - 4, mao[1] + 12
    t.elipse((x, y), 11, 10.5, COURO)
    t.poligono([(x - 7, y - 14), (x + 7, y - 14), (x + 4, y - 8), (x - 4, y - 8)], COURO, .8)
    t.membro((x - 4, y - 9), (x + 4, y - 9), 1.6, 1.6, OURO)
    t.elipse((x - 1, y + 1), 5, 5, OURO)
    for k in range(-2, 3):
        t.ponto(x - 1, y + 1 + k, OURO[0])
    for i in range(3):
        a0 = (mao[0] - 6 + i * 4, mao[1] - 2)
        t.membro(a0, (a0[0] - 3, a0[1] + 6), 2, .7, OSSO)
    x, y, a, b = cab
    if sopro:
        chama(t, giro(x, y, a)(-34, 6), sopro[0], sopro[1], sopro[2])
    cabeca(t, (x, y), a, b, fechado, brilho)
    return t.fecha()


def quadros():
    q = []
    for i in range(6):  # 0-5 parado, contando o que tem no saco
        f = i / 6 * math.tau

        def s(d):
            return math.sin(f + d)

        q.append(dragao(cab=(-44 + 2 * s(1), -132 + 2 * s(.4), 4 + 2 * s(2), 5 + 4 * max(0, s(1))), peito=1.2 * s(0),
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
    # 14-23 Juros em Chamas: enche o peito, sopra e a chama não para quieta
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


def trofeu():
    """O boleto pago, enrolado em cima de um punhado de moedas."""
    t = pedestal()
    for x, y in ((-8, -22), (8, -22), (0, -21)):
        t.elipse((x, y), 5, 2.6, OURO)
    sorte = random.Random(2)
    folha(t, (-10, -45), (10, -47), (11, -26), (-9, -24), PAPEL, .5, sorte)
    verde = [cor(c) for c in ("1f5a34", "3f9a4a", "7ed069", "c8f49a")]
    t.membro((-5, -37), (-1, -32), 1.9, 1.9, verde)
    t.membro((-1, -32), (8, -43), 1.9, 1.9, verde)
    return t.fecha()
