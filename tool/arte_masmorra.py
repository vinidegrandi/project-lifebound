"""A masmorra da expedição: o salão com as três portas e o que aparece nele."""
import math

import numpy as np
from PIL import Image

from gerar_arte import (ACO, ACO_ESCURO, BAYER, CAPA, CONTORNO, COURO, FERRO, H, IMAGENS, OSSO, OURO, Tela, W, cor,
                        degrade)

CHAO = 346
PORTAS = (102, 160, 218)
TOCHAS = (131, 189)
yy, xx = np.mgrid[0:H, 0:W]
TRAMA = np.tile(BAYER, (H // 4, W // 4))
PEDRA = [cor(c) for c in ("1c1a30", "262440", "312e4e", "3f3b60")]


def tijolos(a, y0, y1, alto, largo, tons, rng):
    for l, y in enumerate(range(y0, y1, alto)):
        for x in range(-(l % 2) * largo // 2, W, largo):
            x0, x1, fim = max(x, 0), min(x + largo - 1, W), min(y + alto - 1, y1)
            if x1 <= x0:
                continue
            a[y:fim, x0:x1] = tons[rng.integers(0, len(tons))]
            a[y, x0:x1] = np.minimum(a[y, x0:x1].astype(int) + 12, 255)


def porta(a, x, meia=17, alto=62):
    """Arco de pedra com o corredor escuro atrás."""
    topo = CHAO - alto + meia
    def vao(m):
        return (np.abs(xx - x + .5) < m) & (yy < CHAO) & ((yy >= topo) | (np.hypot(xx - x + .5, yy - topo) < m))
    fora, dentro = vao(meia + 6), vao(meia)
    ang = np.degrees(np.arctan2(topo - yy, xx - x + .5))
    junta = np.where(yy < topo, (ang % 26) < 2.4, (yy - topo) % 11 == 0)
    a[fora] = PEDRA[3]
    a[fora & junta] = PEDRA[0]
    a[fora & ~vao(meia + 5)] = cor("565180")
    a[vao(meia + 1)] = cor("0f0b18")
    fundo = np.clip((yy - topo + 14) / alto, 0, 1)
    a[dentro] = cor("0b0914")
    a[dentro & (TRAMA < fundo * .55)] = cor("1b1730")
    # Os degraus que descem
    for i, y in enumerate((CHAO - 4, CHAO - 9, CHAO - 13)):
        larg = meia - 1 - i * 3
        a[y:y + 2, x - larg:x + larg] = PEDRA[2 - i] if i < 2 else cor("201d36")
    # A pedra do alto do arco
    k = (np.abs(xx - x + .5) < 5) & (yy > topo - meia - 9) & (yy < topo - meia + 2)
    a[k] = cor("565180")
    a[k & (yy == topo - meia + 1)] = PEDRA[0]
    return dentro


def coluna(a, x):
    m = np.abs(xx - x + .5)
    for meia, y0, y1 in ((9, 0, CHAO), (12, 226, 234), (14, 218, 226), (12, CHAO - 8, CHAO - 2), (14, CHAO - 3, CHAO + 4)):
        p = (m < meia) & (yy >= y0) & (yy < y1)
        k = (xx - x + meia) / (2 * meia)
        a[p] = PEDRA[1]
        a[p & (k < .62 + TRAMA * .2)] = PEDRA[2]
        a[p & (k < .3 + TRAMA * .2)] = PEDRA[3]
        a[p & (k < .1)] = cor("565180")
        a[p & (yy == y1 - 1)] = PEDRA[0]
    for y in range(24, 218, 32):
        a[y, x - 9:x + 9] = PEDRA[0]


def salao(funda=False):
    """O salão das três portas. O de baixo, depois do chefe, é frio, e o fogo das
    tochas dele é azul."""
    rng = np.random.default_rng(12)
    a = np.zeros((H, W, 3), np.uint8)
    tijolos(a, 0, CHAO, 11, 26, PEDRA[:2] + PEDRA[1:3], rng)
    # Quanto mais alto, mais escuro.
    escuro = np.clip((250 - yy) / 210, 0, 1)
    a[TRAMA < escuro * 1.05] = cor("100d1e")
    # As abóbadas entre as colunas
    for x in (-36, 160, 356):
        d = np.hypot((xx - x) / 1.12, yy - 214)
        arco = (yy < 214) & (d > 80) & (d < 88)
        a[arco] = PEDRA[1]
        a[arco & (d > 86.5)] = PEDRA[3]
    # Umidade que escorre pela parede
    for _ in range(26):
        x, y, n = rng.integers(0, W), rng.integers(200, 300), rng.integers(6, 26)
        a[y:y + n, x] = (a[y:y + n, x] * .8).astype(np.uint8)
    vaos = np.zeros((H, W), bool)
    for x in PORTAS:
        vaos |= porta(a, x)
    for x in (62, 258):
        coluna(a, x)
    # O chão, com as lajes em perspectiva
    a[CHAO:] = degrade([cor(c) for c in ("3a3550", "322e48", "28243c", "1c192c", "12101e", "0d0b16")], W, H - CHAO, .8)
    y, passo = CHAO + 8, 9
    a[CHAO] = cor("565180")
    l = 0
    while y < H:
        a[y] = (a[y] * .62).astype(np.uint8)
        for px in range(-30 + (l % 2) * 17, W + 30, 34):
            k = int(160 + (px - 160) * (1 + l * .16))
            if 0 <= k < W:
                a[max(y - passo, CHAO + 2):y, k] = (a[max(y - passo, CHAO + 2):y, k] * .72).astype(np.uint8)
        passo += 3
        y += passo
        l += 1
    # Um tapete gasto leva à porta do meio.
    larg = 13 + (yy - CHAO) * .2
    tapete = (yy > CHAO) & (np.abs(xx - 160 + .5) < larg)
    a[tapete] = (a[tapete] * [1.5, .62, .75]).clip(0, 255).astype(np.uint8)
    a[tapete & (np.abs(xx - 160 + .5) > larg - 3) & (np.abs(xx - 160 + .5) < larg - 1)] = cor("8a5836")
    longe, perto, soma = (1.28, 1.1, .95), (1.3, 1.1, .85), [12, 6, 0]
    if funda:
        a = np.clip(a @ np.array([[.6, .05, .1], [.05, .95, .12], [.05, .16, .82]]), 0, 255).astype(np.uint8)
        longe, perto, soma = (.97, 1.09, 1.16), (.98, 1.12, 1.18), [0, 4, 8]
    # Luz das tochas
    for x in TOCHAS:
        for raio, forca, tinta in ((74, .5, longe), (40, .75, perto)):
            d = np.hypot(xx - x, (yy - 280) * 1.05)
            m = (d < raio) & ~vaos & (TRAMA < (raio - d) / raio * forca * 1.6)
            a[m] = np.clip(a[m] * tinta + soma, 0, 255).astype(np.uint8)
    return Image.fromarray(a)


def bau(aberto):
    t = Tela(56, 48, 28, 44)
    t.poligono([(-17, -14), (17, -14), (16, 0), (-16, 0)], COURO, .5)
    t.membro((-15, -3), (15, -3), 1.6, 1.6, COURO)
    if aberto:
        t.poligono([(-17, -15), (17, -15), (14, -20), (-14, -20)], [cor("0f0b18")] * 4)
        t.poligono([(-15, -19), (15, -19), (17, -31), (-17, -31)], COURO, 0)
        t.membro((-17, -31), (17, -31), 1.4, 1.4, OURO)
        for x, y in ((-9, -16), (-3, -18), (4, -17), (10, -16), (0, -15), (-6, -15), (7, -15)):
            t.elipse((x, y), 3, 2.2, OURO)
    else:
        t.elipse((0, -15), 17, 9, COURO)
        t.poligono([(-17, -15), (17, -15), (17, -11), (-17, -11)], COURO, 0)
    for x in (-14, 14):
        t.membro((x, -13), (x, -1), 1.5, 1.5, OURO)
    t.membro((-16, -13), (16, -13), 1.1, 1.1, OURO)
    if not aberto:
        t.elipse((0, -11), 3.6, 4, OURO)
        t.ponto(0, -11, CONTORNO)
        t.ponto(0, -10, CONTORNO)
    return t.fecha()


def altar():
    t = Tela(56, 48, 28, 44)
    t.poligono([(-18, -4), (18, -4), (20, 0), (-20, 0)], ACO_ESCURO, .5)
    t.poligono([(-11, -18), (11, -18), (13, -4), (-13, -4)], ACO_ESCURO, 0)
    t.poligono([(-17, -23), (17, -23), (15, -17), (-15, -17)], ACO, .4)
    t.elipse((0, -24), 11, 3, ACO_ESCURO)
    t.elipse((0, -24.5), 9, 2, CAPA)
    for x, n in ((-6, 9), (5, 13), (8, 6)):
        t.membro((x, -22), (x, -22 + n), 1.1, .8, CAPA)
    for x in (-15, 15):
        t.membro((x, -24), (x, -30), 1.6, 1.4, OSSO)
        t.ponto(x, -33, cor("ffdf83"))
        t.ponto(x, -34, cor("ff9a3c"))
    # A runa
    for x, y in ((0, -14), (-1, -13), (1, -13), (-2, -12), (2, -12), (-1, -11), (1, -11), (0, -10), (0, -9), (0, -8)):
        t.ponto(x, y, cor("ff5a3c"))
    return t.fecha()


def mercador():
    """Encapuzado, com uma mochila maior do que ele e uma lanterna."""
    roxo = [cor(c) for c in ("241c3c", "3b2f5e", "57468a", "7c68b0")]
    t = Tela(56, 64, 28, 60)
    t.elipse((9, -27), 14, 17, COURO)
    t.membro((-3, -44), (21, -44), 4.4, 4.4, [cor(c) for c in ("2f3b2c", "4a5a3a", "6f7f4a", "9aa562")])
    t.membro((2, -17), (18, -17), 1.4, 1.4, OURO)
    t.poligono([(-13, 0), (9, 0), (5, -26), (-8, -26)], roxo, .1)
    t.elipse((-3, -24), 9, 8, roxo)
    t.elipse((-4, -36), 8.4, 8.6, roxo)
    t.elipse((-6.5, -35), 5, 5.4, [cor("0f0b18")] * 4)
    for x in (-9, -5):
        t.ponto(x, -35, cor("ffdf83"))
    t.membro((-6, -24), (-17, -21), 3, 2.4, roxo)
    t.membro((-18, -21), (-18, -17), .9, .9, FERRO)
    t.elipse((-18, -12), 4, 5, OURO)
    t.elipse((-18, -12), 2.2, 3, [cor("fff4d0")] * 4)
    return t.fecha()


def lenha():
    t = Tela(56, 48, 28, 44)
    for a, b in (((-15, -2), (11, -6)), ((15, -2), (-11, -6)), ((-13, 0), (13, 0))):
        t.membro(a, b, 2.8, 2.6, COURO)
    for x in (-19, -11, 11, 19):
        t.elipse((x, 0), 4, 3, ACO_ESCURO)
    return t.fecha()


def gerar():
    salao().save(IMAGENS / "masmorra.png")
    salao(funda=True).save(IMAGENS / "masmorra_funda.png")
    for nome, img in (("bau", bau(False)), ("bau_aberto", bau(True)), ("altar", altar()), ("lenha", lenha()), ("mercador", mercador())):
        img.save(IMAGENS / f"sala_{nome}.png")


if __name__ == "__main__":
    gerar()
