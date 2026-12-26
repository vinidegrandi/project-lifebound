"""O cenário da tela inicial: um santuário vazio, na beira de um penhasco.

O dia nasce atrás do castelo, no fim da estrada. A fogueira está acesa, a espada
da logo espera fincada na pedra, e ainda não há ninguém ali: a pessoa só entra na
história depois do toque. É sempre a mesma hora, ao contrário dos refúgios.
"""
import math

import numpy as np
from PIL import Image

from gerar_arte import ACO, BAYER, CAPA, CONTORNO, COURO, IMAGENS, LAMINA, Tela, cor, degrade, roda_de_pedras

W, H = 320, 680
MEIO = 160
HORIZONTE = 418
CHAO = 462  # onde o terraço começa
FOGO = (160, 500)  # a base da chama

_yy, _xx = np.mgrid[0:H, 0:W]
_trama = np.tile(BAYER, (H // 4, W // 4))

PEDRA = [cor(c) for c in ("241c38", "372c4c", "4d4062", "6b5b7c")]
PEDRA_ESCURA = [cor(c) for c in ("191329", "271f3a", "382e4e", "50446a")]


def _pontilha(a, onde, forca, c):
    """Pinta com a cor c os pontos em que a força, de 0 a 1, passa da trama."""
    a[onde & (_trama < forca)] = cor(c)


def _ceu(rng):
    a = np.zeros((H, W, 3), np.uint8)
    tons = ("080818", "0a091c", "0d0c23", "120f2b", "181334", "20173f", "2a1b49", "372152", "4a275a", "652e5d",
            "8c3a5b", "bd5151", "e47a48", "f6a552", "fdcc74")
    a[:HORIZONTE + 30] = degrade([cor(c) for c in tons], W, HORIZONTE + 30, .9)
    for _ in range(150):
        x, y = rng.integers(0, W), int(rng.random() ** 1.3 * 330)
        a[y, x] = cor(("4a4a7a", "8f8fc0", "fff4d0")[rng.integers(0, 3)])
    for x, y in ((44, 150), (272, 118), (222, 64), (96, 42), (286, 236)):
        for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
            a[y + dy, x + dx] = cor("fff4d0" if dx == dy == 0 else "6f6fa6")
    # O sol sai de trás do castelo.
    d = np.hypot(_xx - MEIO, (_yy - 404) * 1.05)
    _pontilha(a, d < 96, (96 - d) / 110, "f08a4c")
    _pontilha(a, d < 64, (64 - d) / 50, "fbb35c")
    a[d < 38] = cor("ffdf83")
    a[d < 35] = cor("fff4d0")
    # Nuvens finas, acesas por baixo.
    for y, x0, larg, claro, escuro in ((352, 6, 96, "b04a58", "6a2f5c"), (340, 214, 100, "8f3f5a", "54295c"),
                                       (372, 206, 116, "f08a4c", "9b4058"), (386, -20, 120, "f6a552", "b04a58"),
                                       (312, 24, 70, "5a2b5c", "3c2356"), (300, 236, 70, "54295c", "3c2356")):
        for i, k in enumerate((.35, .7, 1, .8, .45)):
            m = int(larg * (1 - k) / 2)
            a[y + i, max(0, x0 + m):max(0, min(W, x0 + larg - m))] = cor(claro if i > 2 else escuro)
    return a


def _serras(a):
    x = np.arange(W)
    for base, amp, f, fase, c, neblina in ((404, 15, 1.1, .6, "8a3f5e", "e47a48"), (422, 12, 1.7, 2.9, "5b2c55", "b04a58"),
                                           (440, 9, 2.3, 4.6, "3a2048", "74325d")):
        # No meio elas descem, para o vale e o castelo.
        vale = 9 * np.exp(-((x - MEIO) / 46) ** 2)
        topo = base + vale - amp * (np.sin(x * .022 * f + fase) + .5 * np.sin(x * .057 * f + fase) + .2 * np.sin(x * .19))
        serra = _yy > topo
        a[serra] = cor(c)
        _pontilha(a, serra, (_yy - base) / 60, neblina)
        if base == 404:
            _castelo(a)


def _castelo(a):
    """Longe, no fim da estrada, contra o sol."""
    escuro, luz, janela = cor("3a1c44"), cor("8f3f5a"), cor("ffdf83")

    def bloco(x0, x1, topo, base=404):
        a[topo:base, x0:x1] = escuro
        a[topo:base, x0] = luz

    def torre(cx, larg, topo, telhado):
        x0 = cx - larg // 2
        bloco(x0, x0 + larg, topo)
        a[topo:topo + 2, x0 - 1:x0 + larg + 1] = escuro
        for i in range(telhado):
            meio = (larg / 2 + 1) * (i + 1) / telhado
            a[topo - telhado + i, round(cx - meio):round(cx + meio)] = escuro
            a[topo - telhado + i, round(cx - meio)] = luz

    # O penhasco em que ele fica.
    for y in range(402, 432):
        larg = 27 + (y - 402) * 1.1 + 2 * math.sin(y * .9)
        a[y, int(MEIO - larg):int(MEIO + larg)] = escuro
    bloco(138, 183, 392)
    for x in range(138, 183, 4):
        a[390:392, x:x + 2] = escuro
    torre(141, 7, 382, 9)
    torre(179, 7, 378, 11)
    torre(151, 8, 370, 12)
    torre(170, 7, 374, 10)
    torre(161, 11, 356, 17)
    a[334:340, 161] = escuro
    a[334:337, 162:166] = escuro
    for x, y in ((160, 362), (162, 370), (150, 376), (170, 380), (141, 388), (179, 385), (156, 398), (166, 398)):
        a[y:y + 2, x] = janela


def _estrada(a):
    """Desce do castelo, em curvas, até a escada do terraço."""
    for y in range(424, CHAO + 4):
        p = (y - 424) / (CHAO + 4 - 424)
        cx = MEIO + math.sin(p * 8.4 + 2.6) * (8 + 26 * p) * (1 - p ** 3)
        larg = .8 + 6 * p * p
        x0, x1 = round(cx - larg), round(cx + larg)
        a[y, x0:x1 + 1] = cor("c4654f" if p < .5 else "a0545a")
        a[y, x0] = cor("f0a05c")


def _alvenaria(a, mask, claro=0, lado=1):
    """Blocos de pedra. O lado de dentro, virado para o sol e o fogo, é aceso."""
    fiada = _yy // 10
    col = (_xx + (fiada % 2) * 7) // 14
    tons = np.array([cor(c) for c in ("2b2240", "332948", "3a2f50", "2f2544")])
    cores = tons[(fiada * 7 + col * 5 + fiada * col) % 4] + claro
    cores[(_yy % 10 == 0) | ((_xx + (fiada % 2) * 7) % 14 == 0)] = np.array(cor("1a1429")) + claro
    a[mask] = np.clip(cores, 0, 255)[mask]
    a[mask & ~np.roll(mask, lado, 1)] = cor("150f22")
    a[mask & ~np.roll(mask, -1, 0)] = cor("150f22")
    a[mask & ~np.roll(mask, 1, 0)] = cor("6b5b7c")
    a[mask & ~np.roll(mask, -lado, 1)] = cor("c4654f")
    a[np.roll(mask & ~np.roll(mask, -lado, 1), -lado, 1) & mask] = cor("7d4458")


def _colunas(a, rng):
    """O que sobrou do portal: a da esquerda ainda segura um pedaço do arco."""
    x = np.arange(W)
    topo = 236 + (x * 7 % 11)
    esq = (_xx >= 36) & (_xx < 58) & (_yy > 250) & (_yy < CHAO + 14)
    r = np.hypot(_xx - 132, _yy - 252)
    arco = (r > 75) & (r < 95) & (_yy <= 252) & (_yy > 178) & (_xx < 74 + (_yy // 6 * 5 % 11))
    _alvenaria(a, arco, 0, 1)
    _alvenaria(a, esq, 0, 1)
    dire = (_xx >= 264) & (_xx < 286) & (_yy > 330 + (x * 13 % 17) + (285 - x) * .8) & (_yy < CHAO + 14)
    _alvenaria(a, dire, 0, -1)
    muro = (((_xx < 36) & (_yy > 372 + (x // 7 * 11 % 23) - (30 - x) * .6))
            | ((_xx >= 286) & (_yy > 398 + (x // 6 * 7 % 19) - (x - 286) * .7))) & (_yy < CHAO + 10)
    _alvenaria(a, muro, -8, 1)
    for x0, y0, y1, e, lado in ((36, 246, 254, 4, 1), (36, CHAO + 6, CHAO + 16, 5, 1), (264, CHAO + 6, CHAO + 16, 5, -1)):
        faixa = (_xx >= x0 - e) & (_xx < x0 + 22 + e) & (_yy >= y0) & (_yy < y1)
        a[faixa] = cor("4d4062")
        a[faixa & (_yy == y0)] = cor("8a7898")
        a[faixa & (_yy == y1 - 1)] = cor("150f22")
        a[faixa & (_xx == (x0 + 21 + e if lado > 0 else x0 - e))] = cor("d6774f")
    # Era caindo.
    for px, y0, comp in ((40, 254, 70), (48, 254, 44), (54, 254, 88), (60, 222, 26), (268, 352, 40), (276, 346, 66),
                         (283, 344, 30), (20, 372, 40), (306, 396, 34)):
        gx = px
        for i in range(comp):
            gx += rng.integers(-1, 2)
            for e in (-1, 0, 1):
                if rng.random() < .8 - .55 * i / comp and 0 <= gx + e < W:
                    a[y0 + i, gx + e] = cor(("1d3230", "2c4a3a", "4a6b42")[rng.integers(0, 3)])


def _estatua(quebrada=False):
    """Um cavaleiro de pedra, de frente, com as mãos na espada. 64x124, com os pés em y = 100."""
    t = Tela(64, 124, 32, 4)
    t.poligono([(-13, 24), (13, 24), (17, 60), (19, 98), (-19, 98), (-17, 60)], PEDRA_ESCURA, .1)
    # Pregas do manto
    for x0, x1 in ((-9, -13), (9, 13), (-5, -6), (5, 6)):
        t.membro((x0, 50), (x1, 97), 1.6, 2.2, PEDRA_ESCURA)
    t.membro((-4, 62), (-5, 94), 4, 4.4, PEDRA)
    t.membro((4, 62), (5, 94), 4, 4.4, PEDRA)
    t.poligono([(-10, 24), (10, 24), (9, 48), (11, 66), (-11, 66), (-9, 48)], PEDRA, .4)
    t.membro((-8, 50), (8, 50), 1.6, 1.6, PEDRA_ESCURA)
    # Espada, com a ponta no chão
    t.membro((0, 46), (0, 97), 2, 1.4, PEDRA)
    t.membro((-8, 48), (8, 48), 1.5, 1.5, PEDRA)
    for l in (-1, 1):
        t.membro((l * 13, 27), (l * 15, 39), 4.4, 3.8, PEDRA)
        t.membro((l * 15, 39), (l * 2, 43), 3.6, 3, PEDRA)
        t.elipse((l * 13, 25), 6.4, 5.6, PEDRA)
    if quebrada:
        t.poligono([(-5, 17), (-1, 20), (2, 16), (5, 21), (5, 25), (-5, 25)], PEDRA, .3)
        # Um corvo pousado no que sobrou.
        corvo = ("...##.....", "..#o##....", ".#####....", "...#####..", "...######.", "....#######", ".....##.###",
                 ".....#.....")
        for j, linha in enumerate(corvo):
            for i, c in enumerate(linha):
                if c != ".":
                    t.ponto(i - 6, j + 9, cor("ffdf83" if c == "o" else "0a0814"))
    else:
        t.membro((0, 18), (0, 22), 5, 6, PEDRA_ESCURA)
        t.elipse((0, 10), 7.6, 9.4, PEDRA)
        t.poligono([(-1.4, 1), (1.4, 1), (1.4, 20), (-1.4, 20)], PEDRA, .9)
        for x in range(-5, 6):
            if x:
                t.ponto(x, 10, CONTORNO)
    # Pedestal
    t.poligono([(-22, 98), (22, 98), (22, 103), (-22, 103)], PEDRA, .9)
    t.poligono([(-19, 103), (19, 103), (19, 118), (-19, 118)], PEDRA, .3)
    return np.array(t.fecha())


def _cola(a, peca, x, y, sol):
    """Põe a peça no cenário, com um fio de luz do lado do sol: 1 à direita, -1 à esquerda."""
    corpo = (peca[..., 3] > 0) & (peca[..., :3] != np.array(CONTORNO)).any(-1)
    corpo &= (peca[..., :3] != np.array(cor("0a0814"))).any(-1)
    for i, tom in ((1, "e08a5a"), (2, "93546a")):
        fora = ~np.roll(corpo, -sol * i, 1)
        for j in range(1, i):
            fora &= np.roll(corpo, -sol * j, 1)
        fio = corpo & fora
        peca[fio, :3] = cor(tom)
    h, w = peca.shape[:2]
    m = peca[..., 3] > 0
    a[y:y + h, x:x + w][m] = peca[..., :3][m]


def _terraco(a, rng):
    beira = CHAO + (np.arange(W) * 5 % 7 // 3)
    chao = _yy >= beira
    terra = [cor(c) for c in ("6a4a62", "57405a", "463650", "382c46", "2b233a", "201a2f", "171325", "100d1b", "0c0a16", "0a0813")]
    a[chao] = degrade(terra, W, H, .8)[chao]
    piso = np.zeros((H, W, 3), np.uint8)
    piso[CHAO:] = degrade(terra, W, H - CHAO, .8)
    a[chao] = piso[chao]
    a[(_yy >= beira) & (_yy < beira + 2)] = cor("c4654f")
    y, passo, l = CHAO + 9, 9, 0
    while y < H:
        a[y] = (a[y] * .66).astype(np.uint8)
        for px in range(-300, W + 300, 40):
            k = int(MEIO + (px + (l % 2) * 20 - MEIO) * (1 + l * .2))
            if 0 <= k < W:
                a[max(y - passo, CHAO + 3):y, k] = (a[max(y - passo, CHAO + 3):y, k] * .7).astype(np.uint8)
        passo += 3
        y += passo
        l += 1
    # Os degraus redondos em volta da fogueira.
    for rx, ry, cy, claro in ((104, 27, 512, 0), (78, 20, 506, 8), (52, 13, 500, 16)):
        lateral = (((_xx - MEIO) / rx) ** 2 + ((_yy - cy - 6) / ry) ** 2 < 1) & (_yy > cy)
        lateral |= (np.abs(_xx - MEIO) < rx) & (_yy >= cy) & (_yy < cy + 6)
        cima = ((_xx - MEIO) / rx) ** 2 + ((_yy - cy) / ry) ** 2 < 1
        ang = np.degrees(np.arctan2((_yy - cy) / ry, (_xx - MEIO) / rx))
        a[lateral] = np.array(cor("2a2038")) + claro // 2
        a[lateral & (np.abs(ang % 15 - 7) < .6)] = cor("150f22")
        a[cima] = np.array(cor("4a3a56")) + claro
        dentro = ((_xx - MEIO) / rx) ** 2 + ((_yy - cy) / ry) ** 2
        a[cima & (np.abs(ang % 15 - 7) < .55)] = np.array(cor("2f253f")) + claro
        a[cima & (dentro > .93) & (_yy > cy)] = cor("9a6a72")
    # Musgo e mato nas juntas.
    for _ in range(130):
        x, y = rng.integers(0, W), rng.integers(CHAO + 2, H - 4)
        if ((x - MEIO) / 108) ** 2 + ((y - 514) / 34) ** 2 < 1:
            continue
        alto = rng.integers(2, 5 + (y - CHAO) // 40)
        inclina = rng.uniform(-.5, .5)
        for i in range(alto):
            gx = int(x + inclina * i)
            if 0 <= gx < W:
                a[y - i, gx] = cor(("16241f", "22382c", "3b5236")[min(2, i // 2)])


def _luz_do_fogo(a, so):
    d = np.hypot(_xx - FOGO[0], (_yy - FOGO[1]) * np.where(_yy > FOGO[1] - 20, 1.9, 1.1))
    f = np.clip((1 - d / 128) * 4 + _trama - .5, 0, 3).astype(int)
    ganho = np.array([[1, 1, 1], [1.28, 1.08, .94], [1.65, 1.22, .88], [2.1, 1.4, .86]])[f]
    a[so] = np.clip(a * ganho, 0, 255).astype(np.uint8)[so]


def cenario():
    rng = np.random.default_rng(26)
    a = _ceu(rng)
    _serras(a)
    _estrada(a)
    longe = a.copy()
    _terraco(a, rng)
    _colunas(a, rng)
    _cola(a, _estatua(), 48, 364, 1)
    _cola(a, _estatua(quebrada=True), 208, 364, -1)
    # Pedras caídas.
    for cx, cy, rx, ry in ((30, 494, 15, 9), (48, 501, 8, 5), (292, 500, 13, 8), (274, 505, 7, 4), (14, 560, 18, 10), (304, 578, 20, 11)):
        nx, ny = (_xx - cx) / rx, (_yy - cy) / ry
        m = nx * nx + ny * ny < 1
        a[m] = np.array(PEDRA, np.uint8)[np.digitize(-ny - abs(nx) * .4, [-.5, .2, .7])][m]
    _luz_do_fogo(a, (a != longe).any(-1))
    pedras = roda_de_pedras()
    h, w = pedras.shape[:2]
    m = pedras[..., 3] > 0
    a[FOGO[1] - 16:FOGO[1] + 16, FOGO[0] - 30:FOGO[0] + 30][m] = pedras[..., :3][m]
    return a


QUADROS = 10


def espada():
    """A espada da logo, fincada na pedra, com o pano ao vento. Quadros de 72x64; a pedra fica em y = 60."""
    quadros = []
    for q in range(QUADROS):
        fase = q / QUADROS * math.tau
        t = Tela(72, 64, 14, 0)
        t.poligono([(-2.6, 20), (2.6, 20), (2.6, 60), (-2.6, 60)], LAMINA, .5)
        for y in range(20, 60):
            t.ponto(-2, y, cor("ffffff"))
            t.ponto(0, y, cor("5b6b88"))
            t.ponto(2, y, cor("f5a85c" if y > 40 else "9fb2c8"))
        t.membro((-8, 18), (8, 18), 1.7, 1.7, ACO)
        t.membro((0, 8), (0, 16), 1.6, 1.6, COURO)
        t.elipse((0, 5), 3, 3, ACO)
        # O pano sai do punho.
        comprido = 36
        for i in range(comprido):
            p = i / comprido
            y = 10 + i * .22 + math.sin(i * .24 - fase) * 3.4 * p ** .7
            inclina = math.cos(i * .24 - fase)
            tom = CAPA[1] if inclina > .5 else CAPA[3] if inclina < -.5 else CAPA[2]
            corte = max(0, i - comprido + 5)
            for j in range(6):
                if abs(j - 2.5) >= corte * .6:
                    t.ponto(2 + i, y + j, CAPA[3] if j == 0 else tom)
        t.membro((-2, 12), (2, 12), 2, 2, CAPA)
        quadros.append(t.fecha())
    return quadros


def gerar():
    Image.fromarray(cenario()).save(IMAGENS / "abertura.png", optimize=True)
    q = espada()
    folha = Image.new("RGBA", (72 * QUADROS, 64))
    for i, img in enumerate(q):
        folha.paste(img, (72 * i, 0))
    folha.save(IMAGENS / "abertura_espada.png", optimize=True)


if __name__ == "__main__":
    gerar()
