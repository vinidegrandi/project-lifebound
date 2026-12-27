"""O que os refúgios de todas as classes têm em comum: céu, rocha, folhagem, móveis e fogos.

As medidas são as do cenário antes de `com_topo`: o herói se senta em x = 164, com
os pés em y = 372, e olha para o fogo, em x = 104. No celular aparecem mais ou menos
x de 40 a 280 e y de 125 a 400, com um botão em cada canto do alto.
"""
import functools
import math

import numpy as np

from gerar_arte import (ACO, AMANHECER, BAYER, CAPA, CEUS, CONTORNO, COURO, DIA, ENTARDECER, FERRO, FOGO,
                        FORCA_DO_FOGO, H, LAMINA, LUZ, NOITE, OSSO, OURO, PEDREGULHO, Tela, W, cola, com_topo,
                        cor, degrade, estrelas, ilumina, lua, luz_quente, nuvens, pedregulho, riscos,
                        roda_de_fogo, salva_momentos, sol)

CHAO = 346
yy, xx = np.mgrid[0:H, 0:W]
TRAMA = np.tile(BAYER, (H // 4, W // 4))


def rampa(*cs):
    return [cor(c) for c in cs]


MADEIRA = rampa("2a1a18", "47291f", "6b412b", "94633d")
MADEIRA_CLARA = rampa("4a2c1c", "7a4c2c", "a9744a", "d0a068")
VIDRO = rampa("1d3b33", "2f6350", "55967a", "b8e0b8")
PEDRA = rampa("24262f", "3b3d49", "585a67", "7d7f8a")
ROXO = rampa("2a1840", "472a68", "6d4596", "9b74c4")
AZUL = rampa("16284a", "24477a", "3a74ad", "7fb4dc")
VERDE = rampa("14302a", "22503c", "3b7a4e", "7ab060")
CERA = rampa("b39a73", "e2d0a0", "fff4d0", "ffffff")
BRONZE = rampa("3d2416", "7a4a22", "b57a34", "e8b860")

# Onde fica a base da chama em cada tipo de fogo. As mesmas alturas estão em
# lib/refugios.dart, contadas a partir do chão.
NO_CHAO = FOGO
NA_LAREIRA = (FOGO[0], 352)
NO_BRASEIRO = (FOGO[0], 352)

# Ao ar livre, as peças são desenhadas com a cor delas e recebem a luz da hora.
LUZ_DE_FORA = {
    AMANHECER: (.88, (1.1, .97, 1.04), .92),
    DIA: (.7, (1.05, 1.05, .97), 1),
    ENTARDECER: (.92, (1.2, .92, .84), .95),
    NOITE: (1.18, (.62, .78, 1.12), .85),
}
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
AZUL_DA_NOITE = ("0a1024", "0f1832", "152442", "1d3352", "294664", "3a5c74", "527482", "6f8d90")


# ----------------------------------------------------------------- máscaras
def retangulo(a, x0, y0, x1, y1, c, luz=None, sombra=None):
    a[y0:y1, max(x0, 0):x1] = cor(c)
    if luz:
        a[y0, max(x0, 0):x1] = cor(luz)
        a[y0:y1, max(x0, 0)] = cor(luz)
    if sombra:
        a[y1 - 1, max(x0, 0):x1] = cor(sombra)
        a[y0:y1, x1 - 1] = cor(sombra)


def caixa(x0, y0, x1, y1):
    return (xx >= x0) & (xx < x1) & (yy >= y0) & (yy < y1)


def poligono(pts):
    m = np.zeros((H, W), bool)
    for (x1, y1), (x2, y2) in zip(pts, pts[1:] + pts[:1]):
        if y1 != y2:
            m ^= ((y1 > yy) != (y2 > yy)) & (xx < (x2 - x1) * (yy - y1) / (y2 - y1) + x1)
    return m


def ogiva(cx, meia, y0, y1, bico=.7):
    """Vão em arco pontudo: reto de [y1] até [y0], e o arco acima. Com bico 0, é redondo."""
    r = np.maximum(np.hypot(xx - cx - meia * bico, (yy - y0) * .85), np.hypot(xx - cx + meia * bico, (yy - y0) * .85))
    return (np.abs(xx - cx) < meia) & (yy >= y0) & (yy < y1) | (yy < y0) & (r < meia * (1 + bico))


def dilata(m, n):
    for _ in range(n):
        m = m | np.roll(m, 1, 0) | np.roll(m, -1, 0) | np.roll(m, 1, 1) | np.roll(m, -1, 1)
    return m


def contorna(a, m, claro, escuro):
    """Luz na beirada de cima e da esquerda, sombra embaixo e à direita."""
    a[m & ~np.roll(m, -1, 0) | m & ~np.roll(m, -1, 1)] = cor(escuro)
    a[m & ~np.roll(m, 1, 0) | m & ~np.roll(m, 1, 1)] = cor(claro)


def pinta(a, m, tons, luz, trama=.7):
    """Tons da rampa conforme a [luz], de 0 a 1, pontilhada entre um e outro."""
    n = len(tons)
    i = np.clip(np.rint(luz * (n - 1) + (TRAMA - .5) * trama), 0, n - 1).astype(int)
    a[m] = np.array(tons, np.uint8)[np.broadcast_to(i, (H, W))[m]]


def moldura(a, vao, esp, base, claro, escuro):
    """Aro em volta de um vão."""
    aro = dilata(vao, esp) & ~vao
    a[aro] = cor(base)
    contorna(a, aro, claro, escuro)
    return aro


# ----------------------------------------------------------------- luz
def brilho(a, x, y, raio, forca=.8, tinta=(1.5, 1.25, .95), soma=(26, 14, 0)):
    """Halo em volta de uma vela, de uma lanterna ou de algo mágico."""
    d = np.hypot(xx - x, yy - y)
    m = (d < raio) & (TRAMA < (raio - d) / raio * forca)
    a[m] = np.clip(a[m] * tinta + soma, 0, 255).astype(np.uint8)


def feixe(a, x0, x1, y0, y1, inclina, tinta, forca):
    """Luz que entra por uma janela e desce até o chão, pontilhada."""
    x = xx - (yy - y1) * inclina * (yy > y1)
    m = (x >= x0) & (x < x1) & (yy > y1) & (yy < CHAO + 48) & (TRAMA < np.where(yy >= CHAO, .8, .3))
    a[m] = np.clip(a[m] * (1 + np.array(tinta) * forca) + np.array(tinta) * 14 * forca, 0, 255).astype(np.uint8)


def escurece_o_alto(a, ate=230, forca=.72):
    k = np.clip((ate - yy) / ate + (TRAMA - .5) * .3, 0, 1)[..., None]
    a[:] = (a * (1 - k * forca)).astype(np.uint8)


# ----------------------------------------------------------------- céu e natureza
def ceu(m, astro, ate=CHAO, noite=AZUL_DA_NOITE, raio=22, semente=6, tufos=None, faixas=True):
    """Céu do momento. [astro] diz onde fica o sol ou a lua em cada um."""
    a = np.zeros((H, W, 3), np.uint8)
    a[:ate] = degrade([cor(c) for c in CEUS.get(m, noite)], W, ate, .9)
    a[ate:] = a[ate - 1]
    estrelas(a, np.random.default_rng(semente), 90, 1.3, 250, ("50708a", "9fc0c8", "fff4d0"), m)
    x, y = astro[m]
    if m == NOITE:
        lua(a, x, y, raio, noite[5])
    else:
        sol(a, m, x, y)
    if m == DIA:
        nuvens(a, tufos or ((84, 186, 66), (250, 170, 60), (196, 240, 50)))
    elif faixas:
        riscos(a, {AMANHECER: ((150, 40, 110, "a07aa2"), (172, 170, 120, "e8a69a"), (204, 40, 100, "f6c69c"),
                               (226, 150, 110, "fbdcae")),
                   ENTARDECER: ((130, 30, 110, "87405a"), (160, 190, 120, "b65a55"), (186, 10, 90, "dd8150"),
                                (210, 150, 130, "f2ab5c")),
                   NOITE: ((170, 20, 90, noite[4]), (214, 190, 100, noite[5]))}[m])
    return a


def serra(a, base, amp, f, c, fase=0, ate=CHAO, neve=None):
    """Uma fileira de montanhas, pontudas, com neve no alto se houver cor para ela."""
    x = np.arange(W)
    pico = np.abs(((x * f + fase) / 90) % 2 - 1)
    topo = base - amp * (pico + .16 * np.abs(((x * f + fase) / 37) % 2 - 1) + .05 * np.abs(((x * f) / 11) % 2 - 1))
    m = (yy > topo) & (yy < ate)
    a[m] = cor(c)
    if neve:  # a neve desce pelas encostas, em pontas, e o outro lado fica na sombra
        linha = base - amp * .62 + 5 * np.abs((x / 7) % 2 - 1) + 6 * np.sin(x * .23)
        a[m & (yy < linha)] = cor(neve)
        desce = np.sign(np.gradient(pico)) < 0
        a[m & (yy < linha) & desce & (yy > topo + 3)] = (np.array(cor(neve)) * .55 + np.array(cor(c)) * .45).astype(
            np.uint8)
    return m


@functools.lru_cache(8)
def _celulas(semente, tam, achata):
    """Pedaços irregulares, como um vitral: o sorteio de cada um, o centro e a beirada."""
    rng = np.random.default_rng(semente)
    n = int((W + 40) * (H + 40) * achata / (tam * tam))
    pontos = rng.random((n, 3)) * [W + 40, H + 40, 1] - [20, 20, 0]
    perto = np.full((H, W), 1e9)
    segundo = perto.copy()
    qual = np.zeros((H, W), int)
    for i, (px, py, _) in enumerate(pontos):
        d = np.hypot(xx - px, (yy - py) * achata)
        novo = d < perto
        segundo = np.where(novo, perto, np.minimum(segundo, d))
        qual[novo] = i
        perto = np.minimum(perto, d)
    return pontos[qual], segundo - perto


def rocha(a, m, tons, semente=1, tam=24, achata=1.0, luz=0.0, junta=1.4):
    """Pedra bruta em facetas, clara no alto de cada uma."""
    p, borda = _celulas(semente, tam, achata)
    l = .38 + p[..., 2] * .3 + ((p[..., 0] - xx) * .4 + (p[..., 1] - yy) * .8 * achata) / tam * .5
    pinta(a, m, tons, np.where(borda < junta, l - .4, l) + luz)


def alvenaria(a, m, tons, larg=18, alt=9, luz=0.0, semente=0):
    """Blocos de pedra ou tijolos, com a junta escura."""
    fiada = yy // alt
    x = xx + (fiada % 2) * (larg // 2)
    sorteio = np.random.default_rng(semente).random((H // alt + 2, W // larg + 3))[fiada, x // larg]
    l = .3 + sorteio * .4 + np.where(yy % alt == 1, .22, 0) + luz
    pinta(a, m, tons, np.where((yy % alt == 0) | (x % larg == 0), 0, l), .3)


def tabuas(a, m, tons, larg=14, luz=0.0, semente=0, deitadas=False):
    """Tábuas com veios, em pé ou deitadas."""
    u, v = (yy, xx) if deitadas else (xx, yy)
    rng = np.random.default_rng(semente)
    n = max(H, W)
    sorteio = rng.random(n // larg + 2)[u // larg]
    veio = rng.random((n, n // 9 + 2))[u, (v + (u * 5) % 9) // 9] < .16
    l = .36 + sorteio * .24 + np.where(u % larg == 0, .3, 0) - np.where(veio, .22, 0) + luz
    pinta(a, m, tons, np.where(u % larg == larg - 1, 0, l), .25)


def copa(a, bolas, tons, semente=1, luz=0.0):
    """Folhagem: cada bola é (x, y, raio), da de trás para a da frente."""
    rng = np.random.default_rng(semente)
    grao = np.repeat(np.repeat(rng.random((H // 2, W // 2)), 2, 0), 2, 1)
    grao = np.roll(grao, 1, 1) * .5 + grao * .5
    for x, y, r in bolas:
        f1, f2 = rng.random(2) * 6.3
        ang = np.arctan2(yy - y, xx - x)
        d = np.hypot(xx - x, (yy - y) * 1.15)
        m = d < r * (1 + .1 * np.sin(5 * ang + f1) + .07 * np.sin(11 * ang + f2)) - grao * 2.4
        nivel = .46 + ((xx - x) * LUZ[0] + (yy - y) * LUZ[1]) / r * .42 + (grao - .5) * .55
        pinta(a, m, tons, nivel + luz, .3)


def madeirame(a, pts, tons, semente=1):
    """Tronco ou galho grosso. Os pontos são (x, y, meia largura), em ordem."""
    rng = np.random.default_rng(semente)
    casca = rng.random((H // 7 + 1, W))
    for (x0, y0, r0), (x1, y1, r1) in zip(pts, pts[1:]):
        t = np.clip(((xx - x0) * (x1 - x0) + (yy - y0) * (y1 - y0)) / ((x1 - x0) ** 2 + (y1 - y0) ** 2), 0, 1)
        dx, dy = xx - x0 - t * (x1 - x0), yy - y0 - t * (y1 - y0)
        r = r0 + (r1 - r0) * t
        m = np.hypot(dx, dy) < r
        l = .5 - (dx * .8 + dy * .5) / np.maximum(r, 1) * .45
        pinta(a, m, tons, l - np.where(casca[yy // 7, xx] < .3, .25, 0), .4)


def capim(a, rng, n, y0, y1, tons, alto=(2, 6)):
    for _ in range(n):
        x, y, h = int(rng.integers(0, W)), int(rng.integers(y0, y1)), int(rng.integers(*alto))
        a[max(0, y - h):y, x] = tons[int(rng.integers(0, len(tons)))]


def agua(a, m, tons, semente=3):
    """Água parada, com riscos de luz."""
    rng = np.random.default_rng(semente)
    risco = rng.random((H, W // 10 + 2))[yy, (xx + yy * 7 % 10) // 10]
    pinta(a, m, tons, .25 + np.where(risco > .8, .5, 0) + np.where(risco > .95, .3, 0), .5)


# ----------------------------------------------------------------- chão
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


def chao_de_terra(a, terra, rng, pedrinhas=160):
    a[CHAO:] = degrade([cor(c) for c in terra], W, H - CHAO, 1)
    for _ in range(pedrinhas):
        x, y = int(rng.integers(0, W - 3)), int(rng.integers(CHAO + 2, CHAO + 90))
        l = int(rng.integers(1, 4))
        a[y, x:x + l] = np.minimum(a[y, x:x + l].astype(int) + 22, 255)
        a[y + 1, x:x + l] = (a[y + 1, x:x + l] * .7).astype(np.uint8)


def tapete(a, cx, cy, rx, ry, borda, meio, trama):
    d = ((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2
    a[d < 1] = cor(borda)
    dentro = d < .74
    a[dentro] = cor(meio)
    a[dentro & ((xx + yy * 2) % 14 < 2)] = cor(trama)
    a[(d < .56) & (d > .46)] = cor(borda)


# ----------------------------------------------------------------- fogos
def lenha(a, x, y):
    """Duas toras cruzadas, com a brasa embaixo. A chama nasce em (x, y)."""
    m = ((xx - x) / 15) ** 2 + ((yy - y) / 4) ** 2 < 1
    rng = np.random.default_rng(4)
    a[m] = cor("1b1216")
    a[m & (rng.random((H, W)) < .4)] = cor("ad2c36")
    a[m & (rng.random((H, W)) < .16)] = cor("f58a3c")
    t = Tela(40, 18)
    t.membro((7, 13), (31, 6), 2.3, 1.9, COURO)
    t.membro((33, 13), (9, 6), 2.3, 1.9, COURO)
    return cola(a, t, x - 20, y - 12)


def braseiro(a, tons=FERRO, brasa=("4a1d1a", "ad2c36", "f58a3c"), luz=None):
    """Bacia de metal com três pés. A chama nasce em NO_BRASEIRO."""
    tons = ilumina(tons, luz)
    x, y = NO_BRASEIRO
    a[((xx - x) / 20) ** 2 + ((yy - 376) / 5) ** 2 < 1] = (
        a[((xx - x) / 20) ** 2 + ((yy - 376) / 5) ** 2 < 1] * .55).astype(np.uint8)
    t = Tela(48, 34)
    for px, dx in ((13, -3), (35, 3), (24, 0)):
        t.membro((px, 12), (px + dx, 28 if dx else 30), 1.6, 1.3, tons)
        t.membro((px + dx - 1, 29 if dx else 31), (px + dx + 1, 29 if dx else 31), 1.4, 1.4, tons)
    t.poligono([(6, 5), (42, 5), (36, 15), (30, 19), (18, 19), (12, 15)], tons, .1)
    t.poligono([(8, 7), (22, 7), (19, 17), (14, 14)], tons, .5)
    t.membro((6, 5), (42, 5), 1.8, 1.8, tons)
    a = cola(a, t, x - 24, y - 6)
    m = ((xx - x) / 15) ** 2 + ((yy - y + 1) / 2.6) ** 2 < 1
    rng = np.random.default_rng(4)
    a[m] = cor(brasa[0])
    a[m & (rng.random((H, W)) < .6)] = cor(brasa[1])
    a[m & (rng.random((H, W)) < .3)] = cor(brasa[2])
    return a


def lareira(a, tons, meia=44, alto=262, boca=29, arco=306, prateleira=MADEIRA, larg=16, alt=10, chamine=None):
    """Lareira encostada na parede do fundo. Devolve o cenário e a boca, onde a luz não bate."""
    x = FOGO[0]
    if chamine:
        fora = (np.abs(xx - x) < chamine + np.clip(yy - alto + 34, 0, 34) * (meia - chamine) / 40) & (yy < alto)
        alvenaria(a, fora, tons, larg, alt, -.1)
        a[fora & ~np.roll(fora, -1, 1)] = tons[0]
        a[fora & ~np.roll(fora, 1, 1)] = tons[3]
    corpo = caixa(x - meia, alto, x + meia, CHAO + 9)
    alvenaria(a, corpo, tons, larg, alt, .05)
    a[corpo & ~np.roll(corpo, 1, 1)] = tons[3]
    a[corpo & ~np.roll(corpo, -1, 1)] = tons[0]
    vao = (np.abs(xx - x) < boca) & (yy > arco) & (yy < CHAO + 9)
    vao |= (np.hypot(xx - x, (yy - arco) * 1.5) < boca) & (yy <= arco)
    aro = dilata(vao, 4) & ~vao & (yy < CHAO + 9)
    pinta(a, aro, tons, .72 + .2 * np.sin((np.arctan2(yy - arco, xx - x) * 7)), .3)
    a[aro & dilata(vao, 1)] = tons[0]
    a[vao] = cor("160f14")
    a[vao & (yy > 322) & (TRAMA < (yy - 322) / 30)] = cor("4a1d1a")
    a[vao & (yy > 338) & (TRAMA < (yy - 338) / 22)] = cor("7a2f1e")
    beiral = caixa(x - meia - 6, alto - 8, x + meia + 6, alto + 1)
    a[beiral] = prateleira[2]
    a[beiral & (yy == alto - 8)] = prateleira[3]
    a[beiral & (yy >= alto - 1)] = prateleira[0]
    # Piso de pedra na frente, para as brasas não queimarem o chão
    soleira = (yy >= CHAO + 9) & (yy < CHAO + 15) & (np.abs(xx - x) < meia + (yy - CHAO - 9) * .8)
    a[soleira] = tons[2]
    a[soleira & (yy == CHAO + 9)] = tons[3]
    a[soleira & (yy == CHAO + 14)] = tons[0]
    for dx in (-17, 17):  # suportes de ferro da lenha
        retangulo(a, x + dx - 1, 336, x + dx + 2, 355, "4a5068", "7e879c", "17192a")
    return lenha(a, *NA_LAREIRA), vao


def aquece(a, onde, m, solido, alcance=120, dentro=True, tinta=None):
    """A luz do fogo no cenário. Dentro de casa, ela aparece mais de dia."""
    f = FORCA_DO_FOGO[m]
    luz_quente(a, solido, alcance, (1 + f) / 2 if dentro else f, onde, tinta)


# ----------------------------------------------------------------- objetos
def objeto(w, h, desenha, luz=None):
    """Uma peça pequena. As rampas que ela usa recebem a luz da hora."""
    t = Tela(w, h)
    desenha(t, lambda tons: ilumina(tons, luz))
    return t


def poe(a, w, h, x, y, desenha, luz=None):
    """Põe uma peça com o pé, no meio, em (x, y)."""
    return cola(a, objeto(w, h, desenha, luz), x - w // 2, y - h + 1)


def barril(t, r):
    t.membro((13, 9), (13, 27), 9.6, 9.6, r(MADEIRA_CLARA))
    for y in (8, 28):
        t.membro((4, y), (22, y), 1.2, 1.2, r(FERRO))
    t.elipse((13, 4), 8.4, 2.6, r(MADEIRA))


def caixote(t, r):
    t.poligono([(1, 3), (29, 3), (29, 27), (1, 27)], r(MADEIRA_CLARA), 0)
    for y in (11, 19):
        for x in range(2, 29):
            t.ponto(x, y, r(MADEIRA)[1])
    t.membro((4, 25), (26, 5), 1.4, 1.4, r(MADEIRA_CLARA))
    for x in (3, 27):
        t.membro((x, 4), (x, 26), 1.6, 1.6, r(MADEIRA_CLARA))
    t.membro((3, 4), (27, 4), 1.4, 1.4, r(MADEIRA_CLARA))
    t.membro((3, 26), (27, 26), 1.4, 1.4, r(MADEIRA_CLARA))


def bau(t, r):
    """Baú aberto, com moedas até a borda."""
    t.poligono([(5, 2), (37, 2), (40, 14), (2, 14)], r(MADEIRA), 0)
    t.membro((5, 3), (37, 3), 1.6, 1.6, r(OURO))
    for i in range(12):
        t.elipse((6 + i * 2.7, 15 - (i * 7 % 5) * .8), 2.4, 1.8, r(OURO))
    t.poligono([(2, 16), (40, 16), (38, 31), (4, 31)], r(MADEIRA_CLARA), 0)
    t.membro((2, 17), (40, 17), 1.2, 1.2, r(OURO))
    for x in (6, 36):
        t.membro((x, 17), (x, 30), 1.3, 1.3, r(OURO))
    t.elipse((21, 21), 3, 3.4, r(OURO))
    t.ponto(21, 21, CONTORNO)
    t.ponto(21, 22, CONTORNO)


def moedas(t, r, larg=44, alto=16):
    """Um monte de moedas, com algumas soltas em volta."""
    rng = np.random.default_rng(larg)
    ouro = r(OURO)
    t.poligono([(3, alto - 1), (larg * .3, alto * .4), (larg * .48, 2), (larg * .62, alto * .3),
                (larg - 4, alto - 1)], ouro, .4)
    for _ in range(larg * alto // 5):
        x, y = int(rng.integers(2, larg - 2)), int(rng.integers(2, alto - 1))
        if t.px[y, x, 3] and t.px[y, x + 1, 3]:
            t.ponto(x, y, ouro[3])
            t.ponto(x + 1, y, ouro[3])
            t.ponto(x, y + 1, ouro[1])
            t.ponto(x + 1, y + 1, ouro[1])
    for k in (.08, .9):
        t.elipse((larg * k, alto - 2), 2.2, 1.4, ouro)


def vela(t, r):
    t.membro((4, 8), (4, 14), 1.4, 1.4, CERA)
    t.ponto(4, 5, cor("ffffff"))
    t.ponto(4, 4, cor("ffdf83"))
    t.ponto(4, 3, cor("f58a3c"))


def lanterna(t, r):
    t.membro((7, 8), (7, 14), 4, 4, OURO)
    t.membro((3, 4), (11, 4), 1.4, 1.4, FERRO)
    t.membro((3, 17), (11, 17), 1.4, 1.4, FERRO)


def pendura(a, x, y0, y, desenha=lanterna, raio=34):
    """Lanterna presa a uma corda que vem de [y0]."""
    a[y0:y - 8, x] = CONTORNO
    a = cola(a, objeto(16, 22, desenha), x - 7, y - 11)
    brilho(a, x, y, raio)
    return a


def saco(t, r):
    t.elipse((11, 16), 9, 8, r(COURO))
    t.membro((11, 5), (11, 8), 3, 2, r(COURO))
    t.membro((8, 8), (14, 8), 1, 1, r(OURO))


def caveira(t, r):
    t.elipse((9, 7), 7, 6, r(OSSO))
    t.poligono([(5, 11), (13, 11), (12, 16), (6, 16)], r(OSSO), .4)
    for x in (6, 11):
        t.elipse((x, 8), 1.7, 2, [CONTORNO] * 4)


def vaso(t, r, tons=CAPA):
    t.elipse((9, 14), 7, 8, r(tons))
    t.membro((9, 4), (9, 7), 3, 2.4, r(tons))
    t.membro((5, 3), (13, 3), 1.2, 1.2, r(tons))


CAPAS_DE_LIVRO = [CAPA, AZUL, VERDE, ROXO, COURO, OURO, ACO, rampa("3d1f3d", "653562", "8f4663", "c77a8a")]


def livros(a, x0, x1, y, rng, alto=(9, 16), falhas=.12):
    """Uma fileira de livros em pé, de [x0] a [x1], com a base em [y]."""
    x, x1 = max(x0, 0), min(x1, W)
    while x < x1 - 2:
        l, h = int(rng.integers(3, 6)), int(rng.integers(*alto))
        l = min(l, x1 - x)
        sorte, tons = rng.random(), CAPAS_DE_LIVRO[int(rng.integers(0, len(CAPAS_DE_LIVRO)))]
        if sorte < falhas:
            x += l + 2
            continue
        a[y - h:y, x:x + l] = tons[1]
        a[y - h:y, x] = tons[2]
        a[y - h, x:x + l] = tons[2]
        a[y - h:y, x + l - 1] = tons[0]
        if h > 11 and l > 3:
            a[y - h + 3, x + 1:x + l - 1] = OURO[2]
            a[y - 4, x + 1:x + l - 1] = OURO[1]
        x += l


def pilha_de_livros(n, semente=2):
    def desenha(t, r):
        rng = np.random.default_rng(semente)
        for i in range(n):
            y, dx = 4 * n - i * 4, int(rng.integers(-2, 3))
            tons = r(CAPAS_DE_LIVRO[int(rng.integers(0, len(CAPAS_DE_LIVRO)))])
            l = int(rng.integers(7, 10))
            t.poligono([(12 + dx - l, y - 1), (12 + dx + l, y - 1), (12 + dx + l, y + 3), (12 + dx - l, y + 3)],
                       tons, .4)
            for x in range(12 + dx - l + 1, 12 + dx + l - 2):
                t.ponto(x, y + 1, cor("e2d0a0"))
    return desenha
