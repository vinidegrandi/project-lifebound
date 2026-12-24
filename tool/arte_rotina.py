"""Monstros das atividades que vieram com o formulário inicial.

Mesmas convenções de arte_monstros.py: olham para a esquerda e recebem a fase
do movimento em s, passo, atq e dor.
"""
import math

from arte_monstros import BRANCO, PAPEL, PASTA, QUEIJO, X, Y, dentes, olho, quadros, tela
from gerar_arte import ACO, CAPA, CONTORNO, COURO, FERRO, OSSO, OURO, anda, cor, folha

BOCA = [cor("2a0f1c")] * 4


def fase(s, passo, atq, dor):
    """Caminhada e deslocamento do corpo: avança no ataque e recua ao preparar ou apanhar."""
    p = math.sin(passo) if passo is not None else 0
    return p, -11 * max(0, atq) + 6 * max(0, -atq) + 7 * dor


def pernas(t, x, y, p, abre, rampa, sapato, r=3.2):
    for px, k in ((abre, -p), (-abre, p)):
        pe = (x + px - 5 * k, Y - 1 - 3 * max(0, k))
        t.membro((x + px, y), pe, r, r - .4, rampa)
        t.membro(pe, (pe[0] - 4, pe[1]), 2.6, 2.2, sapato)


def bravo(t, x, y, larg=5):
    """Sobrancelhas de quem não gostou da visita."""
    for lado in (-1, 1):
        for d in range(larg):
            t.ponto(x + lado * (3 + d * 1.4), y - d * .8, CONTORNO)
            t.ponto(x + lado * (3 + d * 1.4), y - d * .8 - 1, CONTORNO)


# ------------------------------------------------------- trabalho braçal
TIJOLO = [cor(c) for c in ("5a2420", "8e3f2e", "bd6242", "e2946a")]
MASSA = cor("cdb9a0")
CIMENTO = [cor(c) for c in ("4a4c58", "70737f", "9da0a8", "cfd0d2")]


def tijolos(s=0, passo=None, atq=0, dor=0):
    t = tela()
    p, dx = fase(s, passo, atq, dor)
    x, base = X + 2 + dx * .7, Y - 14 - abs(p) * 2
    for px, sobe in ((10, max(0, -p) * 4), (-10, max(0, p) * 4)):
        t.poligono([(X + px - 7, base - 2), (X + px + 7, base - 2), (X + px + 7, Y - sobe), (X + px - 8, Y - sobe)],
                   CIMENTO, .4)
        t.poligono([(X + px - 9, Y - 4 - sobe), (X + px + 7, Y - 4 - sobe), (X + px + 7, Y + 1 - sobe),
                    (X + px - 9, Y + 1 - sobe)], CIMENTO, 1)

    def braco(o, a1, a2):
        c = anda(o, a1, 12)
        m = anda(c, a2, 11)
        t.membro(o, c, 4.4, 4, TIJOLO)
        t.membro(c, m, 4, 4, TIJOLO)
        return m

    def punho(m):
        t.poligono([(m[0] - 7, m[1] - 5), (m[0] + 6, m[1] - 5), (m[0] + 6, m[1] + 6), (m[0] - 7, m[1] + 6)], CIMENTO, .4)
        for k in (-3, 1):
            t.poligono([(m[0] + k - 1, m[1] - 2), (m[0] + k + 2, m[1] - 2), (m[0] + k + 2, m[1] + 3),
                        (m[0] + k - 1, m[1] + 3)], [CIMENTO[0]] * 4)

    punho(braco((x + 19, base - 31), 24 + 12 * p, 4))
    # Parede de tijolos, com as fiadas desencontradas
    for i in range(8):
        y = base - 1 - i * 5 - s * i / 8
        l = 17 + 4 * (i / 7)
        d = dx * .3 * i / 7
        t.poligono([(x - l + d, y - 5), (x + l + d, y - 5), (x + l + d, y), (x - l + d, y)], TIJOLO, (.4, 1, .4, 0)[i % 4])
        for k in range(int(2 * l)):
            t.ponto(x - l + d + k, y - 1, MASSA)
        for k in range(-3, 4):
            jx = k * 10 + (5 if i % 2 else 0)
            if abs(jx) < l - 1:
                for j in range(4):
                    t.ponto(x + jx + d, y - 5 + j, MASSA)
    fx, fy = x - 1 + dx * .3, base - 25 - s * .7
    for px in (-7, 7):
        t.elipse((fx + px, fy), 4.6, 4 if not dor else 1.6, [CONTORNO] * 4)
        for k in (0, 1):
            t.ponto(fx + px - 1 + k, fy, OURO[3])
            t.ponto(fx + px - 1 + k, fy + 1, OURO[2])
    bravo(t, fx, fy - 4)
    ab = 5 + 3 * max(0, atq)
    t.poligono([(fx - 9, fy + 8), (fx + 9, fy + 8), (fx + 8, fy + 8 + ab), (fx - 8, fy + 8 + ab)], [CONTORNO] * 4)
    for k in range(4):
        t.poligono([(fx - 7 + k * 4, fy + 8), (fx - 5 + k * 4, fy + 8), (fx - 5 + k * 4, fy + 11), (fx - 7 + k * 4, fy + 11)],
                   CIMENTO, 1)
    # Capacete de obra
    cx, cy = x + dx * .3, base - 41 - s
    t.elipse((cx, cy), 17, 11, QUEIJO)
    t.poligono([(cx - 18, cy), (cx + 18, cy), (cx + 18, cy + 5), (cx - 18, cy + 5)], TIJOLO, .4)
    t.membro((cx - 23, cy + 1), (cx + 17, cy + 1), 2, 2, QUEIJO)
    t.membro((cx - 2, cy - 11), (cx - 3, cy - 2), 2, 2, QUEIJO)
    if atq < 0:
        a1, a2 = -140, -178
    elif atq > 0:
        a1, a2 = -72 - 10 * atq, -70
    else:
        a1, a2 = -26, -46 + 6 * s
    punho(braco((x - 21, base - 24), a1, a2))
    return t.fecha()


