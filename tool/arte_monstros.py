"""Um monstro por atividade, além do Brutamontes. Todos olham para a esquerda.

As folhas têm os mesmos 23 quadros de `quadros_bruto`: parado, andando, ataque,
ferido e queda. Cada desenho recebe a fase do movimento:
  s     respiração, de -1 a 1
  passo fase da caminhada em radianos, ou None parado
  atq   de -1 (preparando) a 1 (acertando)
  dor   de 0 a 1
"""
import math

from gerar_arte import CAPA, CONTORNO, COURO, FERRO, OSSO, OURO, Tela, anda, cor, folha, tomba

X, Y = 46, 78  # ponto do chão sob o monstro
BRANCO = [cor(c) for c in ("8f8aa8", "c9c2da", "efeaf6", "ffffff")]
SANGUE = cor("e0483c")


def tela():
    return Tela(128, 92, 16, 12)


def olho(t, x, y, r, pupila=(-1, 0), veias=False):
    t.elipse((x, y), r, r, BRANCO)
    if veias:
        for dx, dy in ((r - 1, 0), (r - 2, 1), (r - 1.4, -2), (0, r - 1), (1, -r + 1)):
            t.ponto(x + dx, y + dy, SANGUE)
    for dx in (0, 1):
        for dy in (0, 1):
            t.ponto(x + pupila[0] + dx - 1, y + pupila[1] + dy, CONTORNO)


def dentes(t, x0, x1, y, para, passo=5, alt=4):
    """Fileira de dentes: para = 1 aponta para baixo, -1 para cima."""
    x = x0
    while x + passo <= x1 + .5:
        t.poligono([(x, y), (x + passo - 1, y), (x + passo / 2 - .5, y + alt * para)], OSSO, 1)
        x += passo


# ---------------------------------------------------------------- leitura
LESMA = [cor(c) for c in ("2f2352", "5a3f8c", "8f68c0", "cfa6ea")]
BARRIGA = [cor(c) for c in ("6b5a86", "a48fb8", "d8c4dc", "f6e8f4")]
CHAPEU = [cor(c) for c in ("16234a", "24407c", "3b66b4", "7fa8e4")]
MAGIA = [cor(c) for c in ("1f7a6a", "3fc09a", "9af0c4", "ffffff")]


