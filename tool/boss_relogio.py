"""O Ceifador: a morte, que tem todo o tempo do mundo.

A ampulheta fica no lugar do coração, a auréola lembra um mostrador, e a foice
gira como um ponteiro. Um pêndulo balança na outra mão.
"""
import math

from boss_base import bez, esmaga, some
from gerar_arte import CONTORNO, COURO, OSSO, OURO, anda
from monstro_base import AZUL, BRASA, FERRUGEM, FUNDO, LAMINA, MADEIRA, PALIDO, QUADRO, Boneco, dobra, r4, trapos

MANTO = r4("12121f", "25263a", "414460", "6a7092")
MANTO_T = r4("0c0c17", "1a1a2a", "2d2e45", "474a66")
AREIA = r4("a8641c", "e8a030", "ffd868", "fff6c0")
LATAO = r4("3c2618", "6e4a22", "a87c34", "dcb45c")


def foice(t, m, ang, tras, frente):
    """Presa em `m`. A lâmina fica na ponta e corta para a frente dele."""
    fim, alto = anda(m, ang + 180, tras), anda(m, ang, frente)
    dx, dy = math.sin(math.radians(ang)), math.cos(math.radians(ang))

    def p(u, v):
        return alto[0] + dx * u + dy * v, alto[1] + dy * u - dx * v

    fora = bez(p(8, -8), p(20, 22), p(12, 58), p(-22, 80), 12)
    dentro = bez(p(-22, 80), p(0, 52), p(0, 22), p(-8, 0), 12)
    t.poligono(fora + dentro, LAMINA, .1)
    fio = bez(p(-22, 80), p(5, 54), p(5, 24), p(-3, 0), 12)
    t.faceta(dentro + fio[::-1], LAMINA[3])
    for a, b in zip(fora[2:10], fora[3:11]):
        t.membro(a, b, .5, .5, [LAMINA[0]] * 4)
    t.membro(fim, alto, 2.4, 2.2, MADEIRA)
    for k in (.2, .24, .72, .76):
        q = (fim[0] + (alto[0] - fim[0]) * k, fim[1] + (alto[1] - fim[1]) * k)
        t.elipse(q, 2.8, 2.8, LATAO)
    # A ponta é a de um ponteiro: um anel e uma lança
    t.elipse(p(0, 0), 5.4, 5.4, OURO)
    t.elipse(p(0, 0), 2.6, 2.6, FUNDO)
    t.poligono([p(5, -3.4), p(18, 0), p(5, 3.4)], OURO, .6)
    t.poligono([p(4, -5), p(-4, -5), p(-2, -18)], LAMINA, .4)


def mao(t, m, ang):
    """Dedos de osso, fechados em volta do cabo."""
    t.elipse(m, 5, 5, OSSO)
    for i in range(4):
        q = anda(m, ang, 4.5 - i * 3)
        t.membro(anda(q, ang + 90, 5), anda(q, ang - 90, 4), 1.5, 1.2, OSSO)


def aureola(t, c, gira, brilho):
    for i in range(12):
        a = gira + i * 30
        r = 15 if i % 3 == 0 else 8
        p, q = anda(c, a, 30), anda(c, a, 34 + r)
        t.poligono([anda(p, a + 90, 3), q, anda(p, a - 90, 3)], OURO if i % 3 == 0 else LATAO, .5)
    n = 48
    for i in range(n):
        a = i * 360 / n
        t.membro(anda(c, a, 32), anda(c, a + 360 / n, 32), 2.4, 2.4, OURO if brilho > .9 else LATAO)
    for i in range(12):
        t.elipse(anda(c, gira + i * 30, 32), 1.6, 1.6, BRASA if brilho > .9 else OURO)


def ampulheta(t, c, areia, brilho):
    """`areia` é o que ainda não caiu, de 0 a 1."""
    x, y = c
    vidro = r4("1c2a3c", "2c4258", "46647c", "9cc4d4")
    t.poligono([(x - 9, y - 14), (x + 9, y - 14), (x + 1.4, y), (x + 9, y + 14), (x - 9, y + 14), (x - 1.4, y)], vidro, .1)
    h = 12 * areia
    if h > 1:
        l = 8 * h / 14
        t.poligono([(x - l, y - h), (x + l, y - h), (x + .8, y), (x - .8, y)], AREIA, .4 + .5 * brilho)
    h = 12 * (1 - areia)
    if h > 1:
        l = 7.6
        t.poligono([(x - l, y + 13), (x + l, y + 13), (x + l * .4, y + 13 - h), (x - l * .4, y + 13 - h)], AREIA, .4 + .5 * brilho)
    if 0 < areia < 1:
        for k in range(11):
            t.ponto(x, y + k, AREIA[2])
    t.pontos(((x - 6, y - 11), (x - 5, y - 10), (x - 6, y + 10)), vidro[3])
    for k in (-15, 15):
        t.membro((x - 10, y + k), (x + 10, y + k), 2, 2, OURO)
    for k in (-10.5, 10.5):
        t.membro((x + k, y - 14), (x + k, y + 14), 1, 1, OURO)


