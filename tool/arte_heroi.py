"""Herói sem elmo, sentado perto da fogueira, com pequenas atividades.

Cada linha da folha é uma atividade de 8 quadros, na ordem de ATIVIDADES.
"""
import math

import numpy as np
from PIL import Image

from gerar_arte import (ACO, ACO_ESCURO, CAPA, CONTORNO, COURO, IMAGENS, LAMINA, OURO, Tela, anda, cor)

PELE = [cor(c) for c in ("7a4630", "b5754a", "dda271", "f4cfa0")]
CABELO = [cor(c) for c in ("2a1712", "4a2a1c", "74452a", "9c6a3f")]
BATATA = [cor(c) for c in ("6b4a26", "9a7038", "c79d55", "e6c684")]
MIOLO = [cor(c) for c in ("b59a4e", "d9c274", "f1e2a0", "fff6cf")]
CARNE = [cor(c) for c in ("5a2417", "8f4222", "c06a30", "e39a4e")]
PEDRA = [cor(c) for c in ("3b4048", "5a626c", "838d97", "aeb7bd")]
L, A = 92, 68


def cotovelo(o, m, l=7.6):
    """Onde dobra um braço de dois ossos iguais que vai do ombro à mão."""
    dx, dy = m[0] - o[0], m[1] - o[1]
    d = max(.1, math.hypot(dx, dy))
    alto = math.sqrt(max(0, l * l - (min(d, 2 * l) / 2) ** 2))
    return o[0] + dx / 2 - dy / d * -alto, o[1] + dy / 2 + dx / d * -alto


def sentado(mao_f, mao_t, tronco=8, cabeca=0, boca=0, pisca=False, tras=None, frente=None, vento=0.0):
    """Virado para a esquerda. Origem no chão, sob o quadril; mãos em coordenadas absolutas."""
    t = Tela(L, A, 52, 62)
    q = (5, -17)
    ombro = anda(q, 180 + tronco, 18)
    peito = anda(q, 180 + tronco, 12)
    cab = anda(ombro, 180 + tronco + cabeca, 10)
    ox, oy = ombro
    # Tronco de árvore e elmo no chão
    t.membro((-1, -7), (19, -7), 6.6, 6.6, COURO)
    t.elipse((20, -7), 4, 6.4, BATATA)
    t.elipse((20, -7), 2, 3.4, COURO)
    t.membro((32, -10), (37, -8), 1.6, 1.0, CAPA)
    t.elipse((30, -5), 4.8, 5.4, ACO)
    t.poligono([(25, -5), (30, -5), (30, 0), (26, 0)], ACO, 0)
    for x in range(26, 30):
        t.ponto(x, -6, CONTORNO)
    # Capa caindo por trás do tronco
    t.poligono([(ox, oy - 2), (ox + 5, oy), (12 + vento, -18), (14 + vento * 1.6, -5),
                (7 + vento, -4), (5, -16)], CAPA, 0)
    t.poligono([(ox + 2, oy), (ox + 5, oy + 1), (11 + vento, -18), (12 + vento * 1.6, -6), (9 + vento, -6)], CAPA, .5)

    def perna(j, pe, rampa):
        t.membro(q, j, 4, 3.4, rampa)
        t.membro(j, pe, 3.2, 2.5, rampa)
        t.membro((pe[0], pe[1] + 1), (pe[0] - 4, pe[1] + 1.4), 1.9, 1.6, rampa)
        t.elipse(j, 3.3, 3.1, rampa)

    def braco(o, m, rampa):
        c = cotovelo(o, m)
        t.membro(o, c, 2.9, 2.5, rampa)
        t.membro(c, m, 2.5, 2.1, rampa)

    perna((-11, -18), (-16, -3), ACO_ESCURO)
    if tras:
        tras(t)
    braco((ox - 1, oy + 1), mao_t, ACO_ESCURO)
    t.elipse(mao_t, 2, 2, PELE)
    t.membro(q, peito, 4.8, 6, ACO)
    t.membro((q[0] - 3.5, q[1] - 1), (q[0] + 3.5, q[1] - 1), 1.6, 1.6, COURO)
    perna((-8, -19), (-9, -3), ACO)
    # Cabeça: cabelo curto e barba
    hx, hy = cab
    t.membro(ombro, cab, 2.6, 2.6, PELE)
    t.elipse((hx + 1.4, hy - 1.4), 6.2, 6.2, CABELO)
    t.elipse((hx - 1.6, hy + .4), 5, 6, PELE)
    t.membro((hx - 3.6, hy + 5 + boca), (hx + 2.4, hy + 4 + boca * .5), 1.7, 2.2, CABELO)
    t.membro((hx - 3.6, hy - 6.6), (hx + 3, hy - 6), 1.5, 2.2, CABELO)
    t.ponto(hx - 6.6, hy + 1, PELE[2])
    t.ponto(hx - 6.6, hy + 2, PELE[1])
    t.ponto(hx - 4, hy, PELE[1] if pisca else CONTORNO)
    t.ponto(hx - 4, hy - 2, CABELO[1])
    t.ponto(hx - 5, hy - 2, CABELO[1])
    t.ponto(hx + 2, hy + 1, PELE[1])
    if boca:
        t.ponto(hx - 5, hy + 3, CONTORNO)
    if frente:
        frente(t)
    braco((ox + 1, oy + 1), mao_f, ACO)
    t.elipse(mao_f, 2.1, 2, PELE)
    t.elipse((ox + 1, oy + .5), 4, 3.6, ACO)
    return t.fecha()