def lesma(s=0, passo=None, atq=0, dor=0):
    t = tela()
    onda = math.sin(passo) if passo is not None else 0
    frente = -9 * max(0, atq) + 5 * max(0, -atq) + 6 * dor
    cx, cy = X - 8 + frente, Y - 40 + s - 2 * abs(onda) + 3 * max(0, atq)
    # Cauda e corpo rente ao chão
    t.membro((X + 8, Y - 6), (X + 38 + 3 * onda, Y - 2), 7, 1.6, LESMA)
    t.elipse((X + 6, Y - 9 - onda), 17, 9.5, LESMA)
    for i in range(3):
        t.elipse((X + 14 + i * 7, Y - 13 + i * 3 - onda), 2.2, 1.6, [LESMA[3]] * 4)
    # Pescoço erguido e barriga clara
    t.membro((X, Y - 9), (cx + 3, cy + 6), 10, 8, LESMA)
    t.membro((X - 6, Y - 6), (cx - 2, cy + 9), 5.4, 4, BARRIGA)
    for i in range(5):
        k = i / 5
        px, py = X - 9 + (cx - X + 6) * k, Y - 8 + (cy - Y + 16) * k
        for d in range(5):
            t.ponto(px + d, py, BARRIGA[1])
    # Bracinho de trás segurando um livro
    t.membro((cx + 8, cy + 14), (cx + 16, cy + 19), 2.4, 2, LESMA)
    t.poligono([(cx + 12, cy + 12), (cx + 23, cy + 10), (cx + 24, cy + 23), (cx + 13, cy + 25)], CAPA, .4)
    t.poligono([(cx + 22, cy + 11), (cx + 24, cy + 11), (cx + 25, cy + 22), (cx + 23, cy + 22)], OSSO, 1)
    # Cabeça
    t.elipse((cx, cy), 10, 9, LESMA)
    for d in range(6):
        t.ponto(cx - 7 + d, cy + 6 + (1 if 0 < d < 5 and not dor else 0), CONTORNO)
    # Óculos redondos
    for dx in (-6, 4):
        t.elipse((cx + dx, cy), 5.2, 5.2, OURO)
        t.elipse((cx + dx, cy), 3.9, 3.9, BRANCO)
        for k in range(2):
            for j in range(2 if not dor else 1):
                t.ponto(cx + dx - 2 + k, cy + j, CONTORNO)
        t.ponto(cx + dx + 2, cy - 2, BRANCO[3])
    t.ponto(cx - 1, cy, OURO[2])
    # Chapéu de mago, dobrado na ponta
    t.poligono([(cx - 9, cy - 7), (cx + 11, cy - 7), (cx + 8, cy - 20), (cx + 15, cy - 29), (cx + 1, cy - 23)],
               CHAPEU, .4)
    t.poligono([(cx + 4, cy - 7), (cx + 11, cy - 7), (cx + 8, cy - 20), (cx + 15, cy - 29), (cx + 6, cy - 22)],
               CHAPEU, 0)
    t.membro((cx - 14, cy - 6), (cx + 15, cy - 7), 1.8, 1.8, CHAPEU)
    t.membro((cx - 8, cy - 9), (cx + 10, cy - 10), 1.3, 1.3, OURO)
    for dx, dy in ((0, 0), (-1, 0), (1, 0), (0, -1), (0, 1)):
        t.ponto(cx + 3 + dx, cy - 16 + dy, OURO[3])
    # Cajado com orbe
    m = (cx - 15 - max(0, atq), cy + 16 - 6 * max(0, -atq) - 3 * max(0, atq))
    ang = 172 + 10 * s * .3 - 72 * max(0, atq) * -1 + 26 * max(0, -atq) * -1
    ponta, pe = anda(m, ang if atq <= 0 else -(180 - 62 * atq), 24), anda(m, ang - 180 if atq <= 0 else 62 * atq, 14)
    t.membro(pe, ponta, 1.2, 1.4, COURO)
    if atq > .4:
        t.elipse((ponta[0] - 2, ponta[1]), 8, 8, MAGIA)
    t.elipse(ponta, 4.2, 4.2, MAGIA)
    t.membro((cx - 1, cy + 14), m, 2.6, 2.1, LESMA)
    return t.fecha()


# ---------------------------------------------------------------- trabalho
PAPEL = [cor(c) for c in ("7d6a58", "b8a384", "e4d5b0", "fff6dc")]
PASTA = [cor(c) for c in ("3a2a4a", "5c4468", "866592", "b596bc")]


