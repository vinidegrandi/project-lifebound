"""Os monstros de quem não trabalha: jardim, trabalhos manuais, cuidado e passatempos.

As convenções estão em monstro_base.py.
"""
import math

from boss_base import bez
from gerar_arte import CONTORNO, COURO, OSSO, OURO, anda, folha
from monstro_base import (BRASA, CARNE, CERA, FERRUGEM, FUNDO, LAMINA, MADEIRA, MUSGO, PALIDO, PERGAMINHO,
                          TRAPO, X, Y, Boneco, dobra, mistura, passada, quadros, r4, trapos)

# ------------------------------------------------------------ força: Mandrágora
# Saiu da terra com vaso e tudo, e trouxe o forcado de quem a plantou.
RAIZ = r4("3a2420", "6b4630", "a07448", "d4ac70")
RAIZ_T = r4("2a1a1c", "4c3228", "755238", "9c7850")
BARRO = r4("4a1e18", "823a24", "b85e36", "e29460")
FOLHA = r4("173422", "2c5c30", "4f8e3a", "96c858")
FLOR = r4("40205c", "6c3c94", "a068c8", "dcb0f0")


def mandragora(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    a, b = passada(passo, 7, 4), passada(None if passo is None else passo + math.pi, 7, 4)
    balanca = s if passo is None else 3 * math.sin(passo)
    dx = mistura(atq, 5, 0, -8) + 6 * dor
    corpo = dict(dx=dx, dy=.7 * s + (0 if passo is None else abs(math.cos(passo)) - 1),
                 ang=mistura(atq, 8, 0, -11) + 11 * dor + balanca * .5, eixo=(X + 4, 60))

    def garra(m, base, rampa):
        for g in (-46, -16, 14, 42):
            k = anda(m, base + g, 5)
            t.membro(m, k, 1.6, 1.2, rampa)
            t.membro(k, anda(k, base + g * .4, 5), 1.2, .4, rampa)

    with t.junto(**corpo):
        ombro_t, ombro_f = t.p((X + 16, 34)), t.p((X - 8, 45))
        qt, qf = t.p((X + 11, 62)), t.p((X - 3, 62))
    # Braço de trás: uma raiz comprida que arrasta no chão
    m2 = (ombro_t[0] + 17 + balanca, mistura(atq, 48, 62 + s, 54))
    t.tubo(bez(ombro_t, (ombro_t[0] + 12, ombro_t[1] - 1), (m2[0] + 7, m2[1] - 16), m2, 12), 5, 2.6, RAIZ_T)
    garra(m2, 12, RAIZ_T)
    # Pernas de raiz, abertas em dedos
    for q, pe, sobe, rampa in ((qt, X + 17 - b[0], b[1], RAIZ_T), (qf, X - 9 - a[0] - 5 * max(0, atq), a[1], RAIZ)):
        p = (pe, Y - 3 - sobe)
        dobra(t, q, p, (9, 9), (5.6, 4.4, 3.4), rampa, 1)
        for u, w in ((-10, 2.4), (-6, 1), (7, 2.4)):
            t.membro(p, (p[0] + u, p[1] + w), 2.4, .7, rampa)
    with t.junto(**corpo):
        # O tronco, torcido, com o rosto nele
        t.tubo(bez((X + 7, 58), (X + 15, 44), (X + 4, 34), (X + 1, 15), 14), 14, 11.4, RAIZ)
        for x, y, u, w in ((X + 16, 30, 8, -5), (X + 17, 42, 7, 1), (X + 9, 19, 9, -4)):
            t.membro((x, y), (x + u, y + w), 2.2, .5, RAIZ)
        for x0, y0, y1, k in ((X + 9, 18, 50, 3), (X + 13, 26, 52, 2), (X + 5, 38, 52, 2)):
            t.pontos([(x0 + k * math.sin(y * .22), y) for y in range(y0, y1)], RAIZ[0])
        # O vaso quebrado, que ela usa como saia
        beira = [(X - 12, 47), (X - 7, 50), (X - 3, 46), (X + 3, 51), (X + 9, 47), (X + 14, 50), (X + 22, 45)]
        t.poligono([*beira, (X + 17, 66), (X - 7, 66)], BARRO, .1)
        t.poligono([(X + 14, 50), (X + 22, 45), (X + 17, 66), (X + 10, 66)], BARRO, -.6)
        t.poligono([(X - 12, 47), (X - 7, 50), (X - 5, 66), (X - 7, 66)], BARRO, .9)
        t.membro((X - 9, 57), (X + 19, 56), 1.5, 1.5, BARRO)
        t.pontos([(X + 2 + i * .6 + (i % 3), 51 + i) for i in range(11)], BARRO[0])
        t.elipse((X + 1, 49), 5, 2.2, MUSGO)
        t.elipse((X + 13, 48), 5, 2, MUSGO)
        # O grito
        c = (X - 3, 23)
        grito = 2.5 + s * .5 + 4 * max(abs(atq), dor)
        t.elipse((c[0] - 1, c[1] + 9), 5.6, 3 + grito, FUNDO)
        t.elipse((c[0] - 1, c[1] + 10 + grito * .5), 3, 1 + grito * .4, CARNE)
        for u in (-4, 0, 4):
            t.membro((c[0] - 1 + u, c[1] + 6 - grito * .5), (c[0] - 1 + u * .8, c[1] + 9 - grito * .4), 1, .4, OSSO)
        for u in (-3, 2):
            t.membro((c[0] - 1 + u, c[1] + 13 + grito * .5), (c[0] - 1 + u, c[1] + 10 + grito * .5), 1, .4, OSSO)
        for ex, r in ((-6, 3), (4, 3.4)):
            t.elipse((c[0] + ex, c[1] - 2), r, r * .9, FUNDO)
            if dor < 1:
                t.elipse((c[0] + ex - .4, c[1] - 1.6), 1.5, 1.4, BRASA)
        t.membro((c[0] - 11, c[1] - 7), (c[0] - 3, c[1] - 4), 1.8, 1.4, RAIZ)
        t.membro((c[0] + 10, c[1] - 8), (c[0] + 1, c[1] - 4), 2, 1.4, RAIZ)
        t.membro((c[0] - 1, c[1] - 3), (c[0] - 5, c[1] + 2), 1.8, 1.6, RAIZ)
        # As folhas largas e as flores roxas
        topo = (X + 1, 11)
        for g, l, r in ((108, 21, 4.4), (136, 25, 4.6), (-112, 19, 4.2), (-140, 23, 4.6), (164, 22, 4.6), (-170, 21, 4.4)):
            g += balanca * 2.4 + 8 * dor
            p1, p2 = anda(topo, g, l * .55), anda(topo, g, l)
            p2 = (p2[0], p2[1] + abs(math.sin(math.radians(g))) * 9)
            t.membro(topo, p1, 2, r, FOLHA)
            t.membro(p1, p2, r, .6, FOLHA)
            t.membro(topo, p1, .5, .5, [FOLHA[0]] * 4)
            t.membro(p1, ((p1[0] + p2[0]) / 2, (p1[1] + p2[1]) / 2), .5, .5, [FOLHA[0]] * 4)
        for x, y in ((-7, 2), (0, -3), (7, 1)):
            f = (topo[0] + x, topo[1] + y)
            for g in range(0, 360, 72):
                t.elipse(anda(f, g + 20, 2.4), 1.7, 1.7, FLOR)
            t.ponto(*f, OURO[3])
    # O forcado
    m = mistura(atq, (X - 16, 40), (X - 25, 47), (X - 27, 48))
    m = (m[0] + dx, m[1] + s)
    ang = mistura(atq, -118, -176 + balanca, -84)
    ponta, fim = anda(m, ang, mistura(atq, 21, 26, 11)), anda(m, ang + 180, mistura(atq, 30, 31, 33))
    fim = (fim[0], min(fim[1], Y - 1))
    t.membro(fim, ponta, 1.5, 1.5, MADEIRA)
    t.membro(anda(ponta, ang + 90, 7), anda(ponta, ang - 90, 7), 1.5, 1.5, FERRUGEM)
    for u in (-7, 0, 7):
        o = anda(ponta, ang + 90, u)
        t.membro(o, anda(o, ang, 13), 1.3, .5, LAMINA)
    t.elipse(ponta, 2.2, 2.2, COURO)
    t.tubo(bez(ombro_f, (ombro_f[0] - 6, ombro_f[1] + 5), (m[0] + 7, m[1] + 7), m, 12), 4.6, 2.8, RAIZ)
    garra((m[0] + 1, m[1]), -90, RAIZ)
    return t.fecha()


# ----------------------------------------------------- destreza: Aranha da Cripta
# Um novelo no lugar da barriga, e agulhas nas patas da frente.
CARAPACA = r4("1c1628", "382f48", "5e5272", "9686a4")
CARAPACA_T = r4("120e1b", "241e30", "3a3248", "584e68")
LA = r4("4a0e1e", "86202e", "c0403c", "f08058")
LA_CLARA = r4("6e5438", "b09064", "dcc494", "fff0cc")


def aranha(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    fase = 0 if passo is None else passo
    dx = mistura(atq, 6, 0, -9) + 6 * dor
    dy = .9 * s + mistura(atq, -3, 0, 2) + 3 * dor + (0 if passo is None else math.sin(passo * 2))
    ang = mistura(atq, 11, 0, -7) + 7 * dor

    def perna(o, pe, sobe, i, rampa):
        """Sobe até o joelho e desce até o chão."""
        if passo is not None:
            k = fase + i * math.pi
            pe = (pe[0] - 6 * math.sin(k), pe[1] - 5 * max(0, -math.cos(k)))
        j = (o[0] + (pe[0] - o[0]) * .72, sobe + dy)
        t.membro(o, j, 2.4, 2.2, rampa)
        t.elipse(j, 2.8, 2.8, rampa)
        t.membro(j, pe, 2.2, .6, rampa)
        for k in (.25, .5, .72):
            q = (j[0] + (pe[0] - j[0]) * k, j[1] + (pe[1] - j[1]) * k)
            t.pontos((q, (q[0], q[1] + 1)), rampa[0])

    with t.junto(dx, dy, ang, (X + 6, 58)):
        base = [t.p((X - 4 + i * 4, 53)) for i in range(4)]
    for i, (pe, alto) in enumerate(((-26, 36), (-6, 27), (38, 20), (60, 30))):
        perna(base[i], (X + pe, Y - 3), alto, i + 1, CARAPACA_T)
    with t.junto(dx, dy, ang, (X + 6, 58)):
        # O novelo
        c, r = (X + 27, 34), 20
        t.elipse(c, r, r * .94, LA)
        for g, voltas in ((-58, (-15, -11, -7, -3)), (28, (1, 5, 9, 13, 17)), (80, (8, 12, 16))):
            for d in voltas:
                o = anda(c, g + 90, d)
                u = math.sqrt(max(0, (r - 2) ** 2 - d * d))
                meio = anda(o, g + 90, 5)
                arco = bez(anda(o, g, -u), meio, meio, anda(o, g, u), 40)
                t.pontos([q for q in arco if math.hypot(q[0] - c[0], q[1] - c[1]) < r - 2], LA[0 if d % 2 else 1])
        for q in bez((c[0] - 10, c[1] - 15), (c[0] + 2, c[1] - 9), (c[0] + 5, c[1] + 4), (c[0] - 4, c[1] + 17), 26):
            t.elipse(q, 1.2, 1.2, LA_CLARA)
        for q in bez((c[0] + 6, c[1] - 18), (c[0] + 14, c[1] - 6), (c[0] + 14, c[1] + 4), (c[0] + 7, c[1] + 16), 26):
            t.elipse(q, 1.2, 1.2, LA_CLARA)
        # Um par de agulhas de osso espetado nele
        for g, l in ((158, 17), (196, 15)):
            o = anda(c, g, r - 4)
            f = anda(c, g, r + l - 6)
            t.membro(o, f, 1, 1, OSSO)
            t.elipse(f, 2, 2, CERA)
        # Tórax
        t.membro((X + 11, 47), (X - 2, 49), 9, 10, CARAPACA)
        for i in range(3):
            t.membro((X + 1 + i * 5, 41), (X + 3 + i * 5, 36 - i % 2 * 2), 1.4, .4, CARAPACA)
        ombros = [t.p((X - 4, 42)), t.p((X - 5, 56))]
        fio = t.p((X + 11, 27))
    for i, (pe, alto) in enumerate(((-3, 38), (26, 40), (50, 36))):
        perna((base[i][0], base[i][1] + 3), (X + pe, Y), alto, i, CARAPACA)
    # As agulhas: cruzam no ar e, no ataque, espetam uma depois da outra
    bate = 0 if passo is None else 2 * math.sin(passo)
    pontas = []
    for i, o in enumerate(ombros):
        m = mistura(atq, ((X - 18, 14), (X - 30, 22))[i], ((X - 32, 26), (X - 38, 40))[i], ((X - 34, 38), (X - 36, 52))[i])
        m = (m[0] + dx * .6, m[1] + s * (1.6 if i else -1.6) + bate * (1 if i else -1))
        g = mistura(atq, (-122, -98)[i], (-24, -128)[i], (-66, -84)[i])
        j = mistura(atq, ((X - 6, 24), (X - 20, 34))[i], ((X - 20, 30), (X - 28, 50))[i], ((X - 20, 30), (X - 26, 47))[i])
        j = (j[0] + dx, j[1] + dy)
        p, f = anda(m, g, mistura(atq, 21, 21, 17)), anda(m, g + 180, 11)
        t.membro(f, p, 1.3, .5, LAMINA)
        t.elipse(f, 2.2, 2.2, OURO)
        rampa = CARAPACA if i else CARAPACA_T
        t.membro(o, j, 2.8, 2.4, rampa)
        t.elipse(j, 3, 3, rampa)
        t.membro(j, m, 2.4, 1.6, rampa)
        t.elipse(m, 2, 2, rampa)
        pontas.append(f)
    # A cabeça fica à frente das patas
    with t.junto(dx, dy, ang, (X + 6, 58)):
        h = (X - 14, 49)
        t.elipse(h, 11, 10, CARAPACA)
        abre = 2 + s + 4 * max(abs(atq), dor)
        for lado in (-1, 1):
            o = (h[0] - 4 + lado * 3, h[1] + 6)
            k = (o[0] - 3 + lado * abre * .5, o[1] + 6)
            t.membro(o, k, 2.6, 2, CARAPACA)
            t.membro(k, (k[0] - 1 - lado * 2, k[1] + 7), 1.6, .4, OSSO)
        for x, y, r2 in ((-6, 0, 3), (2, -1, 3.2), (-8, -5, 1.7), (-3, -7, 1.9), (3, -7, 1.7), (7, -4, 1.4)):
            t.elipse((h[0] + x, h[1] + y), r2, r2, FUNDO)
            if dor < 1:
                t.elipse((h[0] + x, h[1] + y), r2 * .62, r2 * .62, BRASA if r2 > 2 else CERA)
    # O fio vai do novelo à agulha de cima
    f = pontas[0]
    t.pontos(bez(fio, (fio[0] - 6, fio[1] - 13), (f[0] + 12, f[1] - 9), f, 60), LA[2])
    return t.fecha()


# --------------------------------------------------------- estamina: Troll da Ponte
# Ninguém passa por ele. Nas costas, num cesto, vai quem ele protege.
TROLL = r4("1f3440", "355860", "5a8a86", "9cc4ac")
TROLL_T = r4("172631", "284349", "426a68", "6a9486")
VIME = r4("4a2c1c", "80552e", "b88848", "e8c480")
MANTA = r4("2c2450", "4a3c80", "7466b0", "b0a4e0")


def troll(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    a, b = passada(passo, 7, 4), passada(None if passo is None else passo + math.pi, 7, 4)
    balanca = 0 if passo is None else math.sin(passo)
    dx = mistura(atq, 5, 0, -7) + 6 * dor
    corpo = dict(dx=dx, dy=.7 * s + (0 if passo is None else abs(math.cos(passo)) - 1),
                 ang=mistura(atq, 8, 0, -12) + 10 * dor + 2 * balanca, eixo=(X + 6, 60))
    with t.junto(**corpo):
        ombro_t, ombro_f = t.p((X + 14, 35)), t.p((X - 5, 43))
        qt, qf = t.p((X + 13, 60)), t.p((X - 2, 61))
        # O cesto, com o filhote que espia
        with t.junto(ang=-3 * balanca - 6 * dor, eixo=(X + 22, 44)):
            espia = 1.2 * s + mistura(atq, 6, 0, 1) + 7 * dor
            f = (X + 29, 9 + espia)
            for lado in (-1, 1):
                t.poligono([(f[0] + lado * 6, f[1] - 3), (f[0] + lado * 15, f[1] - 6), (f[0] + lado * 7, f[1] + 4)], TROLL, .4)
            t.elipse(f, 8.6, 8, TROLL)
            for i in range(3):
                t.membro((f[0] - 1 + i * 2, f[1] - 7), (f[0] - 3 + i * 4, f[1] - 12 + i % 2), .9, .4, MUSGO)
            for ex in (-4.6, 2):
                t.elipse((f[0] + ex, f[1]), 2.3, 2.5, OSSO)
                t.pontos(((f[0] + ex - 1, f[1]), (f[0] + ex - 1, f[1] + 1)), CONTORNO)
            t.elipse((f[0] - 2, f[1] + 3.4), 2, 1.5, TROLL)
            t.poligono([(X + 14, 17), (X + 43, 15), (X + 45, 24), (X + 13, 26)], MANTA, .4)
            for i in range(4):
                t.elipse((X + 17 + i * 8, 18 + i % 2), 4.4, 3.2, MANTA)
            t.poligono([(X + 13, 22), (X + 45, 20), (X + 40, 50), (X + 17, 52)], VIME, .1)
            t.poligono([(X + 34, 21), (X + 45, 20), (X + 40, 50), (X + 32, 51)], VIME, -.6)
            for l in range(7):
                y = 26 + l * 4
                for x in range(X + 14 + l // 2, X + 44 - l // 2):
                    t.ponto(x, y, VIME[0])
                    if (x + l * 3) % 6 < 3:
                        t.ponto(x, y - 2, VIME[3 if x < X + 30 else 2])
            t.membro((X + 12, 22), (X + 46, 20), 2, 2, VIME)
    # Braço de trás, que apoia o cesto
    m2 = (X + 31 + dx, 54 + s)
    dobra(t, ombro_t, m2, (14, 14), (6, 5, 4), TROLL_T, -1)
    for q, pe, sobe, rampa in ((qt, X + 18 - b[0], b[1], TROLL_T), (qf, X - 8 - a[0] - 5 * max(0, atq), a[1], TROLL)):
        p = (pe, Y - 4 - sobe)
        dobra(t, q, p, (8, 8), (7, 5.6, 4.6), rampa, 1)
        t.membro((p[0] + 2, p[1] + 1), (p[0] - 7, p[1] + 1.4), 3.4, 3, rampa)
        for i in range(3):
            t.elipse((p[0] - 9 + i * 2.4, p[1] + 2.6), 1.3, 1.3, OSSO)
    with t.junto(**corpo):
        t.elipse((X + 8, 50), 17, 14, TROLL)
        t.membro((X + 9, 40), (X + 2, 36), 15, 14, TROLL)
        t.elipse((X - 1, 51), 9, 9, TROLL)
        t.pontos(((X - 6, 54), (X - 5, 55)), TROLL[0])
        trapos(t, (X - 10, 59), (X + 24, 58), 11, 7, COURO, .1, 4, -balanca)
        t.membro((X - 9, 59), (X + 24, 57), 2, 2, MADEIRA)
        # As faixas que prendem o cesto
        for o, f in (((X + 15, 25), (X - 9, 46)), ((X + 20, 40), (X - 9, 47))):
            t.membro(o, f, 2.4, 2.4, MANTA)
        t.elipse((X - 9, 46), 3.4, 3.4, MANTA)
        t.membro((X - 9, 48), (X - 11, 55), 1.8, .8, MANTA)
        t.membro((X - 8, 48), (X - 6, 54), 1.8, .8, MANTA)
        # Cabeça baixa, de nariz enorme e presas
        c = (X - 10, 21)
        t.poligono([(c[0] + 6, c[1] - 4), (c[0] + 21, c[1] - 11 + s), (c[0] + 11, c[1] + 5)], TROLL, .1)
        t.elipse(c, 11, 10, TROLL)
        fala = 1.4 + 3 * max(abs(atq), dor)
        t.poligono([(c[0] - 11, c[1] + 5), (c[0] + 4, c[1] + 5), (c[0] + 3, c[1] + 7 + fala), (c[0] - 9, c[1] + 7 + fala)], FUNDO)
        t.membro((c[0] + 3, c[1] + 8 + fala), (c[0] - 9, c[1] + 8 + fala), 3.4, 2.6, TROLL)
        for x, h in ((-10, 6), (-1, 5)):
            t.poligono([(c[0] + x - 1.6, c[1] + 8 + fala), (c[0] + x + 1.8, c[1] + 8 + fala), (c[0] + x - .6, c[1] + 8 + fala - h)], OSSO,
                       .9)
        for ex in (-7, 2):
            t.elipse((c[0] + ex, c[1] - 3), 2.4, 2, FUNDO)
            if dor < 1:
                t.pontos(((c[0] + ex, c[1] - 3), (c[0] + ex - 1, c[1] - 3)), BRASA[2])
        t.membro((c[0] - 11, c[1] - 6), (c[0] + 5, c[1] - 6), 2, 2.2, TROLL)
        t.tubo([(c[0] - 4, c[1] - 3), (c[0] - 11, c[1] + 1), (c[0] - 14, c[1] + 6)], 3, 3.6, TROLL)
        t.pontos(((c[0] - 15, c[1] + 8), (c[0] - 12, c[1] + 8)), CONTORNO)
        for i in range(7):
            o = (c[0] - 6 + i * 2.6, c[1] - 9 + abs(i - 2) * .7)
            t.membro(o, (o[0] + 4 + i * .6, o[1] - 5 + i * 1.7), 1.7, .5, MUSGO)
    # A clava: um esteio da ponte, com guizos na ponta
    m = mistura(atq, (X - 26, 24), (X - 28, 56), (X - 29, 52))
    m = (m[0] + dx, m[1] + s + balanca)
    ang = mistura(atq, 172, -156 + 2 * s, -66)
    fim, topo = anda(m, ang + 180, 8), anda(m, ang, mistura(atq, 21, 25, 16))
    t.membro(fim, topo, 2, 3, MADEIRA)
    t.elipse(topo, 8, 8, MADEIRA)
    t.membro(anda(topo, ang + 90, 7.4), anda(topo, ang - 90, 7.4), 1.8, 1.8, FERRUGEM)
    for g in (-58, 0, 58):
        q = anda(topo, ang + g, 8.6)
        t.elipse(q, 2.7, 2.7, OURO)
        t.pontos((q, (q[0], q[1] + 1)), CONTORNO)
    dobra(t, ombro_f, m, (15, 14), (7.4, 6, 4.6), TROLL, 1)
    t.elipse(m, 4.6, 4.6, TROLL)
    for i in range(3):
        t.membro((m[0] + 1, m[1] - 2.6 + i * 2.6), (m[0] - 4, m[1] - 2.4 + i * 2.6), 1.4, 1, TROLL)
    return t.fecha()


# ------------------------------------------------------ inteligência: Rei Esquecido
# A cruz na coroa, o manto de duas cores e a base torneada de uma peça de xadrez.
MARFIM = r4("6c5a4c", "a89478", "dcc8a0", "fff4d8")
EBANO = r4("120f1a", "231d30", "3c344c", "62587a")


def rei(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    onda = 0 if passo is None else math.sin(passo)
    dx = mistura(atq, 5, 0, -8) + 5 * dor
    desliza = 0 if passo is None else -2 * abs(onda)
    ang = mistura(atq, 7, 0, -10) + 10 * dor + 3 * onda
    v = 1.5 * s + 3 * onda + mistura(atq, -3, 0, 6)
    corpo = dict(dx=dx, dy=.6 * s + desliza, ang=ang, eixo=(X + 5, 66))

    def xadrez(canto, u, w, nu, nw, claro, escuro, luz):
        """Casas de um tabuleiro entre dois lados que se abrem."""
        for i in range(nu):
            for k in range(nw):
                q = [tuple(canto[e] + u(k + b)[e] * (i + a) / nu + w(k + b)[e] for e in (0, 1))
                     for a, b in ((0, 0), (1, 0), (1, 1), (0, 1))]
                t.poligono(q, claro if (i + k) % 2 else escuro, luz)

    # A base, que desliza no chão
    with t.junto(dx=dx * .5, dy=desliza * .4):
        for y, l, r in ((73, 21, 5), (67, 17, 3), (63, 13, 3.4)):
            t.elipse((X + 5, y), l, r, MARFIM)
        t.membro((X - 14, 75), (X + 24, 75), 2.4, 2.4, MARFIM)
    with t.junto(**corpo):
        # Manto xadrez, aberto atrás
        t.poligono([(X + 2, 24), (X + 15, 24), (X + 37 + v, 66), (X + 24 + v, 70), (X + 6, 60)], EBANO, .1)
        xadrez((X + 5, 25), lambda k: (10 + k * 3.4, 0), lambda k: (k * 1.6 + v * k / 6, k * 7), 4, 6, MARFIM, EBANO, .1)
        trapos(t, (X + 13 + v, 66), (X + 45 + v, 66), 9, 7, EBANO, .4, 3, v * .4)
        ombro_t = t.p((X + 15, 31))
        # Túnica escura, fina na cintura
        t.poligono([(X - 6, 27), (X + 14, 27), (X + 11, 44), (X + 18, 63), (X - 9, 63), (X - 3, 44)], TRAPO, .4)
        t.poligono([(X + 7, 27), (X + 14, 27), (X + 11, 44), (X + 18, 63), (X + 9, 63)], TRAPO, -.6)
        t.membro((X - 3, 45), (X + 11, 44), 2, 2, OURO)
        t.membro((X + 1, 46), (X - 1, 62), 1.8, 1.8, OURO)
    # Braço de trás: na mão, um peão
    m2 = mistura(atq, (X + 26, 34), (X + 27, 45 + s), (X + 28, 40))
    m2 = (m2[0] + dx, m2[1])
    dobra(t, ombro_t, m2, (11, 11), (5, 4, 3), EBANO, -1)
    for y, r in ((0, 4.4), (-3, 3), (-6, 2.2), (-9, 3)):
        t.elipse((m2[0] + 3, m2[1] - 5 + y), r, r * (.55 if y > -9 else 1), CERA)
    t.elipse(m2, 2.8, 2.8, PALIDO)
    for i in range(3):
        t.membro((m2[0], m2[1] - 2 + i * 2), (m2[0] + 5, m2[1] - 2.6 + i * 2), .9, .6, PALIDO)
    with t.junto(**corpo):
        # Gola de arminho
        for i in range(7):
            t.elipse((X - 9 + i * 4.4, 30 + math.sin(i / 6 * math.pi) * 4), 4.6, 4.4, MARFIM)
        t.pontos([(X - 8 + i * 4.4 + u, 32 + math.sin(i / 6 * math.pi) * 4 + u) for i in range(7) for u in (0, 1)], EBANO[1])
        # Rosto seco, com a barba comprida
        c = (X - 1, 18)
        t.elipse((c[0] + 3, c[1] + 1), 9, 9.4, MARFIM)
        t.elipse(c, 8, 8.4, PALIDO)
        fala = 2.4 * max(abs(atq), dor)
        for i in range(6):
            o = (c[0] - 6 + i * 2.4, c[1] + 5)
            t.membro(o, (o[0] - 1 + v * .4 - i * .5, c[1] + 19 - abs(i - 2) * 1.8 + fala), 2.4, .5, MARFIM)
        t.elipse((c[0] - 4, c[1] + 6 + fala * .4), 2.4, .8 + fala * .6, FUNDO)
        t.membro((c[0] - 8, c[1] + 4), (c[0] + 2, c[1] + 4), 1.4, 1.6, MARFIM)
        t.membro((c[0] - 5, c[1] - 1), (c[0] - 9, c[1] + 2), 1.4, 1.2, PALIDO)
        for ex in (-6, 0):
            t.elipse((c[0] + ex, c[1] - 1), 2.3, 2.3, FUNDO)
            if dor < 1:
                t.pontos(((c[0] + ex, c[1] - 1), (c[0] + ex - 1, c[1] - 1)), BRASA[2])
        # A coroa alta, com a cruz
        t.poligono([(c[0] - 8, c[1] - 5), (c[0] + 10, c[1] - 6), (c[0] + 13, c[1] - 17), (c[0] + 1, c[1] - 20), (c[0] - 11, c[1] - 15)],
                   OURO, .4)
        t.poligono([(c[0] + 4, c[1] - 6), (c[0] + 10, c[1] - 6), (c[0] + 13, c[1] - 17), (c[0] + 5, c[1] - 19)], OURO, -.6)
        t.membro((c[0] - 8, c[1] - 6), (c[0] + 10, c[1] - 7), 1.8, 1.8, OURO)
        for x in (-5, 1, 7):
            t.elipse((c[0] + x, c[1] - 11), 1.6, 2, CERA if x == 1 else EBANO)
        t.membro((c[0] + 1, c[1] - 20), (c[0] + 1, c[1] - 28), 1.4, 1.4, OURO)
        t.membro((c[0] - 2, c[1] - 25), (c[0] + 4, c[1] - 25), 1.3, 1.3, OURO)
        ombro_f = t.p((X - 7, 33))
    # A espada grande, que anda reto e corta de lado
    m = mistura(atq, (X - 14, 26), (X - 24, 45), (X - 27, 44))
    m = (m[0] + dx, m[1] + s)
    ang = mistura(atq, 148, -170 + 2 * s, -70)
    p = anda(m, ang, 4)
    ponta = anda(m, ang, mistura(atq, 37, 40, 27))
    t.membro(anda(m, ang + 180, 7), p, 1.5, 1.5, COURO)
    t.elipse(anda(m, ang + 180, 8), 2.4, 2.4, OURO)
    t.membro(p, ponta, 3, 2.4, LAMINA)
    t.membro(ponta, anda(ponta, ang, 5), 2.4, .3, LAMINA)
    t.membro(p, anda(p, ang, 22), .5, .5, [LAMINA[0]] * 4)
    t.membro(anda(p, ang + 90, 7), anda(p, ang - 90, 7), 1.6, 1.6, OURO)
    dobra(t, ombro_f, m, (13, 12), (5.6, 4.8, 3.4), EBANO, 1)
    t.elipse(ombro_f, 5.6, 5, EBANO)
    t.elipse(m, 3, 3, PALIDO)
    for i in range(3):
        t.membro((m[0] + 1, m[1] - 2 + i * 2), (m[0] - 3, m[1] - 2 + i * 2), 1, .7, PALIDO)
    return t.fecha()


MONSTROS = {
    "mandragora": mandragora,
    "aranha": aranha,
    "troll": troll,
    "rei": rei,
}


def gerar():
    for nome, desenho in MONSTROS.items():
        folha(quadros(desenho), f"{nome}.png")