def descansando():
    q = []
    for i in range(8):
        s = math.sin(i / 8 * math.tau)
        q.append(sentado((-8, -22), (-11, -21), tronco=9 + s, vento=s, pisca=i == 5))
    return q


def batata():
    q = []
    for i in range(8):
        k = i % 4
        faca = (-15 + (0, 2, 4, 6)[k], -27 + (0, .5, 1, 1.4)[k])
        casca = (2, 4, 6, 8)[k]

        def objeto(t, faca=faca, casca=casca, k=k, i=i):
            t.elipse((-24, -3), 6, 3.4, COURO)       # tigela com as descascadas
            t.elipse((-26, -6), 2.4, 2, MIOLO)
            t.elipse((-22, -6), 2.4, 2, MIOLO)
            t.elipse((-12, -28), 4.2, 3.4, BATATA)
            t.elipse((-13.4, -28.6), 2.6, 2.4, MIOLO)
            for y in range(casca):                   # casca pendurada, em espiral
                t.ponto(-15 + round(math.sin(y * .9 + i)), -25 + y, BATATA[2])
            t.membro(faca, (faca[0] - 6, faca[1] - 2), 1, .6, LAMINA)
        q.append(sentado((faca[0] + 2, faca[1] + 1), (-10, -25), tronco=13, cabeca=10, frente=objeto,
                         pisca=i == 6))
    return q


def comida():
    maos = ((-12, -26), (-8, -32), (-4, -35), (-4, -35), (-8, -31), (-12, -26), (-12, -26), (-12, -26))
    bocas = (0, 1, 1, 0, 1, 0, 1, 0)
    q = []
    for m, b in zip(maos, bocas):
        def objeto(t, m=m):
            t.membro((m[0], m[1] + 1), (m[0] - 1, m[1] - 5), .9, .9, MIOLO)
            t.elipse((m[0] - 1, m[1] - 5), 3, 3.6, CARNE)
        q.append(sentado((m[0] + 1, m[1]), (-9, -21), tronco=6, boca=b, frente=objeto))
    return q


def fogo():
    q = []
    for i in range(8):
        s, c = math.sin(i / 8 * math.tau), math.cos(i / 8 * math.tau)
        m = (-17 + s, -24 + c * .6)

        def objeto(t, m=m, s=s, c=c):
            t.membro((m[0] + 5, m[1] - 3), (-45 + 3 * s, -7 + 2 * c), 1.1, .8, COURO)
            t.ponto(-45 + 3 * s, -7 + 2 * c, cor("ffdf83"))
        q.append(sentado(m, (-14, -22), tronco=24, cabeca=-6, tras=objeto, pisca=i == 3))
    return q


def espada():
    q = []
    for i in range(8):
        k = (0, 1, 2, 3, 4, 3, 2, 1)[i]
        x = -6 - k * 5
        pedra = (x, -25.5 - k * .5)

        def objeto(t, pedra=pedra, i=i, k=k):
            t.membro((0, -23), (-34, -26.4), 1.7, 1.2, LAMINA)
            t.membro((0, -26), (0.4, -20), 1, 1, OURO)
            t.membro((1, -23), (6, -22.4), 1, 1.2, COURO)
            t.elipse((pedra[0], pedra[1] - .6), 2.8, 1.5, PEDRA)
            if 0 < i < 5:                            # faíscas quando a pedra avança
                for dx, dy in ((-4, -2), (-6, -4 - i % 2), (-5, 1)):
                    t.ponto(pedra[0] + dx, pedra[1] + dy, OURO[3])
        # A mão alcança a ponta inclinando o corpo
        q.append(sentado((max(x, -20) + 1, pedra[1] - 1.6), (3, -22), tronco=10 + k * 3, cabeca=8, frente=objeto))
    return q


ATIVIDADES = (descansando, batata, comida, fogo, espada)


def gerar():
    folha = Image.new("RGBA", (L * 8, A * len(ATIVIDADES)))
    for y, f in enumerate(ATIVIDADES):
        for x, img in enumerate(f()):
            folha.paste(img, (x * L, y * A))
    folha.save(IMAGENS / "heroi_fogueira.png")