def papelada(s=0, passo=None, atq=0, dor=0):
    t = tela()
    p = math.sin(passo) if passo is not None else 0
    lado = -8 * max(0, atq) + 5 * max(0, -atq) + 7 * dor
    # Pernas: pilhas de livros
    for x, sobe, r in ((X + 10, max(0, -p) * 4, PASTA), (X - 9, max(0, p) * 4, CAPA)):
        for i in range(3):
            y = Y - i * 5 - sobe
            t.poligono([(x - 7, y - 4), (x + 7, y - 4), (x + 7, y + 1), (x - 7, y + 1)], (r, PASTA, COURO)[i], .4)
            for d in range(-5, 6):
                t.ponto(x + d, y - 1, PAPEL[2])

    def braco(o, ang1, ang2, l=12):
        c = anda(o, ang1, l)
        m = anda(c, ang2, l)
        t.membro(o, c, 3.4, 3.4, PAPEL)
        t.membro(c, m, 3.4, 4, PAPEL)
        t.elipse(c, 2.6, 2.6, CAPA)
        return m

    base = Y - 15 - abs(p) * 2
    braco((X + 15 + lado * .6, base - 32), 30 + 10 * p, 5)
    # Corpo: folhas empilhadas, cada uma um pouco fora do lugar
    for i in range(12):
        k = i / 11
        y = base - i * 4 - s * k
        d = lado * k + math.sin(i * 2.3) * 2.2
        l = 17 - 1.5 * abs(k - .55) * 6
        t.poligono([(X - l + d, y - 3.4), (X + l + d, y - 4), (X + l + d, y + .8), (X - l + d, y + 1)], PAPEL,
                   .9 if i % 3 else .4)
        if i in (2, 7):
            t.membro((X - l + d + 1, y), (X + l + d - 1, y - 1), 1, 1, COURO)
    topo = base - 46 - s
    # Folhas soltas no alto
    t.poligono([(X - 12 + lado, topo), (X - 2 + lado, topo - 9), (X + 7 + lado, topo - 1)], PAPEL, 1)
    t.poligono([(X + 1 + lado, topo), (X + 13 + lado, topo - 7), (X + 17 + lado, topo + 2)], PAPEL, .4)
    # Rosto de tinta
    fx, fy = X - 6 + lado * .8, base - 33 - s * .7
    for dx in (-6, 7):
        t.elipse((fx + dx, fy), 3.4, 3.8 if not dor else 1.6, [CONTORNO] * 4)
        t.ponto(fx + dx - 1, fy, SANGUE)
        t.ponto(fx + dx, fy, SANGUE)
    for d in range(4):  # sobrancelhas bravas
        t.ponto(fx - 9 + d * 1.6, fy - 6 + d * .8, CONTORNO)
        t.ponto(fx + 10 - d * 1.6, fy - 6 + d * .8, CONTORNO)
    t.poligono([(fx - 7, fy + 7), (fx + 8, fy + 7), (fx + 6, fy + 12 + 2 * max(0, atq)),
                (fx - 5, fy + 12 + 2 * max(0, atq))], [CONTORNO] * 4)
    dentes(t, fx - 6, fx + 7, fy + 7, 1, 4, 3)
    # Gravata
    gx, gy = X - 6 + lado * .5, base - 17
    t.poligono([(gx - 3, gy), (gx + 3, gy), (gx + 1.4, gy + 4), (gx - 1.4, gy + 4)], CAPA, 1)
    t.poligono([(gx - 1.6, gy + 4), (gx + 1.6, gy + 4), (gx + 4 + s, gy + 17), (gx + s, gy + 21), (gx - 4 + s, gy + 17)],
               CAPA, .4)
    # Carimbo gigante
    a1, a2 = (-30, -70) if not atq else (-30 - 130 * max(0, -atq) - 50 * atq * (atq > 0), -70 - 100 * max(0, -atq))
    if atq > 0:
        a1, a2 = -70, -75 + 25 * atq
    m = braco((X - 14 + lado * .7, base - 30), a1, a2)
    dir_ = -170 if atq < 0 else (-60 if atq > 0 else -150 + 3 * s)
    fim = anda(m, dir_, 14)
    t.membro(anda(m, dir_ + 180, 5), fim, 1.8, 1.8, COURO)
    t.membro(anda(fim, dir_ + 90, 6), anda(fim, dir_ - 90, 6), 3, 3, COURO)
    f2 = anda(fim, dir_, 4)
    t.membro(anda(f2, dir_ + 90, 7), anda(f2, dir_ - 90, 7), 1.6, 1.6, CAPA)
    t.elipse(m, 3.6, 3.6, PAPEL)
    return t.fecha()


# ---------------------------------------------------------------- corrida
ESTOFO = [cor(c) for c in ("12343c", "1f5a60", "35868a", "78c0b6")]
ALMOFADA = [cor(c) for c in ("6b3d1c", "a8692a", "dca03f", "ffdf83")]


