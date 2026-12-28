"""Os monstros dos treinos e do trabalho. As convenções estão em monstro_base.py."""
import math
import random

from boss_base import bez
from gerar_arte import CONTORNO, COURO, OSSO, OURO, anda, cor, folha
from monstro_base import (BRASA, CARNE, CERA, FERRUGEM, FERRUGEM_T, FUNDO, LAMINA, LOURO, MADEIRA, MUSGO, PALIDO,
                          PERGAMINHO, TRAPO, X, Y, Boneco, carta, chama, dobra, junta, livro, mistura, passada, quadros,
                          r4, trapos)

# --------------------------------------------------- musculação: Ogro da Montanha
# A clava é um tronco com uma mó em cada ponta. Ele a segura como um halter.
OGRO = r4("26302c", "44543f", "6c7c54", "a3aa74")
OGRO_T = r4("1b2322", "303d32", "4c5a42", "727c56")
MO = r4("2c2e38", "4c4f5a", "767a80", "aeb0ac")


def ogro(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    a, b = passada(passo), passada(None if passo is None else passo + math.pi)
    dx = mistura(atq, 3, 0, -6) + 6 * dor
    q = (X + 2 + dx * .5, 53 + .6 * s + (0 if passo is None else abs(math.cos(passo)) - 1) + 2 * max(0, atq))

    def perna(o, pe, sobe, rampa):
        p = (pe, Y - 3 - sobe)
        j = dobra(t, o, p, (13, 13), (7.6, 6, 4.8), rampa, 1)
        t.membro((p[0] + 2, p[1] + 1), (p[0] - 6, p[1] + 1.6), 3.4, 2.4, rampa)
        for i in range(3):
            t.ponto(p[0] - 8 + i * 2, p[1] + 3, OSSO[2])
        t.membro(junta(o, p, 13, 13, 1), (j[0] + (p[0] - j[0]) * .6, j[1] + (p[1] - j[1]) * .6), 5.4, 5, PERGAMINHO)
        for k in (.15, .4, .62):  # faixas de pano nas canelas
            c = (j[0] + (p[0] - j[0]) * k, j[1] + (p[1] - j[1]) * k)
            t.membro((c[0] - 5, c[1] + 1), (c[0] + 5, c[1] - 1), .5, .5, [PERGAMINHO[1]] * 4)

    lean = mistura(atq, 8, -5, -24) + 12 * dor - s
    # Por onde passa a clava, e as duas mãos nela
    c = mistura(atq, (X + 1, 0), (X - 3, 53), (X - 25, 60))
    c = (c[0] + dx * .6, c[1] + 1.2 * s)
    ang = mistura(atq, 4, -7, 16) + 6 * dor + (0 if passo is None else 5 * math.sin(passo))
    comp = mistura(atq, 28, 27, 22)

    def na_clava(k):
        r = math.radians(ang)
        return c[0] + math.cos(r) * comp * k, c[1] + math.sin(r) * comp * k

    corpo = dict(dx=dx * .5, dy=q[1] - 53, ang=lean, eixo=(X + 2, 53))
    with t.junto(**corpo):
        ombro_t, ombro_f = t.p((X + 12, 27)), t.p((X - 13, 28))
    dobra(t, ombro_t, na_clava(.42), (15, 15), (7, 6, 4.6), OGRO_T, -1)
    perna((q[0] + 7, q[1]), X + 15 - b[0], b[1], OGRO_T)
    perna((q[0] - 6, q[1]), X - 9 - a[0] - 5 * max(0, atq), a[1], OGRO)
    with t.junto(**corpo):
        # Barriga, peito e costas enormes
        t.elipse((X + 2, 47), 15, 13, OGRO)
        t.elipse((X + 1, 32), 20, 14, OGRO)
        t.elipse((X - 8, 33), 8, 7, OGRO)
        t.elipse((X + 6, 33), 8.4, 7, OGRO)
        for i in range(3):
            for u in (-4, -3, -2, 1, 2, 3):
                t.ponto(X - 3 + u, 42 + i * 3, OGRO[1])
        # Pele de urso num ombro só, tanga e cinto largo de quem levanta peso
        t.membro((X + 12, 21), (X - 8, 47), 3.6, 2.6, COURO)
        for i in range(5):
            t.membro((X + 15 - i * 3, 19 + i * 3), (X + 18 - i * 3, 27 + i * 3), 2, .5, COURO)
        trapos(t, (X - 12, 56), (X + 16, 55), 14, 6, TRAPO, .4, 4)
        t.membro((X - 12, 53), (X + 16, 52), 4.4, 4.4, COURO)
        t.elipse((X - 1, 53), 5, 4.4, FERRUGEM)
        t.elipse((X - 1, 53), 2.4, 2, FUNDO)
        # Cabeça enterrada nos ombros, presas e orelhas rasgadas
        t.membro((X - 12, 22), (X + 9, 20), 6, 7, OGRO)
        t.poligono([(X + 2, 14), (X + 12, 9), (X + 4, 19)], OGRO_T, .4)
        t.elipse((X - 5, 14), 8.4, 9, OGRO)
        t.membro((X - 10, 19), (X - 2, 20), 5, 4.6, OGRO)
        t.membro((X - 13, 11), (X - 1, 9), 1.6, 1.8, OGRO)
        t.membro((X - 12, 13), (X - 1, 12), .9, .9, FUNDO)
        t.pontos(((X - 11, 13), (X - 10, 13), (X - 5, 12), (X - 4, 12)), BRASA[2 if atq else 1])
        if atq or dor:
            t.membro((X - 13, 21), (X - 3, 21), 1.8, 1.8, FUNDO)
        else:
            t.membro((X - 14, 20), (X - 3, 20), .6, .6, FUNDO)
        for x, h in ((X - 13, 6), (X - 4, 7)):
            t.poligono([(x - 1.6, 21), (x + 1.8, 21), (x - .4, 21 - h)], OSSO, .9)
        t.poligono([(X - 1, 8), (X + 4, 1), (X + 3, 10)], OSSO, .4)  # chifre partido
        for i in range(5):  # tranças
            t.membro((X + 3, 8 + i * 2.4), (X + 12 + i, 12 + i * 3.4), 1.6, .6, TRAPO)
    # A clava
    t.membro(na_clava(-1), na_clava(1), 2.6, 2.6, MADEIRA)
    for k in (-.86, .86):
        o = na_clava(k)
        with t.junto(o[0], o[1], ang):
            t.elipse((0, 0), 5, 11, MO)
            t.elipse((-1.6, 0), 3.8, 9, MO)
            t.elipse((-1.6, 0), 1.7, 2.6, FUNDO)
            for v in (-6, 5):
                t.membro((-3, v), (0, v + 1), .5, .5, [MO[0]] * 4)
    m = na_clava(-.3)
    dobra(t, ombro_f, m, (15, 15), (8, 6.6, 5), OGRO, 1)
    with t.junto(**corpo):
        t.elipse((X - 13, 27), 9, 8, OGRO)
    for p in (m, na_clava(.42)):
        t.elipse(p, 4.4, 4, OGRO)
        t.membro((p[0] - 3, p[1] - 3), (p[0] + 3, p[1] - 3), 1.6, 1.6, PERGAMINHO)
    return t.fecha()


# -------------------------------------------------------------- cardio: Lobo Atroz
# Vive correndo: faixas nas patas, língua de fora e a corrente que arrebentou.
PELO = r4("14131f", "2a2a3c", "4a4c62", "8488a0")
PELO_T = r4("100f19", "1f1f2d", "343548", "555870")


def lobo(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    sorte = random.Random(4)
    # Do galope: 1 esticado, -1 encolhido. Parado, as quatro patas no chão.
    corre = 1 if passo is not None else max(0, atq) if atq > 0 else 0
    k = math.cos(passo) if passo is not None else 1

    def meio(a, b, f):
        return [tuple(p[e] + (q[e] - p[e]) * f for e in (0, 1)) for p, q in zip(a, b)]

    def pata(em_pe, encolhida, esticada):
        galope = meio(encolhida, esticada, (k + 1) / 2)
        return meio(em_pe, galope, corre)

    dx = mistura(atq, 3, 0, -9) + 3 * dor
    dy = (-2 * k if passo is not None else 0) + mistura(atq, 4, 0, -7) + .5 * s
    lean = (4 * math.sin(passo) if passo is not None else 0) + mistura(atq, -3, 0, 5) + 5 * dor

    def tufo(p, a, c, r=2.6, rampa=PELO):
        t.membro(p, anda(p, a, c), r, .5, rampa)

    def perna(pts, rs, rampa, faixa=False):
        for i in range(len(pts) - 1):
            t.membro(pts[i], pts[i + 1], rs[i], rs[i + 1], rampa)
        p, j = pts[-1], pts[-2]
        t.membro(p, (p[0] - 6, p[1] + .6), 2.8, 2.2, rampa)
        for i in range(3):
            t.membro((p[0] - 5 - i * 1.4, p[1] + .4), (p[0] - 8 - i * 1.6, p[1] + 2.2), 1, .4, OSSO)
        if faixa:
            a, b = meio([j], [p], .4)[0], meio([j], [p], .85)[0]
            t.membro(a, b, 3.8, 3.4, PERGAMINHO)
            for f in (.3, .7):
                c = meio([a], [b], f)[0]
                t.pontos(((c[0], c[1] - 1), (c[0] + 1, c[1])), PERGAMINHO[0])

    # O corpo mexe, as patas no chão não
    def solta(pts):
        return [t.p(pts[0])] + [(x + dx * corre, y + min(0, dy) * corre) for x, y in pts[1:]]

    corpo = dict(dx=dx, dy=dy, ang=lean, eixo=(X + 10, 46))
    with t.junto(**corpo):
        t.tubo(bez((X + 34, 44), (X + 44, 42), (X + 50, 34), (X + 58, 40 + 3 * s), 10), 3, 1, PELO_T, 5)
        for i in range(4):
            tufo((X + 44 + i * 3, 41 - i), 110 - i * 12, 8, 2.4, PELO_T)
        tras = solta(pata([(X + 28, 48), (X + 36, 58), (X + 32, 67), (X + 36, Y - 2)],
                          [(X + 28, 46), (X + 24, 58), (X + 14, 62), (X + 6, 71)],
                          [(X + 28, 46), (X + 34, 58), (X + 44, 64), (X + 50, 74)]))
        frente = solta(pata([(X - 2, 46), (X - 3, 60), (X - 1, Y - 2)], [(X - 2, 46), (X + 2, 60), (X + 12, 67)],
                            [(X - 2, 46), (X - 14, 58), (X - 22, 71)]))
        tras_f = solta(pata([(X + 32, 48), (X + 41, 60), (X + 35, 68), (X + 41, Y - 2)],
                            [(X + 32, 47), (X + 29, 60), (X + 20, 66), (X + 13, 75)],
                            [(X + 32, 47), (X + 43, 55), (X + 51, 57), (X + 61, 65)]))
        frente_f = solta(pata([(X - 10, 48), (X - 15, 61), (X - 13, Y - 2)], [(X - 10, 47), (X - 7, 61), (X + 3, 71)],
                              [(X - 10, 47), (X - 26, 54), (X - 39, 61)]))
    perna(tras, [8, 5, 3, 2.6], PELO_T)
    perna(frente, [7, 4, 2.8], PELO_T)
    with t.junto(**corpo):
        t.tubo(bez((X - 6, 40), (X + 8, 34), (X + 18, 44), (X + 32, 45), 12), 17, 10, PELO, 11)
        for i in range(4):
            t.pontos([(X + 12 + i * 4 - j * .3, 42 + j) for j in range(7)], PELO[0])
    perna(tras_f, [10, 5.4, 3.2, 2.8], PELO, True)
    perna(frente_f, [9, 4.6, 3], PELO, True)
    with t.junto(**corpo):
        # Juba eriçada
        for i in range(15):
            f = i / 14
            p = (X - 14 + 38 * f, 27 + 9 * f + 2 * math.sin(f * 3))
            tufo(p, 160 - 18 * f + sorte.uniform(-10, 10), 13 - 6 * f + sorte.uniform(0, 3), 3.2)
        for i in range(8):
            tufo((X - 18 + i * 2.6, 44 + sorte.uniform(-3, 5)), 20 + sorte.uniform(-14, 14), 9, 3)
        t.membro((X - 8, 36), (X - 22, 32), 14, 10, PELO)
        for i in range(7):
            tufo((X - 14 + sorte.uniform(-3, 3), 26 + i * 3.6), 120 - i * 16, 10, 3)
        cab = dict(dx=mistura(atq, 4, 0, -3), dy=mistura(atq, -3, .6 * s, 2), ang=mistura(atq, 8, 0, -8) + 14 * dor,
                   eixo=(X - 14, 34))
        with t.junto(**cab):
            c = (X - 25, 31)
            t.poligono([(c[0] + 3, c[1] - 7), (c[0] + 9, c[1] - 19), (c[0] + 12, c[1] - 5)], PELO_T, .4)
            t.elipse(c, 10, 9, PELO)
            # Boca: o queixo fecha na mordida
            with t.junto(ang=mistura(atq, -8, 2 * s, 9), eixo=(c[0], c[1] + 5)):
                t.membro((c[0] - 2, c[1] + 8), (c[0] - 17, c[1] + 15), 3.6, 2, PELO)
                t.poligono([(c[0] - 2, c[1] + 2), (c[0] - 20, c[1] + 3), (c[0] - 18, c[1] + 13), (c[0] - 1, c[1] + 8)],
                           CARNE, -.6)
                t.membro((c[0] - 3, c[1] + 8), (c[0] - 14, c[1] + 11), 1.6, 1.2, CARNE)
                for i, a in enumerate((5, 3, 3)):
                    x = c[0] - 16 + i * 4
                    t.poligono([(x - 1.2, c[1] + 13.6 - i * 1.6), (x + 1.4, c[1] + 13 - i * 1.6),
                                (x, c[1] + 13 - a - i * 1.6)], OSSO, .9)
            t.membro((c[0] - 3, c[1]), (c[0] - 20, c[1] + 1), 6, 3.6, PELO)
            t.elipse((c[0] - 23, c[1] - .5), 2, 1.8, FUNDO)
            for i, a in enumerate((6, 4, 3, 3, 3)):
                x = c[0] - 21 + i * 3.6
                t.poligono([(x - 1.2, c[1] + 4), (x + 1.4, c[1] + 4), (x, c[1] + 4 + a)], OSSO, .9)
            t.pontos([(c[0] - 12 + i * 2, c[1] - 3) for i in range(4)], PELO[0])
            t.poligono([(c[0], c[1] - 6), (c[0] + 3, c[1] - 20), (c[0] + 9, c[1] - 6)], PELO, .4)
            t.poligono([(c[0] + 2.4, c[1] - 7), (c[0] + 4, c[1] - 15), (c[0] + 6, c[1] - 7)], PELO, -.6)
            t.membro((c[0] - 9, c[1] - 3), (c[0] - 2, c[1] - 6), 1.4, 1.4, [PELO[0]] * 4)
            if dor < 1:
                t.pontos([(c[0] - 7 + i, c[1] - 2 - i * .4) for i in range(4)], cor("ff3b2c"))
                t.pontos(((c[0] - 6, c[1] - 2), (c[0] - 5, c[1] - 3)), cor("ffd08a"))
            t.pontos([(c[0] - 1 + i * .5, c[1] - 6 + i) for i in range(9)], CARNE[2])
            v = 6 * corre
            t.tubo(bez((c[0] - 12, c[1] + 10), (c[0] - 17, c[1] + 17), (c[0] - 12 + v, c[1] + 20),
                       (c[0] - 11 + v, c[1] + 25 + s), 8), 2.4, 1.4, CARNE)
        # Coleira e corrente
        t.membro((X - 14, 21), (X - 9, 47), 2.4, 2.4, COURO)
        for i in range(5):
            t.elipse((X - 13.6 + i, 24 + i * 5), 1.3, 1.3, OURO)
        solto = bez((X - 8, 48), (X - 4 + 8 * corre, 62), (X + 2 + 12 * corre, 62 - 10 * corre),
                    (X + 1 + 23 * corre, 68 - 6 * corre + s), 9)
        for i, p in enumerate(solto):
            t.elipse(p, 1.9, 1.3 if i % 2 else 2, FERRUGEM)
    return t.fecha()


# ----------------------------------------------------------- esporte: Campeão Caído
# A bola do mangual é de couro costurado. Coroa de louros e medalha.
BOLA = r4("3a1c16", "6a3622", "9c5a34", "cc8c54")


def campeao(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    a, b = passada(passo), passada(None if passo is None else passo + math.pi)
    dx = mistura(atq, 4, 0, -8) + 5 * dor
    dy = .7 * s + (0 if passo is None else abs(math.cos(passo)) - 1)
    lean = mistura(atq, 8, 0, -16) + 12 * dor + s
    v = mistura(atq, -3, 0, 8) + s + (3 if passo is not None else 0)
    corpo = dict(dx=dx, dy=dy, ang=lean, eixo=(X + 2, 50))
    with t.junto(**corpo):
        t.poligono([(X + 2, 20), (X + 14, 22), (X + 25 + v * .5, 48), (X + 30 + v, 62), (X + 10, 60)], TRAPO, 0)
        trapos(t, (X + 8, 57), (X + 31 + v, 60), 15, 6, TRAPO, .3, 3, v * .4)
        ombro_t, quadril = t.p((X + 10, 27)), t.p((X + 2, 50))

    def perna(o, pe, sobe, rampa):
        p = (pe, Y - 3 - sobe)
        j = dobra(t, o, p, (13.5, 13.5), (5, 4.2, 3.2), rampa, 1)
        t.membro((p[0] + 1, p[1] + 1), (p[0] - 6, p[1] + 1.6), 2.8, 1.8, rampa)
        t.elipse(j, 4, 4, rampa)

    perna((quadril[0] + 5, quadril[1]), X + 17 - b[0], b[1], FERRUGEM_T)
    perna((quadril[0] - 4, quadril[1]), X - 10 - a[0] - 6 * max(0, atq), a[1], FERRUGEM)
    with t.junto(**corpo):
        q = (X + 2, 50)
        t.poligono([(q[0] - 9, 46), (q[0] + 10, 46), (q[0] + 12, 57), (q[0] - 11, 57)], FERRUGEM, .1)
        trapos(t, (q[0] - 8, 47), (q[0] + 4, 47), 19, 3, TRAPO, .6, 8, v * .3)
        t.membro(q, (X - 1, 31), 8.4, 11.5, FERRUGEM)
        t.elipse((X - 3, 29), 12.5, 10, FERRUGEM)
        t.membro((X - 7, 46), (X + 10, 45), 1.6, 1.6, COURO)
        for a0, b0 in (((X - 8, 26), (X - 4, 33)), ((X - 4, 33), (X - 7, 38)), ((X + 4, 30), (X + 6, 37))):
            for i in range(8):  # rachaduras com brasa
                f = i / 7
                t.ponto(a0[0] + (b0[0] - a0[0]) * f, a0[1] + (b0[1] - a0[1]) * f, BRASA[1 if i % 3 == 0 else 0])
        t.elipse((X + 9, 23), 8, 6.6, FERRUGEM)
        for u, w in ((4, -9), (9, -6)):
            t.membro((X + 9 + u * .5, 19), (X + 9 + u, 21 + w), 1.6, .4, FERRUGEM)
        # Elmo fechado, sem rosto dentro
        c = (X - 9, 13)
        t.membro((c[0] + 3, c[1] + 6), (c[0] + 5, c[1] + 10), 4, 5, FERRUGEM_T)
        t.elipse(c, 7.6, 8.4, FERRUGEM)
        t.poligono([(c[0] - 9, c[1]), (c[0] + 2, c[1] - 2), (c[0] + 3, c[1] + 8), (c[0] - 5, c[1] + 11)], FERRUGEM, .4)
        t.membro((c[0] - 7, c[1]), (c[0] + 1, c[1] - 1), 1.2, 1.2, FUNDO)
        if dor < 1:
            t.pontos(((c[0] - 1, c[1] - 1), (c[0] - 6, c[1])), BRASA[1])
            t.pontos(((c[0] - 5, c[1]), (c[0] - 4, c[1])), BRASA[2])
        for i in range(3):
            t.pontos(((c[0] - 4 + i * 2, c[1] + 5), (c[0] - 4 + i * 2, c[1] + 6)), CONTORNO)
        for i in range(6):
            o = (c[0] - 7 + i * 2.8, c[1] - 4 - .5 * i)
            t.membro(o, (o[0] - 2.4, o[1] - 4.4), 1.5, .5, LOURO)
            t.membro(o, (o[0] + 2.6, o[1] + 1.6), 1.2, .5, LOURO)
        t.membro((c[0] + 8, c[1] - 6), (c[0] + 14 + v * .4, c[1] + 3), 1.2, .5, CERA)
        for u in ((X - 9, 24), (X + 4, 23)):
            t.membro(u, (X - 2.5, 35), 1.1, 1.1, CERA)
        t.elipse((X - 2, 38), 4, 4, OURO)
        t.pontos(((X - 2, 37), (X - 2, 38), (X - 2, 39)), OURO[0])
        gira = dict(ang=mistura(atq, 100, 2 * s, 46), eixo=(X - 9, 26))
        with t.junto(**gira):
            m = t.p((X - 16, 43))
    # Mangual: o cabo sai da mão e a bola vem atrás, na ponta da corrente
    cabo = mistura(atq, -215, -140 + 3 * s, -92) - 20 * dor
    f = anda(m, cabo, 22)
    t.membro(anda(m, cabo + 180, 7), f, 1.5, 1.7, MADEIRA)
    t.membro(anda(m, cabo, 18), f, 2.2, 2.2, FERRUGEM)
    folga = (0 if passo is None else 3 * math.cos(passo)) + 2 * s
    o = mistura(atq, (f[0] + 17, f[1] + 12), (f[0] - 13 + folga, f[1] + 21), (f[0] - 10, f[1] + 9))
    o = (max(X - 48, o[0]), max(3, min(o[1], Y - 9)))
    curva = mistura(atq, (6, -12), (-9, -7), (-6, -4))
    for i, p in enumerate(bez(f, (f[0] + curva[0], f[1] + curva[1]), (o[0], o[1] - 14), o, 8)[:-1]):
        t.elipse(p, 1.7, 1.2 if i % 2 else 1.9, FERRUGEM)
    vira = mistura(atq, -40, 4 * s, 60)
    for i in range(8):
        g = i * 45 + 20 + vira
        t.membro(anda(o, g, 7), anda(o, g, 13), 2, .4, FERRUGEM)
    t.elipse(o, 9.4, 9.4, BOLA)
    for i in range(5):
        g, h = i * 72 + 36 + vira, i * 72 + 108 + vira
        t.membro(anda(o, g, 3.6), anda(o, h, 3.6), .5, .5, [cor("2e1612")] * 4)
        t.membro(anda(o, g, 3.6), anda(o, g, 8.6), .5, .5, [cor("2e1612")] * 4)
    # Os braços, com as duas mãos no cabo
    c = anda(m, cabo + 180, 5)
    dobra(t, ombro_t, c, (15, 24), (4.4, 3.8, 2.6), FERRUGEM_T, mistura(atq, -1, 1, 1))
    with t.junto(**corpo), t.junto(**gira):
        t.membro((X - 9, 26), (X - 15, 36), 5, 4.2, FERRUGEM)
        t.membro((X - 15, 36), (X - 16, 43), 4, 3.4, FERRUGEM)
    with t.junto(**corpo):
        t.elipse((X - 10, 23), 8, 6.4, FERRUGEM)
        for u, w in ((-7, -8), (-1, -9)):
            t.membro((X - 10 + u * .5, 19), (X - 10 + u, 22 + w), 1.5, .4, FERRUGEM)
    t.elipse(m, 3.4, 3.2, FERRUGEM)
    return t.fecha()


# ------------------------------------------------- trabalho braçal: Golem da Muralha
# Feito de um pedaço de muro, com corda de obra e marreta de pedreiro.
ROCHA = r4("23262f", "434855", "6c7280", "a4a8ac")
ROCHA_T = r4("191b23", "2e323d", "4a4f5c", "6e7480")
MURO = r4("33343f", "575a68", "828694", "b8bcc2")


def golem(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    sorte = random.Random(3)

    def pedra(c, rx, ry, n=7, rampa=ROCHA, a0=0):
        """Uma rocha facetada, sempre com o mesmo contorno."""
        pts = []
        for i in range(n):
            a = a0 + i / n * math.tau
            k = sorte.uniform(.88, 1.1)
            pts.append((c[0] + math.cos(a) * rx * k, c[1] + math.sin(a) * ry * k))
        t.poligono(pts, rampa, .1)
        m = (c[0] - rx * .16, c[1] - ry * .2)
        for a, b in zip(pts, pts[1:] + pts[:1]):
            d = ((a[0] + b[0]) / 2 - c[0], (a[1] + b[1]) / 2 - c[1])
            luz = (d[0] * -.55 + d[1] * -.83) / (math.hypot(*d) or 1)
            if luz > .2 or luz < -.55:
                t.faceta([a, b, m], rampa[3 if luz > .8 else 2 if luz > .2 else 0])

    def musgo(x, y, r):
        t.elipse((x, y), r, r * .5, MUSGO)
        for i in range(3):
            o = (x - r * .6 + i * r * .6, y)
            t.membro(o, (o[0], y + r * sorte.uniform(.6, 1.3)), .9, .4, MUSGO)

    a, b = passada(passo, 6, 5), passada(None if passo is None else passo + math.pi, 6, 5)
    balanca = 0 if passo is None else 3 * math.sin(passo)
    dx = mistura(atq, 4, 0, -4) + 5 * dor
    corpo = dict(dx=dx, dy=.7 * s + mistura(atq, -1, 0, 2), ang=mistura(atq, 7, 0, -10) + 8 * dor + balanca * .6,
                 eixo=(X + 2, 56))
    with t.junto(**corpo), t.junto(ang=-balanca * 4 + 14 * atq, eixo=(X + 22, 24)):
        pedra((X + 25, 32), 9, 9, 7, ROCHA_T)
        pedra((X + 30, 46), 8, 9, 6, ROCHA_T)
        pedra((X + 31, 61), 10, 10, 7, ROCHA_T)
    for x, (anda_x, sobe), rampa in ((X + 13, b, ROCHA_T), (X - 10, a, ROCHA)):
        pedra((x - anda_x * .5 + dx * .4, 61 - sobe * .6), 8, 8, 6, rampa)
        pedra((x + (1 if rampa is ROCHA_T else -1) - anda_x, 72 - sobe), 10.5, 6.6, 7, rampa)
    with t.junto(**corpo):
        pedra((X + 2, 53), 14, 8, 7)
        pedra((X + 2, 34), 24, 19, 9, ROCHA, .2)
        for l in range(4):  # o peito é um pedaço de muralha
            y0 = 21 + l * 8
            for k in range(-1, 4):
                x = X - 20 + k * 13 + (l % 2) * 6
                e, d = max(x, X - 17 + abs(l - 1) * 2), min(x + 12, X + 22 - abs(l - 1) * 2)
                if d - e > 3:
                    t.poligono([(e, y0), (d, y0), (d, y0 + 7), (e, y0 + 7)], MURO, (.4, .1, .4, .1, .5)[(k * 2 + l) % 5])
                    t.membro((e + 1, y0), (d - 1, y0), .5, .5, [MURO[3 if l < 2 else 2]] * 4)
        n = (X - 4, 35)
        t.elipse(n, 7, 7, FUNDO)
        t.elipse(n, 5.4 + .5 * s, 5.4 + .5 * s, BRASA)
        for g in (20, 75, 140, 200, 260, 320):
            p = n
            for k in range(4):
                q = anda(p, g + sorte.uniform(-26, 26), sorte.uniform(3, 4.6))
                if k:
                    t.membro(p, q, .7, .5, [BRASA[1 if k < 2 else 0]] * 4)
                p = q
        c = (X - 8, 14)
        pedra(c, 9.6, 8.4, 7, ROCHA, .5)
        t.membro((c[0] - 9, c[1] - 1), (c[0] + 4, c[1] - 2), 1.8, 1.8, FUNDO)
        if dor < 1:
            for ex in (-6, 0):
                t.elipse((c[0] + ex, c[1] - 1), 1.6, 1.2, BRASA)
        t.membro((c[0] - 7, c[1] + 5), (c[0] + 1, c[1] + 5), .8, .8, FUNDO)
        pedra((X + 18, 20), 11, 9, 7)
        corda = bez((X + 16, 19), (X + 13, 34), (X + 4, 46), (X - 14, 50), 24)
        t.tubo(corda, 1.8, 1.8, PERGAMINHO)
        t.pontos(corda[::2], PERGAMINHO[0])
        for x, y in ((X + 13, 11), (X + 21, 10)):
            t.poligono([(x, y - 5), (x + 6, y - 5), (x + 6, y + 3), (x, y + 3)], MURO, .4)
            t.membro((x + 1, y - 5), (x + 5, y - 5), .5, .5, [MURO[3]] * 4)
        musgo(X + 20, 13, 6)
        musgo(X + 8, 18, 4)
    # Ombro e braço da frente, que erguem a marreta
    bx, by = dx, corpo["dy"] + balanca * .4
    golpe = atq if atq < 0 else round(atq)  # a marreta desce de uma vez
    cotovelo = mistura(golpe, (X - 36, 28), (X - 28, 41), (X - 33, 38))
    punho = mistura(golpe, (X - 37, 11), (X - 31, 60), (X - 35, 50))
    cotovelo, punho = (cotovelo[0] + bx, cotovelo[1] + by), (punho[0] + bx, punho[1] + by)
    cabo = mistura(golpe, -246, -156 + 2 * s, -33)
    g = anda(punho, cabo, mistura(golpe, 30, 40, 18))
    fim = anda(punho, cabo + 180, mistura(golpe, 10, 14, 24))
    t.membro(fim, g, 1.8, 1.8, MADEIRA)
    with t.junto(g[0], g[1], -cabo + 180):
        t.poligono([(-13, -7), (12, -7), (12, 7), (-13, 7)], FERRUGEM, .4)
        t.poligono([(-13, -7), (-9, -7), (-9, 7), (-13, 7)], FERRUGEM, .9)
        t.poligono([(8, -7), (12, -7), (12, 7), (8, 7)], FERRUGEM, 0)
        t.membro((-1, -8), (-1, 8), 1.6, 1.6, COURO)
    pedra(cotovelo, 9, 10, 6)
    with t.junto(**corpo):
        pedra((X - 21, 24), 12, 10, 7, ROCHA, .3)
        for x, y in ((X - 30, 15), (X - 22, 13)):
            t.poligono([(x, y - 5), (x + 6, y - 5), (x + 6, y + 3), (x, y + 3)], MURO, .4)
            t.membro((x + 1, y - 5), (x + 5, y - 5), .5, .5, [MURO[3]] * 4)
        musgo(X - 23, 16, 6)
    with t.junto(punho[0], punho[1], mistura(golpe, 150, 0, 20)):
        pedra((0, 0), 13, 12, 8, ROCHA, .2)
        for i in range(3):
            t.membro((-8 + i * 6, 3), (-9 + i * 6, 10), 2.6, 2.4, ROCHA)
        t.membro((-2, -10), (-5, -6), .9, .9, [BRASA[1]] * 4)
    t.membro((cotovelo[0] + 2, cotovelo[1] - 5), (cotovelo[0] - 3, cotovelo[1] - 2), .9, .9, [BRASA[1]] * 4)
    return t.fecha()


# --------------------------------------------------- trabalho em pé: Morto Errante
# Anda há séculos com a casa nas costas e botas de ferro gastas.
MORTO = r4("33403f", "586a5e", "869277", "bcbf98")
MORTO_T = r4("232d30", "3d4b47", "5e6b5c", "858d74")
LONA = r4("2b2430", "4a3d44", "6e5c58", "9c866e")


def andarilho(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    a, b = passada(passo, 9, 6), passada(None if passo is None else passo + math.pi, 9, 6)
    dx = mistura(atq, 5, 0, -7) + 5 * dor
    corpo = dict(dx=dx, dy=.7 * s + (0 if passo is None else abs(math.cos(passo)) - 1),
                 ang=mistura(atq, 9, 0, -13) + 12 * dor + s, eixo=(X + 4, 52))
    balanca = s * 2 + (0 if passo is None else 5 * math.sin(passo)) + 8 * atq

    def perna(o, pe, sobe, pano):
        p = (pe, Y - 9 - sobe)
        dobra(t, o, p, (12, 11), (4.6, 3.8, 3), pano, 1)
        # Bota de ferro, grande demais, com a sola cravejada
        t.membro((p[0], p[1] - 3), (p[0], p[1] + 5), 5, 5.4, FERRUGEM if pano is LONA else FERRUGEM_T)
        t.membro((p[0] + 1, p[1] + 5), (p[0] - 8, p[1] + 6), 4.4, 3.4, FERRUGEM if pano is LONA else FERRUGEM_T)
        t.membro((p[0] - 5, p[1] - 3), (p[0] + 5, p[1] - 4), 1.4, 1.4, COURO)
        t.membro((p[0] - 11, p[1] + 9), (p[0] + 5, p[1] + 9), 1, 1, [FERRUGEM[0]] * 4)

    with t.junto(**corpo):
        # O fardo: baú, manta enrolada, panela e um sino
        t.poligono([(X + 8, 16), (X + 30, 12), (X + 34, 40), (X + 12, 46)], LONA, .1)
        t.poligono([(X + 8, 16), (X + 30, 12), (X + 31, 20), (X + 9, 24)], LONA, .9)
        for x in (X + 14, X + 26):
            t.membro((x, 15), (x + 4, 43), 1.4, 1.4, COURO)
        t.membro((X + 8, 9), (X + 30, 5), 5, 5, TRAPO)
        for x in (X + 13, X + 25):
            t.membro((x, 3), (x + 1, 12), 1, 1, COURO)
        t.elipse((X + 31, 5), 3, 3.4, TRAPO)
        t.elipse((X + 31, 5), 1.2, 1.4, FUNDO)
        with t.junto(ang=balanca * 1.6, eixo=(X + 32, 38)):
            t.membro((X + 32, 38), (X + 32, 43), .6, .6, FERRUGEM)
            t.poligono([(X + 30, 43), (X + 34, 43), (X + 37, 51), (X + 27, 51)], OURO, .4)
            t.elipse((X + 32, 52), 1.6, 1.6, FERRUGEM)
        quadril, ombro_t = t.p((X + 4, 51)), t.p((X + 7, 28))
        # Capa surrada
        t.poligono([(X - 2, 20), (X + 12, 22), (X + 18 - balanca * .4, 58), (X + 4, 60)], LONA, -.4)
        trapos(t, (X + 3, 58), (X + 18, 57), 10, 4, LONA, .1, 5, -balanca * .4)
    # Braço de trás, com uma lanterna
    m = (ombro_t[0] + 9 + balanca * .4, ombro_t[1] + 21)
    dobra(t, ombro_t, m, (12, 11), (3.6, 3, 2.4), MORTO_T, 1)
    t.poligono([(m[0] - 3, m[1] + 3), (m[0] + 4, m[1] + 3), (m[0] + 5, m[1] + 11), (m[0] - 4, m[1] + 11)], FUNDO)
    chama(t, (m[0], m[1] + 9), 2, 6, BRASA, s)
    for x in (-4, 4):
        t.membro((m[0] + x * .8, m[1] + 3), (m[0] + x, m[1] + 11), .6, .6, FERRUGEM)
    t.membro((m[0] - 4, m[1] + 12), (m[0] + 5, m[1] + 12), 1, 1, FERRUGEM)
    t.membro((m[0] - 3, m[1] + 2), (m[0] + 4, m[1] + 2), 1.2, 1.2, FERRUGEM)
    perna((quadril[0] + 4, quadril[1]), X + 16 - b[0], b[1], r4("1e1926", "342c36", "4e4146", "6e5f54"))
    perna((quadril[0] - 3, quadril[1]), X - 7 - a[0] - 7 * max(0, atq), a[1], LONA)
    with t.junto(**corpo):
        # Corpo curvado, costelas e alças do fardo
        t.membro((X + 4, 51), (X - 2, 31), 7, 9, MORTO)
        t.elipse((X - 3, 29), 10, 9, MORTO)
        t.poligono([(X - 10, 30), (X - 1, 31), (X, 42), (X - 7, 43)], FUNDO)
        for i in range(4):
            t.membro((X - 10 + i * .6, 32 + i * 3), (X, 33 + i * 2.6), .8, .8, OSSO)
        t.poligono([(X - 6, 46), (X + 11, 44), (X + 14, 57), (X + 4, 61), (X - 7, 57)], TRAPO, .1)
        trapos(t, (X - 7, 56), (X + 13, 56), 10, 5, TRAPO, .4, 6, -balanca * .3)
        t.membro((X - 6, 46), (X + 11, 45), 1.8, 1.8, COURO)
        t.membro((X - 7, 21), (X + 3, 43), 1.5, 1.5, COURO)
        # Cabeça sob um chapéu de peregrino, de aba caída
        c = (X - 11, 15)
        t.membro((X - 5, 24), c, 4, 4, MORTO_T)
        t.elipse(c, 7, 8, MORTO)
        t.poligono([(c[0] - 7, c[1] + 3), (c[0] + 2, c[1] + 4), (c[0], c[1] + 11), (c[0] - 6, c[1] + 11)], MORTO, .1)
        t.membro((c[0] - 6, c[1] + 6), (c[0] - 1, c[1] + 6), 1.2 + .8 * max(dor, abs(atq)), 1, FUNDO)
        for x in (-5, -3, -1):
            t.ponto(c[0] + x, c[1] + 5, OSSO[3])
        for ex in (-5, 0):
            t.elipse((c[0] + ex, c[1] + 1), 2, 2, FUNDO)
            if dor < 1:
                t.ponto(c[0] + ex, c[1] + 1, BRASA[2])
        for i in range(5):  # cabelo ralo
            t.membro((c[0] + 3, c[1]), (c[0] + 5 + i, c[1] + 9 + i % 2 * 3), .8, .4, PALIDO)
        t.poligono([(c[0] - 6, c[1] - 3), (c[0] - 3, c[1] - 12), (c[0] + 5, c[1] - 11), (c[0] + 9, c[1] - 3)], LONA, .4)
        t.membro((c[0] - 14, c[1] + 1), (c[0] - 1, c[1] - 4), 1.4, 2.2, LONA)
        t.membro((c[0] - 1, c[1] - 4), (c[0] + 15, c[1] + 2), 2.2, 1.4, LONA)
        t.membro((c[0] - 6, c[1] - 4.6), (c[0] + 8, c[1] - 4.6), 1, 1, TRAPO)
        gira = dict(ang=mistura(atq, 96, 2 * s, 34), eixo=(X - 6, 27))
        with t.junto(**gira):
            ombro, m = t.p((X - 6, 27)), t.p((X - 21, 44))
    # Cajado de caminhada, com a ponta de ferro
    cabo = mistura(atq, 158, 184 + (0 if passo is None else 8 * math.sin(passo)), 268) + 12 * dor
    alto, baixo = anda(m, cabo, mistura(atq, 25, 36, 26)), anda(m, cabo + 180, mistura(atq, 22, 31, 30))
    baixo = (baixo[0], min(baixo[1], Y - 1))
    t.membro(baixo, alto, 1.6, 1.8, MADEIRA)
    t.membro(anda(alto, cabo + 180, 7), alto, 2.6, 3.4, MADEIRA)
    for d in (4, 9):
        p = anda(alto, cabo + 180, d)
        t.membro(anda(p, cabo + 90, 3), anda(p, cabo - 90, 3), 1, 1, FERRUGEM)
    for g in (-50, 0, 50):
        t.membro(alto, anda(alto, cabo + g, 6), 1.4, .4, FERRUGEM)
    dobra(t, ombro, m, (13, 12), (4.2, 3.4, 2.6), MORTO, 1)
    t.elipse(m, 3, 3, MORTO)
    with t.junto(**corpo):
        t.elipse((X - 6, 25), 6, 5, LONA)
        trapos(t, (X - 12, 27), (X, 27), 7, 3, LONA, .4, 2)
    return t.fecha()


# -------------------------------------------------------- trabalho mental: Gárgula
# A lança é uma pena enorme, que pinga tinta. No cinto, os livros de contas.
GRANITO = r4("232a38", "435064", "708396", "b2c2c8")
GRANITO_T = r4("18202c", "2e3949", "4e5d6e", "76868f")
TINTA = r4("0c1034", "1c2a6a", "3a54b0", "8cb0f0")
PENA = r4("5a5c74", "9094a8", "ccd0d8", "ffffff")


def gargula(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    voa = passo is not None
    bate = math.sin(passo * 2) * 22 if voa else 3 * s + mistura(atq, 16, 0, -20)
    dx = mistura(atq, 6, 0, -10) + 6 * dor
    dy = (-6 + 2 * math.sin(passo * 2) if voa else .7 * s) + mistura(atq, 2, 0, -2)
    corpo = dict(dx=dx, dy=dy, ang=mistura(atq, 6, 0, -12) + 12 * dor - (8 if voa else 0), eixo=(X + 6, 54))

    def asa(o, ang, rampa):
        with t.junto(ang=ang, eixo=o):
            punho = (o[0] + 9, o[1] - 23)
            pontas = [(o[0] + 24, o[1] - 27), (o[0] + 34, o[1] - 10), (o[0] + 29, o[1] + 9), (o[0] + 12, o[1] + 14)]
            for i in range(3):
                p, q = pontas[i], pontas[i + 1]
                meio = ((p[0] + q[0]) / 2 * .8 + punho[0] * .2, (p[1] + q[1]) / 2 * .8 + punho[1] * .2)
                t.poligono([punho, p, meio, q], rampa, .4 if i % 2 else .1)
            t.poligono([punho, pontas[3], o], rampa, .1)
            for p in pontas:
                t.membro(punho, p, 1.5, .8, rampa)
            t.membro(o, punho, 3.4, 2.2, rampa)
            t.membro(punho, (punho[0] - 3, punho[1] - 6), 1.6, .4, OSSO)

    def perna(o, pe, rampa):
        j = (pe[0] - 5, (o[1] + pe[1]) / 2 - 1)
        c = (pe[0] + 5, pe[1] - 7)
        t.membro(o, j, 7, 5, rampa)
        t.membro(j, c, 4.4, 3, rampa)
        t.membro(c, pe, 3, 3, rampa)
        for i in range(3):
            t.membro((pe[0] + 1 - i * 2.5, pe[1]), (pe[0] - 4 - i * 2.8, pe[1] + 2), 1.7, .5, GRANITO)

    with t.junto(**corpo):
        asa((X + 13, 27), -bate - 16, GRANITO_T)
        quadril, ombro_t = t.p((X + 7, 53)), t.p((X + 9, 29))
        # Rabo com a ponta molhada de tinta
        rabo = bez((X + 12, 56), (X + 28, 66), (X + 42, 62 + 3 * s), (X + 38, 46 + 3 * s), 12)
        t.tubo(rabo, 4.4, 1.4, GRANITO_T)
        p = rabo[-1]
        t.poligono([(p[0] - 4, p[1] + 1), (p[0] + 1, p[1] - 9), (p[0] + 5, p[1] + 1)], TINTA, .4)
    if voa:
        pes = [(quadril[0] + 9, quadril[1] + 19), (quadril[0] - 8, quadril[1] + 18)]
    else:
        pes = [(X + 17, Y - 2), (X - 7 - 6 * max(0, atq), Y - 2)]
    perna((quadril[0] + 5, quadril[1]), pes[0], GRANITO_T)
    m2 = (ombro_t[0] + 6, ombro_t[1] + 24)
    dobra(t, ombro_t, m2, (13, 13), (5, 4, 3), GRANITO_T, 1)
    for g in (-30, 0, 30):
        t.membro(m2, anda(m2, g, 6), 1.6, .4, GRANITO_T)
    perna((quadril[0] - 4, quadril[1]), pes[1], GRANITO)
    with t.junto(**corpo):
        t.membro((X + 6, 52), (X, 33), 9, 12, GRANITO)
        t.elipse((X - 1, 31), 14, 11, GRANITO)
        for p, q in (((X - 8, 35), (X + 2, 37)), ((X - 5, 41), (X + 5, 42)), ((X + 5, 28), (X + 10, 34))):
            t.membro(p, q, .5, .5, [GRANITO[0]] * 4)
        for p, l in (((X + 6, 20), 5), ((X - 6, 25), 3)):
            t.elipse(p, l, 2, MUSGO)
            t.membro((p[0] + 1, p[1]), (p[0] + 2, p[1] + 5), 1, .4, MUSGO)
        # Livros presos por uma corrente e um pergaminho no cinto
        t.membro((X - 6, 49), (X + 15, 47), 1.6, 1.6, FERRUGEM)
        livro(t, (X + 5, 50), (X + 17, 56), CERA)
        livro(t, (X + 6, 56), (X + 18, 61), TINTA)
        t.membro((X + 11, 47), (X + 12, 62), 1, 1, FERRUGEM)
        carta(t, (X - 3, 56), 6 + 2 * s, 4.4, 7)
        # Cabeça de demônio, com chifres de carneiro
        with t.junto(ang=-8 * max(0, atq) + 8 * dor, eixo=(X - 6, 22)):
            c = (X - 11, 18)
            t.membro((X - 3, 27), c, 7, 6, GRANITO)
            t.poligono([(c[0] + 4, c[1] - 1), (c[0] + 16, c[1] - 7), (c[0] + 7, c[1] + 6)], GRANITO_T, .4)
            t.elipse(c, 8, 8, GRANITO)
            t.membro((c[0] - 3, c[1] + 4), (c[0] - 9, c[1] + 5), 4.6, 3.4, GRANITO)
            abre = 1 + 2.4 * max(abs(atq), dor)
            t.poligono([(c[0] - 12, c[1] + 5), (c[0] + 1, c[1] + 5), (c[0] - 1, c[1] + 6 + abre), (c[0] - 11, c[1] + 6 + abre)],
                       FUNDO)
            for x in (-11, -7, -3):
                t.poligono([(c[0] + x - 1.2, c[1] + 5), (c[0] + x + 1.4, c[1] + 5), (c[0] + x, c[1] + 8.4)], OSSO, .9)
            t.membro((c[0] - 9, c[1] - 1), (c[0] + 2, c[1] - 3), 1.6, 1.6, GRANITO)
            t.membro((c[0] - 8, c[1] + 1), (c[0] - 1, c[1]), 1, 1, FUNDO)
            if dor < 1:
                t.pontos(((c[0] - 7, c[1] + 1), (c[0] - 6, c[1] + 1), (c[0] - 2, c[1]), (c[0] - 1, c[1])), cor("7ae8ff"))
                t.pontos(((c[0] - 7, c[1]), (c[0] - 2, c[1] - 1)), cor("e8ffff"))
            t.tubo(bez((c[0] + 1, c[1] - 6), (c[0] + 9, c[1] - 17), (c[0] + 18, c[1] - 9), (c[0] + 11, c[1] - 1), 12), 3.4, .8,
                   OSSO)
            t.tubo(bez((c[0] - 5, c[1] - 6), (c[0] - 7, c[1] - 13), (c[0] - 1, c[1] - 17), (c[0] + 3, c[1] - 15), 8), 2.6, .7,
                   OSSO)
        asa((X + 8, 25), -bate, GRANITO)
        ombro = t.p((X - 9, 29))
    # A pena: a ponta é de aço, e o resto, de pássaro
    m = mistura(atq, (X + 4, 26), (X - 27, 43), (X - 28, 42))
    m = (m[0] + dx, m[1] + dy)
    ang = mistura(atq, -88, -5 + 2 * s + (6 if voa else 0), -84)
    ponta, fim = anda(m, ang, mistura(atq, 24, 22, 28)), anda(m, ang + 180, 40)
    t.membro(m, fim, 1.4, .9, PENA)
    for i in range(9):  # as barbas da pena
        o = anda(m, ang + 180, 12 + i * 3.4)
        larg = 6.6 * math.sin((i + 1.6) / 11 * math.pi) + 1
        for lado in (-1, 1):
            t.membro(o, anda(o, ang + 180 + 34 * lado, larg + 3), 1.8, .8, PENA if lado > 0 else r4("44465c", "74788e", "a8acb8", "d8dce0"))
    t.membro(m, anda(m, ang, 14), 1.4, 2.2, PENA)
    t.membro(anda(m, ang, 13), ponta, 2.8, .4, TINTA)
    gota = (ponta[0], ponta[1] + 4 + 3 * (s + 1) / 2)
    if atq <= 0 and gota[1] < Y:
        t.elipse(gota, 1.2, 1.6, TINTA)
    if atq > 0:
        for i in range(5):
            t.elipse((max(X - 60, ponta[0] - 2 + i), ponta[1] - 6 + i * 3.4), 1.3, 1.1, TINTA)
    dobra(t, ombro, m, (14, 14), (6, 5, 3.6), GRANITO, 1)
    t.elipse(ombro, 7, 6.4, GRANITO)
    for i in range(3):
        t.membro((m[0] + 2, m[1] - 2 + i * 2), (m[0] - 3, m[1] - 2 + i * 2), 1.3, .9, GRANITO)
    return t.fecha()


MONSTROS = {
    "ogro": ogro,
    "lobo": lobo,
    "campeao": campeao,
    "golem": golem,
    "andarilho": andarilho,
    "gargula": gargula,
}


def gerar():
    for nome, desenho in MONSTROS.items():
        folha(quadros(desenho), f"{nome}.png")
    import arte_carcereiro
    arte_carcereiro.gerar()
    import arte_condenado
    arte_condenado.gerar()
