"""Botões ilustrados do refúgio: a lojinha animada e os ícones coloridos."""
import math

import numpy as np
from PIL import Image

from gerar_arte import (ACO, CAPA, CONTORNO, COURO, FERRO, IMAGENS, LAMINA, OSSO, OURO, Tela, cor, folha)

MADEIRA = [cor(c) for c in ("3a2018", "5c3724", "8a5836", "b8824e")]
TABUA = [cor(c) for c in ("4a2a1c", "6f452b", "94633d", "c08b55")]
CREME = [cor(c) for c in ("a08a72", "cdb795", "efe0b8", "fff4d0")]
CAPUZ = [cor(c) for c in ("1f3a34", "2f5a48", "4a8060", "78a878")]
ROSTO = [cor(c) for c in ("8a4f3a", "b8745a", "dc9c78", "f4c49c")]
BARBA = [cor(c) for c in ("77718a", "a5a0b4", "d2cedb", "f4f2f6")]
AZUL = [cor(c) for c in ("24477a", "3a74ad", "6aa8dc", "c4e4f8")]

# ------------------------------------------------------------------ lojinha
L, A, QUADROS = 80, 74, 16
FUNDO = ("1c1322", "281a28", "38232c")


def _toldo(px, balanco):
    """Listras que se abrem para baixo, com a barra em ondas soltas ao vento."""
    n = 9
    for y in range(3, 25):
        k = min(1, (y - 3) / 13)
        x0, x1 = 8 - 7 * k, 71 + 7 * k
        for x in range(L):
            if not x0 <= x <= x1:
                continue
            p = (x - x0) / (x1 - x0 + 1e-6) * n
            faixa = min(n - 1, int(p))
            if y > 16:
                # Cada onda é meia elipse, e o vento passa de uma para a outra.
                fundo = 6 + .9 * math.sin(balanco + faixa * .9)
                if y - 16 > fundo * math.sqrt(max(0, 1 - (2 * (p - faixa) - 1) ** 2)):
                    continue
            rampa = CAPA if faixa % 2 == 0 else CREME
            tom = 3 if y < 5 else 2 if y < 13 else 1 if y < 17 else 2
            if p - faixa < .14 and faixa:
                tom = max(0, tom - 1)
            px[y, x] = (*rampa[tom], 255)
    for x in range(2, 78):  # sombra da dobra
        if px[16, x, 3]:
            px[16, x, :3] = px[16, x, :3] * .72


def _frasco(t, x, base, rampa, bolha):
    t.elipse((x, base - 3.4), 3.3, 3.4, rampa)
    t.membro((x, base - 9), (x, base - 6.4), 1.1, 1.1, CREME)
    t.ponto(x, base - 10, MADEIRA[2])
    t.ponto(x - 1, base - 5, cor("ffffff"))
    t.ponto(x + 1, base - 2 - bolha, rampa[3])