def sofa(s=0, passo=None, atq=0, dor=0):
    t = tela()
    p = math.sin(passo) if passo is not None else 0
    pulo = abs(p) * 4 + 7 * max(0, -atq)
    dx = -13 * max(0, atq) + 6 * max(0, -atq) + 6 * dor
    x, y = X + 2 + dx, Y - 7 - pulo
    abre = 3 + 1.2 * s + 9 * max(0, atq) + 5 * max(0, -atq) + 3 * dor
    # Pés de madeira
    for px, k in ((-24, p), (-14, -p), (18, p), (27, -p)):
        t.membro((x + px, y), (x + px - 1, min(Y, y + 7 + 2 * k)), 2.6, 1.6, COURO)
    alto = y - 18 - abre
    # Encosto, que é a parte de cima da boca
    t.membro((x - 20, alto - 16 - s), (x + 25, alto - 16 - s), 8, 8, ESTOFO)
    t.poligono([(x - 27, alto - 16), (x + 32, alto - 16), (x + 31, alto + 3), (x - 26, alto + 3)], ESTOFO, .4)
    for px in (-14, 3, 20):
        t.ponto(x + px, alto - 9, OURO[2])
    for px in (-6, 12):
        t.membro((x + px, alto - 21 - s), (x + px, alto + 1), .6, .6, [ESTOFO[0]] * 4)
    # Garganta, dentes e língua
    t.poligono([(x - 24, alto + 3), (x + 29, alto + 3), (x + 27, y - 9), (x - 22, y - 9)], [cor("2a0f1c")] * 4)
    t.membro((x + 6, y - 10), (x - 16 - 8 * max(0, atq), y - 10 + 5 * max(0, atq)), 3.4, 3, CAPA)
    dentes(t, x - 23, x + 28, alto + 2, 1, 7, 5)
    # Assento
    t.poligono([(x - 26, y - 11), (x + 31, y - 11), (x + 31, y + 1), (x - 26, y + 1)], ESTOFO, .4)
    t.membro((x - 21, y - 11), (x - 1, y - 11), 3, 3, ESTOFO)
    t.membro((x + 6, y - 11), (x + 26, y - 11), 3, 3, ESTOFO)
    dentes(t, x - 20, x + 26, y - 13, -1, 7, 4)
    # Braços do sofá
    for px, r in ((33, ESTOFO), (-28, ESTOFO)):
        t.membro((x + px, y - 17), (x + px, y - 3), 6, 5, r)
        t.elipse((x + px, y - 19), 7, 6, r)
        t.elipse((x + px, y - 19), 2.4, 2.2, ALMOFADA)
    # Olhos e almofada que virou topete
    for px in (-11, 9):
        olho(t, x + px, alto - 13 - s, 5.6 if not dor else 3.6, (-1, 1))
        for d in range(5):
            t.ponto(x + px - 5 + d * 2, alto - 20 - s + (d if px < 0 else 4 - d), CONTORNO)
    t.poligono([(x + 18, alto - 31 - s), (x + 33, alto - 27 - s), (x + 29, alto - 14 - s), (x + 15, alto - 18 - s)],
               ALMOFADA, .4)
    return t.fecha()


# ---------------------------------------------------------------- alimentação
PAO = [cor(c) for c in ("7a3f1c", "b8692c", "e09a48", "ffcf80")]
ALFACE = [cor(c) for c in ("24502c", "3f7f38", "74b04a", "b4dc70")]
BIFE = [cor(c) for c in ("2e1614", "52281e", "7a402c", "a8623e")]
QUEIJO = [cor(c) for c in ("b8741c", "e0a02c", "ffcf4a", "fff09a")]