# --------------------------------------------- trabalho em pé ou na rua
BOTA = [cor(c) for c in ("35241f", "5d3f30", "8a6143", "bd9060")]
SOLA = [cor(c) for c in ("1c1a22", "33303c", "544f60", "7d778a")]


def bota(s=0, passo=None, atq=0, dor=0):
    t = tela()
    p, dx = fase(s, passo, atq, dor)
    pulo = abs(p) * 6 + 9 * max(0, -atq)
    x, y = X + 4 + dx, Y - pulo
    abre = 3 + s + 9 * max(0, atq) + 4 * max(0, -atq) + 2 * dor
    # Cano da bota, com a boca de cima aberta
    t.poligono([(x + 2, y - 60 - s), (x + 31, y - 57 - s), (x + 29, y - 12), (x - 6, y - 12)], BOTA, .4)
    t.poligono([(x + 19, y - 58 - s), (x + 31, y - 57 - s), (x + 29, y - 12), (x + 18, y - 12)], BOTA, 0)
    t.elipse((x + 16, y - 59 - s), 16, 5, COURO)
    t.elipse((x + 16, y - 59 - s), 12, 3, BOCA)
    t.membro((x + 30, y - 53 - s), (x + 36, y - 60 - s), 1.8, 1.8, CAPA)
    t.membro((x + 36, y - 60 - s), (x + 32, y - 64 - s), 1.8, 1.4, CAPA)
    # Sola de chumbo com cravos
    t.membro((x - 26, y - 4), (x + 27, y - 4), 4.6, 4.6, SOLA)
    t.poligono([(x + 12, y - 8), (x + 31, y - 8), (x + 31, y), (x + 12, y)], SOLA, .4)
    for k in range(6):
        t.ponto(x - 24 + k * 7, y - 3, ACO[3])
    # Boca: a sola se solta da ponta
    t.poligono([(x - 29, y - 8), (x + 10, y - 8), (x + 4, y - 14 - abre), (x - 27, y - 11 - abre)], BOCA)
    t.membro((x - 2, y - 10), (x - 20 - 5 * max(0, atq), y - 9 + 3 * max(0, atq)), 2.6, 2.4, CAPA)
    dentes(t, x - 28, x + 4, y - 8, -1, 6, 4)
    # Peito do pé e biqueira de aço
    t.elipse((x - 8, y - 18 - abre), 21, 11, BOTA)
    t.poligono([(x - 30, y - 11 - abre), (x + 12, y - 11 - abre), (x + 12, y - 4 - abre), (x - 30, y - 4 - abre)], BOCA)
    t.elipse((x - 20, y - 15 - abre), 10, 7, ACO)
    dentes(t, x - 27, x + 6, y - 11 - abre, 1, 6, 4)
    # Cadarços e ilhoses
    for k in range(4):
        cy = y - 30 - abre * .5 - k * 7 - s
        t.membro((x - 1 + k, cy), (x + 13 + k * .6, cy - 4), 1, 1, OSSO)
        t.ponto(x - 2 + k, cy, OURO[3])
        t.ponto(x + 14 + k * .6, cy - 5, OURO[3])
    for q in (-1, 1):
        t.membro((x + 6, y - 27 - abre), (x + 6 + 8 * q, y - 21 - abre + s), .9, .9, OSSO)
    for px in (-14, 0):
        olho(t, x + px, y - 27 - abre - s * .5, 5.2 if not dor else 3)
    bravo(t, x - 7, y - 32 - abre - s * .5)
    return t.fecha()


