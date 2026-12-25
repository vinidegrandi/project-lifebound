"""O que os desenhos dos bosses têm em comum: a moldura, tubos curvos e algarismos."""
import math

import numpy as np
from PIL import Image

from gerar_arte import BAYER, LUZ, OURO, Tela, cor

COLUNAS = 6
LARGURA, ALTURA = 304, 212
PE = (160, 206)  # onde o boss pisa, dentro do quadro

PEDRA = [cor(c) for c in ("2b2f45", "4a5068", "6f7690", "a3abc0")]

FONTE = {
    "0": ("111", "101", "101", "101", "111"), "1": ("010", "110", "010", "010", "111"),
    "2": ("111", "001", "111", "100", "111"), "3": ("111", "001", "011", "001", "111"),
    "4": ("101", "101", "111", "001", "001"), "5": ("111", "100", "111", "001", "111"),
    "6": ("111", "100", "111", "101", "111"), "8": ("111", "101", "111", "101", "111"),
    "7": ("111", "001", "010", "010", "010"), "9": ("111", "101", "111", "001", "111"),
    "+": ("000", "010", "111", "010", "000"), "!": ("010", "010", "010", "000", "010"),
}


def quadro():
    return Tela(LARGURA, ALTURA, *PE)


def bez(a, b, c, d, n=22):
    r = []
    for i in range(n + 1):
        k = i / n
        j = 1 - k
        r.append(tuple(j ** 3 * a[e] + 3 * j * j * k * b[e] + 3 * j * k * k * c[e] + k ** 3 * d[e] for e in (0, 1)))
    return r


def tubo(t, pts, r0, r1, rampa, meio=None):
    """Um tubo liso por `pts`, com raio de r0 a r1 e, no meio do caminho, `meio`."""
    melhor = np.full((t.h, t.w), 9e9)
    luz = np.zeros((t.h, t.w))
    n = len(pts) - 1
    for i in range(n):
        (ax, ay), (bx, by) = pts[i], pts[i + 1]
        dx, dy = bx - ax, by - ay
        k = np.clip(((t.xx - ax) * dx + (t.yy - ay) * dy) / (dx * dx + dy * dy + 1e-6), 0, 1)
        nx, ny = t.xx - ax - k * dx, t.yy - ay - k * dy
        f = (i + k) / n
        r = r0 + (r1 - r0) * f
        if meio is not None:
            r = r + (meio - (r0 + r1) / 2) * np.sin(f * math.pi)
        d = np.hypot(nx, ny) / np.maximum(r, .1)
        m = d < melhor
        melhor[m] = d[m]
        luz[m] = ((nx * LUZ[0] + ny * LUZ[1]) / np.maximum(r, .1))[m]
    t._pinta(melhor <= 1, rampa, luz)


def normal(pts, i):
    a, b = pts[max(0, i - 1)], pts[min(len(pts) - 1, i + 1)]
    dx, dy = b[0] - a[0], b[1] - a[1]
    d = math.hypot(dx, dy) or 1
    return dy / d, -dx / d


def iguais(pts, passo):
    """A mesma linha, com pontos a distâncias iguais."""
    r, falta = [pts[0]], passo
    for a, b in zip(pts, pts[1:]):
        d, feito = math.dist(a, b), 0
        while d - feito >= falta:
            feito += falta
            r.append((a[0] + (b[0] - a[0]) * feito / d, a[1] + (b[1] - a[1]) * feito / d))
            falta = passo
        falta -= d - feito
    return r


def escreve(t, x, y, texto, c):
    for letra in texto:
        for j, linha in enumerate(FONTE[letra]):
            for i, v in enumerate(linha):
                if v == "1":
                    t.ponto(x + i, y + j, c)
        x += 4


def giro(cx, cy, graus):
    co, se = math.cos(math.radians(graus)), math.sin(math.radians(graus))
    return lambda x, y: (cx + x * co - y * se, cy + x * se + y * co)


def esmaga(img, k):
    """Esmaga ou estica o corpo sem tirar os pés do chão."""
    if k == 1:
        return img
    larga = 1 / math.sqrt(k)
    return img.transform(img.size, Image.AFFINE,
                         (1 / larga, 0, PE[0] * (1 - 1 / larga), 0, 1 / k, PE[1] * (1 - 1 / k)), Image.NEAREST)


def some(img, quanto):
    """O boss se desfaz: `quanto` dos pixels, de 0 a 1, já se foi."""
    if not quanto:
        return img
    a = np.array(img)
    a[np.tile(BAYER, (ALTURA // 4 + 1, LARGURA // 4 + 1))[:ALTURA, :LARGURA] * 16 < quanto * 16] = 0
    return Image.fromarray(a)


def pedestal():
    """Onde cada troféu fica. Pisa em (22, 47), e a prenda pousa em y = -21."""
    t = Tela(44, 50, 22, 47)
    t.poligono([(-14, 0), (-14, -4), (14, -4), (14, 0)], PEDRA, .1)
    t.poligono([(-11, -4), (-10, -17), (10, -17), (11, -4)], PEDRA, .4)
    t.poligono([(-13, -17), (-13, -21), (13, -21), (13, -17)], PEDRA, .9)
    t.poligono([(-6, -7), (-6, -14), (6, -14), (6, -7)], OURO, .4)
    return t
