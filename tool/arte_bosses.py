"""Os bosses da semana, um por mês. Olham para a esquerda, como os monstros.

Cada quadro é grande, então a folha tem várias linhas de `COLUNAS` quadros. A
ordem dos movimentos está em lib/arte_bosses.dart: se mudar aqui, mude lá.
"""
import math
import random

import numpy as np
from PIL import Image

from gerar_arte import BAYER, CONTORNO, IMAGENS, OSSO, OURO, Tela, anda, cor
from arte_monstros import BRANCO

COLUNAS = 6
LARGURA, ALTURA = 304, 212
PE = (160, 206)  # onde o boss pisa, dentro do quadro

PELO = [cor(c) for c in ("2b211f", "4a3a30", "76604a", "a68c66")]
PELO_T = [cor(c) for c in ("201919", "382c28", "57473a", "7a6650")]
CARA = [cor(c) for c in ("8a6c4c", "bf9f73", "e6cf9f", "fbeecb")]
MASCARA = [cor(c) for c in ("1b1218", "2e1f22", "3f2b2a", "573c34")]
COBERTOR = [cor(c) for c in ("1c2450", "33417e", "5a6fb4", "a4b8ec")]
REMENDO = [cor(c) for c in ("4a1026", "7a1a2f", "ad2c36", "d6503f")]
MUSGO = [cor(c) for c in ("1f3a24", "356033", "5a8c3c", "93bd58")]
BOCA = [cor(c) for c in ("3a0f1c", "5c1a2a", "7d2836", "a83c48")]
PEDRA = [cor(c) for c in ("2b2f45", "4a5068", "6f7690", "a3abc0")]
VERMELHO = cor("c9302c")


def coroa(t, cx, cy):
    """A coroa torta. (cx, cy) é o meio da base."""
    def p(x, y):
        return cx + x * .95 + y * .28, cy + y * .95 - x * .28

    t.poligono([p(*q) for q in ((-15, 2), (-17, -13), (-9, -5), (-5, -17), (0, -6), (7, -17), (9, -5), (17, -12),
                                (14, 3))], OURO, .4)
    t.poligono([p(-15, 3), p(-15, -1), p(14, 0), p(14, 4)], OURO, 1)
    for x in (-9, 0, 9):
        t.elipse(p(x, 1), 1.9, 1.9, REMENDO if x else COBERTOR)


def trofeu_preguica():
    """A coroa num pedestal. Pisa em (22, 47)."""
    t = Tela(44, 50, 22, 47)
    t.poligono([(-14, 0), (-14, -4), (14, -4), (14, 0)], PEDRA, .1)
    t.poligono([(-11, -4), (-10, -17), (10, -17), (11, -4)], PEDRA, .4)
    t.poligono([(-13, -17), (-13, -21), (13, -21), (13, -17)], PEDRA, .9)
    t.poligono([(-6, -7), (-6, -14), (6, -14), (6, -7)], OURO, .4)
    coroa(t, 0, -24)
    return t.fecha()


