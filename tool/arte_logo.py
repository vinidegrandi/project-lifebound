"""A logo do Strivebound, usada na tela inicial e enquanto o jogo carrega.

As letras são de ferro, frias em cima e em brasa embaixo, como se saíssem da
forja. O "I" de STRIVE é uma espada, que atravessa a palavra BOUND, e o pano
amarrado no punho é o "bound", o que prende a pessoa ao próprio esforço.

A folha tem QUADROS colunas, com o pano ao vento, e duas linhas: na segunda, um
brilho passa pelas letras. Cada letra é um polígono, sem fonte de terceiros.
"""
import math

import numpy as np
from PIL import Image, ImageDraw

from gerar_arte import CAPA, CONTORNO, IMAGENS, cor

LARGURA, ALTURA, QUADROS = 204, 154, 12

ESCALA = 1.2
ALTO = 38  # das letras, antes da escala
MEIO = 121  # o centro da espada
LINHA_1, LINHA_2 = 31, 83  # o alto de cada palavra
_FINO = 8

# Contorno e buracos de cada letra.
LETRAS = {
    "S": ([(23, 0), (24, 12), (21, 12), (17, 6), (11, 6), (9, 8), (9, 11), (11, 14), (20, 18), (25, 23),
           (25, 32), (19, 38), (6, 38), (3, 36), (1, 38), (0, 25), (3, 25), (8, 32), (14, 32), (16, 30),
           (16, 27), (14, 24), (5, 20), (0, 15), (0, 6), (6, 0), (18, 0), (21, 2)],),
    "T": ([(0, 0), (30, 0), (30, 13), (27, 13), (24, 7), (19.5, 7), (19.5, 32), (23, 38), (7, 38),
           (10.5, 32), (10.5, 7), (6, 7), (3, 13), (0, 13)],),
    "R": ([(0, 0), (20, 0), (26, 5), (26, 16), (21, 21), (27, 33), (30, 38), (20, 38), (13, 22), (12, 22),
           (12, 32), (15, 38), (0, 38), (3, 32), (3, 6)],
          [(12, 6), (16, 6), (17.5, 8), (17.5, 14), (16, 16), (12, 16)]),
    "V": ([(0, 0), (14, 0), (12, 5), (17, 25), (21.5, 5), (19, 0), (30, 0), (27.5, 5), (18, 38), (14, 38),
           (3, 5)],),
    "E": ([(0, 0), (24, 0), (25, 12), (22, 12), (19, 6), (12, 6), (12, 15.5), (16, 15.5), (18, 12), (20, 12),
           (20, 25), (18, 25), (16, 21.5), (12, 21.5), (12, 32), (19, 32), (23, 25), (26, 25), (24, 38),
           (0, 38), (3, 32), (3, 6)],),
    "B": ([(0, 0), (20, 0), (25, 4), (25, 14), (21, 18), (27, 23), (27, 33), (21, 38), (0, 38), (3, 32), (3, 6)],
          [(12, 6), (15, 6), (16.5, 7.5), (16.5, 13.5), (15, 15), (12, 15)],
          [(12, 21), (16, 21), (18, 23), (18, 30), (16, 32), (12, 32)]),
    "O": ([(9, 0), (21, 0), (30, 9), (30, 29), (21, 38), (9, 38), (0, 29), (0, 9)],
          [(13, 6), (17, 6), (20.5, 11), (20.5, 27), (17, 32), (13, 32), (9.5, 27), (9.5, 11)]),
    "U": ([(0, 0), (14, 0), (12, 5), (12, 27), (15, 31), (18, 31), (20.5, 27), (20.5, 5), (18, 0), (30, 0),
           (28, 5), (28, 28), (20, 38), (11, 38), (3, 29), (3, 5)],),
    "N": ([(0, 0), (11, 0), (23, 20), (23, 5), (20, 0), (32, 0), (29, 5), (29, 38), (23, 38), (9, 15),
           (9, 33), (12, 38), (0, 38), (3, 33), (3, 5)],),
    "D": ([(0, 0), (19, 0), (28, 9), (28, 29), (19, 38), (0, 38), (3, 32), (3, 6)],
          [(12, 6), (15, 6), (19, 11), (19, 27), (15, 32), (12, 32)]),
}


def _largo(letra):
    return max(x for x, _ in LETRAS[letra][0]) * ESCALA


def _mascara(pecas):
    """Pinta os polígonos em alta resolução e fica com os pixels cheios pela metade."""
    img = Image.new("L", (LARGURA * _FINO, ALTURA * _FINO))
    d = ImageDraw.Draw(img)
    for pontos, cheio in pecas:
        d.polygon([(x * _FINO, y * _FINO) for x, y in pontos], fill=255 * cheio)
    return np.array(img.resize((LARGURA, ALTURA), Image.BOX)) >= 128


