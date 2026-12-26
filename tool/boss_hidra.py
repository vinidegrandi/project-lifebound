"""A Hidra Negra: três cabeças do pântano que não dão sossego.

Cada uma tem uma gema vermelha acesa na testa e um sino na coleira, que toca a
cada movimento.
"""
import math

from boss_base import bez, esmaga, giro, normal, quadro, some, tubo
from gerar_arte import OSSO
from monstro_base import CARNE, FUNDO, MUSGO, r4

ESCAMA = r4("121a20", "24353a", "3f5a58", "7c9c88")
ESCAMA_T = r4("0d1319", "19262c", "2b4042", "4c6660")
VENTRE = r4("3c4030", "6c6e4c", "a09c6c", "d2cc98")
CHIFRE = r4("2a262c", "544a4a", "8a7c6c", "c8baa0")
LATAO = r4("3c2618", "6e4a22", "a87c34", "dcb45c")
GEMA = r4("6a0c18", "c01c28", "ff4438", "ffc4a0")
OLHO = r4("a86a18", "f0b030", "ffec80", "ffffff")


def sino(t, x, y, r=3.4, balanco=0):
    x += balanco
    t.poligono([(x - r * .5, y - r), (x + r * .5, y - r), (x + r, y + r * .7), (x - r, y + r * .7)], LATAO, .5)
    t.poligono([(x - r - 1, y + r * .7), (x + r + 1, y + r * .7), (x + r + 1, y + r + 1), (x - r - 1, y + r + 1)], LATAO, 1)
    t.ponto(x, y + r + 1.6, LATAO[0])


def cabeca(t, c, ang, abre, brilho, rampa, raiva=0):
    """Olha para a esquerda. `abre` é a boca, em graus, e `brilho`, o da gema."""
    E = 1.22
    g = giro(c[0], c[1], ang)

    def p(x, y):
        return g(x * E, y * E)

    g0 = giro(*p(3, 3), ang - abre)

    def q0(x, y):
        return g0(x * E, y * E)

    # Chifres para trás e espinhos na nuca
    for y, compr in ((-4, .8), (-8, 1)):
        pts = bez(p(4, y), p(14, y - 7), p(24 * compr, y - 6), p(33 * compr, y - 19 * compr), 9)
        tubo(t, pts, 4.4, .8, CHIFRE)
    for x, y, a, b in ((8, 0, 25, -1), (7, 4, 21, 9), (4, 7, 13, 16)):
        t.poligono([p(x, y - 4), p(a, b), p(x - 1, y + 4)], CHIFRE, .3)
    # Queixo e boca
    for x in (-6, -13, -20):
        t.poligono([q0(x - 2, 6), q0(x + 2, 6), q0(x + 3, 13)], CHIFRE, .5)
    t.membro(q0(1, 1), q0(-24, 4), 7, 3.4, rampa)
    if abre > 6:
        t.poligono([p(1, 0), p(-23, 4), q0(-22, 0), q0(-2, 1)], CARNE, -.1)
        t.membro(q0(-4, -2), q0(-19, -3.5), 2, 1, CARNE)
        for x, a in ((-22, 7), (-16, 4), (-10, 5)):
            t.poligono([q0(x - 1.6, .6), q0(x + 1.6, .6), q0(x - .6, -a)], OSSO, .7)
    # Focinho comprido e crânio
    t.membro(p(-4, -2), p(-27, 1), 10, 5.6, rampa)
    t.elipse(p(1, -4), 14, 11.6, rampa, math.radians(ang))
    t.elipse(p(-28, -1), 4.6, 4, rampa, math.radians(ang))
    for x, a in ((-27, 7), (-21, 4), (-15, 6), (-9, 4)):
        t.poligono([p(x - 1.6, 3), p(x + 1.8, 3), p(x - .4, 3 + a)], OSSO, .9)
    t.poligono([p(-31, -4), p(-27, -10), p(-23, -4)], CHIFRE, .4)
    t.ponto(*p(-30, -2), FUNDO[0])
    t.ponto(*p(-29, -2), FUNDO[0])
    # Olho sob a arcada
    o = p(-9, -4)
    t.elipse(o, 5.6, 3.6, FUNDO, math.radians(ang + 16))
    t.elipse(o, 3.8, 2.1, OLHO, math.radians(ang + 16))
    for k in (-1, 0, 1):
        t.ponto(o[0] - 1, o[1] + k, FUNDO[0])
    t.membro(p(-16, -6 + raiva), p(-3, -10), 2, 2.6, rampa)
    # A gema na testa, engastada em latão, que pulsa sem parar
    s = p(-1, -11)
    if brilho > 1:
        for k in range(8):
            a = math.radians(k * 45 + 20)
            for d in range(8, 8 + round(4 * brilho), 2):
                t.ponto(s[0] + math.cos(a) * d, s[1] + math.sin(a) * d, GEMA[2])
    t.elipse(s, 5.6, 5, LATAO, math.radians(ang + 16))
    t.elipse(s, 4, 3.6, GEMA)
    if brilho > .6:
        t.elipse(s, 2 * min(1.4, brilho), 1.8 * min(1.4, brilho), [GEMA[2], GEMA[2], GEMA[3], GEMA[3]])
    elif brilho <= 0:
        t.elipse(s, 4, 3.6, r4("1a0a12", "2e121a", "481c22", "6a3034"))