# ------------------------------------------------------- procurar emprego
MADEIRA = [cor(c) for c in ("3b2320", "63402c", "8d6140", "b98a5a")]


def porta(s=0, passo=None, atq=0, dor=0):
    t = tela()
    p, dx = fase(s, passo, atq, dor)
    x, y = X + 4 + dx * .8, Y - 7 - abs(p) * 2
    incl = -5 * max(0, atq) + 4 * max(0, -atq) + 4 * dor  # quanto o alto se inclina
    topo = y - 62 - s
    pernas(t, x, y, p, 11, FERRO, FERRO, 3.6)

    def pt(u, v):
        """Ponto na folha da porta: u de -1 a 1, v de 0 (embaixo) a 1 (no alto)."""
        return x + u * 19 + incl * v, y + (topo - y) * v

    # Batente de pedra em arco
    t.poligono([pt(-1.32, 0), pt(1.32, 0), pt(1.32, .8), pt(.95, 1.03), pt(.4, 1.12), pt(-.4, 1.12), pt(-.95, 1.03),
                pt(-1.32, .8)], CIMENTO, .4)
    for u in (-1.2, 1.2):
        for v in (.18, .36, .54, .72):
            for k in range(-2, 3):
                t.ponto(pt(u, v)[0] + k, pt(u, v)[1], CIMENTO[0])
    # Tábuas
    for i in range(5):
        a, b = -1 + i * .4, -.62 + i * .4
        alto = (.84, .97, 1.02, .97, .84)[i]
        t.poligono([pt(a, .01), pt(b, .01), pt(b, alto), pt(a, alto)], MADEIRA, (.4, 1, .4, 1, 0)[i])
    # Dobradiças
    for v in (.16, .84):
        t.membro(pt(-.95, v), pt(.95, v), 2, 2, FERRO)
        for u in (-.8, -.3, .3, .8):
            t.ponto(*pt(u, v), ACO[3])
    # Postigo com olhos no escuro
    a = pt(-.12, .63)
    t.poligono([pt(-.8, .54), pt(.62, .54), pt(.62, .74), pt(-.8, .74)], FERRO, 1)
    t.poligono([pt(-.7, .56), pt(.52, .56), pt(.52, .72), pt(-.7, .72)], [CONTORNO] * 4)
    for q in (-6, 5):
        for k in range(3):
            for j in range(1 if dor else 3):
                t.ponto(a[0] + q + k - 1, a[1] + j - 1, OURO[3] if j < 2 else OURO[2])
    for q in (-1, 1):
        for d in range(5):
            t.ponto(a[0] - .5 + q * (3 + d * 1.4), a[1] - 3 - d * .5, FERRO[3])
    # Boca na tábua
    b = pt(-.1, .4)
    ab = 4 + 5 * max(0, atq) + s
    t.poligono([(b[0] - 13, b[1] - 2), (b[0] + 12, b[1] - 2), (b[0] + 10, b[1] + ab), (b[0] - 11, b[1] + ab)], BOCA)
    dentes(t, b[0] - 12, b[0] + 12, b[1] - 2, 1, 5, 4)
    # Corrente e cadeado, que servem de arma
    if atq < 0:
        elos = [anda(pt(-1.1, .5), -120 - i * 12, 4.5 * i) for i in range(6)]
    elif atq > 0:
        elos = [anda(pt(-1.1, .5), -80 + i * 3, 5 * i) for i in range(6)]
    else:
        elos = [(pt(-1.1, .5)[0] - 2 * i - 1, pt(-1.1, .5)[1] + 4 * i + s) for i in range(6)]
    for i, e in enumerate(elos):
        t.elipse(e, 2.6, 2.6, ACO)
        t.ponto(*e, CONTORNO)
    cx, cy = elos[-1][0] - 1, elos[-1][1] + (6 if atq <= 0 else 1)
    t.elipse((cx, cy - 5), 5, 5, ACO)
    t.elipse((cx, cy - 5), 2.4, 2.6, [CONTORNO] * 4)
    t.poligono([(cx - 7, cy - 4), (cx + 7, cy - 4), (cx + 6, cy + 7), (cx - 6, cy + 7)], OURO, .4)
    t.elipse((cx, cy), 1.6, 1.6, [CONTORNO] * 4)
    t.membro((cx, cy), (cx, cy + 4), .7, .7, [CONTORNO] * 4)
    # Maçaneta
    t.elipse(pt(.68, .4), 2.8, 2.8, OURO)
    return t.fecha()