def _palavra(antes, depois, y, folga, vao=2):
    """As letras dos dois lados da espada."""
    pecas = []
    x = MEIO - folga - sum(_largo(c) + vao for c in antes) + vao
    for lado, inicio in ((antes, x), (depois, MEIO + folga)):
        x = round(inicio)
        for c in lado:
            contorno, *buracos = LETRAS[c]
            for pontos, cheio in [(contorno, 1), *((b, 0) for b in buracos)]:
                pecas.append(([(x + px * ESCALA, y + py * ESCALA) for px, py in pontos], cheio))
            x = round(x + _largo(c) + vao)
    return _mascara(pecas)


def _desloca(m, dx, dy):
    r = np.zeros_like(m)
    h, w = m.shape
    r[max(0, dy):h + min(0, dy), max(0, dx):w + min(0, dx)] = \
        m[max(0, -dy):h + min(0, -dy), max(0, -dx):w + min(0, -dx)]
    return r


def _cresce(m, quina=False):
    r = m.copy()
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)) + (((1, 1), (1, -1), (-1, 1), (-1, -1)) if quina else ()):
        r |= _desloca(m, dx, dy)
    return r


TRAMA = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + .5) / 16
FERRO_FRIO = [cor(c) for c in ("e6eef2", "c3d0dc", "9fb0c4", "7f8ea6", "66738f", "5c5673")]
BRASA = [cor(c) for c in ("7a3a4a", "ad2c36", "d6503f", "f58a3c", "ffc25a")]


def _ferro(px, m, alto):
    """Frio em cima, em brasa embaixo, com a quina iluminada."""
    yy, xx = np.nonzero(m)
    rampa = np.array(FERRO_FRIO + BRASA, np.uint8)
    p = (yy - alto) / (ALTO * ESCALA)
    n = np.floor(p * (len(rampa) - .6) + TRAMA[yy % 4, xx % 4] * .8 - .2)
    px[yy, xx, :3] = rampa[np.clip(n, 0, len(rampa) - 1).astype(int)]
    px[yy, xx, 3] = 255
    luz = m & ~(_desloca(m, 1, 0) & _desloca(m, 0, 1))
    sombra = m & ~(_desloca(m, -1, 0) & _desloca(m, 0, -1)) & ~luz
    rgb = px[..., :3].astype(float)
    rgb[luz] += (255 - rgb[luz]) * .55
    rgb[sombra] *= .62
    px[..., :3] = rgb.astype(np.uint8)


def _contorna(px, m, relevo=3):
    """A lateral escura, embaixo, e o contorno em volta de tudo."""
    lateral = m.copy()
    for i in range(1, relevo + 1):
        lateral |= _desloca(m, 0, i)
    fora = _cresce(lateral, quina=True)
    px[fora & ~lateral] = (*CONTORNO, 255)
    px[lateral & ~m] = (*cor("3a1626"), 255)


def _espada(px):
    """A lâmina, em pé, com a ponta para baixo. Fica atrás de BOUND."""
    c, topo, ponta = MEIO, LINHA_1, ALTURA - 4
    larg = 5
    lamina = _mascara([([(c - larg, topo), (c + larg, topo), (c + larg, ponta - 13), (c, ponta),
                         (c - larg, ponta - 13)], 1)])
    fora = _cresce(lamina, quina=True)
    px[fora] = (*CONTORNO, 255)
    yy, xx = np.nonzero(lamina)
    d = xx + .5 - c
    tons = np.array([cor(k) for k in ("ffffff", "dbe8ee", "9fb2c8", "5b6b88")], np.uint8)
    n = np.where(d < -3, 0, np.where(d < -1, 1, np.where(d < 1, 3, 2)))
    px[yy, xx, :3] = tons[n]
    # A ponta recebe a luz da fogueira.
    quente = yy + np.abs(d) * .8 > ponta - 13
    px[yy[quente], xx[quente], :3] = np.array([cor(k) for k in ("ffdf83", "f5a85c", "d67a4f", "8f4663")], np.uint8)[n[quente]]


def _bloco(px, x0, y0, x1, y1, tons):
    """Retângulo com luz em cima e à esquerda e sombra do outro lado."""
    luz, meio, escuro = tons
    px[y0:y1, x0:x1] = (*meio, 255)
    px[y1 - 1, x0:x1] = px[y0:y1, x1 - 1] = (*escuro, 255)
    px[y0, x0:x1] = px[y0:y1, x0] = (*luz, 255)


