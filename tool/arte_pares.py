"""O segundo monstro de cada treino e de cada trabalho, que se reveza com o primeiro.

As convenções estão em monstro_base.py.
"""
import math

from boss_base import bez
from gerar_arte import CONTORNO, COURO, OSSO, OURO, anda, cor, folha
from monstro_base import (BRASA, CARNE, CERA, FERRUGEM, FERRUGEM_T, FUNDO, LAMINA, MADEIRA, MUSGO, PALIDO,
                          PERGAMINHO, TRAPO, X, Y, Boneco, chama, dobra, mistura, passada, quadros, r4, trapos)


def andar(passo, larg=7, alto=4):
    """Os dois pés da caminhada: quanto cada um anda e sai do chão."""
    return passada(passo, larg, alto), passada(None if passo is None else passo + math.pi, larg, alto)


# --------------------------------------------------------- musculação: Minotauro
# Carrega nos ombros um tronco com um bloco de pedra em cada ponta, como num agachamento.
TOURO = r4("26140f", "4c2a1c", "7a4830", "b07a50")
TOURO_T = r4("1c0f0d", "381f17", "5a3524", "80583c")
BLOCO = r4("2c2e38", "4c4f5a", "767a80", "aeb0ac")


def minotauro(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    a, b = andar(passo)
    # Respira agachando um pouco, sob o peso
    baixa = 1.4 * (s + 1) + (0 if passo is None else 1.5 * abs(math.sin(passo))) + mistura(atq, 6, 0, 1)
    dx = mistura(atq, 5, 0, -9) + 6 * dor
    lean = mistura(atq, 4, 0, -22) + 12 * dor
    corpo = dict(dx=dx, dy=baixa, ang=lean, eixo=(X + 4, 52))
    with t.junto(**corpo):
        quadril = t.p((X + 5, 52))
        rabo = bez((X + 14, 50), (X + 26, 52), (X + 27, 62), (X + 25 + 3 * s, 68), 8)
        t.tubo(rabo, 1.8, 1, TOURO_T)
        t.elipse(rabo[-1], 2.6, 4, TOURO_T)

    def perna(o, pe, sobe, rampa):
        p = (pe, Y - 2 - sobe)
        j = (pe - 6, (o[1] + p[1]) / 2 - 1)
        c = (pe + 4, p[1] - 9)
        t.membro(o, j, 8.4, 6.4, rampa)
        t.membro(j, c, 5.4, 3.4, rampa)
        t.membro(c, (p[0], p[1] - 2), 3.4, 3.6, rampa)
        for u in (-3, 0, 3):  # tufos sobre o casco
            t.membro((p[0] + u, p[1] - 6), (p[0] + u * 1.5, p[1] - 1), 1.6, .5, rampa)
        t.poligono([(p[0] - 4, p[1] - 2), (p[0] + 3, p[1] - 2), (p[0] + 4, Y + .6 - sobe), (p[0] - 7, Y + .6 - sobe)], FERRUGEM_T, .4)

    perna((quadril[0] + 6, quadril[1]), X + 17 - b[0], b[1], TOURO_T)
    perna((quadril[0] - 5, quadril[1]), X - 7 - a[0] - 7 * max(0, atq), a[1], TOURO)
    gira = 3 * s + (0 if passo is None else 5 * math.sin(passo)) + mistura(atq, -7, 0, 10)

    def bloco(p, atras):
        with t.junto(p[0], p[1], gira * 1.6 + lean * .3):
            for u in (-5, 5):
                t.membro((0, 0), (u, 10), .8, .8, FERRUGEM)
            t.poligono([(-8, 10), (8, 10), (9, 27), (-9, 27)], BLOCO, .1 if atras else .5)
            t.poligono([(4, 10), (8, 10), (9, 27), (5, 27)], BLOCO, -.6)
            t.membro((-8, 18), (8, 18), 1.1, 1.1, FERRUGEM)
            t.pontos(((-5, 13), (-4, 14), (-3, 14), (-2, 23), (-1, 22), (0, 23)), BLOCO[0])
            t.elipse((-6, 27), 2.6, 1.2, MUSGO)

    with t.junto(**corpo):
        trave = [(X + 2 + math.cos(math.radians(gira)) * k, 20 + math.sin(math.radians(gira)) * k) for k in (-34, 34)]
        costas, frente = t.p(trave[1]), t.p(trave[0])
    bloco(costas, True)
    with t.junto(**corpo):
        # Tronco em V, com o peito cruzado de cintas
        t.elipse((X + 4, 48), 12, 10, TOURO)
        t.elipse((X + 3, 32), 19, 14, TOURO)
        t.elipse((X - 6, 33), 8, 7, TOURO)
        t.elipse((X + 8, 33), 7.6, 6.6, TOURO)
        for i in range(3):
            for u in (-4, -3, -2, 2, 3, 4):
                t.ponto(X + u, 41 + i * 3, TOURO[1])
        t.membro((X - 9, 24), (X + 12, 44), 1.6, 1.6, COURO)
        t.membro((X + 14, 25), (X - 5, 45), 1.6, 1.6, COURO)
        t.elipse((X + 2, 35), 3, 3, OURO)
        trapos(t, (X - 7, 55), (X + 17, 54), 13, 6, TRAPO, .4, 5)
        t.membro((X - 7, 53), (X + 17, 52), 4, 4, COURO)
        for i in range(5):
            t.elipse((X - 6 + i * 5.4, 53), 1.1, 1.1, OURO)
    t.membro(costas, frente, 3, 3, MADEIRA)
    for k in (.05, .95):
        p = (costas[0] + (frente[0] - costas[0]) * k, costas[1] + (frente[1] - costas[1]) * k)
        t.membro((p[0], p[1] - 3), (p[0], p[1] + 3), 1.6, 1.6, FERRUGEM)
    bloco(frente, False)
    with t.junto(**corpo):
        # Os braços sobem até a trave
        for o, k, rampa in (((X + 15, 28), .27, TOURO_T), ((X - 11, 29), .73, TOURO)):
            m = tuple(trave[1][e] + (trave[0][e] - trave[1][e]) * k for e in (0, 1))
            lado = 1 if k > .5 else -1
            c = ((o[0] + m[0]) / 2 - 6 * lado, o[1] + 11)
            t.membro(o, c, 6.4, 5, rampa)
            t.membro(c, m, 4.8, 3.6, rampa)
            for f in (.35, .6):
                q = tuple(c[e] + (m[e] - c[e]) * f for e in (0, 1))
                t.membro((q[0] - 4, q[1]), (q[0] + 4, q[1]), .9, .9, COURO)
            t.elipse(m, 4, 3.8, rampa)
        # Cabeça baixa, de quem vai investir
        with t.junto(ang=mistura(atq, 10, 0, -16) + 10 * dor, eixo=(X - 4, 20)):
            c = (X - 9, 14)
            for i in range(6):
                t.membro((c[0] + 4 + i, c[1] - 6 + i * 2.6), (c[0] + 11 + i * 1.6, c[1] - 6 + i * 4), 2.8, .7, TOURO_T)
            for lado, rampa in ((1, r4("5c4a40", "8a745c", "b8a280", "d8c8a4")), (0, OSSO)):
                o = (c[0] + 1 + 5 * lado, c[1] - 6)
                t.tubo(bez(o, (o[0] - 8 + 16 * lado, o[1] - 2), (o[0] - 13 + 24 * lado, o[1] - 6),
                           (o[0] - 10 + 19 * lado, o[1] - 15), 9), 3, .6, rampa)
            t.poligono([(c[0] + 5, c[1] - 3), (c[0] + 15, c[1] - 1), (c[0] + 6, c[1] + 3)], TOURO_T, .4)
            t.elipse(c, 8.6, 8.4, TOURO)
            t.membro((c[0] - 3, c[1] + 4), (c[0] - 9, c[1] + 10), 5.6, 4.6, TOURO)
            t.elipse((c[0] - 11, c[1] + 11), 4, 3.6, r4("4a2c28", "7a4c44", "a87466", "d0a090"))
            t.pontos(((c[0] - 13, c[1] + 10), (c[0] - 12, c[1] + 10), (c[0] - 9, c[1] + 11)), CONTORNO)
            t.pontos([anda((c[0] - 12, c[1] + 14), g, 3.2) for g in range(-80, 81, 20)], OURO[2])
            t.membro((c[0] - 8, c[1] - 2), (c[0] + 2, c[1] - 3), 1.6, 1.8, TOURO)
            t.membro((c[0] - 6, c[1] + .4), (c[0], c[1]), .9, .9, FUNDO)
            if dor < 1:
                t.pontos(((c[0] - 5, c[1] + .4), (c[0] - 4, c[1] + .4), (c[0] - 1, c[1])), BRASA[2 if atq else 1])
            if atq > 0:  # bufa
                t.elipse((c[0] - 18, c[1] + 13), 3, 2, PALIDO)
                t.elipse((c[0] - 23, c[1] + 11), 1.6, 1.2, PALIDO)
    return t.fecha()


# ------------------------------------------------------------- cardio: Arauto dos Ossos
# Morreu correndo com um recado: a tocha na mão, asas nos pés e o cantil na cintura.
ASA = r4("7c8098", "a8aec0", "d4d8e0", "ffffff")
AZUL_T = r4("141c38", "24346a", "3c5a9c", "7898d0")


def arauto(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    corre = passo is not None
    a, b = andar(passo, 15, 11)
    onda = s if not corre else math.sin(passo * 2)
    dx = mistura(atq, 5, 0, -11) + 6 * dor
    dy = .8 * s + (-3 * abs(math.sin(passo)) if corre else 0) + mistura(atq, 2, 0, -1)
    lean = (-14 if corre else -6) + mistura(atq, 14, 0, -12) + 16 * dor
    corpo = dict(dx=dx, dy=dy, ang=lean, eixo=(X + 4, 50))
    with t.junto(**corpo):
        # O cachecol, que fica para trás
        for k, rampa in ((6, TRAPO), (0, CERA)):
            cauda = bez((X + 2, 25), (X + 14, 20 - k * .5), (X + 24, 30 + 5 * onda - k), (X + 40, 21 - 4 * onda + k), 10)
            t.tubo(cauda, 3, 2, rampa)
        quadril, ombro_t, ombro_f = t.p((X + 4, 50)), t.p((X + 6, 29)), t.p((X - 5, 30))

    def perna(o, pe, sobe, lado):
        p = (pe, Y - 3 - sobe)
        j = dobra(t, o, p, (14, 14), (2.6, 2, 1.5), OSSO, 1)
        t.elipse(j, 3, 3, OSSO)
        t.membro((p[0] + 2, p[1] + 1), (p[0] - 6, p[1] + 2), 1.8, 1.2, OSSO)
        t.membro((p[0] + 2, p[1] + 2.6), (p[0] - 6, p[1] + 2.8), .9, .9, COURO)
        t.membro((p[0], p[1] - 4), (p[0] + 1, p[1]), 2, 2, COURO)
        for i in range(3):  # a asa da sandália
            t.membro((p[0] + 2, p[1] - 2), (p[0] + 11 - i * 2, p[1] - 9 + i * 3.4 - lado), 1.6, .6, ASA)

    # O braço de trás vai ao contrário da perna
    m2 = (ombro_t[0] + 9 + (a[0] * .7 if corre else 2 * s), ombro_t[1] + 17 - (6 if corre else 0))
    j = dobra(t, ombro_t, m2, (12, 12), (2.2, 1.8, 1.4), OSSO, 1)
    t.elipse(j, 2.4, 2.4, OSSO)
    for g in (-40, -10, 20):
        t.membro(m2, anda(m2, g, 5), 1, .5, OSSO)
    perna((quadril[0] + 3, quadril[1]), X + 15 - b[0], b[1], 0)
    perna((quadril[0] - 2, quadril[1]), X - 6 - a[0] - 7 * max(0, atq), a[1], 1)
    with t.junto(**corpo):
        t.membro((X + 3, 50), (X + 1, 28), 1.8, 1.8, OSSO)
        t.poligono([(X - 5, 47), (X + 11, 46), (X + 8, 54), (X + 3, 52), (X - 2, 55)], OSSO, .4)
        t.elipse((X, 33), 9.6, 9, FUNDO)
        for i in range(5):
            larg = (8, 9.4, 9.4, 8, 6)[i]
            t.membro((X - larg, 27 + i * 3.4), (X + larg - 1, 26 + i * 3.4), 1, 1, OSSO)
        t.membro((X - 2, 26), (X - 2, 41), 1.2, 1, OSSO)
        # Tabardo rasgado, com o brasão de quem ele servia
        t.poligono([(X - 8, 27), (X - 1, 25), (X, 46), (X - 4 + onda, 58), (X - 7, 53), (X - 11 + onda, 57)], AZUL_T, .4)
        for u, w in ((0, 0), (-1, 1), (0, 1), (1, 1), (0, 2), (0, 3), (-1, 4), (1, 4)):
            t.ponto(X - 5 + u, 33 + w, OURO[3])
        t.membro((X - 11, 47), (X + 11, 45), 1.6, 1.6, COURO)
        # Bolsa do recado e cantil
        t.membro((X + 7, 25), (X - 8, 47), 1, 1, COURO)
        t.poligono([(X + 6, 45), (X + 17, 44), (X + 18, 53), (X + 7, 54)], COURO, .4)
        t.membro((X + 7, 48), (X + 17, 47), .6, .6, [COURO[0]] * 4)
        t.elipse((X + 12, 50), 1.6, 1.6, CERA)
        t.elipse((X - 9, 53), 3.6, 4.4, r4("5a3a1c", "946428", "c89840", "f0d078"))
        t.elipse((X - 9, 47.6), 1.8, 2, r4("5a3a1c", "946428", "c89840", "f0d078"))
        # Crânio com elmo leve de asas
        t.membro((X + 1, 26), (X - 3, 20), 2, 2, OSSO)
        t.tubo([(X - 7, 23), (X, 25), (X + 7, 23)], 3, 3, CERA)
        c = (X - 6, 13)
        fala = 1.4 + 2.4 * max(abs(atq), dor, .4 if corre else 0)
        t.poligono([(c[0] - 6, c[1] + 4 + fala), (c[0] + 3, c[1] + 3 + fala), (c[0] + 1, c[1] + 7 + fala), (c[0] - 5, c[1] + 8 + fala)],
                   OSSO, .1)
        t.elipse(c, 7.4, 7.4, OSSO)
        t.poligono([(c[0] - 7, c[1] + 2), (c[0] + 2, c[1] + 2), (c[0], c[1] + 7), (c[0] - 6, c[1] + 7)], OSSO, .4)
        for ex in (-5, 0):
            t.elipse((c[0] + ex, c[1] + 1), 2, 2.2, FUNDO)
            if dor < 1:
                t.ponto(c[0] + ex, c[1] + 1, BRASA[2])
        for k in range(-6, 1, 2):
            t.ponto(c[0] + k, c[1] + 6, CONTORNO)
        t.elipse((c[0] + 1, c[1] - 4), 8, 5, OURO)
        t.membro((c[0] - 8, c[1] - 2), (c[0] + 9, c[1] - 2), 1.3, 1.3, OURO)
        for i in range(4):
            t.membro((c[0] + 4, c[1] - 4), (c[0] + 16 - i * 1.6, c[1] - 14 + i * 4 + onda), 2, .7, ASA)
    # A tocha do revezamento
    m = mistura(atq, (X - 2, 17), (X - 21, 32), (X - 22, 36))
    m = (m[0] + dx + (-b[0] * .3 if corre else 0), m[1] + dy)
    ang = mistura(atq, 150, 200, 262)
    alto = anda(m, ang, 15)
    dobra(t, ombro_f, m, (12, 12), (2.2, 1.8, 1.4), OSSO, 1)
    t.membro(anda(m, ang + 180, 8), alto, 1.6, 2.4, MADEIRA)
    t.membro(anda(alto, ang + 90, 4), anda(alto, ang - 90, 4), 1.6, 1.6, FERRUGEM)
    fogo = anda(alto, ang, 4)
    chama(t, fogo, 6.4 + 2 * max(0, atq), 17 + 5 * max(0, atq), BRASA, s * 1.6 + (passo or 0))
    if corre or atq > 0:  # as fagulhas ficam para trás
        for i in range(5):
            t.ponto(fogo[0] + 7 + i * 4, fogo[1] - 6 + 4 * math.sin(i * 2 + (passo or 0)), BRASA[1 + i % 2])
    t.elipse(ombro_f, 4.6, 4, OURO)
    for i in range(3):
        t.membro((m[0] + 1, m[1] - 2 + i * 2), (m[0] - 3, m[1] - 2 + i * 2), 1, .8, OSSO)
    return t.fecha()


# ------------------------------------------------------------- esporte: Cavaleiro Negro
# Ainda disputa a justa: a lança listrada, a prenda no braço e as vitórias riscadas no escudo.
NEGRO = r4("12121e", "272a3e", "474d68", "8a94b4")
NEGRO_T = r4("0d0d16", "1c1e2e", "33374c", "5c6480")


def cavaleiro(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    a, b = andar(passo)
    v = s + (3 * math.sin(passo) if passo is not None else 0) + mistura(atq, -4, 0, 9)
    dx = mistura(atq, 7, 0, -12) + 5 * dor
    dy = .6 * s + (0 if passo is None else abs(math.cos(passo)) - 1)
    lean = mistura(atq, 8, 0, -16) + 12 * dor
    corpo = dict(dx=dx, dy=dy, ang=lean, eixo=(X + 3, 50))
    with t.junto(**corpo):
        t.poligono([(X + 2, 20), (X + 15, 23), (X + 24 + v * .5, 46), (X + 27 + v, 66), (X + 8, 64)], TRAPO, -.1)
        trapos(t, (X + 7, 62), (X + 28 + v, 65), 11, 5, TRAPO, .2, 3, v * .4)
        quadril, ombro_t = t.p((X + 3, 50)), t.p((X + 11, 28))

    def perna(o, pe, sobe, rampa):
        p = (pe, Y - 3 - sobe)
        j = dobra(t, o, p, (13.5, 13.5), (6, 5, 4), rampa, 1)
        t.membro((p[0] + 2, p[1] + 1), (p[0] - 5, p[1] + 1.4), 3.2, 2.2, rampa)
        t.membro((p[0] - 5, p[1] + 1.4), (p[0] - 10, p[1] + 2.6), 2, .5, rampa)
        t.elipse(j, 4.6, 4.6, rampa)
        t.membro((j[0] - 3, j[1]), (j[0] - 8, j[1] - 3), 1.6, .4, rampa)

    perna((quadril[0] + 5, quadril[1]), X + 17 - b[0], b[1], NEGRO_T)
    perna((quadril[0] - 4, quadril[1]), X - 9 - a[0] - 8 * max(0, atq), a[1], NEGRO)
    # A lança: passa por trás do corpo, sob o braço
    m = mistura(atq, (X + 6, 40), (X - 6, 41), (X - 15, 37))
    m = (m[0] + dx, m[1] + dy)
    ang = mistura(atq, 262, 208 + v * .5, 268)
    ponta = anda(m, ang, mistura(atq, 40, 46, 30))
    cabo = anda(m, ang + 180, mistura(atq, 26, 19, 26))

    def lanca():
        t.membro(cabo, m, 2, 2.4, MADEIRA)
        listras = 9
        for i in range(listras):
            p, q = (tuple(m[e] + (ponta[e] - m[e]) * (i + k) / listras for e in (0, 1)) for k in (0, 1))
            t.membro(p, q, 4.2 - i * .36, 4.2 - (i + 1) * .36, CERA if i % 2 else PERGAMINHO)
        t.membro(ponta, anda(ponta, ang, 6), 1.8, .4, LAMINA)
        g = anda(m, ang, 3)
        t.poligono([anda(g, ang + 100, 8), anda(g, ang - 100, 8), anda(m, ang + 170, 7), anda(m, ang - 170, 7)], NEGRO, .5)

    with t.junto(**corpo):
        t.membro((X + 3, 51), (X + 1, 31), 9, 12, NEGRO)
        t.elipse((X, 30), 13, 10.6, NEGRO)
        t.poligono([(X - 10, 47), (X + 13, 46), (X + 16, 60), (X + 4, 57), (X - 11, 61)], NEGRO, .1)
        for x in (X - 4, X + 3, X + 9):
            t.membro((x, 48), (x - .6, 58), .5, .5, [NEGRO[0]] * 4)
        t.membro((X - 9, 46), (X + 13, 45), 1.7, 1.7, COURO)
        t.elipse((X, 46), 2.6, 2.4, OURO)
        for y in (30, 35, 40):
            t.membro((X - 9, y + 1), (X + 8, y), .5, .5, [NEGRO[0]] * 4)
        t.membro((X - 1, 24), (X - 1, 44), .6, .6, OURO)
    # Braço de trás, com o escudo
    e = (ombro_t[0] + 12 + mistura(atq, -3, 0, 5), ombro_t[1] + 14 + s)
    dobra(t, ombro_t, e, (10, 10), (5, 4.4, 3.4), NEGRO_T, 1)
    with t.junto(e[0], e[1], 8 + 2 * s):
        t.poligono([(-10, -15), (0, -18), (10, -15), (10, 2), (0, 17), (-10, 2)], FERRUGEM, .1)
        t.poligono([(-8, -13), (0, -16), (0, -1), (-8, -1)], CERA, .4)
        t.poligono([(0, -16), (8, -13), (8, -1), (0, -1)], PERGAMINHO, .1)
        t.poligono([(-8, -1), (0, -1), (0, 14), (-8, 2)], PERGAMINHO, .4)
        t.poligono([(0, -1), (8, -1), (8, 2), (0, 14)], CERA, .1)
        for i in range(3):  # as vitórias
            t.pontos([(-6 + i * 2, k) for k in (1, 2, 3, 4)], COURO[0])
    lanca()
    with t.junto(**corpo):
        # Elmo fechado, com chifres e penacho
        t.membro((X - 1, 24), (X - 3, 19), 6, 6, NEGRO_T)
        c = (X - 4, 13)
        for i in range(7):
            f = i / 6
            t.membro((c[0] + 2 + f * 5, c[1] - 8 + f * 3), (c[0] + 12 + f * 9 + v * .5, c[1] - 14 + f * 17), 2.6, .7, CERA if i % 2 else TRAPO)
        t.elipse(c, 8.4, 9, NEGRO)
        t.poligono([(c[0] - 9, c[1] - 2), (c[0] - 1, c[1] - 3), (c[0] + 1, c[1] + 8), (c[0] - 6, c[1] + 10), (c[0] - 11, c[1] + 4)], NEGRO, .6)
        t.membro((c[0] - 10, c[1]), (c[0], c[1] - 1), 1, 1, FUNDO)
        if dor < 1:
            t.pontos(((c[0] - 8, c[1]), (c[0] - 7, c[1]), (c[0] - 3, c[1] - 1), (c[0] - 2, c[1] - 1)), cor("ff4a34"))
        for i in range(3):
            t.pontos(((c[0] - 7 + i * 2.4, c[1] + 4), (c[0] - 7 + i * 2.4, c[1] + 6)), CONTORNO)
        t.membro((c[0] - 5, c[1] - 8), (c[0] - 4, c[1] - 1), .7, .7, OURO)
        for x, h in ((-6, -1), (6, 1)):
            o = (c[0] + x, c[1] - 5)
            t.tubo(bez(o, (o[0] + 6 * h, o[1] - 1), (o[0] + 8 * h, o[1] - 6), (o[0] + 5 * h, o[1] - 13), 8), 2.4, .5, OSSO)
        ombro = t.p((X - 10, 28))
    dobra(t, ombro, m, (11, 11), (5.6, 4.8, 3.8), NEGRO, 1)
    t.elipse(ombro, 7.6, 6.6, NEGRO)
    t.membro((ombro[0] - 3, ombro[1] - 5), (ombro[0] - 7, ombro[1] - 12), 2.2, .4, NEGRO)
    t.membro((ombro[0] + 3, ombro[1] - 6), (ombro[0] + 1, ombro[1] - 13), 2, .4, NEGRO)
    # A prenda de alguém, amarrada no braço
    t.membro((ombro[0] - 6, ombro[1] + 6), (ombro[0] + 5, ombro[1] + 7), 1.4, 1.4, AZUL_T)
    for i in (0, 1):
        t.membro((ombro[0] + 5, ombro[1] + 7), (ombro[0] + 11 + v * .4, ombro[1] + 11 + i * 4), 1.3, .7, AZUL_T)
    t.elipse(m, 4, 3.6, NEGRO)
    return t.fecha()


# ------------------------------------------------------ trabalho braçal: Ferreiro Maldito
# Nunca larga o serviço: a bigorna vai nas costas, e o ferro, em brasa na tenaz.
CINZA = r4("231a22", "443640", "6e5a60", "a08c88")
CINZA_T = r4("19131a", "32282f", "524349", "746469")


def ferreiro(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    a, b = andar(passo, 6, 3)
    balanca = 0 if passo is None else math.sin(passo)
    dx = mistura(atq, 4, 0, -8) + 6 * dor
    dy = .7 * s + (0 if passo is None else abs(math.cos(passo)) - 1) + 2 * max(0, atq)
    lean = mistura(atq, 10, 0, -20) + 12 * dor + 2 * balanca
    corpo = dict(dx=dx, dy=dy, ang=lean, eixo=(X + 4, 54))
    with t.junto(**corpo):
        quadril, ombro_t = t.p((X + 5, 54)), t.p((X + 12, 32))
        # A bigorna, amarrada nas costas
        with t.junto(X + 24, 26, 14):
            t.poligono([(-12, -9), (13, -9), (17, -6), (8, -2), (5, 3), (9, 9), (-9, 9), (-5, 3), (-8, -2)], FERRUGEM, .4)
            t.poligono([(-12, -9), (13, -9), (12, -6), (-11, -6)], FERRUGEM, .9)
            t.elipse((1, -11), 3.4, 1.6, BRASA)

    def perna(o, pe, sobe, rampa):
        p = (pe, Y - 3 - sobe)
        dobra(t, o, p, (12, 12), (7, 6, 4.6), rampa, 1)
        t.membro((p[0], p[1] - 6), (p[0], p[1]), 4.6, 4.8, COURO)
        t.membro((p[0] + 2, p[1] + 1), (p[0] - 7, p[1] + 1.4), 3.6, 2.8, COURO)
        t.membro((p[0] - 4, p[1] - 6), (p[0] + 4, p[1] - 6), 1, 1, FERRUGEM)

    perna((quadril[0] + 6, quadril[1]), X + 17 - b[0], b[1], CINZA_T)
    perna((quadril[0] - 5, quadril[1]), X - 9 - a[0] - 5 * max(0, atq), a[1], CINZA)
    # Braço de trás, com a tenaz e uma lâmina que ainda brilha
    m2 = (ombro_t[0] + 13 + balanca, ombro_t[1] + 19 + s)
    dobra(t, ombro_t, m2, (12, 12), (6, 5.4, 4), CINZA_T, 1)
    f = (m2[0] + 2, m2[1] + 15)
    for u in (-2, 2):
        t.membro((m2[0] + u, m2[1] - 4), (m2[0] - u * .6, m2[1] + 7), .9, .9, FERRUGEM)
        t.membro((m2[0] - u * .6, m2[1] + 7), (f[0] + u * .6, f[1]), .9, .8, FERRUGEM)
    t.membro((f[0], f[1] - 2), (f[0] + 1, min(Y - 1, f[1] + 11)), 2.6, 1, BRASA)
    t.elipse(m2, 4, 3.6, COURO)
    with t.junto(**corpo):
        t.elipse((X + 4, 46), 15, 14, CINZA)
        t.elipse((X + 2, 34), 18, 13, CINZA)
        # Rachaduras de brasa no peito
        for pts in (((X + 9, 27), (X + 12, 32), (X + 10, 36), (X + 14, 41)), ((X + 13, 31), (X + 17, 33))):
            for p, q in zip(pts, pts[1:]):
                t.membro(p, q, .7, .7, [BRASA[1]] * 4)
        # Avental de couro, queimado
        t.poligono([(X - 11, 32), (X + 5, 31), (X + 10, 48), (X + 9, 70), (X + 2, 67), (X - 5, 71), (X - 14, 68), (X - 14, 47)], COURO, .4)
        t.poligono([(X + 5, 31), (X + 10, 48), (X + 9, 70), (X + 5, 68)], COURO, -.6)
        for x, y, r in ((X - 6, 60, 1.6), (X + 1, 55, 1.2), (X - 10, 53, 1)):
            t.elipse((x, y), r, r, FUNDO)
        t.membro((X - 11, 32), (X + 8, 20), 1.4, 1.4, COURO)
        t.membro((X - 14, 49), (X + 18, 47), 1.8, 1.8, FERRUGEM)
        for x, h in ((X - 9, 8), (X - 4, 10), (X + 2, 7)):  # as ferramentas do bolso
            t.membro((x, 50), (x + .6, 50 - h), 1, 1, MADEIRA)
            t.membro((x - 1.6, 50 - h), (x + 2.4, 50 - h), 1.2, 1.2, LAMINA)
        t.poligono([(X - 12, 49), (X + 5, 48), (X + 5, 56), (X - 12, 57)], COURO, .1)
        # Cabeça: máscara de ferro e a barba em chamas
        t.membro((X - 1, 26), (X - 4, 20), 8, 7.6, CINZA)
        c = (X - 7, 15)
        abre = 2 * max(abs(atq), dor)
        chama(t, (c[0] - 1, c[1] + 20), 8, 12, BRASA, s * 1.4 + balanca)
        for i, (u, h) in enumerate(((-7, 12), (-3, 17 + abre), (2, 15), (6, 10))):
            t.poligono([(c[0] + u - 3, c[1] + 5), (c[0] + u + 3, c[1] + 5), (c[0] + u + math.sin(i + s * 2), c[1] + 6 + h)], [BRASA[k] for k in (0, 0, 1, 2)], .4 if i % 2 else .9)
        t.elipse(c, 9, 9.4, CINZA)
        t.poligono([(c[0] + 4, c[1] - 3), (c[0] + 15, c[1] - 8), (c[0] + 7, c[1] + 4)], CINZA_T, .4)
        t.poligono([(c[0] - 10, c[1] - 5), (c[0] + 5, c[1] - 6), (c[0] + 6, c[1] + 3), (c[0] + 1, c[1] + 7), (c[0] - 9, c[1] + 6)], FERRUGEM, .5)
        for u, w in ((-8, -3), (3, -4), (4, 2), (-8, 4)):
            t.ponto(c[0] + u, c[1] + w, FERRUGEM[0])
        t.membro((c[0] - 8, c[1]), (c[0] - 5, c[1]), 1.3, 1.3, FUNDO)
        t.membro((c[0] - 1, c[1] - .6), (c[0] + 2, c[1] - .6), 1.3, 1.3, FUNDO)
        if dor < 1:
            t.pontos(((c[0] - 7, c[1]), (c[0] - 6, c[1]), (c[0], c[1] - 1), (c[0] + 1, c[1] - 1)), BRASA[2 if atq <= 0 else 3])
        for x, h in ((c[0] - 6, -1), (c[0] + 5, 1)):
            t.tubo(bez((x, c[1] - 6), (x + 3 * h, c[1] - 11), (x + 7 * h, c[1] - 10), (x + 8 * h, c[1] - 16), 8), 2.8, .6, OSSO)
        ombro = t.p((X - 12, 32))
    # O martelo
    m = mistura(atq, (X + 2, 17), (X - 26, 51), (X - 25, 52))
    m = (m[0] + dx, m[1] + dy + balanca)
    ang = mistura(atq, 128, -12 + 4 * balanca, -72)
    cab = anda(m, ang, mistura(atq, 21, 18, 16))
    t.membro(anda(m, ang + 180, 11), cab, 1.8, 1.8, MADEIRA)
    eixo = ang + 90
    p, q = anda(cab, eixo, 9), anda(cab, eixo + 180, 9)
    t.membro(p, q, 5.6, 5.6, FERRUGEM)
    face = p if p[0] < q[0] else q
    t.elipse(face, 5, 5, BRASA)
    t.elipse(cab, 3, 3, FERRUGEM)
    if atq > .5:
        for i in range(8):
            f = anda((face[0], min(face[1], Y - 5)), 110 + i * 20, 9 + i % 3 * 4)
            t.membro(f, anda(f, 110 + i * 20, 2), .7, .4, BRASA)
    dobra(t, ombro, m, (14, 14), (8, 6.6, 5), CINZA, 1)
    t.elipse(ombro, 8.4, 7.6, CINZA)
    t.membro((m[0] - 3.6, m[1] - 3), (m[0] + 4, m[1] + 3), 3.8, 3.8, COURO)
    return t.fecha()


# ---------------------------------------------------- trabalho em pé: Barqueiro dos Mortos
# Passa o dia de pé, levando gente de um lado para o outro. As moedas são a passagem.
CHARCO = r4("121a1e", "23343a", "3c5558", "6e8c86")
CHARCO_T = r4("0d1316", "19262a", "2b3e41", "4c6462")
PALHA = r4("4a3018", "84602c", "bc9648", "e8cc7c")


def barqueiro(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    onda = s if passo is None else math.sin(passo)
    v = 1.4 * onda + mistura(atq, -4, 0, 8)
    dx = mistura(atq, 5, 0, -9) + 5 * dor
    corpo = dict(dx=dx, dy=.8 * onda, ang=mistura(atq, 8, 0, -13) + 11 * dor + 1.5 * onda, eixo=(X + 4, 62))
    with t.junto(**corpo):
        # Manto encharcado, que pinga
        t.poligono([(X - 7, 28), (X + 12, 26), (X + 20, 46), (X + 25 + v * .4, 68), (X - 14 + v * .4, 68), (X - 11, 44)], CHARCO, .1)
        trapos(t, (X - 15 + v * .4, 66), (X + 26 + v * .4, 66), 12, 9, CHARCO, .4, 6, v * .4)
        t.poligono([(X + 7, 28), (X + 13, 27), (X + 24 + v * .4, 68), (X + 13, 72), (X + 9, 48)], CHARCO, -.6)
        for x, k in ((X - 6, X - 10), (X + 1, X)):
            t.membro((x, 47), (k + v * .4, 70), .7, .7, [CHARCO[0]] * 4)
        for x, y in ((X - 8, 66), (X + 3, 70), (X + 14, 67), (X + 20, 63)):
            t.elipse((x + v * .4, y), 3, 1.4, MUSGO)
            t.membro((x + v * .4, y), (x + v * .5, y + 6), .8, .5, MUSGO)
        ombro_t = t.p((X + 11, 33))
    # O lampião, numa vara curta às costas
    m2 = (ombro_t[0] + 13, ombro_t[1] + 9 + onda)
    dobra(t, ombro_t, m2, (9, 9), (4.6, 4, 2.6), CHARCO_T, 1)
    t.membro((m2[0] - 2, m2[1] + 9), (m2[0] + 6, m2[1] - 22), 1.2, 1, MADEIRA)
    t.membro((m2[0] + 6, m2[1] - 22), (m2[0] + 13, m2[1] - 23), 1, 1, MADEIRA)
    l = (m2[0] + 13 + onda, m2[1] - 11)
    t.membro((m2[0] + 13, m2[1] - 23), (l[0], l[1] - 7), .5, .5, FERRUGEM)
    t.poligono([(l[0] - 5, l[1] - 5), (l[0] + 5, l[1] - 5), (l[0] + 4, l[1] + 7), (l[0] - 4, l[1] + 7)], FUNDO)
    chama(t, (l[0], l[1] + 4), 3.4, 9, r4("2468b0", "50b0f0", "b0ecff", "ffffff"), onda)
    for u in (-5, 5):
        t.membro((l[0] + u, l[1] - 5), (l[0] + u * .8, l[1] + 7), .8, .8, FERRUGEM)
    t.membro((l[0] - 5, l[1] - 6), (l[0] + 5, l[1] - 6), 1.3, 1.3, FERRUGEM)
    t.membro((l[0] - 5, l[1] + 8), (l[0] + 5, l[1] + 8), 1.3, 1.3, FERRUGEM)
    t.elipse(m2, 2.6, 2.6, OSSO)
    with t.junto(**corpo):
        # Bolsa das passagens
        t.membro((X - 11, 49), (X + 18, 47), 1.6, 1.6, MADEIRA)
        t.elipse((X + 10, 54), 5, 5.6, COURO)
        t.membro((X + 7, 49), (X + 13, 49), 1, 1, OURO)
        for p in ((X + 8, 50), (X + 12, 51), (X + 10, 48.6)):
            t.elipse(p, 1.7, 1.7, OURO)
        # Ombros curvos e a barba de limo
        t.elipse((X + 4, 31), 14, 9, CHARCO)
        t.poligono([(X - 11, 30), (X + 16, 26), (X + 20, 40), (X + 2, 45), (X - 13, 40)], CHARCO, .4)
        trapos(t, (X - 13, 39), (X + 19, 39), 8, 6, CHARCO, .4, 11, v * .3)
        c = (X - 6, 21)
        t.elipse((c[0] + 3, c[1]), 10, 10, CHARCO_T)
        t.elipse((c[0] - 1, c[1] + 1), 7.6, 8, FUNDO)
        fala = 1.6 * max(abs(atq), dor)
        t.elipse((c[0] - 2, c[1]), 5.4, 6, PALIDO)
        for ex in (-4, 1):
            t.elipse((c[0] + ex, c[1] + 1), 1.9, 2, FUNDO)
            if dor < 1:
                t.ponto(c[0] + ex, c[1] + 1, cor("b0ecff"))
        for i, (u, h) in enumerate(((-6, 11), (-3, 17), (0, 20), (3, 14))):
            t.membro((c[0] + u, c[1] + 6 + fala), (c[0] + u - 1 + math.sin(i + onda), c[1] + 6 + h + fala), 2.2, .6, MUSGO if i % 2 else PALIDO)
        # Chapéu de palha, largo como um telhado
        t.poligono([(c[0] - 18, c[1] - 1), (c[0] - 8, c[1] - 8), (c[0] + 1, c[1] - 17), (c[0] + 11, c[1] - 9), (c[0] + 21, c[1] - 3), (c[0] + 2, c[1] - 2)], PALHA, .4)
        t.poligono([(c[0] + 1, c[1] - 17), (c[0] + 11, c[1] - 9), (c[0] + 21, c[1] - 3), (c[0] + 7, c[1] - 3)], PALHA, -.6)
        for u in (-13, -8, -3):
            t.membro((c[0] + u, c[1] - 3), (c[0] + u * .3, c[1] - 13), .4, .4, [PALHA[1]] * 4)
        ombro = t.p((X - 9, 33))
    # O remo: em pé, como cajado, e de lado, como machado
    m = mistura(atq, (X + 3, 27), (X - 23, 42), (X - 21, 42))
    m = (m[0] + dx, m[1] + .8 * onda)
    ang = mistura(atq, 138, 180 + 2 * onda, 276)
    alto = anda(m, ang, mistura(atq, 20, 22, 11))
    baixo = anda(m, ang + 180, mistura(atq, 27, 35, 30))
    t.membro((baixo[0], min(baixo[1], Y - 1)), alto, 1.5, 1.5, MADEIRA)
    pa = [anda(anda(alto, ang, d), ang + 90 * lado, larg) for lado, pts in ((1, ((0, 2), (5, 5), (17, 5.4), (20, 3))), (-1, ((20, 3), (17, 5.4), (5, 5), (0, 2)))) for d, larg in pts]
    t.poligono(pa, MADEIRA, .6)
    t.membro(alto, anda(alto, ang, 16), .6, .6, [MADEIRA[0]] * 4)
    t.elipse(anda(alto, ang, 18), 2.4, 1.6, MUSGO)
    t.poligono([(ombro[0] - 1, ombro[1] - 4), (ombro[0] + 8, ombro[1] + 6), (m[0] + 8, m[1] + 6), (m[0], m[1] + 5), (m[0], m[1] - 4)], CHARCO, .4)
    trapos(t, (m[0], m[1] + 4), (m[0] + 12, m[1] + 3), 11, 3, CHARCO, .4, 9, v * .4)
    t.elipse(m, 2.6, 2.6, OSSO)
    for i in range(3):
        t.membro((m[0] + 1, m[1] - 2 + i * 2), (m[0] - 3, m[1] - 2 + i * 2), .9, .7, OSSO)
    return t.fecha()


# --------------------------------------------------------- trabalho mental: Olho Vigilante
# Não pisca há séculos. Cada tentáculo cuida de uma tarefa: pena, carta, carimbo e vela.
POLVO = r4("2a1830", "4e2c50", "804c74", "c088a0")
POLVO_T = r4("1c1022", "361e3a", "583452", "80567a")
BRANCO = r4("8a7078", "c4a8a4", "ecdccc", "fffaf0")
IRIS = r4("5a3206", "b06a10", "f0b030", "fff0a0")


def olho(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    onda = s if passo is None else math.sin(passo)
    dx = mistura(atq, 7, 0, -13) + 7 * dor
    dy = 2.4 * onda + mistura(atq, -4, 0, 3)
    c = (X + 4 + dx, 34 + dy)
    lean = mistura(atq, 8, 0, -10) + 16 * dor

    def tentaculo(de, meio, ate, r, rampa):
        pts = bez(de, (de[0] + (meio[0] - de[0]) * .5, meio[1]), meio, ate, 12)
        t.tubo(pts, r, 1.2, rampa)
        for q in pts[3:-1:2]:
            t.ponto(q[0] - 1, q[1] + 1, rampa[3])
        return ate

    def pena(p, ang):
        t.membro(p, anda(p, ang + 180, 17), 1, .7, BRANCO)
        for i in range(6):
            o = anda(p, ang + 180, 5 + i * 2.2)
            for lado in (-1, 1):
                t.membro(o, anda(o, ang + 180 + 34 * lado, 5 - abs(i - 2.5) * .7), 1.2, .5, BRANCO)
        t.membro(p, anda(p, ang, 5), 1.2, .3, AZUL_T)

    b = 3 * math.sin(onda * 1.5 + 1)
    # Os de trás
    v = tentaculo((c[0] + 12, c[1] + 12), (c[0] + 34, c[1] + 24), (c[0] + 33, c[1] + 6 + b), 5, POLVO_T)
    t.membro((v[0], v[1] + 1), (v[0], v[1] - 6), 2.2, 2, PERGAMINHO)
    chama(t, (v[0], v[1] - 8), 2.6, 8, BRASA, s * 1.5)
    u = tentaculo((c[0] + 8, c[1] + 16), (c[0] + 20, c[1] + 36), (c[0] + 28, c[1] + 34 - b), 5, POLVO_T)
    with t.junto(u[0] + 3, u[1] - 2, 12):
        t.poligono([(-6, -9), (6, -8), (6, 8), (-6, 9)], PERGAMINHO, .4)
        for y in range(-6, 6, 2):
            for x in range(-4, 4 - y % 3):
                t.ponto(x, y, PERGAMINHO[1])
    tentaculo((c[0] + 2, c[1] + 16), (c[0] + 12, c[1] + 40), (c[0] + 4 + b, min(Y - 2, c[1] + 43)), 5, POLVO_T)
    # Hastes com olhinhos, no alto
    for i, (x, y) in enumerate(((-13, -29), (0, -33), (13, -30), (23, -21))):
        k = (c[0] + x + math.sin(onda + i) * 1.5, max(1, c[1] + y + math.cos(onda * 2 + i)))
        t.tubo(bez((c[0] + x * .5, c[1] - 14), (c[0] + x * .5, c[1] - 22), (k[0] + 2, k[1] + 8), k, 7), 2.6, 1.6, POLVO)
        t.elipse(k, 4, 3.8, POLVO)
        t.elipse((k[0] - 1, k[1]), 2.8, 2.6, BRANCO)
        if dor < 1:
            t.elipse((k[0] - 2, k[1]), 1.2, 1.4, FUNDO)
        else:
            t.membro((k[0] - 3, k[1]), (k[0] + 1, k[1]), .6, .6, FUNDO)
    with t.junto(ang=lean, eixo=c):
        t.elipse(c, 23, 21, POLVO)
        for x, y, r in ((15, -8, 2.4), (18, 2, 1.8), (13, 10, 2.2), (8, -15, 1.8), (18, -2, 1)):
            t.elipse((c[0] + x, c[1] + y), r, r * .8, POLVO)
        # O olho, vermelho de cansaço
        e = (round(c[0]) - 7, round(c[1]) - 1)
        t.elipse(e, 15.6, 14.6, POLVO_T)
        t.elipse(e, 14, 13, BRANCO)
        for g, comp in ((20, 7), (60, 8), (100, 6), (140, 8), (170, 6), (215, 7), (330, 7), (355, 6)):
            p = (e[0] + math.sin(math.radians(g)) * 13, e[1] + math.cos(math.radians(g)) * 12)
            q = (p[0] + (e[0] - p[0]) * comp / 14, p[1] + (e[1] - p[1]) * comp / 14 + 1)
            r = ((p[0] + q[0]) / 2 + 1, (p[1] + q[1]) / 2 - 1)
            for a1, a2 in ((p, r), (r, q)):
                for f in range(5):
                    t.ponto(a1[0] + (a2[0] - a1[0]) * f / 4, a1[1] + (a2[1] - a1[1]) * f / 4, CARNE[2])
        i = (e[0] - 4, e[1] + 1)
        abre = mistura(atq, .7, 1, 1.35)
        t.elipse(i, 7.4, 7.8, IRIS)
        for g in range(0, 360, 30):
            t.ponto(i[0] + math.sin(math.radians(g)) * 5.6, i[1] + math.cos(math.radians(g)) * 6, IRIS[1])
        t.elipse(i, 2.2 * abre, 5 * abre ** .5, FUNDO)
        t.pontos(((i[0] - 3, i[1] - 4), (i[0] - 2, i[1] - 4), (i[0] - 3, i[1] - 3)), cor("ffffff"))
        # Pálpebras pesadas
        fecha = mistura(atq, 4, 0, -4) + 9 * dor + (1.2 if s < -.5 else 0)
        for y in range(-15, 16):
            larg = 15.6 * math.sqrt(max(0, 1 - (y / 14.8) ** 2))
            for x in range(-int(larg), int(larg) + 1):
                arco = 2.4 * (x / 15) ** 2
                # Dois pontos de largura, para a rotação não deixar buracos
                if y < -7.5 + fecha + arco:
                    for u in (0, .5):
                        t.ponto(e[0] + x + u, e[1] + y, POLVO[2 if y < -11 + fecha + arco else 1])
                elif y > 10 - fecha * .4 - arco:
                    t.ponto(e[0] + x, e[1] + y, POLVO[1])
        for x in range(-13, 14):
            t.ponto(e[0] + x, e[1] - 7 + fecha + 2.4 * (x / 15) ** 2, CONTORNO)
        for x in range(-9, 10, 3):  # olheira
            t.ponto(e[0] + x, e[1] + 14.6 - abs(x) * .16, POLVO[0])
    # Os da frente: a pena, que fura, e o carimbo
    p = mistura(atq, (c[0] - 20, c[1] - 14), (c[0] - 30, c[1] + 19 + b), (c[0] - 33, c[1] + 15))
    p = (max(X - 46, p[0]), p[1])
    k = tentaculo((c[0] - 10, c[1] + 16), mistura(atq, (c[0] - 34, c[1] + 26), (c[0] - 14, c[1] + 36), (c[0] - 18, c[1] + 26)), p, 5.4, POLVO)
    pena(k, mistura(atq, -40, -12, -78))
    q = tentaculo((c[0] - 2, c[1] + 18), (c[0] - 4, c[1] + 40), (c[0] - 15 - b, min(Y - 9, c[1] + 34)), 5.4, POLVO)
    t.membro((q[0], q[1] - 4), (q[0] - 1, q[1] + 3), 1.6, 1.6, MADEIRA)
    t.poligono([(q[0] - 5, q[1] + 3), (q[0] + 3, q[1] + 3), (q[0] + 4, q[1] + 7), (q[0] - 6, q[1] + 7)], CERA, .4)
    return t.fecha()


MONSTROS = {
    "minotauro": minotauro,
    "arauto": arauto,
    "cavaleiro": cavaleiro,
    "ferreiro": ferreiro,
    "barqueiro": barqueiro,
    "olho": olho,
}


def gerar():
    for nome, desenho in MONSTROS.items():
        folha(quadros(desenho), f"{nome}.png")