def hamburguer(s=0, passo=None, atq=0, dor=0):
    t = tela()
    p = math.sin(passo) if passo is not None else 0
    dx = -10 * max(0, atq) + 5 * max(0, -atq) + 7 * dor
    x, y = X + 2 + dx * .8, Y - 12 - abs(p) * 3
    abre = 6 + s + 6 * max(0, atq) + 5 * max(0, -atq) + 2 * dor
    # Pernas curtas com botas
    for px, k in ((9, -p), (-10, p)):
        pe = (x + px - 5 * k, Y - 3 * max(0, k))
        t.membro((x + px, y), pe, 3.4, 3, PAO)
        t.membro(pe, (pe[0] - 4, pe[1]), 2.6, 2.2, COURO)
    # Braço de trás
    c = (x + 31, y - 13)
    t.membro((x + 23, y - 18), c, 3, 2.8, PAO)
    t.membro(c, (x + 30 + 3 * p, y - 3), 2.8, 3.4, PAO)
    # Pão de baixo, carne e queijo escorrendo
    t.membro((x - 18, y - 4), (x + 19, y - 4), 6, 6, PAO)
    t.membro((x - 21, y - 11), (x + 22, y - 11), 4.4, 4.4, BIFE)
    t.poligono([(x - 24, y - 16), (x + 25, y - 16), (x + 22, y - 12), (x + 12, y - 13), (x + 7, y - 6), (x + 2, y - 13),
                (x - 9, y - 13), (x - 14, y - 4), (x - 18, y - 13)], QUEIJO, 1)
    # Boca e dentes
    m = y - 16 - abre
    t.poligono([(x - 22, m), (x + 23, m), (x + 23, y - 15), (x - 22, y - 15)], [cor("2a0f14")] * 4)
    dentes(t, x - 20, x + 20, y - 15, -1, 6, 4)
    # Alface e pão de cima
    for i in range(10):
        t.elipse((x - 23 + i * 5.2, m + (i % 2) * 1.6), 4, 2.6, ALFACE)
    dentes(t, x - 20, x + 20, m + 2, 1, 6, 5)
    t.elipse((x, m - 9 - s), 26, 15, PAO)
    t.membro((x - 22, m - 3), (x + 23, m - 3), 3, 3, PAO)
    for gx, gy in ((-9, -20), (1, -22), (11, -19), (18, -13), (-3, -17), (8, -14)):
        t.ponto(x + gx, m + gy - s, OSSO[3])
        t.ponto(x + gx + 1, m + gy - s, OSSO[2])
    for px in (-13, 3):
        olho(t, x + px, m - 8 - s, 4.4 if not dor else 2.8)
        t.membro((x + px - 4, m - 14 - s + (0 if px < 0 else 3)), (x + px + 4, m - 14 - s + (3 if px < 0 else 0)),
                 1, 1, BIFE)
    # Garfo no braço da frente
    if atq < 0:
        c, mao, g = (x - 17, y - 34), (x - 9, y - 43), -140
    elif atq > 0:
        c, mao, g = (x - 32, y - 20), (x - 38 - 4 * atq, y - 18), -84
    else:
        c, mao, g = (x - 31, y - 12), (x - 35, y - 21 + s), -172
    t.membro((x - 21, y - 18), c, 3, 2.8, PAO)
    a, b = anda(mao, g + 180, 12), anda(mao, g, 15)
    t.membro(a, b, 1.2, 1.2, FERRO)
    e, d = anda(b, g + 90, 4), anda(b, g - 90, 4)
    t.membro(e, d, 1.2, 1.2, FERRO)
    for o in (e, b, d):
        t.membro(o, anda(o, g, 8), 1, .7, FERRO)
    t.membro(c, mao, 2.8, 3.4, PAO)
    return t.fecha()


# ---------------------------------------------------------------- sono
MANTO = [cor(c) for c in ("1c2450", "33417e", "5a6fb4", "a4b8ec")]