def pescoco(t, pts, r0, r1, rampa, lado=1, coleira=.62, balanco=0):
    # Crista de espinhos
    n = len(pts) - 1
    for i in range(2, n - 1, 2):
        nx, ny = normal(pts, i)
        r = r0 + (r1 - r0) * i / n
        x, y = pts[i]
        dx, dy = pts[i + 1][0] - x, pts[i + 1][1] - y
        t.poligono([(x + nx * r * .7 * lado - dx, y + ny * r * .7 * lado - dy),
                    (x + nx * (r + 9) * lado - dx * .8, y + ny * (r + 9) * lado - dy * .8),
                    (x + nx * r * .7 * lado + dx, y + ny * r * .7 * lado + dy)], CHIFRE, .4)
    tubo(t, pts, r0, r1, rampa)
    # Placas claras no ventre
    for i in range(1, n):
        nx, ny = normal(pts, i)
        r = r0 + (r1 - r0) * i / n
        a = (pts[i][0] - nx * r * .92 * lado, pts[i][1] - ny * r * .92 * lado)
        b = (pts[i][0] - nx * r * .3 * lado, pts[i][1] - ny * r * .3 * lado)
        t.membro(a, b, 2.1, 1.7, VENTRE)
    # Escamas
    for i in range(1, n, 2):
        nx, ny = normal(pts, i)
        r = r0 + (r1 - r0) * i / n
        for k in (.05, .5):
            x, y = pts[i][0] + nx * r * k * lado, pts[i][1] + ny * r * k * lado
            for d in (-1, 0, 1):
                t.ponto(x + d, y + abs(d), rampa[1 if rampa is ESCAMA else 0])
    # Coleira com sino
    i = int(n * coleira)
    nx, ny = normal(pts, i)
    r = r0 + (r1 - r0) * i / n + 1
    a = (pts[i][0] + nx * r, pts[i][1] + ny * r)
    b = (pts[i][0] - nx * r, pts[i][1] - ny * r)
    t.membro(a, b, 1.9, 1.9, LATAO)
    q = b if lado == 1 else a
    sino(t, q[0] - 1, q[1] + 5, 3.6, balanco)


def pata(t, x, y, rampa, frente):
    t.membro((x + 6, -30), (x + 2, -12 - y), 13, 8, rampa)
    t.membro((x + 2, -11 - y), (x - 4, -4 - y), 8, 6, rampa)
    for i in range(3):
        a = (x - 12 + i * 7, -3 - y)
        t.membro(a, (a[0] - 6, -.4 - y), 2.6, .8, OSSO)