def preguica(sobe=0, tronco=0, cab=(0, 0), braco_f=(-58, -19, -8), braco_t=(124, 197, 174),
             pes=(0, 0), ergue=(0, 0), olhos="sono", boca="sorriso", manto=0,
             achata=1, some=0):
    """A Grande Preguiça: um bicho enorme de coroa torta e cobertor nas costas.

    Ângulos em graus: 0 = para baixo, negativo = para a frente dela. Cada braço
    tem o do ombro, o do cotovelo e o das garras. `sobe` levanta o corpo,
    `tronco` inclina (negativo = para a frente), `pes` anda com cada pé e
    `ergue` tira cada pé do chão.
    """
    sorte = random.Random(4)  # o mesmo pelo em todo quadro
    t = Tela(LARGURA, ALTURA, *PE)
    co, se = math.cos(math.radians(tronco)), math.sin(math.radians(tronco))

    def p(x, y):
        """Um ponto do corpo, que gira em volta do quadril."""
        y += 18
        return 8 + (x - 8) * co - y * se, -18 + (x - 8) * se + y * co - sobe

    def tufos(cx, cy, rx, ry, a0, a1, n, rampa, alt=7):
        for i in range(n):
            a = math.radians(a0 + (a1 - a0) * i / (n - 1))
            x, y = cx + math.cos(a) * rx, cy + math.sin(a) * ry
            c = alt + sorte.random() * 4
            t.membro((x, y), (x + math.cos(a) * c * .7 - 1, y + math.sin(a) * c * .5 + c * .7), 3.2, .6, rampa)

    def garras(m, ang, abre):
        for i in range(3):
            g = ang + (i - 1) * abre
            o = (m[0] + (i - 1) * 5, m[1] + 2)
            k = anda(o, g, 14.5)
            t.membro(o, k, 3.4, 2.7, OSSO)
            t.membro(k, anda(k, g - 28, 14.5), 2.7, .6, OSSO)

    def braco(ombro, a, medidas, rampa, franja, frente):
        l1, l2, r1, r2, r3 = medidas
        cot = anda(ombro, a[0], l1)
        mao = anda(cot, a[1], l2)
        if not frente:
            t.membro(ombro, cot, r1, r2, rampa)
            t.membro(cot, mao, r2, r3, rampa)
        else:
            t.membro(ombro, cot, r1, r2, rampa)
        # Franja comprida embaixo do braço
        for i in range(7):
            k = .1 + i * .13
            x, y = ombro[0] + (cot[0] - ombro[0]) * k, ombro[1] + (cot[1] - ombro[1]) * k + 8
            t.membro((x, y), (x + 1, y + 11), 3, .6, rampa)
        punho = anda(cot, a[1], l2 + 4)
        garras(punho, a[2], 13 if math.cos(math.radians(a[2])) > 0 else -17)
        if frente:
            t.membro(cot, mao, r2, r3, rampa)
            for i in range(5):
                k = .1 + i * .17
                x, y = cot[0] + (mao[0] - cot[0]) * k, cot[1] + (mao[1] - cot[1]) * k
                t.membro((x + 8, y + 2), (x + 11, y + 12), 3, .6, rampa)
        t.elipse(anda(cot, a[1], l2 + 3), 10.5, 8, rampa)
        if frente:
            t.elipse(((ombro[0] + cot[0] * 3) / 4 - 3, (ombro[1] + cot[1] * 3) / 4 - 4), 6, 3, MUSGO)

    # Cobertor de retalhos, preso nos ombros
    m = manto
    t.poligono([p(6, -128), p(40, -122), p(62 + m * .4, -88), (72 + m * .8, -40), (80 + m, -3), (20, -1), p(0, -60)],
               COBERTOR, .1)
    for q in ([p(48, -104), p(60, -88), (66 + m * .6, -68), p(50, -72)],
              [(56 + m * .7, -46), (70 + m * .8, -43), (75 + m * .9, -22), (60 + m * .8, -26)]):
        t.poligono(q, REMENDO, .4)
    t.poligono([(50 + m * .5, -68), (64 + m * .6, -64), (70 + m * .8, -46), (56 + m * .7, -48)], OURO, -.1)
    # Braço de trás
    braco(p(26, -104), braco_t, (39, 27, 13, 11, 9), PELO_T, 0, False)
    # Pernas curtas
    for x, anda_x, alto, r in ((28, pes[1], ergue[1], PELO_T), (-18, pes[0], ergue[0], PELO)):
        x += anda_x
        t.elipse((x, -14 - alto - sobe * .4), 19, 15 + sobe * .4, r)
        t.elipse((x - 8, -4 - alto), 14, 5, r)
        for i in range(3):
            t.membro((x - 16 + i * 6, -3 - alto), (x - 22 + i * 6, -.5 - alto), 2.2, .7, OSSO)
    # Corpo em pera, barriga clara e musgo
    c = p(8, -58)
    t.elipse(c, 40, 48, PELO)
    t.elipse(p(2, -94), 32, 27, PELO)
    tufos(*c, 38, 45, -50, 100, 13, PELO)
    b = p(-8, -52)
    t.elipse(b, 23, 32, CARA)
    for i in range(16):
        x, y = b[0] - 18 + i * 2.4, b[1] + 26 + abs(i - 8) * -1.1
        t.membro((x, y), (x + 1, y + 8), 2, .5, CARA)
    for i in range(5):
        for d in range(4):
            t.ponto(b[0] - 10 + d + i * 5 % 17, b[1] - 14 + i * 8, CARA[1])
    for x, y in ((34, -88), (42, -60), (30, -34), (16, -112)):
        q = p(x, y)
        t.elipse(q, 6, 3, MUSGO)
        t.elipse((q[0] + 4, q[1] + 3), 3.4, 2, MUSGO)
    # Cabeça
    cx, cy = p(-20, -116)
    cx, cy = cx + cab[0], cy + cab[1]
    t.elipse((cx, cy), 25, 22, PELO)
    tufos(cx, cy, 23, 19, -160, -20, 9, PELO, 4)
    tufos(cx, cy, 22, 19, 20, 75, 5, PELO, 5)
    t.elipse((cx - 5, cy + 3), 19, 16, CARA)
    t.elipse((cx - 15, cy + 1), 7.6, 5, MASCARA, .45)
    t.elipse((cx + 5, cy + 1), 8.4, 5.2, MASCARA, -.45)
    for ex in (cx - 14, cx + 3):
        if olhos in ("fechado", "dor"):
            for k in range(-4, 5):
                y = abs(k) * .5 if olhos == "dor" else -abs(k) * .35
                t.ponto(ex + k, cy + 1 + y, CARA[2])
            continue
        t.elipse((ex, cy + 1), 3.8, 3.8, BRANCO)
        # A pálpebra cai; com raiva, abre mais e fica torta.
        caida = 4 if olhos == "sono" else 2
        for k in range(-4, 5):
            for j in range(caida):
                t.ponto(ex + k * .95, cy - 3 + j, MASCARA[2])
            torta = 0 if olhos == "sono" else round((k if ex < cx else -k) * .4)
            if abs(k) < 4:
                t.ponto(ex + k, cy - 3 + caida + torta, MASCARA[0])
        for k in (-1, 0):
            for j in ((2, 3) if olhos == "sono" else (0, 1, 2)):
                t.ponto(ex + k - 1, cy + j, VERMELHO)
    t.elipse((cx - 8, cy + 8), 5, 3.6, MASCARA)
    t.ponto(cx - 10, cy + 6, CARA[2])
    if boca == "bocejo":
        t.elipse((cx - 7, cy + 18), 8, 8.5, MASCARA)
        t.elipse((cx - 7, cy + 19), 6.4, 6.6, BOCA)
        t.elipse((cx - 7, cy + 23), 4, 2.6, REMENDO)
        for k in (-4, 2):
            t.poligono([(cx - 7 + k - 1, cy + 11), (cx - 7 + k + 3, cy + 11), (cx - 7 + k + 1, cy + 16)], OSSO, 1)
    else:
        for k in range(-11, 8):
            curva = -.045 if boca == "sorriso" else .035
            t.ponto(cx - 5 + k, cy + 15 + round((k + 2) ** 2 * curva), CONTORNO)
        for k in (-6, 3):
            t.poligono([(cx - 5 + k - 1, cy + 14), (cx - 5 + k + 3, cy + 14), (cx - 5 + k + 1, cy + 18)], OSSO, 1)

    coroa(t, cx + 4, cy - 20)
    # Braço da frente, comprido, apoiado nas garras
    braco(p(-14, -90), braco_f, (45, 32, 14, 12, 9.5), PELO, 1, True)
    img = t.fecha()
    if achata != 1:
        # Esmaga ou estica o corpo sem tirar os pés do chão.
        larga = 1 / math.sqrt(achata)
        img = img.transform(img.size, Image.AFFINE,
                            (1 / larga, 0, PE[0] * (1 - 1 / larga), 0, 1 / achata, PE[1] * (1 - 1 / achata)),
                            Image.NEAREST)
    if some:
        a = np.array(img)
        a[np.tile(BAYER, (ALTURA // 4 + 1, LARGURA // 4 + 1))[:ALTURA, :LARGURA] * 16 < some * 16] = 0
        img = Image.fromarray(a)
    return img


def quadros_preguica():
    q = []
    for i in range(6):  # 0-5 parada, quase dormindo
        s = math.sin(i / 6 * math.tau)
        q.append(preguica(sobe=1.2 * s, cab=(0, 1.4 - 1.4 * s if i != 4 else 4),
                          olhos="fechado" if i == 4 else "sono",
                          braco_f=(-58 - s, -19 + 2 * s, -8), braco_t=(124 + 3 * s, 197 + 4 * s, 174 + 6 * s),
                          manto=1.5 * s))
    for i in range(6):  # 6-11 andando
        f = i / 6 * math.tau
        s, c = math.sin(f), math.cos(f)
        q.append(preguica(sobe=2 * abs(c), tronco=-3 + 2 * s, pes=(9 * s, -9 * s),
                          ergue=(6 * max(0, c), 6 * max(0, -c)), cab=(-2, 1.5 * abs(s)),
                          braco_f=(-58 + 14 * s, -19 + 20 * s, -8 + 12 * s), braco_t=(110 - 16 * s, 170 - 16 * s, 160),
                          manto=4 * s))
    # 12-17 patada: a garra da frente sobe e varre para a frente
    q.append(preguica(tronco=6, braco_f=(-100, -170, -190), braco_t=(110, 150, 140), olhos="bravo", manto=-3))
    q.append(preguica(sobe=2, tronco=9, braco_f=(-122, -178, -200), braco_t=(104, 136, 126), olhos="bravo",
                      boca="bocejo", manto=-5))
    q.append(preguica(tronco=-13, cab=(-3, 3), braco_f=(-84, -66, -46), braco_t=(120, 160, 150), olhos="bravo",
                      boca="bocejo", manto=9))
    q.append(preguica(tronco=-15, cab=(-3, 4), braco_f=(-66, -30, 0), braco_t=(125, 165, 155), olhos="bravo",
                      boca="bocejo", manto=7))
    q.append(preguica(tronco=-10, cab=(-2, 3), braco_f=(-60, -20, 0), braco_t=(124, 180, 165), olhos="bravo", manto=4))
    q.append(preguica(tronco=-4, braco_f=(-58, -19, -6), braco_t=(124, 190, 170), manto=1))
    # 18-19 leva golpe
    q.append(preguica(sobe=1, tronco=8, cab=(5, -1), braco_f=(-74, -60, -40), braco_t=(100, 130, 110), olhos="dor",
                      boca="triste", manto=-6))
    q.append(preguica(tronco=4, cab=(2, 0), braco_f=(-64, -36, -20), braco_t=(114, 160, 140), olhos="dor",
                      boca="triste", manto=-2))
    # 20-26 a Soneca Pesada: espreguiça, boceja, salta e cai de barriga
    q.append(preguica(sobe=2, tronco=3, cab=(0, -2), braco_f=(-112, -158, -158), braco_t=(130, 176, 168),
                      olhos="fechado", boca="bocejo"))
    q.append(preguica(sobe=5, tronco=5, cab=(2, -4), braco_f=(-124, -166, -166), braco_t=(140, 172, 166),
                      olhos="fechado", boca="bocejo", achata=1.03))
    q.append(preguica(sobe=-2, tronco=-4, cab=(-1, 4), braco_f=(-48, -10, 0), braco_t=(80, 40, 20), olhos="fechado",
                      achata=.88, manto=4))
    q.append(preguica(sobe=4, tronco=-12, cab=(-4, -2), braco_f=(-112, -122, -110), braco_t=(120, 140, 130),
                      pes=(4, 6), olhos="fechado", manto=16, achata=1.04))
    q.append(preguica(sobe=-3, tronco=-16, cab=(-7, 6), braco_f=(-72, -60, -52), braco_t=(76, 60, 60), olhos="fechado",
                      achata=.6, manto=12))
    q.append(preguica(sobe=-3, tronco=-14, cab=(-6, 6), braco_f=(-66, -44, -30), braco_t=(80, 60, 50), olhos="fechado",
                      achata=.72, manto=6))
    q.append(preguica(sobe=-1, tronco=-7, cab=(-3, 4), braco_f=(-60, -28, -14), braco_t=(110, 150, 130), achata=.9,
                      manto=2))
    # 27-32 cai no sono de vez e some
    q.append(preguica(tronco=8, cab=(5, 0), braco_f=(-80, -70, -50), braco_t=(100, 120, 100), olhos="dor", boca="triste"))
    q.append(preguica(tronco=2, cab=(0, 8), braco_f=(-46, -8, 0), braco_t=(70, 30, 20), olhos="fechado", boca="triste",
                      achata=.9))
    for k, some in ((.72, 0), (.6, 0), (.58, .4), (.58, .8)):
        q.append(preguica(sobe=-3, tronco=-10, cab=(-8, 12), braco_f=(-56, -34, -20), braco_t=(76, 40, 30),
                          olhos="fechado", boca="triste", achata=k, some=some))
    return q


# Os quadros, o troféu e o canto do rosto, de 56 x 60, no primeiro quadro
BOSSES = {"preguica": (quadros_preguica, trofeu_preguica, (108, 53))}


def gerar():
    for nome, (quadros, trofeu, (x, y)) in BOSSES.items():
        q = quadros()
        q[0].crop((x, y, x + 56, y + 60)).save(IMAGENS / f"boss_{nome}_rosto.png")
        trofeu().save(IMAGENS / f"boss_{nome}_trofeu.png")
        img = Image.new("RGBA", (LARGURA * COLUNAS, ALTURA * -(-len(q) // COLUNAS)))
        for i, quadro in enumerate(q):
            img.paste(quadro, (i % COLUNAS * LARGURA, i // COLUNAS * ALTURA))
        img.save(IMAGENS / f"boss_{nome}.png", optimize=True)


if __name__ == "__main__":
    gerar()