def _lojinha(i):
    f = i / QUADROS * math.tau
    img = np.zeros((A, L, 4), np.uint8)
    yy, xx = np.mgrid[0:A, 0:L]

    # Lá dentro, à luz do lampião
    luz_x = 19 + 1.6 * math.sin(f)
    dentro = (xx >= 6) & (xx < 74) & (yy >= 17) & (yy < 52)
    d = np.hypot(xx - luz_x, (yy - 31)) + .8 * math.sin(f * 3)
    img[dentro] = (*cor(FUNDO[0]), 255)
    img[dentro & (d < 40)] = (*cor(FUNDO[1]), 255)
    img[dentro & (d < 24)] = (*cor(FUNDO[2]), 255)
    img[dentro & (d < 12)] = (*cor("5c3528"), 255)

    t = Tela(L, A)
    # Prateleira do fundo, com uma espada e um escudo à venda
    t.membro((60, 42), (69, 27), .9, .7, LAMINA)
    t.membro((58.6, 39), (63, 41.6), .9, .9, OURO)
    t.membro((59.4, 43), (58.4, 44.6), .9, .9, COURO)
    t.poligono([(53, 26), (61, 26), (61, 32), (57, 37), (53, 32)], ACO, .4)
    t.membro((57, 27), (57, 34), .7, .7, OURO)

    # Vendedor: respira, pisca e acompanha a moeda com a cabeça
    sobe = .5 * math.sin(f)
    alto = max(0, math.sin((i - 2) / 8 * math.pi)) if 2 <= i <= 10 else 0
    cx, cy = 38, 36 - sobe
    t.membro((cx - 8, 50), (cx + 8, 50), 6.5, 6.5, CAPUZ)
    t.elipse((cx, cy), 9, 9.6, CAPUZ)
    t.elipse((cx + .8, cy + 1.6), 6.4, 6.6, ROSTO)
    t.elipse((cx + .8, cy + 8.4), 6.2, 5.6, BARBA)
    t.membro((cx - 2.6, cy + 4.6), (cx + 4.2, cy + 4.6), 1.5, 1.5, BARBA)
    olhar = -1 if alto > .35 else 0
    if i in (12, 13):
        for x in (cx - 2, cx + 3, cx - 1, cx + 4):
            t.ponto(x, cy + .6, ROSTO[0])
    else:
        for x in (cx - 2, cx + 3):
            for y in (0, 1):
                t.ponto(x + 1, cy + y + olhar, CONTORNO)
    for x in (-3, -2, 2.6, 3.6):
        t.ponto(cx + 1 + x, cy - 2 + olhar - (alto > .35), BARBA[1])
    t.elipse((cx + 1.2, cy + 3), 1.6, 1.4, ROSTO)

    # Braço que joga a moeda
    mao = (52, 46.6 - (1.6 if i in (2, 3) else 0) + (1 if i in (1, 11) else 0))
    t.membro((cx + 9, 50), mao, 2.6, 2, CAPUZ)
    t.elipse(mao, 2.1, 1.8, ROSTO)

    # Lampião pendurado
    topo, base = (19, 20), (luz_x, 27)
    t.membro(topo, base, .5, .5, FERRO)
    t.membro((base[0] - 2.4, 28), (base[0] + 2.4, 28), .9, .9, FERRO)
    t.membro((base[0], 30), (base[0], 32.4), 2.7, 2.7, OURO)
    t.elipse((base[0], 31.4 + .4 * math.sin(f * 4)), 1.3, 1.9, [cor("fff4d0")] * 4)
    t.membro((base[0] - 2.4, 35.4), (base[0] + 2.4, 35.4), .9, .9, FERRO)

    # Postes e balcão
    for x in (6.5, 72.5):
        t.membro((x, 18), (x, 56), 2, 2, MADEIRA)
    for k, (x, r) in enumerate(((13, CAPA), (20.5, AZUL))):
        _frasco(t, x, 50, r, (i // 4 + k) % 3)
    for k in range(3):  # pilha de moedas
        t.membro((63, 48.6 - k * 2), (67, 48.6 - k * 2), 1.1, 1.1, OURO)
    if i in (13, 14):
        t.ponto(63, 43, cor("ffffff"))
    t.poligono([(4, 53), (76, 53), (76, 73), (4, 73)], TABUA, 0)
    t.poligono([(1.5, 49.6), (78.5, 49.6), (78.5, 55), (1.5, 55)], TABUA, 1)

    peca = np.array(t.fecha())
    cheio = peca[..., 3] > 0
    img[cheio] = peca[cheio]
    # Tábuas do balcão
    for x in range(5, 76):
        for y in range(56, 73):
            if y in (56, 64):
                img[y, x, :3] = cor("2e1a14") if y == 56 else cor("4a2a1c")
    # Veios e pregos, longe do nome que o jogo escreve no meio
    for x, y, larg in ((9, 59, 7), (14, 62, 5), (61, 60, 6), (66, 58, 5), (8, 70, 6), (13, 67, 7), (60, 70, 7), (65, 67, 5)):
        img[y, x:x + larg, :3] = cor("5a3522")
    for x in (6, 73):
        for y in (60, 68):
            img[y, x, :3] = cor("c3d0dc")
    # Moeda no ar, girando
    if alto:
        my = mao[1] - 3 - alto * 17
        larg = (2, 1, 0, 1)[i % 4]
        for dy in range(-2, 3):
            for dx in range(-larg, larg + 1):
                if abs(dy) == 2 and abs(dx) == 2:
                    continue
                y, x = round(my) + dy, round(mao[0]) + dx
                img[y, x] = (*(OURO[3] if dx <= 0 and dy < 1 else OURO[2]), 255)
    _toldo(img, f)
    # Contorno por fora de tudo
    a = img[..., 3] > 0
    o = np.zeros_like(a)
    o[1:] |= a[:-1]
    o[:-1] |= a[1:]
    o[:, 1:] |= a[:, :-1]
    o[:, :-1] |= a[:, 1:]
    img[o & ~a] = (*CONTORNO, 255)
    return Image.fromarray(img)


# ------------------------------------------------------------------- ícones
# Do tamanho da taça, em arte_trofeus.py, para ficarem lado a lado no menu.
LADO = 28


def _rotina():
    """Pergaminho com a semana riscada."""
    t = Tela(LADO, LADO)
    t.poligono([(5, 4), (23, 4), (23, 24), (5, 24)], CREME, .5)
    t.membro((4.5, 3.8), (23, 3.8), 1.9, 1.9, CREME)
    t.membro((4.5, 23.6), (23, 23.6), 1.9, 1.9, CREME)
    for x in (3, 24):
        for y in (3, 4, 23, 24):
            t.ponto(x, y, MADEIRA[2 if y % 2 else 1])
    # Os dias feitos em vermelho, os que faltam em branco
    for k in range(12):
        x, y = 7 + k % 4 * 4, 8 + k // 4 * 5
        for dx in range(3):
            for dy in range(3):
                feito = CAPA[3] if dx + dy == 0 else CAPA[2]
                t.ponto(x + dx, y + dy, feito if k < 7 else CREME[1])
    return t.fecha()


def _atributos():
    """Escudo com uma estrela no centro."""
    t = Tela(LADO, LADO)
    t.poligono([(3, 2), (25, 2), (25, 13), (21, 20), (14, 26), (7, 20), (3, 13)], OURO, .5)
    t.poligono([(5, 4), (14, 4), (14, 23.6), (8.4, 19), (5, 12.6)], AZUL, .5)
    t.poligono([(14, 4), (23, 4), (23, 12.6), (19.6, 19), (14, 23.6)], AZUL, 0)
    for y in range(-6, 7):
        for x in range(-6, 7):
            # Quatro pontas, a de cima e a de baixo mais finas
            if math.sqrt(abs(x)) + math.sqrt(abs(y)) <= 2.5:
                t.ponto(14 + x, 12 + y, OSSO[3] if x <= 0 else OSSO[2])
    return t.fecha()


def _cenario():
    """Um quadro com a fogueira acesa diante das montanhas."""
    t = Tela(LADO, LADO)
    t.poligono([(2, 3), (26, 3), (26, 25), (2, 25)], OURO, .5)
    ceu = [cor(c) for c in ("241f4a", "3b2f63", "6d3f6c", "b8605a")]
    for y in range(5, 23):
        for x in range(4, 24):
            t.ponto(x, y, ceu[min(3, (y - 5 + (x + y) % 2) // 4)])
    for dx, dy in ((0, 0), (1, 0), (-1, 1), (0, 1), (-1, 2), (0, 2), (0, 3), (1, 3)):  # lua
        t.ponto(19 + dx, 6 + dy, OSSO[3])
    for x, y in ((6, 7), (12, 6), (15, 9)):
        t.ponto(x, y, OSSO[2])
    for x in range(4, 24):
        serra = 12 + min(abs(x - 9), abs(x - 20) + 2)
        for y in range(min(serra, 19), 19):
            t.ponto(x, y, cor("2c2747") if y > serra else cor("574a78"))
        for y in range(19, 23):
            t.ponto(x, y, cor("3a2a38") if y == 19 and abs(x - 14) < 7 else cor("1f1828"))
    for largura, y in ((0, 13), (0, 14), (1, 15), (1, 16), (2, 17), (2, 18), (2, 19)):  # fogo
        for x in range(-largura, largura + 1):
            dentro = abs(x) < largura and y > 15
            t.ponto(14 + x, y, cor("fff4d0") if dentro and y > 17 else OURO[3] if dentro else cor("f08a3c"))
    for x in range(10, 19):
        t.ponto(x, 20, MADEIRA[2 if x % 3 else 1])
    return t.fecha()


def gerar():
    folha([_lojinha(i) for i in range(QUADROS)], "lojinha.png")
    _rotina().save(IMAGENS / "icone_rotina.png")
    _atributos().save(IMAGENS / "icone_atributos.png")
    _cenario().save(IMAGENS / "icone_cenario.png")


if __name__ == "__main__":
    gerar()