# --------------------------------------------------------- cuidar da casa
PRATO = [cor(c) for c in ("6f7fa0", "a3b4cc", "dbe6ee", "ffffff")]
CANECA = [cor(c) for c in ("1f5a60", "35868a", "5fb0a8", "a8e0d0")]
ESPUMA = [cor(c) for c in ("a8c8e8", "cfe6f8", "eef8ff", "ffffff")]


def louca(s=0, passo=None, atq=0, dor=0):
    t = tela()
    p, dx = fase(s, passo, atq, dor)
    x, y = X + 3 + dx * .5, Y - 10 - abs(p) * 2
    pernas(t, x, y, p, 9, FERRO, FERRO, 2.6)

    def lado(k):
        """Quanto a pilha entorta em cada altura."""
        return dx * .6 * k + 3 * math.sin(k * 5 + s * .8) * (1 + dor)

    # Braço de trás com frigideira
    o = (x + 15 + lado(.5), y - 24)
    m = (x + 28 + lado(.5), y - 18 + 2 * s + 3 * p)
    t.membro(o, m, 2.6, 2.4, ACO)
    t.membro(m, (m[0] + 2, m[1] - 12), 1.4, 1.4, COURO)
    t.elipse((m[0] + 3, m[1] - 19), 9, 8, FERRO)
    t.elipse((m[0] + 3, m[1] - 19), 6, 5, [FERRO[1]] * 4)
    # Panela na base e pratos empilhados
    t.poligono([(x - 20, y - 14), (x + 20, y - 14), (x + 17, y + 2), (x - 17, y + 2)], ACO, .4)
    t.membro((x - 21, y - 14), (x + 21, y - 14), 2, 2, ACO)
    for q in (-1, 1):
        t.membro((x + 20 * q, y - 9), (x + 25 * q, y - 10), 1.6, 1.6, FERRO)
    for i in range(5):
        k = i / 4
        larg = (24, 20, 23, 18, 21)[i]
        px, py = x + lado(k), y - 18 - i * 6.6
        t.poligono([(px - larg, py - 2), (px + larg, py - 2), (px + larg - 7, py + 5), (px - larg + 7, py + 5)], PRATO, .4)
        t.membro((px - larg + 1, py - 2), (px + larg - 1, py - 2), 1.6, 1.6, PRATO)
        for d in range(int(larg) - 5):
            t.ponto(px - larg + 5 + d * 2, py + 2, [CAPA, CANECA, PASTA][i % 3][2])
    # Molho escorrendo
    for px, c in ((9, 9), (13, 5), (-15, 6)):
        t.membro((x + px + lado(.7), y - 34), (x + px + lado(.7), y - 34 + c), 1.6, 1.8, QUEIJO)
    # Caneca é a cabeça
    cx, cy = x + lado(1) - 2 + dx * .2, y - 56 - s
    t.elipse((cx + 15, cy + 1), 6, 7, CANECA)
    t.elipse((cx + 15, cy + 1), 3, 4, [CONTORNO] * 4)
    t.poligono([(cx - 15, cy - 11), (cx + 14, cy - 11), (cx + 12, cy + 11), (cx - 13, cy + 11)], CANECA, .4)
    t.elipse((cx - 1, cy - 11), 15, 3.6, CANECA)
    for px, py, r in ((-9, -13, 4), (-2, -15, 5), (6, -13, 4.4), (11, -11, 3)):
        t.elipse((cx + px, cy + py - s * .5), r, r, ESPUMA)
    for px in (-8, 5):
        olho(t, cx + px, cy - 2, 4.6 if not dor else 2.6)
    bravo(t, cx - 1.5, cy - 6, 4)
    ab = 3 + 3 * max(0, atq)
    t.poligono([(cx - 8, cy + 5), (cx + 5, cy + 5), (cx + 4, cy + 5 + ab), (cx - 7, cy + 5 + ab)], BOCA)
    dentes(t, cx - 7, cx + 5, cy + 5, 1, 4, 3)
    # Garfo no braço da frente
    if atq < 0:
        m, g = (x - 20, y - 46), -150
    elif atq > 0:
        m, g = (x - 30 - 4 * atq, y - 26), -86
    else:
        m, g = (x - 26, y - 20 + s), -168
    t.membro((x - 15 + lado(.5), y - 26), m, 2.6, 2.4, ACO)
    a, b = anda(m, g + 180, 8), anda(m, g, 13)
    t.membro(a, b, 1.3, 1.3, PRATO)
    e, d = anda(b, g + 90, 4), anda(b, g - 90, 4)
    t.membro(e, d, 1.2, 1.2, PRATO)
    for o in (e, b, d):
        t.membro(o, anda(o, g, 7), 1, .7, PRATO)
    t.elipse(m, 3, 3, ACO)
    # Bolhas de sabão
    for i in range(3):
        t.elipse((x + 22 + i * 5, y - 50 - i * 6 - 3 * s), 2.6 - i * .6, 2.6 - i * .6, ESPUMA)
    return t.fecha()


