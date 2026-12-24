"""Refúgios que se abrem com o nível. Todos têm o fogo e o herói no mesmo lugar."""
import math

import numpy as np

from gerar_arte import (ACO, AMANHECER, BAYER, CAPA, CEUS, CONTORNO, COURO, DIA, ENTARDECER, FERRO, FOGO,
                        FORCA_DO_FOGO, H, NOITE, OURO, Tela, W, cola, com_topo, cor, degrade,
                        estrelas, ilumina, lua, luz_quente, nuvens, pedregulho, riscos, roda_de_fogo,
                        salva_momentos, sol)

CHAO = 346
yy, xx = np.mgrid[0:H, 0:W]
TRAMA = np.tile(BAYER, (H // 4, W // 4))
MADEIRA = [cor(c) for c in ("2a1a18", "47291f", "6b412b", "94633d")]
VIDRO = [cor(c) for c in ("1d3b33", "2f6350", "55967a", "b8e0b8")]


def retangulo(a, x0, y0, x1, y1, c, luz=None, sombra=None):
    a[y0:y1, max(x0, 0):x1] = cor(c)
    if luz:
        a[y0, max(x0, 0):x1] = cor(luz)
        a[y0:y1, max(x0, 0)] = cor(luz)
    if sombra:
        a[y1 - 1, max(x0, 0):x1] = cor(sombra)
        a[y0:y1, x1 - 1] = cor(sombra)


def brilho(a, x, y, raio, forca=.8):
    """Halo quente em volta de uma vela ou lanterna."""
    d = np.hypot(xx - x, yy - y)
    m = (d < raio) & (TRAMA < (raio - d) / raio * forca)
    a[m] = np.clip(a[m] * [1.5, 1.25, .95] + [26, 14, 0], 0, 255).astype(np.uint8)


def chao_em_perspectiva(a, terra, linha=.68, largura=34, verticais=True):
    a[CHAO:] = degrade([cor(c) for c in terra], W, H - CHAO, .8)
    y, passo, l = CHAO + 8, 9, 0
    while y < H:
        a[y] = (a[y] * linha).astype(np.uint8)
        if verticais:
            for px in range(-30 + (l % 2) * largura // 2, W + 30, largura):
                k = int(160 + (px - 160) * (1 + l * .16))
                if 0 <= k < W:
                    y0 = max(y - passo, CHAO + 2)
                    a[y0:y, k] = (a[y0:y, k] * .72).astype(np.uint8)
        passo += 3
        y += passo
        l += 1


def feixe(a, x0, x1, y0, y1, inclina, tinta, forca):
    """Luz que entra por uma janela e desce até o chão, pontilhada."""
    x = xx - (yy - y1) * inclina * (yy > y1)
    m = (x >= x0) & (x < x1) & (yy > y1) & (yy < CHAO + 48) & (TRAMA < np.where(yy >= CHAO, .8, .3))
    a[m] = np.clip(a[m] * (1 + np.array(tinta) * forca) + np.array(tinta) * 14 * forca, 0, 255).astype(np.uint8)


# Dentro de casa a luz de fora muda menos.
LUZ_INTERNA = {
    AMANHECER: (.9, (1.06, 1.0, 1.02), 1),
    DIA: (.7, (1.04, 1.04, 1.0), .95),
    ENTARDECER: (.92, (1.12, .98, .9), 1),
    NOITE: None,
}
# (inclinação, tinta, força) da luz que entra pelas janelas.
FEIXE = {
    AMANHECER: (.75, (.9, .6, .45), .55),
    DIA: (.12, (.8, .75, .55), .75),
    ENTARDECER: (-.75, (1, .5, .15), .7),
    NOITE: (.2, (.15, .3, .6), .3),
}


def clareira(m):
    """Acampamento na mata. A arte de base é a do fim da tarde."""
    rng = np.random.default_rng(5)
    a = np.zeros((H, W, 3), np.uint8)
    ceu = CEUS.get(m, ("0a1024", "0f1832", "152442", "1d3352", "294664", "3a5c74", "527482", "6f8d90"))
    a[:CHAO] = degrade([cor(c) for c in ceu], W, CHAO, .9)
    estrelas(a, np.random.default_rng(6), 80, 1.4, 240, ("50708a", "9fc0c8", "fff4d0"), m)
    if m == NOITE:
        lua(a, 168, 186, 24, "3a5c74")
        riscos(a, ((150, 190, 100, "1d3352"), (214, 60, 100, "3a5c74"), (232, 170, 90, "527482")))
    else:
        sol(a, m, *{AMANHECER: (140, 258), DIA: (166, 156), ENTARDECER: (196, 262)}[m])
    if m == DIA:
        nuvens(a, ((84, 186, 66), (250, 170, 60), (196, 240, 50)))
    elif m == AMANHECER:
        riscos(a, ((130, 40, 110, "a07aa2"), (166, 170, 120, "e8a69a"), (200, 40, 100, "f6c69c"),
                   (222, 150, 110, "fbdcae")))
    elif m == ENTARDECER:
        riscos(a, ((120, 30, 110, "87405a"), (150, 190, 120, "b65a55"), (182, 10, 90, "dd8150"),
                   (206, 150, 130, "f2ab5c")))
    serras = {AMANHECER: ("a78aa8", "7e6d92"), DIA: ("86b0c8", "5f958c"), ENTARDECER: ("8a4a62", "643a58"),
              NOITE: ("2b4a5c", "1f384a")}[m]
    x = np.arange(W)
    for base, amp, f, c in ((276, 26, 1.0, serras[0]), (300, 14, 2.1, serras[1])):
        topo = base - amp * (np.sin(x * .021 * f + .6) + .4 * np.sin(x * .07 * f))
        a[(yy > topo) & (yy < CHAO)] = cor(c)

    # Cor e ponta iluminada dos pinheiros, do fundo para a frente
    fundo, mata, lado, frente = {
        AMANHECER: (("6a5a80", "a07c94"), ("3f3f62", "8a6c84"), ("2f3452", "755c74"), ("262b44", "644e64")),
        DIA: (("4c8468", "86b472"), ("2f6a4c", "6ea85a"), ("275a42", "5e9850"), ("1f4a3a", "4f8848")),
        ENTARDECER: (("4a2f4c", "6b3f55"), ("2c2438", "5a3646"), ("211f30", "4e3440"), ("1a1a2a", "46303c")),
        NOITE: (("1b3242", "2c4c5c"), ("132433", "24404f"), ("0f1c2a", "1f3846"), ("0b1622", "1b313f")),
    }[m]

    def pinheiro(px, base, alt, c, luz):
        for i in range(alt):
            k = i / alt
            larg = alt * .24 * k * (.62 + .38 * ((i % 13) / 13))
            y = base - alt + i
            if not 0 <= y < H:
                continue
            x0, x1 = max(0, int(px - larg)), max(0, min(W, int(px + larg) + 1))
            a[y, x0:x1] = cor(c)
            if i % 13 > 8:  # ponta dos galhos pega o sol
                a[y, max(x0, x1 - 3):x1] = cor(luz)
        a[base:base + 6, max(0, px - 2):max(0, px + 2)] = cor("2a1a18")

    for px in range(4, W, 17):
        pinheiro(px + int(rng.integers(-4, 5)), 338, int(rng.integers(52, 84)), *fundo)
    for px in range(-4, W + 10, 25):
        if not 120 < px < 220:
            pinheiro(px + int(rng.integers(-5, 6)), CHAO, int(rng.integers(92, 136)), *mata)
    pinheiro(18, CHAO + 8, 226, *frente)
    pinheiro(306, CHAO + 8, 250, *frente)
    pinheiro(62, CHAO + 2, 168, *lado)

    # Relva
    a[CHAO:] = degrade([cor(c) for c in ("5c6338", "4c5735", "3c4931", "2d3a2b", "212c26", "182120", "11181b",
                                         "0d1218")], W, H - CHAO, .9)
    for _ in range(900):
        px, py = int(rng.integers(0, W)), int(rng.integers(CHAO, CHAO + 110))
        alt = int(rng.integers(2, 5))
        c = [cor("6f7a3e"), cor("4a5a34"), cor("2f3d2b")][int(rng.integers(0, 3))]
        a[max(CHAO - 3, py - alt):py, px] = c
    terra = ((xx - 150) / 92) ** 2 + ((yy - 380) / 17) ** 2 < 1 - (TRAMA - .5) * .25
    a[terra] = np.where((TRAMA[terra] > .5)[:, None], cor("4e4436"), cor("443a30"))
    # A base é a do fim da tarde: aqui a luz é relativa a ela
    relva, barro, objetos = {
        AMANHECER: ((.95, (.95, 1.0, 1.25), .9), (.9, (1.05, 1.0, 1.15), 1), (.9, (1.05, 1.0, 1.1), 1)),
        DIA: ((.7, (.92, 1.16, .8), 1), (.62, (1.1, 1.0, .85), 1), (.72, (1.04, 1.02, .98), 1)),
        ENTARDECER: (None, None, None),
        NOITE: ((1.2, (.55, .8, 1.2), .9), (1.15, (.75, .82, 1.1), .9), (1.2, (.72, .82, 1.12), .9)),
    }[m]
    chao = (yy >= CHAO - 3) & ~terra & (a[..., 1] >= a[..., 2])
    a[chao] = ilumina(a[chao], relva)
    a[terra] = ilumina(a[terra], barro)
    # Barraca com lampião
    t = Tela(110, 84)
    lona = ilumina([cor(c) for c in ("4a3a30", "7d6447", "b08f60", "dcc08a")], objetos)
    t.poligono([(38, 10), (98, 14), (108, 76), (74, 78)], lona, 0)
    t.poligono([(40, 8), (4, 78), (74, 78)], lona, .5)
    t.poligono([(40, 26), (26, 78), (54, 78)], [cor("2a1a18")] * 4)
    t.poligono([(40, 30), (31, 78), (47, 78)], [cor("8a6440" if m == DIA else "d98a3c")] * 4)
    t.poligono([(40, 26), (38, 60), (24, 78), (30, 60)], lona, 1)
    t.membro((40, 4), (40, 10), 1.2, 1.2, MADEIRA)
    a = cola(a, t, 208, CHAO - 66)
    for px, py, rx, ry in ((72, 352, 9, 6), (200, 362, 7, 4), (60, 360, 6, 4)):
        pedregulho(a, px, py, rx, ry, ilumina([cor(c) for c in ("2a2a30", "4a4a4c", "73706a", "a39a86")], objetos))
    # Mochila e panela
    t = Tela(30, 30)
    t.membro((14, 14), (14, 22), 7, 7.5, COURO)
    t.membro((8, 9), (20, 9), 3, 3, CAPA)
    t.ponto(14, 17, OURO[3])
    a = cola(a, t, 226, 356)
    a = roda_de_fogo(a, rng, objetos)
    luz_quente(a, yy >= CHAO, 120, FORCA_DO_FOGO[m])
    return com_topo(a, cor(ceu[0]), rng if m in (ENTARDECER, NOITE) else None)


def taverna(m):
    """Salão de madeira, com lareira de pedra e neve lá fora."""
    rng = np.random.default_rng(3)
    a = np.zeros((H, W, 3), np.uint8)
    # Parede de tábuas
    a[:CHAO] = cor("4a2f26")
    for x0 in range(0, W, 14):
        a[:CHAO, x0:x0 + 13] = [cor("4f3228"), cor("462c24"), cor("553629")][int(rng.integers(0, 3))]
        a[:CHAO, x0] = cor("5f4030")
        a[:CHAO, x0 + 13:x0 + 14] = cor("2a1a18")
        for _ in range(5):
            y = int(rng.integers(0, CHAO - 12))
            a[y:y + int(rng.integers(4, 12)), x0 + int(rng.integers(3, 11))] = cor("3d2620")
    sombra = np.clip((230 - yy) / 230 + (TRAMA - .5) * .3, 0, 1)[..., None]
    a[:CHAO] = (a * (1 - sombra * .72))[:CHAO].astype(np.uint8)

    def viga(x0, y0, x1, y1, esp):
        t = np.clip(((xx - x0) * (x1 - x0) + (yy - y0) * (y1 - y0)) / ((x1 - x0) ** 2 + (y1 - y0) ** 2), 0, 1)
        dy = (yy - y0 - t * (y1 - y0)) * abs(x1 - x0) / math.hypot(x1 - x0, y1 - y0) + \
             (xx - x0 - t * (x1 - x0)) * abs(y1 - y0) / math.hypot(x1 - x0, y1 - y0) * np.sign(-(y1 - y0) or 1)
        pau = np.abs(dy) < esp
        a[pau] = cor("3a231c")
        a[pau & (dy < -esp + 2)] = cor("6b412b")
        a[pau & (dy > esp - 1.5)] = cor("1d1214")

    viga(0, 196, W, 196, 7)
    viga(0, 150, 160, 40, 5)
    viga(160, 40, W, 150, 5)
    for x0 in (30, 282):
        retangulo(a, x0, 150, x0 + 12, CHAO, "3a231c", "6b412b", "1d1214")

    a = ilumina(a, LUZ_INTERNA[m])

    # Janela com o céu do momento e neve
    retangulo(a, 142, 222, 196, 286, "2a1a18", "6b412b", "1d1214")
    vidraca = CEUS[m][2:] if m != NOITE else ("14203c", "1f3252", "33506e", "5a7a90")
    a[227:281, 147:191] = degrade([cor(c) for c in vidraca], 44, 54, .9)
    dentro = (yy >= 227) & (yy < 281) & (xx >= 147) & (xx < 191)
    sx, sy, raio, c = {AMANHECER: (156, 268, 7, "fffbe4"), DIA: (180, 236, 6, "fffbe4"),
                       ENTARDECER: (182, 266, 7, "fff4d0"), NOITE: (178, 240, 6, "e9dfc0")}[m]
    d = np.hypot(xx - sx, yy - sy)
    if m != NOITE:
        a[dentro & (d < 14) & (TRAMA < (14 - d) / 10)] = cor("ffe9a8")
    a[dentro & (d < raio)] = cor(c)
    flocos = [(int(rng.integers(228, 280)), int(rng.integers(148, 190))) for _ in range(46)]
    if m == NOITE:
        for y, x in flocos:
            a[y, x] = cor("dbe8ee")
    neve = (yy >= 276 + 2 * np.sin(xx * .3)) & (yy < 281) & (xx >= 147) & (xx < 191)
    a[neve] = cor({AMANHECER: "f0d0cc", DIA: "f4fafc", ENTARDECER: "e0a890", NOITE: "c3d0dc"}[m])
    a[227:281, 168:170] = cor("47291f")
    a[252:254, 147:191] = cor("47291f")
    retangulo(a, 138, 286, 200, 291, "6b412b", "94633d", "2a1a18")

    # Prateleiras com garrafas e canecas
    for y in (246, 276):
        retangulo(a, 212, y, 276, y + 4, "6b412b", "94633d", "2a1a18")
        px = 216
        while px < 270:
            rampa = [VIDRO, CAPA, OURO, ACO][int(rng.integers(0, 4))]
            t = Tela(12, 24)
            alt = int(rng.integers(8, 13))
            t.membro((5, 20 - alt * .5), (5, 20), 2.6, 2.8, rampa)
            if rampa is not OURO:
                t.membro((5, 20 - alt), (5, 20 - alt * .5), 1, 1.2, rampa)
            a = cola(a, t, px - 2, y - 23)
            px += int(rng.integers(8, 12))
    # Escudo na parede, sobre a viga da lareira
    t = Tela(34, 38)
    t.membro((3, 34), (31, 6), 1.2, 1, ACO)
    t.membro((31, 34), (3, 6), 1.2, 1, ACO)
    t.poligono([(8, 6), (26, 6), (26, 20), (17, 32), (8, 20)], OURO, 0)
    t.poligono([(10, 8), (24, 8), (24, 19), (17, 29), (10, 19)], CAPA, .4)
    t.elipse((17, 16), 3, 3, OURO)
    a = cola(a, t, 87, 212)

    # Lareira
    fx = FOGO[0]
    pedras = ("3b3c46", "474852", "53545e", "41424c")
    for l, y in enumerate(range(262, CHAO + 8, 10)):
        for x0 in range(fx - 44 - (l % 2) * 8, fx + 44, 16):
            b0, b1 = max(x0, fx - 44), min(x0 + 15, fx + 44)
            if b1 > b0:
                retangulo(a, b0, y, b1, y + 9, pedras[int(rng.integers(0, 4))], "6a6b74", "24252e")
    boca = (np.abs(xx - fx) < 29) & (yy > 306) & (yy < CHAO + 8) | (np.hypot((xx - fx), (yy - 306) * 1.5) < 29) & (yy <= 306)
    a[boca] = cor("160f14")
    a[boca & (yy > 326) & (TRAMA < (yy - 326) / 34)] = cor("4a1d1a")
    retangulo(a, fx - 50, 254, fx + 50, 263, "6b412b", "a9744a", "2a1a18")
    for px, alt in ((fx - 38, 9), (fx - 32, 6), (fx + 36, 8)):
        retangulo(a, px, 254 - alt, px + 4, 254, "e2d0a0", "fff4d0", "b39a73")
        a[250 - alt:254 - alt, px + 1:px + 3] = cor("ffdf83")
        brilho(a, px + 2, 250 - alt, 16)

    # Assoalho
    chao_em_perspectiva(a, ("6b4430", "5c3a2a", "4b3025", "3a2620", "2b1d1b", "1e1517", "161014", "100c12"), .6, 46)
    a[CHAO:CHAO + 2] = cor("2a1a18")
    piso = yy >= CHAO
    a[piso] = ilumina(a[piso], LUZ_INTERNA[m])
    # Barris e mesa à direita
    for bx, by in ((244, 312), (268, 316)):
        t = Tela(36, 48)
        t.membro((17, 12), (17, 36), 11, 11, MADEIRA)
        for y in (12, 34):
            t.membro((7, y), (27, y), 1.2, 1.2, FERRO)
        t.elipse((17, 6), 8, 2.6, MADEIRA)
        a = cola(a, t, bx, by)
    t = Tela(30, 24)
    t.membro((12, 9), (12, 17), 5, 5, MADEIRA)
    t.membro((18, 10), (18, 16), 1.4, 1.4, MADEIRA)
    t.membro((8, 6), (16, 6), 2.6, 2.6, [cor(c) for c in ("b39a73", "e2d0a0", "fff4d0", "ffffff")])
    a = cola(a, t, 249, 296)
    # Tapete sob o herói
    tapete = ((xx - 166) / 60) ** 2 + ((yy - 377) / 14) ** 2 < 1
    n = ((xx - 166) / 53) ** 2 + ((yy - 377) / 11) ** 2 < 1
    a[tapete] = cor("a8692a")
    a[n] = cor("5c1a28")
    a[n & ((xx + yy * 2) % 14 < 2)] = cor("7a1a2f")
    # Lanternas na viga
    for px in (72, 216):
        a[202:216, px] = CONTORNO
        t = Tela(16, 22)
        t.membro((7, 8), (7, 14), 4, 4, OURO)
        t.membro((3, 4), (11, 4), 1.4, 1.4, FERRO)
        t.membro((3, 17), (11, 17), 1.4, 1.4, FERRO)
        a = cola(a, t, px - 7, 213)
        brilho(a, px, 224, 34)
    inclina, tinta, forca = FEIXE[m]
    feixe(a, 147, 191, 227, 291, inclina, tinta, forca)
    a = roda_de_fogo(a, rng)
    luz_quente(a, ~boca, 125, (1 + FORCA_DO_FOGO[m]) / 2)
    return com_topo(a, tuple(int(v) for v in a[0].mean(0) * .8))


def castelo(m):
    """Salão do trono, com vitrais e braseiro."""
    rng = np.random.default_rng(9)
    a = np.zeros((H, W, 3), np.uint8)
    pedra = np.array([cor(c) for c in ("353349", "3d3b53", "44425c", "39374f")])
    fiada = yy // 12
    col = (xx + (fiada % 2) * 12) // 24
    base = pedra[(fiada * 7 + col * 5 + fiada * col) % 4]
    junta = (yy % 12 == 0) | ((xx + (fiada % 2) * 12) % 24 == 0)
    base[junta] = cor("262438")
    escuro = np.clip((210 - yy) / 260 + (TRAMA - .5) * .25, 0, .75)[..., None]
    a[:] = base * (1 - escuro)

    # Vitrais, mais claros com o sol lá fora
    brilho_vidro = {AMANHECER: (1.25, 1.0, .95), DIA: (1.5, 1.5, 1.35), ENTARDECER: (1.6, .95, .7),
                    NOITE: (.55, .62, .85)}[m]
    vidros = [cor(c) for c in ("24477a", "2f5f9a", "3a74ad", "24477a", "5a3a86", "2f5f9a", "a03a52", "3a74ad")]
    vitral = np.zeros((H, W), bool)
    for cx, meia, y0, y1 in ((160, 25, 150, 292), (64, 15, 186, 288), (256, 15, 186, 288)):
        fora = (np.abs(xx - cx) < meia + 4) & (yy >= y0) & (yy < y1 + 4)
        ogiva = np.maximum(np.hypot(xx - cx - meia * .7, (yy - y0) * .8), np.hypot(xx - cx + meia * .7, (yy - y0) * .8))
        fora |= (yy < y0) & (ogiva < meia * 1.7 + 4)
        dentro = (np.abs(xx - cx) < meia) & (yy >= y0) & (yy < y1) | (yy < y0) & (ogiva < meia * 1.7)
        a[fora] = cor("5b5874")
        a[fora & ~np.roll(fora, 1, 1)] = cor("85829c")
        lx, ly = np.abs(xx - cx), yy - y0
        u, v = (ly + lx * 2) // 14, (ly - lx * 2) // 14  # losangos espelhados
        cel = (u * 3 + v * 5) % 8
        a[dentro] = np.array(vidros)[cel][dentro]
        chumbo = ((ly + lx * 2) % 14 < 2) | ((ly - lx * 2) % 14 < 2) | (lx < 1)
        a[dentro & chumbo] = cor("1d1b2c")
        claro = dentro & ~chumbo & (TRAMA < .25)
        a[claro] = np.minimum(a[claro].astype(int) + 34, 255)
        vidro = dentro & ~chumbo
        a[vidro] = np.clip(a[vidro] * brilho_vidro, 0, 255).astype(np.uint8)
        vitral |= dentro
    # Rosácea no vitral central
    d = np.hypot(xx - 160, yy - 196)
    a[(d < 17)] = cor("1d1b2c")
    a[(d < 15)] = cor("dca03f")
    a[(d < 15) & (np.sin(np.arctan2(yy - 196, xx - 160) * 8) > .2)] = cor("c0505a")
    a[(d < 6)] = cor("fff4d0")
    if m == NOITE:
        a[d < 15] = (a[d < 15] * .72).astype(np.uint8)

    # Colunas
    for cx in (16, 110, 210, 304):
        for x in range(cx - 10, cx + 10):
            if 0 <= x < W:
                k = (x - cx) / 10
                c = np.array(cor("77748f")) * (1 - .55 * abs(k + .35)) * (1 if (x - cx) % 5 else .8)
                a[96:CHAO, x] = c
        for y0, y1, e in ((92, 104, 15), (CHAO - 10, CHAO + 4, 14)):
            retangulo(a, cx - e, y0, min(W, cx + e), y1, "5b5874", "95929f", "262438")
    # Arcos entre as colunas
    for cx in (63, 160, 257):
        r = np.hypot(xx - cx, (yy - 96) * .85)
        arco = (r > 40) & (r < 49) & (yy < 96)
        a[arco] = cor("5b5874")
        a[arco & (r > 47.6)] = cor("85829c")

    # Estandartes nas colunas do meio
    for cx in (110, 210):
        for y in range(150, 246):
            corte = max(0, y - 232)
            for x in range(cx - 9, cx + 9):
                if corte and abs(x - cx + .5) < corte * .7:
                    continue
                borda = x in (cx - 9, cx + 8) or y < 152
                a[y, x] = cor("dca03f") if borda else cor("8c1f33") if (x - cx) % 6 else cor("6a1629")
        for i, l in enumerate(("...##...", "..####..", ".##..##.", "##.##.##", ".##..##.", "..####..", "...##...")):
            for j, ch in enumerate(l):
                if ch == "#":
                    a[182 + i * 2:184 + i * 2, cx - 8 + j * 2:cx - 6 + j * 2] = cor("dca03f")

    chao_em_perspectiva(a, ("5a566e", "4c495f", "3e3b50", "302e41", "242333", "1a1927", "13121d", "0e0d17"), .66, 40)
    a[CHAO:CHAO + 2] = cor("77748f")
    # Tapete vermelho em perspectiva
    meia = 30 + (yy - CHAO) * .5
    tapete = (yy >= CHAO + 2) & (np.abs(xx - 176) < meia)
    a[tapete] = np.where((TRAMA[tapete] < (yy[tapete] - CHAO) / 190)[:, None], cor("3a1020"), cor("6a1629"))
    a[tapete & (np.abs(np.abs(xx - 176) - meia + 4) < 1.2) & (yy < CHAO + 120)] = cor("a8692a")
    a[~vitral] = ilumina(a[~vitral], LUZ_INTERNA[m])
    # Luz colorida que os vitrais jogam no salão
    inclina, tinta, forca = FEIXE[m]
    for cx, meia, y1 in ((64, 15, 292), (160, 25, 296), (256, 15, 292)):
        feixe(a, cx - meia, cx + meia, 150, y1, inclina, tinta, forca)
    for dx, c in ((-18, "4a86c0"), (0, "c0505a"), (18, "dca03f")):
        x = xx - (yy - 296) * inclina
        luz = (yy > CHAO + 4) & (yy < CHAO + 48) & (np.abs(x - 160 - dx) < 8) & (TRAMA < .3)
        a[luz] = ((a[luz].astype(int) * 2 + cor(c)) // 3).astype(np.uint8)
    # Degraus e trono à direita
    for i in range(3):
        retangulo(a, 214 + i * 7, CHAO + 6 - i * 7, W, CHAO + 14 - i * 7, "504d66", "85829c", "262438")
    t = Tela(64, 92)
    t.poligono([(14, 14), (22, 4), (32, 0), (42, 4), (50, 14), (50, 80), (14, 80)], OURO, 0)
    t.poligono([(18, 16), (24, 8), (32, 5), (40, 8), (46, 16), (46, 58), (18, 58)], CAPA, .4)
    t.elipse((32, 14), 4, 4, OURO)
    t.poligono([(8, 50), (18, 50), (18, 84), (8, 84)], OURO, .4)
    t.poligono([(46, 50), (56, 50), (56, 84), (46, 84)], OURO, 0)
    t.membro((18, 60), (46, 60), 4, 4, CAPA)
    t.poligono([(16, 64), (48, 64), (48, 84), (16, 84)], OURO, 0)
    a = cola(a, t, 236, CHAO - 92)
    # Lustres
    for cx, y in ((63, 132), (257, 132)):
        a[60:y, cx] = CONTORNO
        t = Tela(44, 18)
        t.membro((4, 10), (38, 10), 1.6, 1.6, FERRO)
        for x in (5, 13, 21, 29, 37):
            t.membro((x, 5), (x, 8), 1, 1, [cor("fff4d0")] * 4)
            t.ponto(x, 3, cor("ffdf83"))
        a = cola(a, t, cx - 21, y - 6)
        brilho(a, cx, y, 40, .7)
    # Braseiro de ferro no lugar da roda de pedras
    fx, fy = FOGO
    a = roda_de_fogo(a, rng)
    luz_quente(a, np.ones((H, W), bool), 120, (1 + FORCA_DO_FOGO[m]) / 2)
    return com_topo(a, tuple(int(v) for v in a[0].mean(0)))


def gerar():
    for desenha in (clareira, taverna, castelo):
        salva_momentos(desenha, f"refugio_{desenha.__name__}.png")