def _punho(px):
    c = MEIO
    m = np.zeros((ALTURA, LARGURA), bool)
    m[LINHA_1 - 7:LINHA_1 - 1, c - 15:c + 15] = True
    m[LINHA_1 - 8:LINHA_1 + 1, c - 17:c - 12] = m[LINHA_1 - 8:LINHA_1 + 1, c + 12:c + 17] = True
    m[LINHA_1 - 23:LINHA_1 - 6, c - 3:c + 3] = True
    m[LINHA_1 - 29:LINHA_1 - 22, c - 5:c + 5] = True
    px[_cresce(m, quina=True)] = (*CONTORNO, 255)
    aco = [cor(k) for k in ("c3d0dc", "7f8ea6", "4b566f")]
    couro = [cor(k) for k in ("a06f45", "764a33", "4e2e26")]
    _bloco(px, c - 3, LINHA_1 - 23, c + 3, LINHA_1 - 6, couro)
    for y in range(LINHA_1 - 21, LINHA_1 - 7, 3):
        px[y, c - 3:c + 3] = (*couro[2], 255)
    _bloco(px, c - 15, LINHA_1 - 7, c + 15, LINHA_1 - 1, aco)
    _bloco(px, c - 17, LINHA_1 - 8, c - 12, LINHA_1 + 1, aco)
    _bloco(px, c + 12, LINHA_1 - 8, c + 17, LINHA_1 + 1, aco)
    _bloco(px, c - 5, LINHA_1 - 29, c + 5, LINHA_1 - 22, aco)
    _bloco(px, c - 2, LINHA_1 - 27, c + 2, LINHA_1 - 24, [cor(k) for k in ("ffb08a", "d6503f", "7a1a2f")])


def _pano(px, quadro):
    """Duas pontas de pano, presas no punho, ao vento."""
    fase = quadro / QUADROS * math.tau
    tons = [cor(k) for k in ("7a1a2f", "ad2c36", "d6503f")]
    for comprido, sobe, atraso, grosso in ((58, -.12, 1.4, 6), (70, -.02, 0, 7)):
        m = np.zeros((ALTURA, LARGURA), bool)
        tom = np.zeros((ALTURA, LARGURA), int)
        for i in range(comprido):
            p = i / comprido
            onda = math.sin(i * .16 - fase + atraso)
            y = LINHA_1 - 14 + i * sobe + onda * 4.5 * p ** .6
            g = grosso * (.65 + .35 * min(1, p * 3))
            # A ponta termina em dois bicos.
            corte = max(0, i - comprido + 7)
            for j in range(round(g)):
                if abs(j - (g - 1) / 2) < corte * .5:
                    continue
                yy, xx = round(y - g / 2) + j, MEIO + 2 + i
                if 0 <= yy < ALTURA and xx < LARGURA:
                    m[yy, xx] = True
                    inclina = math.cos(i * .16 - fase + atraso)
                    tom[yy, xx] = 1 + (inclina < -.45) - (inclina > .55)
                    if j == 0:
                        tom[yy, xx] = 2
        px[_cresce(m) & ~m] = (*CONTORNO, 255)
        px[m] = [(*tons[t], 255) for t in tom[m]]


def _no(px):
    """O nó do pano, por cima do punho."""
    c, y = MEIO, LINHA_1 - 18
    m = np.zeros((ALTURA, LARGURA), bool)
    m[y:y + 7, c - 4:c + 5] = True
    px[_cresce(m)] = (*CONTORNO, 255)
    _bloco(px, c - 4, y, c + 5, y + 7, CAPA[3:0:-1])
    px[y + 3, c - 3:c + 4] = (*CAPA[0], 255)


def _brilho(px, letras, quadro):
    """Uma faixa de luz inclinada, da esquerda para a direita."""
    yy, xx = np.nonzero(letras)
    d = xx + yy * .5 - (quadro + .5) / QUADROS * (LARGURA + ALTURA * .5)
    for largo, forca in ((9, .35), (4, .5)):
        f = np.abs(d) < largo
        alvo = px[yy[f], xx[f], :3].astype(float)
        px[yy[f], xx[f], :3] = (alvo + (255 - alvo) * forca).astype(np.uint8)


def quadros():
    strive = _palavra("STR", "VE", LINHA_1, 9)
    bound = _palavra("BOU", "ND", LINHA_2, 1)
    for brilha in (False, True):
        for q in range(QUADROS):
            px = np.zeros((ALTURA, LARGURA, 4), np.uint8)
            _espada(px)
            for m, y in ((strive, LINHA_1), (bound, LINHA_2)):
                _contorna(px, m)
                _ferro(px, m, y)
            _pano(px, q)
            _punho(px)
            _no(px)
            if brilha:
                _brilho(px, strive | bound, q)
            yield px


def gerar():
    q = list(quadros())
    folha = np.vstack([np.hstack(q[:QUADROS]), np.hstack(q[QUADROS:])])
    Image.fromarray(folha).save(IMAGENS / "logo.png", optimize=True)


if __name__ == "__main__":
    gerar()
