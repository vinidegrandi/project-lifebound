"""Os monstros da casa, dos estudos e dos hábitos. As convenções estão em monstro_base.py."""
import math
import random

from boss_base import bez
from gerar_arte import CONTORNO, COURO, OSSO, OURO, Tela, anda, cor, folha
from monstro_base import (AZUL, BRASA, CARNE, CERA, FERRUGEM, FERRUGEM_T, FUNDO, LAMINA, MADEIRA, PALIDO, PERGAMINHO,
                          TRAPO, VERDE, X, Y, Boneco, carta, caveira, chama, dobra, livro, mistura, passada, quadros, r4,
                          trapos)


# --------------------------------------------------------- procurar emprego: Mímico
# Cartas lacradas presas nos dentes e um molho de chaves que não abrem nada.
def mimico(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    a, b = passada(passo, 6, 4), passada(None if passo is None else passo + math.pi, 6, 4)
    balanca = 0 if passo is None else math.sin(passo)
    dx = mistura(atq, 5, 0, -9) + 6 * dor
    corpo = dict(dx=dx, dy=.6 * s + mistura(atq, 2, 0, -1), ang=mistura(atq, 5, 0, -9) + 8 * dor + 3 * balanca,
                 eixo=(X + 3, 66))

    def braco(o, c, m, r):
        t.membro(o, c, r, r * .8, PALIDO)
        t.membro(c, m, r * .8, r * .7, PALIDO)
        t.elipse(c, r, r, PALIDO)
        for g in (-70, -38, -8, 26):
            k = anda(m, g, 6)
            t.membro(m, k, 1.5, 1.2, PALIDO)
            t.membro(k, anda(k, g * .4, 4), 1.2, .4, OSSO)

    with t.junto(**corpo):
        ombro_t, ombro_f = t.p((X + 22, 52)), t.p((X - 18, 55))
        qt, qf = t.p((X + 14, 62)), t.p((X - 8, 62))
    braco(ombro_t, mistura(atq, (X + 38, 20), (X + 40, 33 + s), (X + 36, 36)),
          mistura(atq, (X + 24, 6), (X + 43 - 4 * balanca, Y - 9), (X + 38, Y - 12)), 3.4)
    for q, pe, sobe in ((qt, X + 16 - b[0], b[1]), (qf, X - 10 - a[0] - 4 * max(0, atq), a[1])):
        dobra(t, q, (pe, Y - 2 - sobe), (8, 8), (3.4, 2.6, 2.2), PALIDO, -1)
        t.membro((pe, Y - 1 - sobe), (pe - 6, Y - .6 - sobe), 2, 1.4, PALIDO)
    x0, x1, base = X - 20, X + 26, 65
    abre = mistura(atq, 5, .8 * s, 1) + 2 * dor
    with t.junto(**corpo):
        t.poligono([(x1, 45), (x1 + 8, 41), (x1 + 8, base - 6), (x1, base)], MADEIRA, -.6)
        t.poligono([(x0, 45), (x1, 45), (x1, base), (x0, base)], MADEIRA, .4)
        for y in (51, 57):
            for x in range(x0 + 1, x1):
                t.ponto(x, y, MADEIRA[1])
                if (x * 7 + y) % 11 < 3:
                    t.ponto(x, y + 2, MADEIRA[1])
        # A tampa, com o céu da boca dentro
        with t.junto(dy=-abre):
            t.poligono([(x0 - 2, 34), (x0 + 1, 12), (x0 + 12, 4), (x1 + 2, 6), (x1 + 11, 15), (x1 + 9, 44 + abre),
                        (x1, 45 + abre), (x0, 44 + abre)], MADEIRA, .1)
            t.poligono([(x0 + 2, 34), (x0 + 5, 17), (x0 + 14, 9), (x1 - 2, 10), (x1 + 4, 17), (x1 + 2, 44 + abre),
                        (x0 + 1, 46 + abre)], CARNE, -.6)
            t.poligono([(x0 + 7, 34), (x0 + 10, 20), (x0 + 16, 14), (x1 - 5, 15), (x1 - 1, 21), (x1 - 3, 40)], CARNE, 0)
            for i in range(4):
                t.membro((x0 + 13, 20 + i * 5), (x1 - 6, 20 + i * 5), .5, .5, [CARNE[0]] * 4)
            quina = [(x0 - 1, 33), (x0 + 1, 12), (x0 + 12, 4), (x1 + 2, 6), (x1 + 11, 15), (x1 + 9, 40 + abre)]
            for p, q in zip(quina, quina[1:]):
                t.membro(p, q, 2, 2, FERRUGEM)
            for p in quina[1:-1]:
                t.elipse(p, 2.2, 2.2, OURO)
            for ex, r in ((X - 5, 2.6), (X + 9, 3), (X + 2, 1.6)):
                ey = 24 if r > 2 else 17
                t.elipse((ex, ey), r + 1.2, r + .8, FUNDO)
                if dor < 1:
                    t.elipse((ex, ey), r, r * .8, BRASA)
                    t.pontos(((ex - 1, ey), (ex - 1, ey - 1)), CONTORNO)
                else:
                    t.membro((ex - r, ey), (ex + r, ey), .5, .5, [BRASA[1]] * 4)
            sorte = random.Random(6)
            for i in range(8):
                x = x0 + 4 + i * 5.7
                h = sorte.uniform(8, 13) if i not in (0, 7) else 7
                t.poligono([(x - 2.4, 31 + i % 2), (x + 2.4, 31 + i % 2), (x - .6, 31 + h)], OSSO, .4 if i % 2 else .9)
        for i in range(8):
            x = x0 + 3 + i * 5.7
            h = sorte.uniform(8, 12)
            t.poligono([(x - 2.4, 46), (x + 2.4, 46), (x + .6, 46 - h)], OSSO, .9 if i % 2 else .4)
        # Ferragens e fechadura
        t.membro((x0, 46), (x1, 46), 1.6, 1.6, FERRUGEM)
        t.membro((x0 + 1, base - 1), (x1 - 1, base - 1), 1.6, 1.6, FERRUGEM)
        for x in (x0 + 1, x1 - 1):
            t.membro((x, 46), (x, base - 1), 1.8, 1.8, FERRUGEM)
            t.elipse((x, 47), 2, 2, OURO)
            t.elipse((x, base - 2), 2, 2, OURO)
        t.poligono([(X + 1, 47), (X + 11, 47), (X + 10, 56), (X + 6, 59), (X + 2, 56)], OURO, .4)
        t.elipse((X + 6, 51), 1.6, 1.6, FUNDO)
        t.membro((X + 6, 51), (X + 6, 55), .7, .9, FUNDO)
        # Língua: pende até o chão e, no ataque, estala para a frente
        o = (X + 6, 46)
        p1, p2 = mistura(atq, (X - 8, 36), (X - 14, 40), (X - 16, 38)), mistura(atq, (X - 24, 40), (X - 31, 47), (X - 32, 46))
        p3 = mistura(atq, (X - 26, 52), (X - 25, 62), (X - 33, 34))
        q1, q2 = mistura(atq, (X - 28, 62), (X - 23, 72), (X - 38, 27)), mistura(atq, (X - 20, 66), (X - 32, 76), (X - 42, 38))
        q3 = mistura(atq, (X - 16, 58), (X - 40, 70 - 2 * s), (X - 38, 46))
        lingua = bez(o, p1, p2, p3, 14) + bez(p3, q1, q2, q3, 10)[1:]
        t.tubo(lingua, 5.4, 1.6, CARNE, 4.4)
        t.pontos([(x, y - .6) for x, y in lingua[2:20]], CARNE[1])
        carta(t, (X - 3, 41), -12, 8, 5)
        carta(t, (X + 19, 37 - abre * .5), 24, 6, 4, False)
    m = mistura(atq, (X - 26, 12), (X - 40 - 5 * balanca, 58 + s), (X - 52, 52))
    braco(ombro_f, mistura(atq, (X - 38, 30), (X - 36, 40), (X - 38, 34)), m, 3.4)
    # O molho de chaves
    o = (m[0] - 5, m[1] + 8)
    o = (max(X - 56, o[0]), o[1])
    t.pontos([anda(o, g, 4.6) for g in range(0, 360, 20)], OURO[2])
    gira = 3 * s + 14 * balanca + 30 * atq
    for g in (-32, 2, 34):
        k = anda(o, g + gira, 4.6)
        f = anda(k, g * .5 + gira, 9)
        t.membro(k, f, .8, .8, OURO)
        t.membro(f, anda(f, g * .5 + gira + 90, 2.4), .8, .6, OURO)
    return t.fecha()


# ----------------------------------------------- cuidar da casa: Bruxa do Pântano
# Uma vassoura, um caldeirão que espuma e um avental sujo.
BREU = r4("16181f", "2a2e33", "464c48", "6e7664")
CAPUZ = r4("1c1f16", "363c26", "565e38", "868c50")
VERRUGA = r4("3a4a2e", "647a42", "93a85c", "c8d48c")
PALHA = r4("4a3018", "84602c", "bc9648", "e8cc7c")
ESPUMA = r4("6aa88c", "a8dcb8", "dcf8dc", "ffffff")


def bruxa(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    a, b = passada(passo, 6, 3), passada(None if passo is None else passo + math.pi, 6, 3)
    balanca = s * 2 + (0 if passo is None else 5 * math.sin(passo)) - 5 * atq
    dx = mistura(atq, 5, 0, -7) + 5 * dor
    corpo = dict(dx=dx, dy=.7 * s + (0 if passo is None else abs(math.cos(passo)) - 1),
                 ang=mistura(atq, 9, 0, -12) + 12 * dor + s, eixo=(X + 6, 58))
    # Pés com sapatos pontudos
    for pe, sobe in ((X + 14 - b[0], b[1]), (X - 4 - a[0] - 5 * max(0, atq), a[1])):
        t.membro((pe + 1, Y - 9 - sobe), (pe, Y - 2 - sobe), 2.4, 2.4, PALIDO)
        t.membro((pe + 1, Y - 2 - sobe), (pe - 7, Y - 2 - sobe), 2.4, 1.6, BREU)
        t.membro((pe - 7, Y - 2 - sobe), (pe - 10, Y - 5 - sobe), 1.4, .5, BREU)
    with t.junto(**corpo):
        ombro_t = t.p((X + 9, 32))
        # Saia remendada
        t.poligono([(X - 5, 40), (X + 14, 38), (X + 24, 66), (X - 12, 66)], BREU, .1)
        trapos(t, (X - 13, 65), (X + 25, 65), 9, 9, BREU, .4, 2, -balanca * .3)
        t.poligono([(X + 8, 42), (X + 14, 38), (X + 24, 66), (X + 14, 69)], BREU, -.6)
        for x, y, r in ((X + 6, 52, TRAPO), (X + 14, 58, CAPUZ)):
            t.poligono([(x, y), (x + 7, y - 1), (x + 8, y + 6), (x + 1, y + 7)], r, .4)
            t.pontos([(x + i, y - 1) for i in (0, 3, 6)], PERGAMINHO[2])
    # Braço de trás segura o caldeirão pela alça
    m2 = (ombro_t[0] + 13 + balanca * .5, ombro_t[1] + 13)
    dobra(t, ombro_t, m2, (11, 11), (5, 4.4, 2.4), BREU, 1)
    t.elipse(m2, 2.6, 2.6, VERRUGA)
    k = (m2[0] + 3 - balanca * .6, m2[1] + 18)
    for lado in (-9, 9):
        t.membro((m2[0], m2[1] + 1), (k[0] + lado, k[1] - 5), .8, .8, FERRUGEM)
    t.elipse(k, 11, 9.4, FERRUGEM)
    t.membro((k[0] - 9, k[1] - 6), (k[0] + 9, k[1] - 6), 2, 2, FERRUGEM)
    for i, (x, y, r) in enumerate(((-6, -9, 3.4), (0, -10, 4), (6, -9, 3), (-3, -12, 2.6), (3, -13, 2))):
        t.elipse((k[0] + x, k[1] + y + math.sin(i * 2 + s * 1.5)), r, r, ESPUMA)
    t.tubo([(k[0] - 7, k[1] - 7), (k[0] - 9, k[1] - 2), (k[0] - 8, k[1] + 3)], 2, 1.2, ESPUMA)
    for i, (x, y) in enumerate(((-8, -18), (4, -21), (9, -15))):
        t.elipse((k[0] + x, k[1] + y - 2 * s * (1 if i % 2 else -1)), 1.5, 1.5, ESPUMA)
    for x in (-6, 6):
        t.membro((k[0] + x, k[1] + 7), (k[0] + x * 1.2, k[1] + 11), 1.6, 1, FERRUGEM)
    with t.junto(**corpo):
        # Corpo corcunda, xale e avental
        t.membro((X + 5, 42), (X + 5, 31), 9, 11, BREU)
        t.poligono([(X - 7, 42), (X + 6, 42), (X + 8, 62), (X - 9, 62)], PERGAMINHO, .4)
        for x, y in ((X - 4, 50), (X - 3, 51), (X - 4, 51), (X + 2, 56), (X + 3, 56), (X - 1, 46), (X + 3, 48)):
            t.ponto(x, y, PERGAMINHO[1])
        t.membro((X - 8, 42), (X + 14, 40), 1.6, 1.6, COURO)
        for i, x in enumerate((X - 5, X + 11)):
            t.elipse((x, 45), 2, 2.6, CERA if i else VERDE)
        t.elipse((X + 7, 26), 11, 9, CAPUZ)
        t.poligono([(X - 7, 25), (X + 16, 22), (X + 20, 37), (X + 4, 41), (X - 9, 36)], CAPUZ, .4)
        trapos(t, (X - 9, 35), (X + 19, 36), 8, 7, CAPUZ, .4, 7, -balanca * .3)
        # Cabeça: nariz de gancho, queixo pontudo e cabelo de musgo
        c = (X - 8, 20)
        for i in range(6):
            t.membro((c[0] + 5, c[1] - 3 + i), (c[0] + 6 + i * 1.6 - balanca * .4, c[1] + 14 + i % 2 * 4), 1.8, .5, PALIDO)
        t.elipse(c, 7.4, 8, VERRUGA)
        fala = 1 + 2 * max(abs(atq), dor)
        t.membro((c[0] - 2, c[1] + 5 + fala * .6), (c[0] - 9, c[1] + 9 + fala), 2.6, 1, VERRUGA)
        t.poligono([(c[0] - 8, c[1] + 4), (c[0] - 1, c[1] + 4), (c[0] - 1, c[1] + 5 + fala), (c[0] - 7, c[1] + 6 + fala)], FUNDO)
        t.ponto(c[0] - 5, c[1] + 4, OSSO[3])
        t.tubo([(c[0] - 6, c[1] - 1), (c[0] - 12, c[1] + 0), (c[0] - 14, c[1] + 5)], 2.4, 1, VERRUGA)
        t.ponto(c[0] - 10, c[1], CERA[1])
        t.membro((c[0] - 8, c[1] - 3), (c[0] - 1, c[1] - 4), 1.5, 1.2, FUNDO)
        if dor < 1:
            t.pontos(((c[0] - 6, c[1] - 3), (c[0] - 5, c[1] - 3), (c[0] - 2, c[1] - 4)), VERDE[2])
        # Chapéu amassado
        t.poligono([(c[0] - 6, c[1] - 6), (c[0] + 9, c[1] - 7), (c[0] + 9, c[1] - 17), (c[0] + 18, c[1] - 21 + s),
                    (c[0] + 11, c[1] - 24), (c[0] + 1, c[1] - 19)], BREU, .4)
        t.poligono([(c[0] + 4, c[1] - 7), (c[0] + 9, c[1] - 7), (c[0] + 9, c[1] - 17), (c[0] + 18, c[1] - 21 + s),
                    (c[0] + 7, c[1] - 18)], BREU, -.6)
        t.membro((c[0] - 13, c[1] - 4), (c[0] + 16, c[1] - 6), 1.8, 1.8, BREU)
        t.membro((c[0] - 5, c[1] - 8), (c[0] + 9, c[1] - 9), 1.3, 1.3, TRAPO)
        caveira(t, (c[0], c[1] - 9), 2.2)
        ombro = t.p((X - 1, 35))
    # A vassoura: em pé, vira aríete na hora de bater
    m = mistura(atq, (X + 2, 30), (X - 29, 45), (X - 25, 43))
    m = (m[0] + dx, m[1] + .7 * s)
    ang = mistura(atq, 128, 184 + balanca, 262)
    alto, baixo = anda(m, ang, mistura(atq, 17, 23, 14)), anda(m, ang + 180, mistura(atq, 26, 33, 34))
    baixo = (baixo[0], min(baixo[1], Y - 1))
    t.membro(baixo, alto, 1.4, 1.4, MADEIRA)
    for i in range(7):
        g = ang + (i - 3) * 9
        t.membro(alto, anda(alto, g, 19 - abs(i - 3) * 1.8), 2.2, .7, PALHA)
    for d in (1, 5):
        p = anda(alto, ang, d)
        t.membro(anda(p, ang + 90, 2.6 + d * .3), anda(p, ang - 90, 2.6 + d * .3), 1, 1, COURO)
    dobra(t, ombro, m, (15, 15), (5, 4.6, 2.6), BREU, -1)
    t.elipse(m, 2.6, 2.6, VERRUGA)
    for i in range(3):
        t.membro((m[0] + 1, m[1] - 2 + i * 2), (m[0] - 3, m[1] - 2 + i * 2), .9, .6, VERRUGA)
    return t.fecha()


# --------------------------------------------------------------- estudar: Necromante
# Lê até tarde: velas derretendo na coroa e um livro aberto que flutua.
ROXO = r4("150f22", "2a1d3c", "46305a", "6e5084")
ROXO_T = r4("0f0b19", "1d152b", "302240", "4a3860")


def necromante(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    onda = 0 if passo is None else math.sin(passo)
    v = 1.5 * s + 4 * onda + mistura(atq, -4, 0, 8)
    dx = mistura(atq, 1, 0, -7) + 2 * dor
    corpo = dict(dx=dx, dy=.7 * s - abs(onda) * 1.5, ang=mistura(atq, 5, 0, -10) + 8 * dor, eixo=(X + 4, 62))
    with t.junto(**corpo):
        t.poligono([(X - 7, 22), (X + 11, 20), (X + 21, 44), (X + 28 + v * .4, 66), (X - 16 + v * .4, 66), (X - 11, 40)], ROXO, .1)
        trapos(t, (X - 17 + v * .4, 64), (X + 29 + v * .4, 64), 14, 8, ROXO, .4, 2, v * .4)
        t.poligono([(X + 6, 24), (X + 13, 24), (X + 26 + v * .4, 66), (X + 14, 72), (X + 9, 48)], ROXO, -.6)
        for x, b in ((X - 5, X - 10), (X + 2, X + 1)):
            t.membro((x, 44), (b + v * .4, 68), .7, .7, [ROXO[0]] * 4)
        t.poligono([(X - 6, 28), (X + 1, 28), (X + 1, 62), (X - 3, 67), (X - 8, 62)], TRAPO, .4)
        for i in range(4):
            y = 35 + i * 7
            runa = ((0, 0), (-1, 1), (1, 1), (0, 2), (0, 3)) if i % 2 else ((-1, 0), (0, 0), (1, 1), (0, 2), (-1, 3))
            t.pontos([(X - 3 - i * .3 + u, y + w) for u, w in runa], OURO[2])
        t.membro((X - 11, 45), (X + 17, 44), 1.4, 1.4, COURO)
        for x in (X - 9, X + 7, X + 13):
            caveira(t, (x, 48))
        # Braço de trás, com o livro
        ergue = 1.6 * s + mistura(atq, -3, 0, 3)
        t.poligono([(X + 8, 24), (X + 14, 34), (X + 33, 30 + ergue), (X + 35, 21 + ergue), (X + 26, 22)], ROXO_T, .4)
        trapos(t, (X + 18, 31), (X + 35, 27 + ergue), 13, 3, ROXO_T, .1, 5, v * .3)
        mao = (X + 36, 21 + ergue)
        for g in (150, 175, 200, 115):
            t.membro(mao, anda(mao, g, 6), 1.2, .6, OSSO)
        chama(t, (X + 36, 14 + ergue), 8, 12, VERDE, s)
        with t.junto(dx=-2, dy=ergue * 1.4):
            t.poligono([(X + 20, 0), (X + 36, 5), (X + 52, 0), (X + 52, 14), (X + 36, 19), (X + 20, 14)], COURO, .4)
            t.poligono([(X + 22, -2), (X + 29, -3), (X + 36, 2), (X + 36, 16), (X + 29, 11), (X + 22, 12)], PERGAMINHO, .9)
            t.poligono([(X + 36, 2), (X + 43, -3), (X + 50, -2), (X + 50, 12), (X + 43, 11), (X + 36, 16)], PERGAMINHO, .4)
            for i in range(4):
                for u in range(9 - i % 2 * 2):
                    t.ponto(X + 24 + u, 1 + i * 3 + u * .4, VERDE[0])
                    t.ponto(X + 39 + u, 4.4 + i * 3 - u * .4, VERDE[0])
            for i, (x, y) in enumerate(((25, -7), (35, -5), (45, -8))):
                y += s * (1 if i % 2 else -1)
                t.pontos([(X + x + u, y + w) for u, w in ((0, 0), (1, 0), (0, 1), (0, 2), (1, 2))], VERDE[2])
        # Gola alta e colar de dentes
        t.poligono([(X - 13, 32), (X - 8, 16), (X - 3, 28), (X + 3, 30), (X + 9, 27), (X + 17, 11), (X + 20, 30), (X + 8, 38),
                    (X - 6, 38)], ROXO, .4)
        for x in range(X - 5, X + 9, 4):
            t.poligono([(x - 1, 34), (x + 1.4, 34), (x, 38)], OSSO, .9)
        # Crânio com capuz
        c = (X, 18)
        t.elipse((c[0] + 2, c[1] - 1), 11, 11.5, ROXO)
        t.poligono([(c[0] + 6, c[1] - 11), (c[0] + 17, c[1] - 4), (c[0] + 10, c[1] + 6)], ROXO, -.1)
        t.elipse((c[0] - 2, c[1] + 1), 8, 9, FUNDO)
        t.elipse((c[0] - 3, c[1] - 1), 6.4, 6.2, OSSO)
        fala = 1.6 * max(max(0, atq), dor)
        t.poligono([(c[0] - 8, c[1] + 2 + fala), (c[0] + 2, c[1] + 2 + fala), (c[0], c[1] + 9 + fala), (c[0] - 6, c[1] + 9 + fala)],
                   OSSO, .4)
        for ex in (-6, 0):
            t.elipse((c[0] + ex, c[1]), 2.1, 2.3, FUNDO)
            if dor < 1:
                t.ponto(c[0] + ex, c[1], VERDE[2])
                t.ponto(c[0] + ex - 1, c[1], VERDE[1])
        t.pontos(((c[0] - 4, c[1] + 3), (c[0] - 3, c[1] + 3)), CONTORNO)
        for k in range(-7, 1):
            t.ponto(c[0] + k, c[1] + 6 + fala, CONTORNO)
            if k % 2:
                t.pontos(((c[0] + k, c[1] + 7 + fala), (c[0] + k, c[1] + 5 + fala)), CONTORNO)
        # Coroa de velas
        t.membro((c[0] - 8, c[1] - 6), (c[0] + 9, c[1] - 7), 1.6, 1.6, OURO)
        for i, (x, y, h) in enumerate(((-8, -8, 5), (-1, -9, 8), (6, -9, 6))):
            t.membro((c[0] + x, c[1] + y), (c[0] + x, c[1] + y - h), 1.8, 1.7, PERGAMINHO)
            t.membro((c[0] + x - 1, c[1] + y), (c[0] + x - 1, c[1] + y + 2), .8, .6, PERGAMINHO)
            chama(t, (c[0] + x, c[1] + y - h - 2), 2.2, 6, BRASA, s * 1.5 + i)
        ombro = t.p((X - 9, 30))
    # Cajado de crânio: aponta para o herói e solta fogo verde
    m = mistura(atq, (X - 17, 34), (X - 21, 41), (X - 27, 39))
    m = (m[0] + dx, m[1] + corpo["dy"])
    ang = mistura(atq, 166, 184 - 2 * onda, 238)
    alto = anda(m, ang, mistura(atq, 24, 28, 19))
    baixo = anda(m, ang + 180, mistura(atq, 34, 37, 36))
    t.membro((baixo[0], min(baixo[1], Y - 1)), alto, 1.4, 1.4, MADEIRA)
    for u, w in ((-32, 9), (32, 9)):
        q = anda(alto, ang + u, w)
        t.membro(alto, q, 1.4, 1.1, MADEIRA)
        t.membro(q, anda(q, ang, 6), 1.2, .7, MADEIRA)
    o = anda(alto, ang, 7)
    chama(t, (o[0], o[1] + 1), 5 + 5 * max(0, atq), 13 + 8 * max(0, atq), VERDE, s * 1.5)
    t.elipse(o, 4.4, 4, OSSO)
    t.poligono([(o[0] - 3, o[1] + 2), (o[0] + 3, o[1] + 2), (o[0] + 2, o[1] + 6), (o[0] - 2, o[1] + 6)], OSSO, .4)
    t.pontos(((o[0] - 2, o[1]), (o[0] - 2, o[1] + 1), (o[0] + 1, o[1]), (o[0] + 1, o[1] + 1)), CONTORNO)
    t.poligono([(ombro[0] + 1, ombro[1] - 4), (ombro[0] + 7, ombro[1] + 7), (m[0] + 7, m[1] + 6), (m[0], m[1] + 6), (m[0], m[1] - 4)],
               ROXO, .4)
    trapos(t, (m[0], m[1] + 4), (m[0] + 12, m[1] + 2), 12, 3, ROXO, .4, 9, v * .4)
    t.elipse(m, 2.4, 2.4, OSSO)
    for i in range(3):
        t.membro((m[0] + 1, m[1] - 2 + i * 2), (m[0] - 3, m[1] - 2 + i * 2), .9, .7, OSSO)
    return t.fecha()


# ----------------------------------------------------------- ler um livro: Serpente Anciã
# O capelo tem o desenho de uns óculos, como o da naja, e ela guarda livros velhos.
ESCAMA = r4("241a34", "47305c", "725088", "b08cc0")
ESCAMA_T = r4("181225", "302142", "4e3862", "765a8c")
VENTRE = r4("6e5c4c", "a89070", "dcc898", "fff0cc")
CAPA_AZUL = r4("16234a", "24407c", "3b66b4", "7fa8e4")


def serpente(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    onda = 0 if passo is None else math.sin(passo)
    # Os livros sob as voltas do corpo
    if passo is None:
        livro(t, (X - 17, 71), (X + 16, 78), CERA)
        livro(t, (X - 11, 64), (X + 20, 71), CAPA_AZUL)
    # Rabo e voltas
    base = 63 if passo is None else 70
    rabo = bez((X + 20, base + 2), (X + 34, Y + 2), (X + 46, Y - 2), (X + 56, 66 - 3 * onda + 2 * s), 14)
    t.tubo(rabo, 8, 1.4, ESCAMA_T)
    for i in range(3):
        p = rabo[-1 - i]
        t.elipse(p, 2 - i * .2, 1.8, OURO)
    if passo is None:
        for y, larg, r, rampa in ((62, 24, 7.6, ESCAMA_T), (53, 19, 7, ESCAMA)):
            t.membro((X + 3 - larg, y), (X + 5 + larg, y), r, r, rampa)
            for i in range(int(larg / 3)):
                x = X + 6 - larg + i * 6.4
                t.pontos(((x, y - 2), (x + 1, y - 1), (x + 2, y - 2), (x + 3, y + 2), (x + 4, y + 3), (x + 5, y + 2)), rampa[0])
    else:
        volta = [(X - 20 + i * 4, 70 + 3 * math.sin(i * 1.1 + passo)) for i in range(12)]
        t.tubo(volta, 7.4, 8, ESCAMA)
        for x, y in volta[1::2]:
            t.pontos(((x - 1, y - 2), (x, y - 1), (x + 1, y - 2)), ESCAMA[0])
    # Pescoço erguido em S
    cab = mistura(atq, (X + 5, 10), (X - 6 + 2 * onda, 12 + 1.5 * s), (X - 33, 38))
    cab = (cab[0] + 9 * dor, cab[1] - 2 * dor)
    pe = (X + 6, 52 if passo is None else 66)
    corpo = bez(pe, mistura(atq, (X + 28, 46), (X + 22, 44), (X + 24, 32)), mistura(atq, (X + 22, 22), (X + 12, 28), (X - 2, 22)),
                (cab[0] + 5, cab[1] + 5), 18)
    n = len(corpo) - 1
    t.tubo(corpo[:int(n * .72)], 8.4, 6.6, ESCAMA)
    for i in range(1, int(n * .7)):
        (x, y), (x2, y2) = corpo[i], corpo[i + 1]
        d = math.hypot(x2 - x, y2 - y) or 1
        nx, ny = (y2 - y) / d, -(x2 - x) / d
        t.membro((x - abs(nx) * 6.6, y - ny * 6), (x - abs(nx) * 1.6, y - ny * 1.6), 1.7, 1.5, VENTRE)
    for f in (.3, .42):  # argolas de ouro, de quando era adorada
        i = int(n * f)
        (x, y), (x2, y2) = corpo[i], corpo[i + 1]
        g = -math.degrees(math.atan2(y2 - y, x2 - x))
        t.membro(anda((x, y), g, 8.4), anda((x, y), g + 180, 8.4), 1.3, 1.3, OURO)
    # O capelo, aberto de frente para nós
    meio = corpo[int(n * .72)]
    aberto = mistura(atq, 1.12, 1, .8) - .25 * dor
    incl = mistura(atq, 10, 4 + s, -42) + 10 * dor
    with t.junto(meio[0], meio[1], incl):
        larg, alto = 18 * aberto, 18
        t.elipse((0, 0), larg, alto, ESCAMA)
        t.elipse((-1, 1), larg - 3.6, alto - 3, ESCAMA_T)
        for i in range(6):
            t.membro((-3.4, 5 + i * 2.3), (2.6, 5 + i * 2.3), 1.1, 1.1, VENTRE)
        # Os óculos do capelo: dois aros e a ponte
        for x in (-8 * aberto, 7 * aberto):
            t.elipse((x, 0), 5.4 * aberto, 5.6, VENTRE)
            t.elipse((x, 0), 3.4 * aberto, 3.6, ESCAMA_T)
            t.elipse((x, 0), 1.3, 1.5, [ESCAMA[3]] * 4)
        t.membro((-3 * aberto, -1), (2 * aberto, -1), 1, 1, VENTRE)
    # Cabeça
    with t.junto(cab[0], cab[1], mistura(atq, 14, 0, -14) + 18 * dor):
        abre = mistura(atq, 14, 5 + 2 * s, 34) + 12 * dor
        with t.junto(ang=-abre, eixo=(3, 3)):
            t.membro((3, 5), (-13, 6), 3.6, 2.2, ESCAMA)
            t.membro((1, 3), (-12, 4.6), 1.4, 1, CARNE)
        if abre > 12:
            t.poligono([(3, 2), (-13, 2), (-11, 8), (2, 7)], CARNE, -.6)
            for x in (-10, -5):
                t.poligono([(x - 1.3, 2), (x + 1.3, 2), (x - .8, 10)], OSSO, .9)
        else:  # a língua sente o ar
            t.membro((-13, 4), (-20, 5 + s), .7, .5, CERA)
            for u in (-1.6, 1.6):
                t.membro((-20, 5 + s), (-23, 5 + s + u), .5, .4, CERA)
        t.elipse((2, -1), 9.4, 7.4, ESCAMA)
        t.membro((0, -1), (-12, 0), 6, 3.6, ESCAMA)
        for i in range(3):
            t.poligono([(-3 + i * 5, -6), (1 + i * 5, -6), (3 + i * 5, -11 + i)], OURO, .4)
        t.elipse((-4, -2), 2.6, 2.2, FUNDO)
        if dor < 1:
            t.elipse((-4, -2), 1.8, 1.7, VERDE)
            t.pontos(((-4, -2), (-4, -3), (-4, -1)), CONTORNO)
        t.membro((-8, -4), (0, -6), 1, 1.2, ESCAMA_T)
        t.pontos(((-14, -1), (-13, -1)), ESCAMA[0])
    if atq > 0:  # veneno
        for i in range(4):
            t.elipse((max(X - 60, cab[0] - 20 + i * 4), cab[1] + 8 + i * 3), 1.4, 1.4, VERDE)
    return t.fecha()


# -------------------------------------------------------------- comer bem: Carniçal
# Nunca se farta: guardanapo no pescoço, cutelo e um pernil na mão.
CADAVER = r4("3c3444", "6a5a66", "9c8884", "d0bfa6")
CADAVER_T = r4("2a2432", "4a3f4a", "6e5f62", "968479")


def carnical(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    a, b = passada(passo, 7, 4), passada(None if passo is None else passo + math.pi, 7, 4)
    treme = .8 * s + (0 if passo is None else 1.6 * abs(math.sin(passo)))
    dx = mistura(atq, 4, 0, -8) + 6 * dor
    corpo = dict(dx=dx, dy=.6 * s + (0 if passo is None else abs(math.cos(passo)) - 1),
                 ang=mistura(atq, 8, 0, -13) + 12 * dor + (0 if passo is None else 3 * math.sin(passo)), eixo=(X + 5, 58))
    with t.junto(**corpo):
        ombro_t, ombro_f, q = t.p((X + 16, 30)), t.p((X - 3, 41)), t.p((X + 4, 60))
    # Braço de trás, com o pernil
    m2 = (ombro_t[0] + 13 + 2 * s, ombro_t[1] + 13 - 2 * abs(atq))
    dobra(t, ombro_t, m2, (13, 12), (5, 4, 3), CADAVER_T, 1)
    with t.junto(m2[0], m2[1], 24 + 4 * s):
        t.membro((0, 5), (0, -7), 1.6, 1.6, OSSO)
        for x in (-1.8, 1.8):
            t.elipse((x, 7), 2, 2, OSSO)
        t.elipse((0, -13), 7, 8.6, MADEIRA)
        t.elipse((-3, -16), 3.6, 4, CARNE)
        t.pontos(((-5, -15), (-4, -13), (-2, -17), (-1, -14)), CARNE[3])
    t.elipse(m2, 3.2, 3.2, CADAVER_T)
    for dq, pe, sobe, rampa in ((8, X + 17 - b[0], b[1], CADAVER_T), (-6, X - 6 - a[0] - 5 * max(0, atq), a[1], CADAVER)):
        p = (pe, Y - 3 - sobe)
        dobra(t, (q[0] + dq, q[1]), p, (9, 9), (6, 4.4, 3.4), rampa, 1)
        t.membro((p[0] + 1, p[1] + 1), (p[0] - 7, p[1] + 1.6), 2.8, 2, rampa)
        for i in range(3):
            t.membro((p[0] - 6 - i, p[1] + i), (p[0] - 10 - i * .6, p[1] + 1.6 + i * .5), 1, .4, OSSO)
    with t.junto(**corpo):
        # Barriga enorme e costurada
        t.elipse((X + 8, 34), 15, 13, CADAVER)
        t.elipse((X + 3, 50 + treme * .5), 21, 16 + treme * .4, CADAVER)
        for i in range(13):
            t.ponto(X - 10 + i * .5, 44 + i, CADAVER[0])
            if i % 3 == 0:
                t.pontos([(X - 12 + i * .5 + u, 44 + i) for u in range(5)], CARNE[1])
        t.pontos(((X + 5, 55), (X + 6, 55), (X + 5, 56)), CADAVER[0])
        trapos(t, (X - 14, 60), (X + 24, 58), 11, 7, TRAPO, .4, 6)
        t.membro((X - 14, 60), (X + 23, 58), 2, 2, COURO)
        for i in range(5):  # espinhas nas costas
            t.membro((X + 13 + i * 2.4, 22 + i * 4), (X + 19 + i * 2.6, 17 + i * 4.4), 1.8, .5, OSSO)
        # Guardanapo sujo
        t.poligono([(X - 14, 31), (X + 6, 30), (X + 1, 40), (X - 6, 50), (X - 13, 42)], PERGAMINHO, .9)
        for x, y in ((X - 9, 37), (X - 8, 37), (X - 9, 38), (X - 5, 42), (X - 4, 42), (X - 5, 43), (X - 11, 40), (X - 1, 35)):
            t.ponto(x, y, CARNE[1])
        t.membro((X + 5, 30), (X + 12, 27), 2, .8, PERGAMINHO)
        t.membro((X + 5, 30), (X + 11, 34), 1.8, .8, PERGAMINHO)
        # Cabeça: quase só boca
        c = (X - 9, 20)
        abre = mistura(atq, 6, 2 + .8 * s, 8) + 3 * dor
        t.elipse((c[0] + 2, c[1] - 3), 11, 9, CADAVER)
        t.poligono([(c[0] + 7, c[1] - 6), (c[0] + 18, c[1] - 11), (c[0] + 10, c[1] + 2)], CADAVER_T, .4)
        t.poligono([(c[0] - 12, c[1] + 1), (c[0] + 7, c[1] + 0), (c[0] + 5, c[1] + 5 + abre), (c[0] - 10, c[1] + 6 + abre)], CARNE, -.6)
        t.membro((c[0] + 4, c[1] + 6 + abre), (c[0] - 10, c[1] + 7 + abre), 4, 3, CADAVER)
        t.membro((c[0] + 1, c[1] + 4 + abre * .5), (c[0] - 9 - abre * .5, c[1] + 4 + abre * .9), 2, 1.4, CARNE)
        for i in range(5):
            x = c[0] - 11 + i * 3.8
            t.poligono([(x - 1.3, c[1] + 1), (x + 1.5, c[1] + 1), (x, c[1] + 5 + i % 2 * 1.6)], OSSO, .9)
            t.poligono([(x, c[1] + 5 + abre), (x + 2.6, c[1] + 5 + abre), (x + 1, c[1] + 2 + abre - i % 2)], OSSO, .4)
        t.membro((c[0] - 9, c[1] - 1), (c[0] + 5, c[1] - 1), 3.4, 3.4, CADAVER)
        t.pontos(((c[0] - 12, c[1] - 1), (c[0] - 10, c[1] - 2)), CONTORNO)
        for ex in (-7, 0):
            t.elipse((c[0] + ex, c[1] - 6), 2.4, 2, FUNDO)
            if dor < 1:
                t.pontos(((c[0] + ex, c[1] - 6), (c[0] + ex - 1, c[1] - 6)), BRASA[2])
        for i in range(4):  # baba
            t.ponto(c[0] - 6, c[1] + 10 + abre + i, ESPUMA[1])
        for i in range(4):
            t.membro((c[0] + 3 + i * 2, c[1] - 11 + i), (c[0] + 9 + i * 2.4, c[1] - 9 + i * 3), .7, .4, PALIDO)
    # Cutelo
    m = mistura(atq, (X - 24, 24), (X - 28, 50), (X - 33, 49))
    m = (m[0] + dx, m[1] + s)
    ang = mistura(atq, -160, -148 + 3 * s, -78)
    with t.junto(m[0], m[1], -ang):
        t.membro((0, -5), (0, 6), 1.5, 1.5, MADEIRA)
        t.poligono([(-3, 6), (3, 6), (4, 22), (-8, 21)], LAMINA, .4)
        t.poligono([(-4, 6), (-2, 6), (-6, 21), (-8, 21)], LAMINA, .9)
        t.elipse((1, 19), 1.2, 1.2, FUNDO)
        t.pontos(((-7, 19), (-6, 17), (-7, 18), (-5, 14), (-6, 20), (-5, 19)), CARNE[2])
    dobra(t, ombro_f, m, (15, 14), (6, 4.8, 3.4), CADAVER, 1)
    t.elipse(ombro_f, 6.4, 6, CADAVER)
    t.elipse(m, 3.4, 3.4, CADAVER)
    return t.fecha()


# -------------------------------------------------------------- dormir bem: Alma Penada
# O capuz cai como uma touca. Ela não prega os olhos, e a lanterna é uma lua.
NEVOA = r4("162430", "2c4858", "527c8c", "98c4c8")
NEVOA_T = r4("0f1922", "1d313e", "355462", "567c88")
LUA = r4("8a7a52", "d8c888", "fff0b8", "ffffff")


def alma(s=0, passo=None, atq=0, dor=0):
    t = Boneco()
    sorte = random.Random(12)
    onda = s if passo is None else math.sin(passo)
    arrasta = (5 if passo is not None else 0) + mistura(atq, -4, 0, 9) - 5 * dor
    corpo = dict(dx=mistura(atq, 6, 0, -12) + 6 * dor, dy=1.6 * onda + mistura(atq, -3, 0, 2),
                 ang=mistura(atq, 7, 0, -14) + 14 * dor - (5 if passo is not None else 0), eixo=(X + 2, 36))

    def mao(m, base):
        for g in (-34, -12, 10, 34):
            k = anda(m, base + g, 6)
            t.membro(m, k, 1.2, .9, OSSO)
            t.membro(k, anda(k, base + g * .3 - 14, 7), .9, .4, OSSO)

    with t.junto(**corpo):
        # O manto se desfaz no ar, sem pés
        for i, (xa, ya, xb, yb, r, rampa) in enumerate(((8, 40, 30, 72, 6, NEVOA_T), (4, 42, 19, 76, 7, NEVOA_T),
                                                        (-2, 42, 4, 74, 7, NEVOA), (3, 40, 12, 66, 7, NEVOA),
                                                        (-7, 42, -9, 66, 5, NEVOA))):
            xb += arrasta + 2 * math.sin(onda * 1.5 + i * 1.7)
            yb -= abs(arrasta) * .3
            t.tubo(bez((X + xa, ya), (X + xa - 3, ya + 14), (X + xb + 6, yb - 12), (X + xb, yb), 10), r, .5, rampa)
        t.poligono([(X - 11, 22), (X + 13, 20), (X + 20, 42), (X + 13, 54), (X + 5, 47), (X - 2, 56), (X - 8, 47), (X - 14, 50),
                    (X - 14, 36)], NEVOA, .1)
        t.poligono([(X + 5, 24), (X + 13, 20), (X + 20, 42), (X + 13, 54), (X + 9, 42)], NEVOA, -.6)
        t.poligono([(X - 9, 27), (X + 2, 27), (X + 1, 43), (X - 8, 43)], FUNDO)
        t.membro((X - 4, 27), (X - 4, 44), 1, 1, OSSO)
        for i in range(4):
            t.membro((X - 9, 30 + i * 3.6), (X + 1, 29 + i * 3.6), .8, .8, OSSO)
        with t.junto(ang=mistura(atq, -50, 4 * onda, 20), eixo=(X + 10, 26)):
            t.poligono([(X + 9, 23), (X + 11, 35), (X + 26, 45), (X + 33, 38), (X + 22, 26)], NEVOA_T, .4)
            trapos(t, (X + 16, 37), (X + 33, 40), 17, 3, NEVOA_T, .1, 7, arrasta * .4)
            mao((X + 32, 42), 20)
        # Capuz comprido, com um guizo na ponta
        c = (X - 3, 13)
        t.elipse((c[0] + 2, c[1]), 12, 13, NEVOA)
        t.poligono([(c[0] - 10, c[1] + 6), (c[0] + 13, c[1] + 5), (c[0] + 18, c[1] + 15), (c[0] + 4, c[1] + 19), (c[0] - 13, c[1] + 15)],
                   NEVOA, .4)
        gx, gy = c[0] + 29 + arrasta * .4, c[1] + 6 + 2 * onda - abs(arrasta) * .5
        t.tubo(bez((c[0] + 4, c[1] - 8), (c[0] + 18, c[1] - 14), (gx + 1, gy - 14), (gx, gy), 12), 6, 1.6, NEVOA)
        t.elipse((gx, gy + 3), 3, 3, OURO)
        t.membro((gx - 1, gy + 4), (gx + 1, gy + 4), .5, .5, FUNDO)
        t.membro((c[0] - 11, c[1] + 1), (c[0] - 3, c[1] - 10), 1.8, 1.8, NEVOA)
        t.membro((c[0] - 3, c[1] - 10), (c[0] + 8, c[1] - 7), 1.8, 1.8, NEVOA)
        t.elipse((c[0] - 2, c[1] + 2), 8, 9.4, FUNDO)
        # Caveira que grita, com olheiras fundas
        grito = 1.6 * max(abs(atq), dor)
        t.elipse((c[0] - 3, c[1]), 5.6, 6, PALIDO)
        t.poligono([(c[0] - 7, c[1] + 3), (c[0] + 1, c[1] + 3), (c[0] - 1, c[1] + 12 + grito), (c[0] - 5, c[1] + 12 + grito)], PALIDO, .1)
        t.elipse((c[0] - 3, c[1] + 7 + grito * .5), 2, 3.6 + grito * .6, FUNDO)
        for ex in (-6, 0):
            t.elipse((c[0] + ex, c[1] + 1), 2.9, 3.4, r4("2c1c30", "3c2840", "4c3450", "5c4060"))
            t.elipse((c[0] + ex, c[1]), 1.9, 2.3, FUNDO)
            if dor < 1:
                t.pontos([(c[0] + ex + u, c[1] + w) for u, w in ((0, -1), (0, 1), (-1, 0), (1, 0))], AZUL[2])
        # Braço da lanterna
        with t.junto(ang=mistura(atq, 34, 3 * onda, 12), eixo=(X - 10, 28)):
            t.poligono([(X - 11, 25), (X - 8, 37), (X - 22, 41), (X - 32, 33), (X - 22, 25)], NEVOA, .4)
            trapos(t, (X - 30, 35), (X - 10, 37), 18, 4, NEVOA, .4, 4, arrasta * .5)
            m = t.p((X - 33, 31))
            for g in (-60, -85, -110):
                t.membro((X - 33, 31), anda((X - 33, 31), g, 5), 1.2, .8, OSSO)
    # A lanterna pende da corrente. No ataque, voa para a frente
    ang = mistura(atq, 40, 4 * onda, -52) + (14 if passo is not None else 0)
    o = anda((m[0] - 3, m[1] + 1), ang, 21)
    o = (max(X - 50, o[0]), o[1])
    for i in range(6):
        k = i / 6 * .62
        t.pontos(((m[0] - 3 + (o[0] - m[0] + 3) * k, m[1] + 1 + (o[1] - m[1] - 1) * k),), FERRUGEM[3 if i % 2 else 2])
    t.pontos([(o[0] + math.cos(i * .7 + onda * .3) * 15, o[1] + math.sin(i * .7 + onda * .3) * 15) for i in range(9)
              if o[0] + math.cos(i * .7 + onda * .3) * 15 > X - 61], AZUL[0])
    for y in range(-11, 12):
        for x in range(-11, 12):
            if x * x + y * y <= 121 and (x - 5) ** 2 + (y + 2) ** 2 >= 72:
                luz = (x * -.55 + y * -.83) / 11
                t.ponto(o[0] + x, o[1] + y, LUA[0 if luz < -.6 else 1 if luz < -.1 else 2 if luz < .6 else 3])
    chama(t, (o[0] + 4, o[1] + 2), 2.6, 8, AZUL, onda * 1.5)
    # Fiapos de alma
    for _ in range(9):
        t.ponto(X + sorte.uniform(-20, 34), sorte.uniform(48, 74) - 3 * onda, AZUL[sorte.choice((0, 1))])
    return t.fecha()


MONSTROS = {
    "mimico": mimico,
    "bruxa": bruxa,
    "necromante": necromante,
    "serpente": serpente,
    "carnical": carnical,
    "alma": alma,
}


def gerar():
    for nome, desenho in MONSTROS.items():
        folha(quadros(desenho), f"{nome}.png")