def ceifador(sobe=0, tronco=0, m=(-50, -92), ang=184, tras=86, frente=84, outra=(66, -84), pendulo=0, areia=.6,
             gira=0, brilho=0, vento=0, queixo=0, cab=(0, 0), olhos=True, solta=None):
    """`m` e `ang` são a mão da frente e a foice; `outra`, a mão do pêndulo.

    Ângulos como nos outros bosses: 0 = para baixo, negativo = para a frente.
    `solta` põe a foice caída em outro lugar: (mão, ângulo).
    """
    t = Boneco(*QUADRO)
    corpo = dict(dy=-sobe, ang=tronco, eixo=(8, -30))
    with t.junto(**corpo):
        ombro_f, ombro_t = t.p((-20, -124)), t.p((30, -124))
        aureola(t, (4 + cab[0] * .6, -156 + cab[1] * .6), gira, brilho)
        # Capa rasgada atrás
        t.poligono([(-22, -128), (34, -130), (56, -80), (66 + vento, -22), (-38 + vento, -20), (-34, -80)], MANTO_T, .1)
        trapos(t, (-40 + vento, -24), (70 + vento, -24), 25, 9, MANTO_T, .4, 3, vento)
    # Braço de trás, com o pêndulo na corrente
    o = (outra[0], outra[1] - sobe)
    meio = dobra(t, ombro_t, o, (32, 30), (9, 8, 3), MANTO_T, -1)
    t.poligono([(meio[0] - 6, meio[1] - 5), (o[0] - 2, o[1] - 5), (o[0] + 4, o[1] + 6), (meio[0] + 4, meio[1] + 9)], MANTO_T, .4)
    trapos(t, (meio[0] - 4, meio[1] + 5), (o[0] + 4, o[1] + 3), 20, 4, MANTO_T, .4, 5, vento * .6)
    for i in range(9):
        q = anda((o[0] + 3, o[1] + 2), pendulo, 4 + i * 4)
        t.elipse(q, 1.8 if i % 2 else 1.2, 1.2 if i % 2 else 1.8, FERRUGEM)
    k = anda((o[0] + 3, o[1] + 2), pendulo, 46)
    t.elipse(k, 9, 9, OURO)
    t.elipse((k[0] - .6, k[1] - .6), 5.4, 5.4, LATAO)
    t.elipse(k, 2, 2, OURO)
    for i in range(4):
        t.membro((o[0] + 1, o[1] - 3 + i * 2), (o[0] + 7, o[1] - 2 + i * 2), 1.6, 1.2, OSSO)
    with t.junto(**corpo):
        # Manto, aberto no peito
        t.poligono([(-26, -124), (32, -126), (42, -96), (46, -58), (54 + vento * .8, -16), (-32 + vento * .8, -16), (-28, -62),
                    (-32, -98)], MANTO, .1)
        t.poligono([(16, -122), (32, -126), (42, -96), (46, -58), (54 + vento * .8, -16), (28 + vento * .8, -14), (24, -70)], MANTO, -.6)
        trapos(t, (-35 + vento * .8, -18), (57 + vento * .8, -18), 19, 9, MANTO, .4, 8, vento)
        for x, b in ((-18, -24), (-4, -6), (10, 14)):
            t.membro((x, -60), (b + vento * .7, -10), 1, .8, [MANTO[0]] * 4)
        for x, b in ((-11, -15), (3, 4)):
            t.membro((x, -56), (b + vento * .7, -14), .8, .6, [MANTO[3]] * 4)
        # As costelas, com a ampulheta no lugar do coração
        t.poligono([(-21, -118), (12, -118), (15, -92), (6, -66), (-14, -66), (-23, -92)], FUNDO)
        t.membro((-4, -118), (-4, -66), 2, 2, PALIDO)
        if brilho:
            t.elipse((-4, -92), 14 + 2 * brilho, 19 + 2 * brilho, [r4("4a2410")[0]] * 4)
        ampulheta(t, (-4, -92), areia, brilho)
        for i, y in enumerate((-114, -104, -94, -84, -74)):
            l = (15, 17.4, 17.6, 15, 11)[i]
            for lado in (-1, 1):
                pts = bez((-4 + lado * 2, y - 2), (-4 + lado * l * .8, y - 5), (-4 + lado * (l + 3), y + 2),
                          (-4 + lado * (l - 4 if i < 4 else 5), y + 7), 7)
                t.tubo(pts if i in (0, 4) else pts[2:], 1.7, 1, OSSO)
        t.membro((-26, -62), (42, -64), 3, 3, COURO)
        for x in (-20, 14, 30):
            t.elipse((x, -61), 4, 4, OSSO)
            t.poligono([(x - 3, -59), (x + 3, -59), (x + 2, -55), (x - 2, -55)], OSSO, .4)
            t.pontos(((x - 2, -61), (x - 1, -61), (x + 1, -61), (x + 2, -61)), CONTORNO)
        # Ombreira e gola
        t.poligono([(-34, -118), (-26, -132), (0, -128), (32, -134), (42, -118), (30, -112), (-2, -119), (-26, -110)], MANTO, .9)
        trapos(t, (-32, -114), (-12, -117), 11, 3, MANTO, .4, 2, vento * .4)
        trapos(t, (14, -116), (40, -115), 13, 4, MANTO, .1, 6, vento * .4)
        t.membro((-24, -122), (26, -124), 1.6, 1.6, OURO)
        t.elipse((-3, -121), 4, 4, OURO)
        t.elipse((-3, -121), 1.8, 1.8, BRASA if brilho > .5 else AREIA)
        # Capuz
        with t.junto(cab[0], cab[1]):
            t.poligono([(-24, -128), (-29, -150), (-18, -172), (2, -182), (26, -176), (40, -160 + vento * .2), (26, -156), (26, -130),
                        (4, -122)], MANTO, .4)
            t.poligono([(6, -178), (26, -176), (40, -160 + vento * .2), (26, -156), (26, -130), (8, -124), (16, -150)], MANTO, -.6)
            t.elipse((-8, -148), 16.4, 20, FUNDO)
            # Caveira comprida, com brasa fria nos olhos
            c = (-10, -152)
            t.elipse(c, 12.4, 12, OSSO)
            t.poligono([(c[0] - 9, c[1] + 6), (c[0] + 7, c[1] + 6), (c[0] + 5, c[1] + 15), (c[0] - 7, c[1] + 15)], OSSO, .4)
            t.poligono([(c[0] - 7, c[1] + 16 + queixo), (c[0] + 5, c[1] + 16 + queixo), (c[0] + 2, c[1] + 23 + queixo),
                        (c[0] - 5, c[1] + 23 + queixo)], OSSO, .1)
            for i in range(-6, 6, 2):
                t.ponto(c[0] + i, c[1] + 14, CONTORNO)
                t.ponto(c[0] + i, c[1] + 13, CONTORNO)
                t.ponto(c[0] + i, c[1] + 17 + queixo, CONTORNO)
            t.poligono([(c[0] - 3, c[1] + 9), (c[0] - 1, c[1] + 4), (c[0] + 1, c[1] + 9)], FUNDO)
            for ex in (-6, 5):
                t.elipse((c[0] + ex, c[1] + 1), 4, 4.4, FUNDO)
                if olhos:
                    t.elipse((c[0] + ex - .6, c[1] + 1), 1.6 + brilho * .8, 1.6 + brilho * .8, AZUL if brilho < .9 else BRASA)
            t.tubo([(-22, -132), (-25, -150), (-16, -168), (2, -176)], 3.2, 3, MANTO)
            # Rachadura na testa
            t.pontos(((c[0] + 2, c[1] - 10), (c[0] + 1, c[1] - 9), (c[0] + 2, c[1] - 8), (c[0] + 3, c[1] - 7), (c[0] + 2, c[1] - 6)), CONTORNO)
    m = (m[0], m[1] - sobe)
    if solta:
        foice(t, *solta, tras, frente)
    else:
        foice(t, m, ang, tras, frente)
    # Braço da frente, com a manga larga
    meio = dobra(t, ombro_f, m, (30, 28), (10, 9, 4), MANTO, -1)
    t.poligono([(meio[0], meio[1] - 7), (m[0] + 5, m[1] - 6), (m[0] + 7, m[1] + 7), (meio[0] + 6, meio[1] + 10)], MANTO, .4)
    trapos(t, (meio[0] + 5, meio[1] + 7), (m[0] + 6, m[1] + 4), 22, 4, MANTO, .4, 4, vento * .6)
    t.elipse(ombro_f, 11, 9.4, MANTO)
    if solta:
        for g in (-50, -20, 10, 40):
            t.membro(m, anda(m, g, 10), 1.8, .8, OSSO)
    else:
        mao(t, m, ang)
    return t.fecha()