# --------------------------------------------------------------- esporte
def bola(s=0, passo=None, atq=0, dor=0):
    t = tela()
    p, dx = fase(s, passo, atq, dor)
    pulo = abs(p) * 5 + 8 * max(0, -atq)
    r = 25
    x, y = X + 3 + dx, Y - 9 - r - pulo * .8 - s
    pernas(t, x, Y - 14 - pulo, p, 10, CAPA, SOLA)
    # Braço de trás
    t.membro((x + 21, y + 4), (x + 31, y + 12 + 2 * p), 3, 2.8, CAPA)
    t.elipse((x + 32, y + 13 + 2 * p), 4.2, 4.2, OSSO)
    # Chifres
    for q in (-1, 1):
        a = (x + 13 * q, y - 19)
        b = (x + 21 * q, y - 28)
        t.membro(a, b, 4.4, 3, CAPA)
        t.membro(b, (x + 19 * q, y - 36), 3, .8, CAPA)
    t.elipse((x, y), r, r, BRANCO)
    # Gomos, que giram um pouco com o passo
    giro = p * .25 + dx * .02
    for ang, dist, tam in ((0.5, 13, 7), (1.75, 19, 6), (3.0, 20, 6), (4.6, 20, 6), (5.6, 21, 5.4)):
        cx, cy = x + math.cos(ang + giro) * dist, y + math.sin(ang + giro) * dist
        gomo = []
        for i in range(5):
            a = i / 5 * math.tau + ang
            gx, gy = cx + math.cos(a) * tam, cy + math.sin(a) * tam
            d = math.hypot(gx - x, gy - y)
            if d > r - 1:
                gx, gy = x + (gx - x) * (r - 1) / d, y + (gy - y) * (r - 1) / d
            gomo.append((gx, gy))
        t.poligono(gomo, FERRO, .4)
    # Rosto
    for px in (-13, 2):
        olho(t, x + px, y - 5, 5.4 if not dor else 3)
    bravo(t, x - 5.5, y - 11)
    ab = 6 + s + 6 * max(0, atq)
    t.poligono([(x - 20, y + 5), (x + 7, y + 5), (x + 3, y + 5 + ab), (x - 15, y + 5 + ab)], BOCA)
    dentes(t, x - 19, x + 6, y + 5, 1, 5, 4)
    if ab > 8:
        dentes(t, x - 14, x + 3, y + 5 + ab, -1, 5, 3)
    # Punho da frente
    if atq < 0:
        m = (x - 18, y - 16)
    elif atq > 0:
        m = (x - 35 - 3 * atq, y + 4)
    else:
        m = (x - 30, y + 10 + s)
    t.membro((x - 20, y + 9), m, 3, 2.8, CAPA)
    t.elipse(m, 5, 5, OSSO)
    return t.fecha()


# ---------------------------------------------------------------- estudo
COURO_AZUL = [cor(c) for c in ("1b2348", "2f3f7a", "4f66ac", "8ea6dc")]


