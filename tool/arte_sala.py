"""A sala de troféus: a parede de pedra, o armário, os nichos e o lustre.

As medidas do armário se repetem em lib/tela_trofeus.dart: se mudar aqui, mude lá.
"""
import math

import numpy as np
from PIL import Image

from gerar_arte import BAYER, CONTORNO, IMAGENS, OURO, Tela, cor

W, H = 320, 460
CHAO = 420  # onde o armário pisa
NICHO = (62, 78)
COLUNAS, LINHAS = (93, 165), (244, 330)
yy, xx = np.mgrid[0:H, 0:W]
TRAMA = np.tile(BAYER, (H // 4 + 1, W // 4 + 1))[:H, :W]
PEDRA = [cor(c) for c in ("1b1628", "251d36", "302643", "3e3252", "544566")]
MADEIRA = [cor(c) for c in ("1a0e15", "2f1a1e", "482826", "63382c", "825037", "a87048")]
FERRO = [cor(c) for c in ("15121f", "2a2536", "4a4358", "7d748c")]
PANO = [cor(c) for c in ("3a0c20", "5f1429", "8c2134", "b53a3f")]


def ret(a, x0, y0, x1, y1, c):
    a[max(y0, 0):y1, max(x0, 0):x1] = c


def parede(a):
    rng = np.random.default_rng(7)
    for l, y in enumerate(range(0, CHAO, 14)):
        for x in range(-(l % 2) * 16, W, 32):
            c = PEDRA[rng.choice([1, 1, 1, 2, 2])]
            ret(a, x, y, x + 31, y + 13, c)
            ret(a, x, y, x + 31, y + 1, PEDRA[min(PEDRA.index(c) + 1, 4)])
            if rng.random() < .35:
                k = rng.integers(3, 24)
                ret(a, x + k, y + 5, x + k + rng.integers(2, 5), y + 6, PEDRA[0])


def flamula(a, x):
    """Um pano comprido com uma estrela, dos dois lados do lustre."""
    topo, meia = CHAO - 262, 11
    ret(a, x - meia - 3, topo - 3, x + meia + 3, topo, OURO[1])
    ret(a, x - meia - 3, topo - 3, x + meia + 3, topo - 2, OURO[3])
    for i in range(-meia, meia):
        fim = topo + 50 + (meia - abs(i)) // 2 * 1
        tom = PANO[(1, 2, 2, 3, 2, 1)[(i + meia) * 6 // (2 * meia)]]
        ret(a, x + i, topo, x + i + 1, fim, tom)
        ret(a, x + i, fim - 3, x + i + 1, fim, OURO[2])
        ret(a, x + i, fim, x + i + 1, fim + 1, CONTORNO)
    for lado in (-meia, meia - 1):
        ret(a, x + lado, topo, x + lado + 1, topo + 50, PANO[0])
    for dy, m in enumerate((0, 0, 1, 5, 3, 2, 3, 3)):
        ret(a, x - m - 1, topo + 18 + dy, x + m + 1, topo + 19 + dy, OURO[3 if dy < 4 else 2])


def chao(a):
    rng = np.random.default_rng(3)
    for l, (y0, y1) in enumerate(((CHAO, 424), (424, 430), (430, 439), (439, H))):
        for x in range(-60 + l * 23 % 47, W, 58 + l * 6):
            c = MADEIRA[2 if rng.random() < .5 else 1]
            ret(a, x, y0, x + 57 + l * 6, y1 - 1, c)
        ret(a, 0, y1 - 1, W, y1, MADEIRA[0])
    ret(a, 0, CHAO, W, CHAO + 1, MADEIRA[3])
    # O tapete
    larg = 78 + (yy - CHAO) * .9
    d = np.abs(xx - 160 + .5)
    t = (yy >= CHAO + 5) & (d < larg)
    a[t] = PANO[1]
    a[t & (TRAMA > .6)] = PANO[2]
    a[t & (((d > larg - 7) & (d < larg - 4)) | (yy == CHAO + 8))] = OURO[1]


def tabua(a, x0, y0, x1, y1, tom=3, veio=True):
    """Madeira em pé ou deitada, com luz em cima e à esquerda."""
    ret(a, x0, y0, x1, y1, MADEIRA[tom])
    if veio:
        rng = np.random.default_rng(x0 * 7 + y0)
        for _ in range((x1 - x0) * (y1 - y0) // 60):
            x, y = rng.integers(x0, x1), rng.integers(y0, y1)
            if x1 - x0 > y1 - y0:
                ret(a, x, y, min(x + rng.integers(4, 14), x1), y + 1, MADEIRA[tom - 1])
            else:
                ret(a, x, y, x + 1, min(y + rng.integers(4, 14), y1), MADEIRA[tom - 1])
    ret(a, x0, y0, x1, y0 + 1, MADEIRA[tom + 1])
    ret(a, x0, y0, x0 + 1, y1, MADEIRA[tom + 1])
    ret(a, x0, y1 - 1, x1, y1, MADEIRA[tom - 2])
    ret(a, x1 - 1, y0, x1, y1, MADEIRA[tom - 2])


def armario(a):
    topo = CHAO - 190
    # A sombra dele na parede
    s = (xx >= 235) & (xx < 243) & (yy >= topo + 8) & (yy < CHAO) & (TRAMA < .7)
    a[s] = PEDRA[0]
    ret(a, 84, topo + 4, 236, CHAO + 2, CONTORNO)
    ret(a, 79, topo - 3, 241, topo + 13, CONTORNO)
    tabua(a, 85, topo + 6, 235, CHAO)
    # A cornija, com uma estrela no meio
    tabua(a, 80, topo - 2, 240, topo + 5, 4)
    tabua(a, 83, topo + 5, 237, topo + 12)
    for x in range(88, 236, 8):
        ret(a, x, topo + 8, x + 3, topo + 10, OURO[1])
        ret(a, x, topo + 8, x + 2, topo + 9, OURO[2])
    # A prateleira e o pé
    tabua(a, 83, 322, 237, 330, 4)
    ret(a, 83, 327, 237, 328, OURO[1])
    tabua(a, 82, 408, 238, CHAO, 4)
    ret(a, 82, 412, 238, 413, OURO[1])
    # As colunas entre os nichos
    for x0, x1 in ((86, 92), (156, 164), (228, 234)):
        for y0, y1 in ((244, 322), (330, 408)):
            tabua(a, x0, y0, x1, y1, 3)
            for y in (y0 + 3, y1 - 6):
                ret(a, x0, y, x1, y + 2, OURO[1])
                ret(a, x0, y, x0 + 3, y + 1, OURO[3])
    # O frontão no alto
    t = Tela(W, H)
    t.poligono([(128, topo - 2), (136, topo - 10), (150, topo - 12), (160, topo - 20), (170, topo - 12), (184, topo - 10),
                (192, topo - 2)], MADEIRA[1:5], .4)
    t.poligono([(136, topo - 3), (141, topo - 8), (152, topo - 9), (160, topo - 16), (168, topo - 9), (179, topo - 8),
                (184, topo - 3)], MADEIRA[1:5], 0)
    t.elipse((160, topo - 8), 4.6, 4.6, OURO)
    f = np.array(t.fecha())
    m = (f[..., 3] > 0) & (yy < topo - 1)
    a[m] = f[m, :3]


def coluna(a, x):
    """Só aparece em telas largas, para a parede não ficar vazia."""
    for meia, y0, y1 in ((10, 0, CHAO), (13, CHAO - 14, CHAO - 4), (15, CHAO - 6, CHAO + 3)):
        m = np.abs(xx - x + .5)
        p = (m < meia) & (yy >= y0) & (yy < y1)
        k = (xx - x + meia) / (2 * meia) + TRAMA * .16
        for lim, tom in ((9, 0), (.86, 1), (.62, 2), (.4, 3), (.18, 4)):
            a[p & (k < lim)] = PEDRA[tom]
        a[p & (yy == y0)] = PEDRA[4]


def sala():
    a = np.zeros((H, W, 3), np.uint8)
    a[:] = PEDRA[0]
    parede(a)
    for x in (44, 276):
        coluna(a, x)
    # Longe do lustre, a parede escurece.
    d = np.hypot((xx - 160) / 1.15, yy - 210) / 200
    a[TRAMA < np.clip(d - .3, 0, 1) * 1.1] = cor("120e1f")
    perto = (TRAMA < np.clip(.62 - d, 0, 1)) & (yy < CHAO)
    a[perto] = np.clip(a[perto] * [1.42, 1.2, 1.0] + [8, 3, 0], 0, 255).astype(np.uint8)
    for x in (106, 214):
        flamula(a, x)
    # A corrente do lustre, que vem do teto
    corrente = Tela(W, H)
    for y in range(-2, 148, 4):
        corrente.elipse((160, y), 1.3, 2.2, FERRO)
    c = np.array(corrente.fecha())
    a[c[..., 3] > 0] = c[c[..., 3] > 0, :3]
    chao(a)
    armario(a)
    return Image.fromarray(a)


def nicho(aceso, escolhido):
    """O fundo de um nicho, com um arco e a luz de quem guarda um troféu."""
    w, h = NICHO
    y, x = np.mgrid[0:h, 0:w]
    t = np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w]
    a = np.zeros((h, w, 3), np.uint8)
    tons = [cor(c) for c in (("2a1420", "47202a", "6b3230", "94503a", "bd7a4a") if aceso else
                             ("120d1c", "171125", "1c152d", "211935", "261d3c"))]
    if escolhido and aceso:
        tons = [cor(c) for c in ("3a1a22", "63302e", "91503a", "c07d4a", "e8ae66")]
    elif escolhido:
        tons = [cor(c) for c in ("171125", "211935", "2b2145", "352a54", "3e3262")]
    luz = 1.08 - np.hypot((x - w / 2 + .5) / 1.0, (y - 34) * .82) / 44
    k = np.clip(luz * 4.6 + t * .95 - .5, 0, 4.49).astype(int)
    a[:] = np.array(tons, np.uint8)[k]
    # O arco no alto
    raio = w / 2
    fora = (y < 20) & (np.hypot(x - raio + .5, (y - 20) * raio / 20) > raio - .5)
    a[fora] = MADEIRA[2]
    a[fora & (y == 0)] = MADEIRA[0]
    beira = ~fora & np.pad(fora, 1)[:-2, 1:-1]
    a[beira] = MADEIRA[0]
    # O chão do nicho, com a sombra da peça
    a[h - 6:] = np.array(MADEIRA[3 if aceso else 1], np.uint8)
    a[h - 6] = MADEIRA[5 if aceso else 2]
    a[(np.hypot((x - w / 2 + .5) / 21, (y - h + 2) / 3) < 1) & (y >= h - 5)] = MADEIRA[1 if aceso else 0]
    a[:, 0] = a[:, 0] // 2
    a[:, 1] = (a[:, 1] * .75).astype(np.uint8)
    if escolhido:
        # O contorno de bronze acompanha o arco.
        dentro = ~fora
        miolo = dentro.copy()
        for _ in range(2):
            p = np.pad(miolo, 1)
            miolo = miolo & p[:-2, 1:-1] & p[2:, 1:-1] & p[1:-1, :-2] & p[1:-1, 2:]
        aro = dentro & ~miolo
        a[aro] = cor("d39a5c")
        a[aro & (y > h - 3)] = cor("8a5836")
    return Image.fromarray(a)


def lustre(k):
    """Um aro de ferro com velas, pendurado por correntes. Pisa em (40, 60)."""
    t = Tela(80, 64, 40, 60)
    for y in range(-60, -34, 4):
        t.elipse((0, y), 1.3, 2.2, FERRO)
    for s in (-1, 1):
        t.membro((0, -34), (s * 27, -13), .8, .8, FERRO)
    t.membro((0, -34), (0, -12), .8, .8, FERRO)
    t.elipse((0, -34), 2.6, 2.6, OURO)
    t.elipse((0, -11), 31, 5.4, FERRO)
    vazio = (t.xx / 27) ** 2 + ((t.yy + 11.4) / 2.6) ** 2 <= 1
    t.px[vazio] = 0
    t.membro((-29, -9), (29, -9), .4, .4, [OURO[1]] * 4)
    for i, x in enumerate((-28, -14, 0, 14, 28)):
        y = -9 - (0 if i in (1, 2, 3) else 3) + (1 if i == 2 else 0)
        t.elipse((x, y), 3.6, 1.6, OURO)
        t.poligono([(x - 2, y - 1), (x - 2, y - 8), (x + 2, y - 8), (x + 2, y - 1)],
                   [cor(c) for c in ("8f7a66", "c9b48f", "f0e0b8", "fff8dc")], .4)
        f = math.sin(k * math.pi / 2 + i * 2.1)
        t.elipse((x + f * .5, y - 11), 2, 3.2 + f * .4, [cor("f58a3c")] * 4)
        t.elipse((x + f * .4, y - 10.4), 1.2, 2, [cor("ffdf83")] * 4)
    return t.fecha()


def gerar():
    sala().save(IMAGENS / "sala_trofeus.png", optimize=True)
    nichos = Image.new("RGB", (NICHO[0] * 4, NICHO[1]))
    for i in range(4):
        nichos.paste(nicho(i % 2 == 1, i >= 2), (i * NICHO[0], 0))
    nichos.save(IMAGENS / "sala_nichos.png", optimize=True)
    folha = Image.new("RGBA", (80 * 4, 64))
    for k in range(4):
        folha.paste(lustre(k), (k * 80, 0))
    folha.save(IMAGENS / "sala_lustre.png", optimize=True)


if __name__ == "__main__":
    gerar()
