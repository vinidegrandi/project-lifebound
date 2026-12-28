"""O segundo monstro da casa, dos estudos e dos hábitos, que se reveza com o primeiro.

As convenções estão em monstro_base.py.
"""
import math
import random

from boss_base import bez
from gerar_arte import CONTORNO, COURO, OSSO, OURO, anda, cor, folha
from monstro_base import (BRASA, CARNE, CERA, FERRUGEM, FUNDO, LAMINA, MADEIRA, MUSGO, PALIDO, PERGAMINHO, TRAPO, X, Y,
                          Boneco, carta, chama, mistura, quadros, r4, trapos)


# --------------------------------------------------------- procurar emprego: Espantalho
# Espera no mesmo lugar há anos, com o chapéu na mão e as cartas pregadas no peito.
SACO = r4("4a3826", "7c6240", "b0925e", "dcc488")
PALHA = r4("4a3018", "84602c", "bc9648", "e8cc7c")
CORVO = r4("0c0c16", "1a1b2c", "2f3350", "5c6690")
XADREZ = r4("1c2a30", "31484c", "4c6c68", "7c9c90")


def espantalho(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    # Tem uma estaca só: anda aos pulos
    pulo = 0 if passo is None else 9 * abs(math.sin(passo))
    balanca = 3 * s + (0 if passo is None else 7 * math.cos(passo))
    dx = mistura(atq, 5, 0, -9) + 6 * dor
    lean = balanca * .5 + mistura(atq, 14, 0, -20) + 14 * dor
    corpo = dict(dx=dx * .3, dy=-pulo, ang=lean, eixo=(X + 5, Y))

    def tufo(p, base, n, comp, abre=70):
        for i in range(n):
            g = base + (i / max(1, n - 1) - .5) * abre
            t.membro(p, anda(p, g, comp - i % 2 * 3), 1.4, .5, PALHA)

    with t.junto(**corpo):
        t.membro((X + 5, 50), (X + 5, Y), 2.4, 1.6, MADEIRA)
        t.pontos(((X + 4, 60), (X + 5, 66), (X + 4, 71)), MADEIRA[0])
        # A travessa dos braços
        t.membro((X - 14, 33), (X + 27, 29), 1.8, 1.8, MADEIRA)
        # Manga de trás, com o corvo pousado
        t.poligono([(X + 9, 26), (X + 27, 25), (X + 29, 38), (X + 11, 36)], XADREZ, -.1)
        trapos(t, (X + 12, 34), (X + 29, 36), 9, 4, XADREZ, .1, 3, balanca * .3)
        tufo((X + 28, 30), 80, 5, 9)
        # Casaco remendado, com palha saindo por baixo
        tufo((X + 1, 54), 0, 7, 13, 90)
        tufo((X + 9, 54), 10, 5, 12, 60)
        t.poligono([(X - 9, 27), (X + 15, 25), (X + 17, 46), (X + 20, 58), (X - 9, 59), (X - 7, 44)], XADREZ, .2)
        t.poligono([(X + 9, 27), (X + 15, 25), (X + 17, 46), (X + 20, 58), (X + 12, 58)], XADREZ, -.6)
        trapos(t, (X - 9, 57), (X + 20, 57), 8, 7, XADREZ, .4, 9, balanca * .3)
        for x, y, r in ((X + 7, 48, TRAPO), (X - 7, 50, SACO)):
            t.poligono([(x, y), (x + 6, y - 1), (x + 7, y + 6), (x + 1, y + 6)], r, .4)
            t.pontos([(x + i, y - 1) for i in (0, 3, 6)], PERGAMINHO[2])
        t.membro((X - 8, 45), (X + 17, 44), 1.3, 1.3, PALHA)
        t.membro((X + 3, 45), (X + 5, 52), 1, .6, PALHA)
        # As cartas, cada uma com um prego
        for q, g, w, h, lacre in (((X + 9, 36), 9, 5, 4, False), ((X - 1, 35), -10 + balanca, 7, 5, True)):
            carta(t, q, g, w, h, lacre)
            t.elipse((q[0], q[1] - h + 1), 1, 1, FERRUGEM)
        # O corvo, com mais uma carta no bico
        k = (X + 21, 17 + .6 * s)
        t.poligono([(k[0] + 2, k[1] + 1), (k[0] + 14, k[1] + 9), (k[0] + 5, k[1] + 8)], CORVO, -.1)
        t.elipse(k, 6, 5.4, CORVO, .5)
        t.poligono([(k[0] - 1, k[1] - 3), (k[0] + 9, k[1] + 5), (k[0] + 1, k[1] + 5)], CORVO, .9)
        t.elipse((k[0] - 4, k[1] - 6), 4, 3.8, CORVO)
        t.poligono([(k[0] - 7, k[1] - 7), (k[0] - 14, k[1] - 4), (k[0] - 6, k[1] - 4)], FERRUGEM, .6)
        t.ponto(k[0] - 5, k[1] - 7, BRASA[2])
        for u in (-1, 2):
            t.membro((k[0] + u, k[1] + 5), (k[0] + u, k[1] + 10), .5, .5, FERRUGEM)
        with t.junto(k[0] - 13, k[1] - 1, 10 + 4 * s):
            t.poligono([(-4, -3), (4, -3), (4, 3), (-4, 3)], PERGAMINHO, .9)
            t.pontos(((-3, -1), (-2, 0), (-1, 0), (0, 0), (1, 0), (2, -1)), PERGAMINHO[1])
        # Cabeça de saco, com o sorriso costurado
        tufo((X - 1, 27), 0, 8, 7, 170)
        with t.junto(ang=balanca + 10 * dor, eixo=(X, 26)):
            c = (X - 2, 15)
            t.elipse(c, 10, 10.4, SACO)
            t.poligono([(c[0] - 5, c[1] + 6), (c[0] + 6, c[1] + 6), (c[0] + 4, c[1] + 13), (c[0] - 3, c[1] + 13)], SACO, .1)
            t.membro((c[0] - 5, c[1] + 10), (c[0] + 6, c[1] + 10), 1.1, 1.1, MADEIRA)
            for ex, r in ((-6, 2.6), (2, 3.2)):
                t.elipse((c[0] + ex, c[1] - 1), r, r, FUNDO)
                if dor < 1:
                    t.elipse((c[0] + ex, c[1] - 1), 1.1, 1.1, BRASA)
            abre = 2.4 * max(abs(atq), dor)
            boca = [(c[0] - 9 + i * 1.6, c[1] + 4 + 2.4 * math.sin(i / 9 * math.pi)) for i in range(10)]
            for i, p in enumerate(boca):
                t.membro(p, (p[0], p[1] + abre * math.sin(i / 9 * math.pi)), .7, .7, FUNDO)
                if i % 2:
                    t.membro((p[0], p[1] - 1.6), (p[0] + .4, p[1] + 1.6 + abre), .4, .4, PERGAMINHO)
            t.pontos([(c[0] + 6 + u, c[1] - 6 + w) for u, w in ((0, 0), (1, 1), (2, 2), (2, 0), (0, 2))], TRAPO[2])
            tufo((c[0] + 5, c[1] - 7), 130, 6, 11, 80)
    # O braço da frente estende o chapéu. No ataque, vira uma foice de palha
    ombro = t.p((0, 0))
    with t.junto(**corpo):
        ombro = t.p((X - 8, 31))
    m = mistura(atq, (X - 6, 6), (X - 33, 44 + s), (X - 36, 48))
    m = (m[0] + dx * .5, m[1] - pulo * .8 + balanca * .4)
    c = ((ombro[0] + m[0]) / 2 + 2, max(ombro[1], m[1]) + 2)
    t.membro(ombro, c, 5, 5.4, XADREZ)
    t.membro(c, m, 5.4, 5.6, XADREZ)
    ang = math.degrees(math.atan2(m[0] - c[0], m[1] - c[1]))
    comp = 9 + 7 * max(0, atq)
    for i in range(6):
        g = ang + (i - 2.5) * 13
        t.membro(m, anda(m, g, comp - i % 2 * 2), 1.5, .5, PALHA)
    h = anda(m, ang, 6)
    if atq <= 0:
        with t.junto(h[0] - 1, h[1] + 4, mistura(atq, 40, 188 + balanca, 0)):
            t.poligono([(-6, 0), (6, 0), (4, -11), (1, -9), (-4, -11)], COURO, .4)
            t.membro((-11, 0), (11, 0), 1.6, 1.6, COURO)
            t.membro((-6, -2.4), (6, -2.4), 1.1, 1.1, CERA)
    return t.fecha()


# ---------------------------------------------------------- cuidar da casa: Lodo Voraz
# Engole tudo o que fica fora do lugar: o prato, a colher, a bota e a escova.
GEL = r4("14402e", "24744a", "4cb468", "b4f0a0")
GEL_F = r4("0e2c22", "184c34", "2c7a4c", "6cc07c")


def lodo(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    # Estica e achata, sem perder volume
    alto = 1 + .05 * s + (0 if passo is None else .16 * math.sin(passo * 2)) + mistura(atq, .2, 0, -.18) - .22 * dor
    largo = 1 / alto
    dx = mistura(atq, 9, 0, -11) + 5 * dor
    inclina = mistura(atq, 8, -1, -11) + (0 if passo is None else -4) + 5 * dor

    def onde(u, w):
        """De (-1..1, 0..1) ao ponto dentro do corpo."""
        return X + 4 + dx + u * 32 * largo + inclina * w * w, Y - w * 52 * alto

    # A poça
    t.elipse((X + 4 + dx * .6, Y - 1.4), 39 * largo, 3.4, GEL_F)
    contorno = []
    for i in range(29):
        g = math.pi * i / 28
        w = math.sin(g) ** .72
        u = -math.cos(g) * (1 + .05 * math.sin(i * 1.3 + s * 2))
        contorno.append(onde(u * (1 - .1 * w), w))
    t.poligono(contorno, GEL_F, .4)
    vazio = t.px.copy()

    # Coisas engolidas, vistas através do gel
    def boia(u, w, fase):
        x, y = onde(u, w)
        return x + 1.4 * math.sin(s * 1.4 + fase), y + 1.6 * math.cos(s * 1.4 + fase)

    p = boia(.42, .55, 0)
    t.elipse(p, 8, 7.4, PALIDO)
    t.elipse(p, 5.4, 5, PALIDO)
    t.elipse((p[0] + .6, p[1] + .6), 4.4, 4, r4("5a4e5c", "8a7c7c", "b8a894", "d8c8a4"))
    p = boia(-.1, .22, 2)
    t.membro(p, (p[0] + 15, p[1] - 5), 1, 1, LAMINA)
    t.elipse((p[0] - 2, p[1] + 1), 3.6, 2.6, LAMINA, -.3)
    p = boia(.62, .2, 4)
    t.poligono([(p[0] - 3, p[1] - 9), (p[0] + 4, p[1] - 9), (p[0] + 4, p[1] + 3), (p[0] - 9, p[1] + 3), (p[0] - 9, p[1] - 1), (p[0] - 3, p[1] - 3)], COURO, .4)
    t.membro((p[0] - 3, p[1] - 8), (p[0] + 4, p[1] - 8), 1, 1, COURO)
    p = boia(.05, .78, 1)
    t.elipse(p, 3, 3, OSSO)
    t.membro((p[0] + 2, p[1] + 1), (p[0] + 9, p[1] + 4), 1.3, 1.1, OSSO)
    for u, w in ((9, 3), (10, 6)):
        t.elipse((p[0] + u, p[1] + w), 1.6, 1.4, OSSO)
    # A camada da frente é meio transparente: cobre metade do fundo e um quarto das coisas
    dentro = t.px.copy()
    t.poligono(contorno, GEL, .4)
    for y in range(t.h):
        for x in range(t.w):
            coisa = (dentro[y, x] != vazio[y, x]).any()
            if dentro[y, x, 3] and ((x + y) % 2 or coisa and x % 2):
                t.px[y, x] = dentro[y, x]
    # A borda grossa e o brilho
    for i, (a, b) in enumerate(zip(contorno, contorno[1:])):
        t.membro(a, b, 2.4, 2.4, GEL if i < 20 else GEL_F)
    q = onde(-.5, .8)
    t.elipse(q, 5, 3, GEL)
    t.faceta([(q[0] - 4, q[1] + 1), (q[0] - 1, q[1] - 3), (q[0] + 4, q[1] - 3), (q[0], q[1] + 1)], GEL[3])
    t.elipse((q[0] - 6, q[1] + 6), 1.2, 1.6, [GEL[3]] * 4)
    # A escova de lenha, espetada no alto
    o = onde(.3, .93)
    f = (o[0] + 9 + 2 * s, o[1] - 15)
    t.membro((o[0] - 2, o[1] + 4), f, 1.4, 1.4, MADEIRA)
    t.membro((f[0] - 5, f[1] + 1), (f[0] + 7, f[1] - 4), 2.4, 2.4, MADEIRA)
    for i in range(6):
        b = (f[0] - 5 + i * 2.2, f[1] - 1 - i * .9)
        t.membro(b, (b[0] - 1.6, b[1] - 6), .9, .6, PALHA)
    t.elipse((o[0], o[1] + 2), 4, 2.4, GEL)
    # Olhos em alturas diferentes e a boca que abre inteira
    for u, w, r in ((-.62, .66, 4.4), (-.22, .72, 5.4)):
        c = onde(u, w)
        t.elipse(c, r, r, r4("8a9a68", "c8d49c", "f4f4d4", "ffffff"))
        if dor < 1:
            t.elipse((c[0] - 1.6, c[1] + .4), r * .45, r * .55, FUNDO)
            t.ponto(c[0] - 2.4, c[1] - 1, cor("ffffff"))
        else:
            t.membro((c[0] - r + 1, c[1]), (c[0] + r - 1, c[1]), .8, .8, FUNDO)
    abre = 3.4 + .8 * s + mistura(atq, 3, 0, 9) + 3 * dor
    c = onde(-.44, .36)
    t.elipse((c[0], c[1] + 1), 14, abre + 1.6, GEL)
    t.elipse((c[0], c[1] + 1), 12.4, abre, FUNDO)
    t.elipse((c[0] + 2, c[1] + abre * .6), 8, abre * .42, CARNE)
    for i in range(5):
        x = c[0] - 9 + i * 4.6
        k = math.sqrt(max(0, 1 - ((x - c[0]) / 12.4) ** 2)) * abre
        t.poligono([(x - 1.6, c[1] + 1 - k), (x + 1.8, c[1] + 1 - k), (x, c[1] + 4.4 - k + abre * .2)], OSSO, .9)
    # Pingos
    for i, (u, comp) in enumerate(((-.9, 7), (.94, 6))):
        a = onde(u, .3)
        t.membro(a, (a[0] + (3 if u > 0 else -3), min(Y - 2, a[1] + comp + 2 * math.sin(s + i))), 3, 2.2, GEL if u < 0 else GEL_F)
    return t.fecha()


# ------------------------------------------------------------------ estudar: Coruja Sombria
# Vira a noite acordada: a ampulheta no pescoço, a pena atrás da orelha e o rolo na garra.
PLUMA = r4("1c1724", "382c3e", "5e4a58", "94786e")
PLUMA_T = r4("14101b", "281f2d", "433541", "6a564f")
PEITO = r4("5a4a48", "94806c", "c8b48c", "ecdcb0")


def coruja(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    voa = passo is not None
    bate = math.sin(passo * 2) if voa else mistura(atq, .9, -.9 + .05 * s, -.2)
    dx = mistura(atq, 6, 0, -11) + 6 * dor
    dy = (-7 - 4 * math.sin(passo * 2 - .8) if voa else .7 * s) + mistura(atq, -7, 0, -2)
    lean = (-10 if voa else 0) + mistura(atq, 10, 0, -18) + 14 * dor
    corpo = dict(dx=dx, dy=dy, ang=lean, eixo=(X + 5, 52))
    aberta = voa or atq != 0

    def asa(o, lado, rampa):
        if not aberta:  # dobrada ao lado do corpo
            for i in range(6):
                t.membro((o[0] + i * 1.4 * lado, o[1] + i * 4), (o[0] + (6 + i * .4) * lado, o[1] + 26 + i * 3.6), 5 - i * .4, 1, rampa)
            return
        for i in range(8):
            g = (92 + 58 * bate) + (i - 3.5) * 11
            comp = 34 - abs(i - 4.4) * 2.6
            q = anda(o, g * lado, comp)
            t.membro(o, q, 4.6, 1.8, rampa)
        for i in range(6):
            q = anda(o, ((92 + 58 * bate) + (i - 2.5) * 13) * lado, 18)
            t.membro(o, q, 5, 3, PLUMA if rampa is PLUMA_T else PLUMA_T)
        t.membro(o, anda(o, (92 + 58 * bate + 40) * lado, 24), 4.4, 2.4, rampa)

    with t.junto(**corpo):
        # Rabo
        for i in range(4):
            t.membro((X + 9, 56), (X + 16 + i * 3, 74 - i * 2), 3.4, 2, PLUMA_T)
        asa((X + 17, 32), 1, PLUMA_T)
        t.elipse((X + 4, 45), 18, 22, PLUMA)
        t.elipse((X, 48), 13, 17, PEITO)
        for i in range(5):  # penas em V no peito
            for k in range(4 if i % 2 else 3):
                x, y = X - 8 + k * 5.4 + (0 if i % 2 else 2.6), 38 + i * 5.4
                t.pontos(((x, y), (x + 1, y + 1), (x + 2, y)), PEITO[0])
    # Garras: uma no chão, outra com o pergaminho
    pes = [t.p((0, 0))] * 2
    with t.junto(**corpo):
        q1, q2 = t.p((X + 10, 63)), t.p((X - 5, 63))
    if voa or atq:
        pes = [(q1[0] + 2, q1[1] + 9), (q2[0] - 4 - 7 * max(0, atq), q2[1] + 8)]
    else:
        pes = [(X + 12, Y - 2), (X - 7, Y - 2)]
    for o, p in zip((q1, q2), pes):
        t.membro(o, p, 4, 2.4, PLUMA)
        for u in (-7, -3, 2):
            t.membro(p, (p[0] + u, p[1] + 2), 1.6, 1, OURO)
            t.membro((p[0] + u, p[1] + 2), (p[0] + u - 2, p[1] + 2.6), .9, .4, FERRUGEM)
    r = pes[0]
    t.membro((r[0] - 9, r[1] + .6), (r[0] + 9, r[1] - .4), 3, 3, PERGAMINHO)
    t.membro((r[0] - 1, r[1] - 2), (r[0], r[1] + 3), 1.1, 1.1, CERA)
    with t.junto(**corpo):
        asa((X - 9, 33), -1 if aberta else -.5, PLUMA)
        # A ampulheta, pendurada
        t.membro((X - 9, 30), (X - 3, 40), .8, .8, COURO)
        t.membro((X + 9, 30), (X - 1, 40), .8, .8, COURO)
        with t.junto(X - 2, 46, 4 * s):
            t.poligono([(-4, -5), (4, -5), (.8, 0), (4, 5), (-4, 5), (-.8, 0)], r4("50788c", "84b0bc", "bce0e0", "ffffff"), .4)
            t.poligono([(-3, 5), (3, 5), (0, 1.6)], OURO, .9)
            t.ponto(0, 0, OURO[2])
            for y in (-6, 6):
                t.membro((-5, y), (5, y), 1.2, 1.2, MADEIRA)
        # Cabeça: gira com o ataque
        with t.junto(ang=mistura(atq, -8, 0, 6) + 10 * dor, eixo=(X, 26)):
            c = (X - 2, 17)
            for x, h in ((-10, -1), (11, 1)):
                t.poligono([(c[0] + x - 4 * h, c[1] - 6), (c[0] + x + 5 * h, c[1] - 17), (c[0] + x + 2 * h, c[1] + 1)], PLUMA, .4 if h < 0 else -.3)
            t.elipse(c, 15, 12.6, PLUMA)
            # A pena de escrever
            t.membro((c[0] + 10, c[1] - 1), (c[0] + 23, c[1] - 14 + s), 1.6, 2.4, CERA)
            t.membro((c[0] + 14, c[1] - 6), (c[0] + 23, c[1] - 14 + s), .5, .5, [CERA[3]] * 4)
            t.membro((c[0] + 10, c[1] - 1), (c[0] + 6, c[1] + 3), .8, .5, PERGAMINHO)
            for ex, rr in ((-7, 7), (5, 7)):
                t.elipse((c[0] + ex, c[1] + 1), rr, rr, PEITO)
                for g in range(0, 360, 30):
                    t.ponto(c[0] + ex + math.sin(math.radians(g)) * 5.6, c[1] + 1 + math.cos(math.radians(g)) * 5.6, PEITO[1])
                t.elipse((c[0] + ex, c[1] + 1), 4.2, 4.2, r4("8a4a08", "e08a18", "ffc83c", "fff0a0"))
                if dor < 1:
                    t.elipse((c[0] + ex - .6, c[1] + 1), 1.9, 2.4, FUNDO)
                    t.ponto(c[0] + ex - 1, c[1], cor("ffffff"))
                else:
                    t.membro((c[0] + ex - 4, c[1] + 1), (c[0] + ex + 4, c[1] + 1), 1, 1, PLUMA)
            t.membro((c[0] - 14, c[1] - 8), (c[0] - 2, c[1] - 3), 1.8, 1.8, PLUMA_T)  # sobrancelhas bravas
            t.membro((c[0] + 12, c[1] - 9), (c[0] + 0, c[1] - 3), 1.8, 1.8, PLUMA_T)
            abre = 3 * max(max(0, atq), dor)
            if abre:
                t.poligono([(c[0] - 3, c[1] + 6), (c[0] + 1, c[1] + 6), (c[0] - 3, c[1] + 10 + abre)], FERRUGEM, .1)
            t.poligono([(c[0] - 4, c[1] + 2), (c[0] + 2, c[1] + 2), (c[0] + 1, c[1] + 6), (c[0] - 4, c[1] + 11)], FERRUGEM, .7)
    return t.fecha()


# --------------------------------------------------------------- ler um livro: Grimório Faminto
# Um livro que se cansou de ficar fechado. O marcador de página virou língua.
CAPA = r4("1c1030", "3a2054", "643a7e", "9c6cb0")


def grimorio(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    onda = 0 if passo is None else math.sin(passo)
    abre = mistura(atq, 34, 21 + 3 * s, 7) + 8 * dor + (6 * abs(onda) if passo is not None else 0)
    dx = mistura(atq, 6, 0, -13) + 6 * dor
    dy = -9 + .8 * s - 2.4 * abs(onda) + mistura(atq, 5, 0, -3)
    corpo = dict(dx=dx, dy=dy, ang=mistura(atq, 10, 0, -8) + 10 * dor, eixo=(X + 10, 60))
    with t.junto(**corpo):
        raizes = [t.p((X + x, 61)) for x in (22, 12, 2, -9)]
    # Pernas de osso, dobradas como as de uma aranha
    for i, o in reversed(list(enumerate(raizes))):
        f = 0 if passo is None else math.sin(passo + i * math.pi * .75)
        sobe = 0 if passo is None else 4 * max(0, math.cos(passo + i * math.pi * .75))
        pe = ((X + 40, X + 25, X - 1, X - 21)[i] - 5 * f + dx * .4, Y - 1 - sobe)
        j = ((o[0] + pe[0]) / 2 + (5 if i < 2 else -5), o[1] - 5)
        rampa = OSSO if i % 2 else r4("5c4a40", "8a745c", "b8a280", "d8c8a4")
        t.membro(o, j, 2, 1.8, rampa)
        t.membro(j, pe, 1.8, .7, rampa)
        t.elipse(j, 2.4, 2.4, rampa)
    dobradica = (X + 26, 52)
    with t.junto(**corpo):
        # Capa de baixo e o miolo
        def metade(cima):
            v = -1 if cima else 1
            with t.junto(ang=(abre if cima else -abre * .12), eixo=dobradica):
                y = dobradica[1]
                t.poligono([(X - 24, y + 4 * v), (X + 28, y + 4 * v), (X + 28, y + 13 * v), (X - 25, y + 13 * v)], PERGAMINHO, .5 if cima else .2)
                for k in (6, 8, 10):
                    t.membro((X - 23, y + k * v), (X + 24, y + k * v), .4, .4, [PERGAMINHO[1]] * 4)
                t.poligono([(X - 28, y + 12 * v), (X + 29, y + 12 * v), (X + 29, y + 17 * v), (X - 28, y + 17 * v)], CAPA, .7 if cima else 0)
                for x in (X - 26, X + 24):  # cantoneiras
                    t.poligono([(x - 3, y + 11 * v), (x + 5, y + 11 * v), (x + 5, y + 18 * v), (x - 3, y + 18 * v)], OURO, .5)
                # O céu da boca e os dentes
                t.poligono([(X - 24, y + 3 * v), (X + 24, y + 1 * v), (X + 24, y + 5 * v), (X - 24, y + 5 * v)], CARNE, .1)
                for i in range(8):
                    x = X - 22 + i * 5.4
                    h = (11, 8, 9, 7, 7, 6, 5, 4)[i]
                    t.poligono([(x - 2.2, y + 4 * v), (x + 2.4, y + 4 * v), (x - .6, y + (4 - h) * v)], OSSO, .9 if cima else .5)
                if cima:
                    return t.p((X - 2, y - 17)), t.p((X - 22, y - 17))

        metade(False)
        t.poligono([(X - 14, 52 - abre * .4), (X + 26, 50), (X + 26, 54), (X - 14, 55)], FUNDO)
        # O marcador de página
        l = mistura(atq, 6, 0, -6)
        fita = bez((X + 16, 52), (X - 6, 48), (X - 26 + l, 44 + 2 * s), (X - 34 + l, 60 + 3 * s - 8 * max(0, atq)), 14)
        t.tubo(fita, 3.6, 2.6, CERA)
        p = fita[-1]
        t.poligono([(p[0] - 3, p[1]), (p[0] + 3, p[1]), (p[0] + 4, p[1] + 7), (p[0], p[1] + 3), (p[0] - 4, p[1] + 7)], CERA, .4)
        metade(True)
        # Lombada
        t.elipse(dobradica, 6, 11, CAPA)
        for y in (44, 52, 60):
            t.membro((X + 22, y), (X + 31, y), 1.1, 1.1, OURO)
        # O olho da capa e as folhas soltas
        with t.junto(ang=abre, eixo=dobradica):
            c = (X - 3, 31)
            t.elipse((c[0], c[1] + 2), 11, 8, CAPA)
            t.elipse(c, 8.4, 6.4, OURO)
            t.elipse(c, 6.6, 4.8, r4("8a7078", "c4a8a4", "ecdccc", "fffaf0"))
            if dor < 1:
                t.elipse((c[0] - 2, c[1]), 2.8, 3.4, r4("1c6a3c", "3cc060", "a0f490", "f0ffe0"))
                t.elipse((c[0] - 2.4, c[1]), 1, 2.6, FUNDO)
            else:
                t.membro((c[0] - 6, c[1]), (c[0] + 6, c[1]), 1.1, 1.1, CAPA)
            t.membro((c[0] - 8, c[1] - 3), (c[0] + 7, c[1] - 6), 2, 2, CAPA)
            for x in (-17, 13):
                t.poligono([(c[0] + x - 2, c[1] + 3), (c[0] + x, c[1] - 1), (c[0] + x + 2, c[1] + 3)], OURO, .6)
    for i, (x, y) in enumerate(((-15, 6), (33, 12), (14, -3))):
        with t.junto(X + x + 2 * s + dx * .4, y + 2.4 * math.sin(s * 1.5 + i * 2) + (8 if atq < 0 else 0), 20 + i * 47 + 9 * s):
            t.poligono([(-4, -5), (4, -4), (4, 5), (-4, 4)], PERGAMINHO, .9 if i % 2 else .5)
            t.pontos([(u, w) for w in (-2, 0, 2) for u in range(-2, 3 - abs(w) // 2)], PERGAMINHO[1])
    return t.fecha()


# --------------------------------------------------------------------- comer bem: Javali Infernal
# Fugiu do banquete, com a maçã na boca, as ervas no pescoço e o espeto nas costas.
COURA = r4("2a1410", "5a2a1c", "94502c", "d08c4c")
COURA_T = r4("1e0f0d", "401f17", "6c3b23", "986438")


def javali(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    corre = passo is not None
    k = math.cos(passo) if corre else 0
    dx = mistura(atq, 8, 0, -13) + 5 * dor
    dy = .6 * s + (-2.6 * abs(k) if corre else 0) + mistura(atq, 2, 0, -2)
    corpo = dict(dx=dx, dy=dy, ang=mistura(atq, -4, 0, 5) + (4 * math.sin(passo) if corre else 0) - 8 * dor, eixo=(X + 14, 56))

    def perna(o, pe, sobe, rampa, tras):
        p = (pe, Y - 1 - sobe)
        j = ((o[0] + p[0]) / 2 + (4 if tras else -2), (o[1] + p[1]) / 2)
        t.membro(o, j, 7, 4.4, rampa)
        t.membro(j, (p[0], p[1] - 2), 3.6, 2.4, rampa)
        t.poligono([(p[0] - 4, p[1] - 3), (p[0] + 2, p[1] - 3), (p[0] + 3, p[1] + 1.4), (p[0] - 5, p[1] + 1.4)], FERRUGEM, .1)

    with t.junto(**corpo):
        qs = [t.p(q) for q in ((X + 34, 56), (X + 4, 58), (X + 28, 58), (X - 3, 58))]
    fases = (0, .5, .15, .65)
    base = (X + 41, X + 7, X + 31, X - 5)
    pes = []
    for q, x, f in zip(qs, base, fases):
        g = (passo or 0) + f * math.tau
        pes.append((x - (12 * math.sin(g) if corre else 0) + dx * .3, 6 * max(0, -math.cos(g)) if corre else 0))
    perna(qs[0], *pes[0], COURA_T, True)
    perna(qs[1], *pes[1], COURA_T, False)
    with t.junto(**corpo):
        # O espeto atravessa o corpo todo
        t.membro((X + 44, 40), (X + 60, 38), 1.4, 1.4, FERRUGEM)
        t.membro((X + 58, 34), (X + 59, 43), 1.2, 1.2, FERRUGEM)
        t.tubo(bez((X + 43, 45), (X + 50, 42), (X + 51, 50), (X + 47, 52 + 2 * s), 7), 1.6, .8, COURA_T)
        t.tubo([(X - 4, 46), (X + 8, 43), (X + 20, 46), (X + 36, 50)], 18, 11, COURA, 15)
        # Pele de assado: cortes em xadrez, que brilham como brasa
        for i in range(5):
            x = X + 10 + i * 6
            t.membro((x, 40 + i), (x + 7, 52 + i * .4), .5, .5, [BRASA[0] if i % 2 else BRASA[1]] * 4)
            t.membro((x + 7, 40 + i), (x, 52 + i * .4), .5, .5, [COURA[0]] * 4)
        # Crina de fogo
        for i in range(9):
            f = i / 8
            p = (X - 10 + 44 * f, 32 + 9 * f * f - 5 * math.sin(f * 3))
            chama(t, (p[0], p[1] + 2), 4 - f * 1.6, 13 - 7 * f + 2 * math.sin(i * 2 + s * 1.6 + (passo or 0) * 2), BRASA, i + s)
        for x, y in ((X + 16, 31), (X + 27, 36)):  # flechas de caça
            t.membro((x, y + 5), (x + 7, y - 9), .8, .8, MADEIRA)
            for u in (-2, 2):
                t.membro((x + 6, y - 7), (x + 8 + u, y - 11), 1.1, .5, PERGAMINHO)
    perna(qs[2], *pes[2], COURA, True)
    perna(qs[3], *pes[3], COURA, False)
    with t.junto(**corpo):
        # A guirlanda de ervas
        for i in range(11):
            g = i / 10
            p = (X - 9 + 9 * math.sin(g * math.pi) * -.3 + g * 5, 30 + g * 32)
            t.membro(p, (p[0] - 5 + i % 3 * 4, p[1] + 3 - i % 2 * 5), 2.2, .7, MUSGO)
        for x, y in ((X - 8, 35), (X - 7, 46), (X - 4, 57)):
            t.elipse((x, y), 1.7, 1.7, CERA)
        with t.junto(ang=mistura(atq, 14, 0, -13) + 12 * dor, eixo=(X - 8, 46)):
            c = (X - 21, 47)
            t.poligono([(c[0] + 5, c[1] - 6), (c[0] + 15, c[1] - 16), (c[0] + 14, c[1] - 3)], COURA_T, .4)
            t.membro((X - 10, 46), c, 13, 11, COURA)
            t.membro(c, (c[0] - 14, c[1] + 6), 8.4, 6.4, COURA)
            t.poligono([(c[0] - 1, c[1] - 7), (c[0] + 6, c[1] - 20), (c[0] + 10, c[1] - 6)], COURA, .5)
            t.poligono([(c[0] + 2, c[1] - 8), (c[0] + 6, c[1] - 16), (c[0] + 8, c[1] - 7)], CARNE, -.6)
            # Focinho
            t.elipse((c[0] - 20, c[1] + 5), 4, 6, r4("4a2420", "804438", "b8705c", "e0a088"))
            t.pontos(((c[0] - 21, c[1] + 3), (c[0] - 21, c[1] + 4), (c[0] - 20, c[1] + 7), (c[0] - 20, c[1] + 8)), CONTORNO)
            # A maçã, presa entre as presas
            t.membro((c[0] - 16, c[1] + 13), (c[0] - 4, c[1] + 12), 3, 3.4, COURA_T)
            t.elipse((c[0] - 14, c[1] + 12), 5.6, 5.2, CERA)
            t.membro((c[0] - 14, c[1] + 7), (c[0] - 12, c[1] + 4), .7, .5, MADEIRA)
            t.membro((c[0] - 12, c[1] + 5), (c[0] - 8, c[1] + 4), 1.3, .5, MUSGO)
            for x, h in ((-8, 13), (-19, 11)):
                o = (c[0] + x, c[1] + 11)
                t.tubo(bez(o, (o[0] - 4, o[1] + 1), (o[0] - 6, o[1] - 4), (o[0] - 4, o[1] - h), 7), 2.2, .5, OSSO)
            t.membro((c[0] - 10, c[1] - 4), (c[0] - 1, c[1] - 6), 1.8, 1.8, COURA)
            t.elipse((c[0] - 6, c[1] - 1), 2.4, 1.6, FUNDO)
            if dor < 1:
                t.pontos(((c[0] - 7, c[1] - 1), (c[0] - 6, c[1] - 1)), BRASA[2])
            if atq > 0 or corre:
                for u, w, r in ((-27, 9, 2), (-31, 6, 1.4)):
                    t.elipse((max(-14, c[0] + u), c[1] + w), r, r * .8, PALIDO)
    return t.fecha()


# ------------------------------------------------------------------------ dormir bem: Mariposa Lunar
# Os olhos quase fechados, as fases da lua nas asas e o pó que dá sono.
ANIL = r4("141a38", "26346a", "46609c", "88a8d8")
ANIL_T = r4("0f142b", "1c274f", "344874", "607ca4")
LUZ = r4("8a7a52", "d8c888", "fff0b8", "ffffff")
PELUGEM = r4("5c5870", "9490a8", "ccc8dc", "f6f4ff")


def mariposa(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    sorte = random.Random(3)
    fase = s if passo is None else math.sin(passo * 2)
    fecha = 1 - .13 * (fase + 1) - (.12 if passo is not None else 0) * (fase + 1) - mistura(atq, 0, 0, .3)
    dx = mistura(atq, 6, 0, -11) + 6 * dor
    dy = 2.2 * fase + mistura(atq, -4, 0, 4)
    corpo = dict(dx=dx, dy=dy, ang=mistura(atq, 8, 0, -16) + 16 * dor - (5 if passo is not None else 0), eixo=(X + 2, 40))

    def asa(lado, rampa, k):
        """A de cima e a de baixo, com a largura [k]."""
        o = (X + 2, 33)

        def p(u, w):
            return o[0] + u * lado * k, o[1] + w

        baixo = [p(*q) for q in ((2, 4), (22, 8), (34, 20), (30, 32), (26, 41), (20, 34), (11, 36), (4, 22))]
        t.poligono(baixo, rampa, -.1)
        t.poligono([p(*q) for q in ((6, 9), (20, 12), (28, 21), (24, 29), (13, 30), (6, 19))], rampa, .4)
        cima = [p(*q) for q in ((0, 0), (12, -20), (32, -33), (45, -30), (47, -16), (38, 2), (24, 12), (6, 9))]
        t.poligono(cima, rampa, .1)
        t.poligono([p(*q) for q in ((5, -1), (15, -17), (31, -28), (41, -26), (42, -16), (34, -2), (22, 7), (8, 5))], rampa, .4)
        for q in ((38, -25), (30, 0), (24, 26)):  # nervuras
            t.membro(p(3, 2), p(*q), .5, .5, [rampa[0]] * 4)
        # As fases da lua: cheia em cima, minguante no meio e nova embaixo
        c, r = p(29, -14), 7.4
        t.elipse(c, (r + 2) * k, r + 2, [rampa[0]] * 4)
        t.elipse(c, r * k, r, LUZ)
        t.pontos([(c[0] + u * k, c[1] + w) for u, w in ((-2, -2), (3, 1), (-1, 4))], LUZ[1])
        c = p(19, 19)
        t.elipse(c, 5.4 * k, 5.4, LUZ)
        t.elipse((c[0] + 2.4 * k, c[1] - 1.4), 4.6 * k, 4.6, [rampa[1]] * 4)
        for i in range(6):  # barrado claro
            t.elipse(p(44.4 - i * 1.7, -25 + i * 5), 1, 1, [rampa[3]] * 4)

    with t.junto(**corpo):
        asa(1, ANIL_T, fecha * .98)
        asa(-1, ANIL, fecha * .86)
        # O corpo peludo, em anéis
        for i in range(6, -1, -1):
            t.elipse((X + 2 + i * .8, 38 + i * 5), 6.4 - i * .6, 4, PELUGEM if i % 2 else ANIL)
        t.elipse((X + 1, 32), 9, 8.4, PELUGEM)
        for i in range(9):
            g = -80 + i * 20
            q = anda((X + 1, 31), g, 7)
            t.membro(q, anda(q, g, 5), 2, .6, PELUGEM)
        # Patinhas, e o fuso que recolhe os sonhos
        for x, y, g in ((-5, 37, -30), (-3, 41, -18), (7, 39, 25)):
            j = anda((X + x, y), g - 25, 7)
            t.membro((X + x, y), j, 1.1, .9, ANIL_T)
            t.membro(j, anda(j, g + 30, 6), .9, .5, ANIL_T)
        c = (X - 3, 21)
        for lado, comp in ((-1, 0), (1, 3)):  # antenas de pluma
            pts = bez((c[0] + 3 * lado, c[1] - 6), (c[0] + 5 * lado, c[1] - 15), (c[0] + (11 + comp) * lado, c[1] - 17),
                      (c[0] + (15 + comp) * lado, c[1] - 11 + s), 9)
            t.tubo(pts, 1, .6, LUZ)
            for i, q in enumerate(pts[2:]):
                t.membro(q, (q[0] + 1.4 * lado, q[1] + 5 - i * .4), .6, .4, LUZ)
        t.elipse(c, 8.6, 8, PELUGEM)
        for u in range(-6, 7, 3):
            t.membro((c[0] + u, c[1] - 6), (c[0] + u * 1.3, c[1] - 10), 1.6, .5, PELUGEM)
        # Olhos enormes, com as pálpebras caindo
        desce = mistura(atq, 1.2, 0, -4.4) + (.8 if s < 0 else 0)
        for ex, r in ((-5, 4.2), (3.4, 4.8)):
            q = (round(c[0] + ex), round(c[1] + 1))
            t.elipse(q, r, r + .6, r4("1a0f2a", "3a1c50", "7a3a8c", "d08cd0"))
            t.ponto(q[0] - 1, q[1] + 1, cor("ffffff"))
            for y in range(-6, 7):
                larg = r * math.sqrt(max(0, 1 - (y / (r + .6)) ** 2))
                for x in range(-int(larg), int(larg) + 1):
                    if y < desce + 6 * dor:
                        for u in (0, .5):
                            t.ponto(q[0] + x + u, q[1] + y, PELUGEM[1 if y > desce - 2 else 2])
        t.pontos(((c[0] - 3, c[1] + 6), (c[0] - 2, c[1] + 7), (c[0] - 1, c[1] + 6)), CONTORNO)
    # O pó da lua cai das asas. No ataque, vai para cima do herói
    for i in range(16):
        x, y = X + sorte.uniform(-36, 44), sorte.uniform(34, 77)
        if atq > 0:
            x, y = X - 22 - sorte.uniform(0, 34) * atq, 24 + sorte.uniform(0, 40)
        t.ponto(max(-15, x + fase), y + 2 * math.sin(s * 1.5 + i), LUZ[1 + i % 2])
        if i % 4 == 0:
            t.pontos([(max(-14, x + fase) + u, y + w) for u, w in ((1, 0), (-1, 0), (0, 1), (0, -1))], LUZ[1])
    return t.fecha()


MONSTROS = {
    "espantalho": espantalho,
    "lodo": lodo,
    "coruja": coruja,
    "grimorio": grimorio,
    "javali": javali,
    "mariposa": mariposa,
}


def gerar():
    for nome, desenho in MONSTROS.items():
        folha(quadros(desenho), f"{nome}.png")