def grimorio(s=0, passo=None, atq=0, dor=0):
    t = tela()
    p, dx = fase(s, passo, atq, dor)
    pulo = abs(p) * 4 + 6 * max(0, -atq)
    x, y = X + 4 + dx, Y - 10 - pulo
    abre = .16 + .03 * s + .34 * max(0, atq) + .2 * max(0, -atq) + .1 * dor  # abertura da capa, em radianos
    pernas(t, x, y - 2, p, 12, COURO, COURO)
    lomba = (x + 24, y - 14)

    def aba(ang, dist, alt):
        """Ponto a partir da lombada: `dist` para a esquerda e `alt` para fora da página."""
        co, se = math.cos(ang), math.sin(ang)
        return lomba[0] - dist * co - alt * se, lomba[1] - dist * se + alt * co

    # Metade de baixo: capa, folhas e dentes
    t.poligono([aba(-.06, 0, 0), aba(-.06, 52, 0), aba(-.06, 52, 14), aba(-.06, 0, 14)], PAPEL, .4)
    for k in (4, 8):
        t.membro(aba(-.06, 3, k), aba(-.06, 51, k), .5, .5, [PAPEL[1]] * 4)
    t.membro(aba(-.06, -1, 14), aba(-.06, 54, 14), 2.6, 2.6, COURO_AZUL)
    # Fundo da boca e língua, que é a fita de marcar página
    t.poligono([aba(-.06, 0, 1), aba(-.06, 50, 1), aba(abre, 50, -1), aba(abre, 0, -1)], BOCA)
    ponta = aba(-.06, 58 + 6 * max(0, atq), 8 + 3 * s)
    t.membro(aba(-.06, 14, 0), aba(-.06, 50, 0), 2.6, 2.6, CAPA)
    t.membro(aba(-.06, 50, 0), ponta, 2.6, 2, CAPA)
    b0 = aba(-.06, 50, 1)
    dentes(t, b0[0], lomba[0] - 8, (b0[1] + lomba[1]) / 2 + 1, -1, 6, 5)

    # Metade de cima, que se ergue
    t.poligono([aba(abre, 0, 0), aba(abre, 52, 0), aba(abre, 52, -12), aba(abre, 0, -12)], PAPEL, 1)
    for k in (-4, -8):
        t.membro(aba(abre, 3, k), aba(abre, 51, k), .5, .5, [PAPEL[1]] * 4)
    for k in range(8):
        a, b, c = aba(abre, 6 + k * 6, -1), aba(abre, 11 + k * 6, -1), aba(abre, 8.5 + k * 6, 4)
        t.poligono([a, b, c], OSSO, 1)
    t.poligono([aba(abre, -3, -12), aba(abre, 55, -12), aba(abre, 50, -30), aba(abre, 2, -30)], COURO_AZUL, .4)
    t.membro(aba(abre, -2, -13), aba(abre, 55, -13), 2.4, 2.4, COURO_AZUL)
    t.membro(aba(abre, 3, -30), aba(abre, 49, -30), 1.4, 1.4, OURO)
    for d in (1, 53):
        t.elipse(aba(abre, d, -14), 3.2, 3.2, OURO)
    t.membro(lomba, (lomba[0], lomba[1] + 14), 5, 5, COURO_AZUL)
    for k in (2, 9):
        t.membro((lomba[0] - 4, lomba[1] + k), (lomba[0] + 4, lomba[1] + k), .9, .9, OURO)
    # Olhos na capa e símbolo dourado
    for d in (40, 24):
        e = aba(abre, d, -23)
        olho(t, e[0], e[1], 6 if not dor else 3.4, (-1, 1))
    e = aba(abre, 32, -30)
    bravo(t, e[0], e[1] + 1)
    e = aba(abre, 9, -22)
    for qx, qy in ((0, -4), (0, 4), (-4, 0), (4, 0)):
        t.membro(e, (e[0] + qx, e[1] + qy), 1.2, .6, OURO)
    # Folhas soltas voando no ataque
    if atq > 0:
        for i, (px, py) in enumerate(((-34, -46), (-20, -58), (4, -62))):
            t.poligono([(x + px, y + py), (x + px + 7, y + py - 3), (x + px + 9, y + py + 5), (x + px + 2, y + py + 8)],
                       PAPEL, 1 if i % 2 else .4)
    return t.fecha()


MONSTROS = {
    "tijolos": tijolos,
    "bota": bota,
    "porta": porta,
    "louca": louca,
    "bola": bola,
    "grimorio": grimorio,
}


def gerar():
    for nome, desenho in MONSTROS.items():
        folha(quadros(desenho), f"{nome}.png")