def hidra(cabecas, sobe=0, tronco=0, gemas=(.5, .5, .5), rabo=0, patas=(0, 0), balanco=0):
    """`cabecas`: a de trás, a do meio e a da frente, cada uma (x, y, ângulo, boca, raiva)."""
    t = quadro()

    def p(x, y):
        return x + tronco, y - sobe

    # Rabo, com um ferrão de osso
    r = bez(p(44, -30), (92, -2), (128 + rabo * .4, -6), (116 + rabo, -44), 18)
    tubo(t, r, 17, 4, ESCAMA)
    for i in range(3, 17, 3):
        nx, ny = normal(r, i)
        t.poligono([(r[i][0] + nx * (13 - i * .7), r[i][1] + ny * (13 - i * .7)),
                    (r[i][0] + nx * (22 - i), r[i][1] + ny * (22 - i)),
                    (r[i + 1][0] + nx * (12 - i * .7), r[i + 1][1] + ny * (12 - i * .7))], CHIFRE, .4)
    x, y = r[-1]
    for a, c in ((-30, 14), (4, 22), (36, 13)):
        t.membro((x, y + 2), (x + math.sin(math.radians(a)) * c, y - math.cos(math.radians(a)) * c), 3, .5, CHIFRE)

    # Pescoço de trás
    (x, y, a, b, ra) = cabecas[0]
    pts = bez(p(20, -58), p(62, -98), (x + 44, y + 22), (x + 9, y + 3))
    pescoco(t, pts, 15, 8, ESCAMA_T, -1, balanco=balanco)
    cabeca(t, (x, y), a, b, gemas[0], ESCAMA_T, ra)
    # Patas de trás e corpo
    pata(t, 40, patas[1], ESCAMA_T, False)
    pata(t, -14, patas[1] * .5, ESCAMA_T, False)
    t.elipse(p(26, -42), 42, 31, ESCAMA)
    t.elipse(p(-2, -48), 27, 28, ESCAMA)
    for i in range(6):
        for j in range(4):
            q = p(4 + i * 11 + (j % 2) * 5, -62 + j * 11)
            if (q[0] - 26) ** 2 / 38 ** 2 + (q[1] + 42) ** 2 / 26 ** 2 < 1:
                for d in (-2, -1, 0, 1, 2):
                    t.ponto(q[0] + d, q[1] + (abs(d) + 1) // 2, ESCAMA[1])
    for i in range(5):  # peito claro
        t.membro(p(-23 + i * 1.6, -60 + i * 9), p(-9 + i * 1, -57 + i * 9), 3.4, 3.4, VENTRE)
    for x, y in ((14, -71), (34, -72), (52, -62), (24, -66)):  # limo do pântano
        q = p(x, y)
        t.elipse(q, 7, 3.4, MUSGO)
        for d in (-4, 0, 4):
            t.membro((q[0] + d, q[1]), (q[0] + d, q[1] + 6 + (x + d) % 5), 1.6, .5, MUSGO)
    # Pescoço do meio
    (x, y, a, b, ra) = cabecas[1]
    pts = bez(p(6, -62), p(36, -112), (x + 42, y + 20), (x + 9, y + 3))
    pescoco(t, pts, 16, 8.5, ESCAMA, -1, balanco=balanco)
    # Pata da frente
    pata(t, 58, patas[0] * .6, ESCAMA, True)
    pata(t, 4, patas[0], ESCAMA, True)
    cabeca(t, (x, y), a, b, gemas[1], ESCAMA, ra)
    # Pescoço da frente
    (x, y, a, b, ra) = cabecas[2]
    pts = bez(p(-8, -52), p(-22, -104), (x + 34, y - 34), (x + 9, y - 1))
    pescoco(t, pts, 14, 8, ESCAMA, -1, .5, balanco=balanco)
    cabeca(t, (x, y), a, b, gemas[2], ESCAMA, ra)
    return t.fecha()


def quadros():
    q = []
    for i in range(6):  # 0-5 parada: cada cabeça no seu ritmo
        f = i / 6 * math.tau

        def s(d):
            return math.sin(f + d)

        q.append(hidra([(38 + 3 * s(0), -168 + 2 * s(1), 4 + 4 * s(.5), 4 + 6 * max(0, s(0)), 0),
                        (-26 + 3 * s(2), -136 + 3 * s(3), 2 + 4 * s(2.4), 12 + 10 * max(0, s(2)), 0),
                        (-74 + 3 * s(4), -72 + 3 * s(5), 6 + 4 * s(4.4), 6 + 8 * max(0, s(4)), 0)],
                       sobe=1.3 * s(0), rabo=5 * s(1), balanco=1.4 * s(2),
                       gemas=tuple(.5 + .4 * s(k * 2.1) for k in range(3))))

    # 6-11 mordida: a cabeça da frente recua e dá o bote
    tras, meio = (40, -166, 6, 8, 1), (-24, -138, 6, 12, 1)
    for frente, tronco, sino_ in (((-56, -90, 28, 6, 1), 4, -2), ((-94, -50, -10, 36, 1), -4, 4),
                                  ((-110, -28, -8, 10, 1), -7, -3), ((-107, -30, -6, 8, 1), -6, 2),
                                  ((-92, -50, 4, 8, 1), -3, -1), ((-78, -68, 6, 6, 0), -1, 0)):
        q.append(hidra([tras, meio, frente], tronco=tronco, balanco=sino_))
    # 12-13 leva golpe
    q.append(hidra([(50, -164, 22, 30, 0), (-8, -140, 26, 34, 0), (-54, -88, 28, 36, 0)], sobe=1, tronco=6, balanco=-4))
    q.append(hidra([(44, -166, 14, 14, 0), (-18, -138, 14, 18, 0), (-64, -80, 16, 16, 0)], tronco=3, balanco=3))

    # 14-25 as Três Presas: as gemas acendem e as três mordem em sequência
    alto = [(52, -172, 24, 4, 1), (-6, -146, 26, 4, 1), (-54, -92, 28, 4, 1)]
    ruge = [(46, -166, 14, 40, 1), (-14, -140, 16, 42, 1), (-62, -84, 18, 42, 1)]
    cheia = (1.6, 1.6, 1.6)
    q.append(hidra(alto, sobe=3, tronco=5, gemas=(.4, 1.2, .4), balanco=-3))
    q.append(hidra(alto, sobe=4, tronco=7, gemas=(1.2, .4, 1.2), balanco=3))
    q.append(hidra(ruge, sobe=2, tronco=4, gemas=cheia, balanco=-4))
    q.append(hidra(ruge, sobe=3, tronco=4, gemas=cheia, balanco=4))
    q.append(hidra([ruge[0], alto[1], (-98, -38, -14, 34, 1)], tronco=-5, gemas=cheia, balanco=4))
    q.append(hidra([ruge[0], alto[1], (-110, -28, -8, 10, 1)], tronco=-7, gemas=cheia, balanco=-2))
    q.append(hidra([alto[0], (-92, -56, -30, 36, 1), (-70, -88, 20, 6, 1)], tronco=-6, gemas=cheia, balanco=-4))
    q.append(hidra([alto[0], (-104, -38, -24, 10, 1), (-64, -92, 22, 6, 1)], tronco=-9, gemas=cheia, balanco=3))
    q.append(hidra([(-66, -84, -38, 38, 1), (-40, -140, 18, 6, 1), (-60, -90, 18, 6, 1)], tronco=-9, gemas=cheia, balanco=4))
    q.append(hidra([(-100, -46, -34, 12, 1), (-36, -144, 18, 6, 1), (-58, -92, 18, 6, 1)], tronco=-13, gemas=cheia, balanco=-4))
    q.append(hidra([(-20, -140, -6, 8, 0), (-28, -140, 8, 8, 0), (-70, -78, 10, 6, 0)], tronco=-5, gemas=(1, 1, 1)))
    q.append(hidra([(24, -164, 2, 6, 0), (-26, -138, 4, 8, 0), (-73, -73, 7, 6, 0)], tronco=-1))

    # 26-31 as cabeças caem, uma depois da outra, com as gemas apagadas
    apagada = (0, 0, 0)
    q.append(hidra([(52, -164, 30, 36, 0), (-6, -140, 34, 40, 0), (-50, -88, 36, 40, 0)], sobe=1, tronco=8, gemas=apagada, balanco=-4))
    q.append(hidra([(40, -158, -10, 20, 0), (-34, -112, -30, 18, 0), (-88, -34, -14, 12, 0)], sobe=-2, tronco=0, gemas=apagada, balanco=3))
    caida = hidra([(2, -98, -34, 14, 0), (-58, -52, -30, 10, 0), (-96, -17, 0, 6, 0)], sobe=-4, tronco=-2, gemas=apagada)
    q.append(esmaga(caida, .94))
    chao = esmaga(hidra([(-34, -48, -20, 8, 0), (-66, -26, -8, 6, 0), (-98, -14, 2, 4, 0)], sobe=-6, tronco=-3, gemas=apagada), .86)
    q += [chao, some(chao, .4), some(chao, .8)]
    return q