def quadros():
    q = []
    for i in range(6):  # 0-5 parado: o pêndulo vai e volta, a areia cai
        f = i / 6 * math.tau

        def s(d):
            return math.sin(f + d)

        q.append(ceifador(sobe=2 + 1.6 * s(0), tronco=.8 * s(1), m=(-50 + s(1), -92 + s(.6)), ang=184 + 1.5 * s(1), pendulo=8 + 22 * s(1.57),
                          areia=.62 - .02 * i, gira=i * 5, vento=4 * s(2), cab=(0, .8 * s(2))))
    # 6-11 foiçada: recolhe, corta para baixo e volta
    q.append(ceifador(sobe=3, tronco=5, m=(-22, -118), ang=158, tras=70, frente=66, pendulo=20, vento=-6, brilho=.4))
    q.append(ceifador(sobe=4, tronco=8, m=(-16, -116), ang=136, tras=70, frente=52, pendulo=28, vento=-9, brilho=.6, queixo=3))
    q.append(ceifador(sobe=1, tronco=-9, m=(-72, -86), ang=244, tras=74, frente=64, pendulo=-30, vento=14, brilho=.8, queixo=4))
    q.append(ceifador(sobe=0, tronco=-11, m=(-70, -72), ang=262, tras=74, frente=66, pendulo=-22, vento=12, brilho=.6, queixo=3))
    q.append(ceifador(sobe=1, tronco=-6, m=(-64, -82), ang=230, tras=80, frente=70, pendulo=6, vento=7, brilho=.2))
    q.append(ceifador(sobe=2, tronco=-2, m=(-54, -90), ang=198, pendulo=18, vento=2))
    # 12-13 leva golpe
    q.append(ceifador(sobe=4, tronco=10, m=(-40, -98), ang=172, pendulo=34, vento=-12, queixo=6, cab=(4, -1), olhos=False))
    q.append(ceifador(sobe=3, tronco=5, m=(-45, -95), ang=178, pendulo=-16, vento=-6, queixo=3, cab=(2, 0), olhos=False))
    # 14-25 Última Badalada: a foice dá a volta no mostrador, uma hora por sino, e desce de uma vez
    for i in range(6):
        l = 1 if i % 2 else -1
        q.append(ceifador(sobe=4 + 2 * (i % 2), tronco=1.5 * l, m=(-34, -104), ang=180 - 60 * i, tras=48, frente=60, pendulo=30 * l,
                          areia=.55 - .1 * i, gira=i * 30, brilho=.4 + .12 * i, vento=5 * l, queixo=i * .8, outra=(60, -90 - 3 * i)))
    fim = dict(areia=0, brilho=1.2)
    q.append(ceifador(sobe=6, tronco=10, m=(-12, -118), ang=132, tras=60, frente=48, pendulo=34, vento=-12, queixo=6, gira=180, outra=(64, -112), **fim))
    q.append(ceifador(sobe=0, tronco=-14, m=(-84, -74), ang=250, tras=84, frente=52, pendulo=-40, vento=20, queixo=7, gira=190, **fim))
    q.append(ceifador(sobe=-2, tronco=-17, m=(-86, -56), ang=264, tras=84, frente=54, pendulo=-34, vento=16, queixo=6, gira=190, **fim))
    q.append(ceifador(sobe=0, tronco=-10, m=(-74, -70), ang=240, tras=84, frente=64, pendulo=-10, vento=9, areia=.2, brilho=.7, queixo=2, gira=185))
    q.append(ceifador(sobe=1, tronco=-5, m=(-62, -82), ang=214, tras=86, frente=76, pendulo=14, vento=5, areia=.4, brilho=.3, gira=182))
    q.append(ceifador(sobe=2, tronco=-1, m=(-53, -90), ang=192, pendulo=24, vento=1, areia=.55, gira=180))
    # 26-31 a areia acaba, e o manto cai vazio
    fim = dict(areia=0, olhos=False)
    q.append(ceifador(sobe=4, tronco=13, m=(-36, -112), ang=166, tras=80, frente=70, pendulo=36, vento=-14, queixo=8, cab=(5, -2), **fim))
    caida = ((-60, -20), 262)
    q.append(ceifador(sobe=-6, tronco=-4, m=(-40, -70), solta=((-52, -60), 236), tras=70, frente=70, pendulo=-8, outra=(50, -64), queixo=6,
                      cab=(-2, 8), vento=4, **fim))
    q.append(esmaga(ceifador(sobe=-12, tronco=-8, m=(-38, -40), solta=caida, tras=70, frente=66, outra=(46, -52), queixo=5, cab=(-6, 16),
                             vento=8, **fim), .82))
    chao = esmaga(ceifador(sobe=-16, tronco=-12, m=(-40, -30), solta=((-60, -10), 266), tras=70, frente=66, outra=(48, -48), queixo=5,
                           cab=(-10, 26), vento=12, **fim), .56)
    q += [chao, some(chao, .4), some(chao, .8)]
    return q