def insonia(s=0, passo=None, atq=0, dor=0):
    t = tela()
    p = math.sin(passo) if passo is not None else s * .6
    dx = -12 * max(0, atq) + 6 * max(0, -atq) + 7 * dor
    x, y = X + dx, Y - 44 + 2.4 * s + p * 2 + 3 * max(0, atq)
    # Manto que termina em pontas e não toca o chão
    pontas = [(x - 17, y + 2)]
    for i in range(7):
        px = x - 18 + i * 7 + (4 + i) * -dx * .05 + 2 * math.sin(s * 2 + i)
        pontas.append((px, y + 34 - (i % 2) * 9 + 2 * math.sin(p * 2 + i * 1.7)))
    pontas += [(x + 24 - dx * .3, y + 24), (x + 18, y + 2)]
    t.poligono(pontas, MANTO, 0)
    t.poligono([(x - 14, y), (x + 8, y), (x + 9, y + 22), (x + 2, y + 29), (x - 4, y + 20), (x - 11, y + 27)], MANTO, .4)
    # Braço de trás
    m = (x + 25, y + 12 + 2 * s)
    t.membro((x + 13, y + 3), m, 4, 2.6, MANTO)
    for d in (-3, 0, 3):
        t.membro(m, (m[0] + 4, m[1] + 4 + d), 1, .6, MANTO)
    # Cabeça com touca de dormir caída
    t.elipse((x, y - 9), 17, 15, MANTO)
    t.poligono([(x - 15, y - 17), (x + 15, y - 19), (x + 21, y - 30), (x + 32, y - 22 + 2 * s), (x + 20, y - 38),
                (x + 2, y - 37)], PASTA, 1)
    t.poligono([(x + 6, y - 18), (x + 15, y - 19), (x + 21, y - 30), (x + 14, y - 35)], PASTA, .4)
    t.membro((x - 15, y - 18), (x + 15, y - 20), 2.8, 2.8, BRANCO)
    t.elipse((x + 32, y - 20 + 2 * s), 3.6, 3.6, BRANCO)
    # Olhos arregalados, com olheiras
    for px, r in ((-9, 7), (7, 7.6)):
        t.elipse((x + px, y - 6), r + 1.4, r + 1.6, [MANTO[0]] * 4)
        olho(t, x + px, y - 7, r if not dor else 3.4, (-1, 0), veias=True)
    if atq:
        t.elipse((x - 3, y + 6), 5, 4.4, [CONTORNO] * 4)
        dentes(t, x - 7, x + 2, y + 3, 1, 3, 2)
    else:
        for i in range(-6, 3):
            t.ponto(x + i, y + 5 + (i % 2), CONTORNO)
    # Despertador como arma
    if atq < 0:
        m = (x - 14, y - 24)
    elif atq > 0:
        m = (x - 27 - 5 * atq, y + 10)
    else:
        m = (x - 25, y + 8 + s)
    t.membro((x - 12, y + 3), m, 4, 2.8, MANTO)
    rx, ry = m[0] - 5, m[1] - 1
    for sx in (-5, 5):
        t.elipse((rx + sx, ry - 8), 3, 2.6, OURO)
        t.membro((rx + sx * .6, ry + 6), (rx + sx, ry + 9), 1, 1, OURO)
    t.elipse((rx, ry), 8, 8, OURO)
    t.elipse((rx, ry), 6, 6, BRANCO)
    t.membro((rx, ry), (rx, ry - 4), .6, .6, [CONTORNO] * 4)
    t.membro((rx, ry), (rx + 3, ry + 1), .6, .6, [CONTORNO] * 4)
    return t.fecha()


def quadros(desenho):
    q = [desenho(s=math.sin(i / 4 * math.tau)) for i in range(4)]
    q += [desenho(passo=i / 6 * math.tau) for i in range(6)]
    q += [desenho(atq=k) for k in (-.6, -1, 1, .85, .5, 0)]
    q += [desenho(dor=k) for k in (1, .5)]
    q += [tomba(desenho(dor=1), (X + 20, 60), g, d) for g, d in ((14, 0), (44, 0), (80, 0), (82, .45), (82, .8))]
    return q


MONSTROS = {
    "lesma": lesma,
    "papelada": papelada,
    "sofa": sofa,
    "hamburguer": hamburguer,
    "insonia": insonia,
}


def gerar():
    for nome, desenho in MONSTROS.items():
        folha(quadros(desenho), f"{nome}.png")
    import arte_carcereiro
    arte_carcereiro.gerar()
