"""Os troféus da sala de troféus, um por boss, e a taça do botão que leva a ela.

São peças de premiação comuns, sem nada do boss: se um boss mudar, o troféu
continua servindo. Cada um tem `QUADROS` quadros lado a lado: o primeiro é a
peça parada, e nos outros um brilho passa por ela.
"""
import math

import numpy as np
from PIL import Image

from boss_base import bez
from gerar_arte import CONTORNO, IMAGENS, cor

LARGURA, ALTURA = 60, 72  # a mesma medida em lib/tela_trofeus.dart
CX, CHAO = 30, 70
QUADROS = 9

# Sete tons por material, da sombra ao brilho.
MATERIAIS = [[cor(c) for c in tons.split()] for tons in (
    "45211a 7a431f b06f2a dea03c f6c753 ffe58c fffbe0",  # ouro
    "262a45 434e6e 6d7d9c 9cb0c8 c8d8e4 ecf5f8 ffffff",  # prata
    "1c1018 341c20 4e2a26 6d3d2b 8c5636 b07a4c d9a873",  # madeira
    "3d0b26 6d1230 a31f38 d63c46 f36c5e ffa68a fff0e0",  # rubi
    "10204f 1c3c86 2a62bd 4591e2 7cc0f6 bfe6ff ffffff",  # safira
    "0c3a30 125a3f 1f8450 3db066 79d889 c0f5b4 ffffff",  # esmeralda
    "2c1250 4c2184 7439b8 9f60dd c896f5 e8cbff ffffff",  # ametista
)]
OURO, PRATA, MADEIRA, RUBI, SAFIRA, ESMERALDA, AMETISTA = range(7)


class Peca:
    """Guarda material e tom de cada pixel, para o brilho poder clarear depois."""

    def __init__(self, w=LARGURA, h=ALTURA, cx=CX, chao=CHAO):
        self.mat = np.full((h, w), -1)
        self.tom = np.zeros((h, w), int)
        yy, xx = np.mgrid[0:h, 0:w]
        self.x, self.y = xx + .5 - cx, yy + .5 - chao  # y negativo = para cima

    def pinta(self, m, material, tom, borda=True):
        if borda:
            # A sombra que a peça da frente faz na de trás.
            s = np.zeros_like(m)
            s[1:] |= m[:-1]
            s[:-1] |= m[1:]
            s[:, 1:] |= m[:, :-1]
            s[:, :-1] |= m[:, 1:]
            s &= ~m
            self.tom[s] = np.maximum(self.tom[s] - 2, 0)
        self.mat[m] = material
        self.tom[m] = np.clip(np.broadcast_to(tom, m.shape)[m], 0, 6)

    def torno(self, perfil, material, cx=0.0, liso=False, borda=True):
        """Uma peça torneada: `perfil` dá o raio em cada altura, de cima para baixo."""
        ys, rs = zip(*perfil)
        r = np.interp(self.y, ys, rs)
        m = (self.y >= ys[0]) & (self.y <= ys[-1]) & (np.abs(self.x - cx) <= r)
        u = (self.x - cx) / np.maximum(r, .1)
        if liso:
            tom = np.select([u < -.86, u < -.3, u < .4, u < .8], [3, 4, 3, 2], 1)
        else:
            # Metal polido: a luz em uma faixa à esquerda e um reflexo na beirada direita.
            tom = np.select([u < -.84, u < -.62, u < -.34, u < -.12, u < .3, u < .58, u < .84],
                            [2, 4, 6, 5, 4, 3, 2], 3)
        # Onde a peça abre para baixo, pega luz de cima; onde fecha, fica na sombra.
        inclina = np.interp(self.y + 1, ys, rs) - np.interp(self.y - 1, ys, rs)
        tom = tom + (inclina > 1.6) - (inclina < -1.6)
        self.pinta(m, material, tom, borda)

    def elipse(self, cx, cy, rx, ry, material, tom, borda=True):
        self.pinta(((self.x - cx) / rx) ** 2 + ((self.y - cy) / ry) ** 2 <= 1, material, tom, borda)

    def bola(self, cx, cy, r, material, borda=True):
        d = np.hypot(self.x - cx, self.y - cy)
        luz = -(.6 * (self.x - cx) + .8 * (self.y - cy)) / r
        tom = np.select([luz > .62, luz > .25, luz > -.15, luz > -.55], [5, 4, 3, 2], 1)
        self.pinta(d <= r, material, tom, borda)
        self.pinta(np.hypot(self.x - cx + r * .38, self.y - cy + r * .42) <= max(r * .24, .6), material, 6, False)

    def tubo(self, pts, r0, r1, material, borda=True):
        melhor, luz = np.full(self.x.shape, 9e9), np.zeros(self.x.shape)
        n = len(pts) - 1
        for i, ((ax, ay), (bx, by)) in enumerate(zip(pts, pts[1:])):
            dx, dy = bx - ax, by - ay
            k = np.clip(((self.x - ax) * dx + (self.y - ay) * dy) / (dx * dx + dy * dy + 1e-9), 0, 1)
            nx, ny = self.x - ax - k * dx, self.y - ay - k * dy
            r = r0 + (r1 - r0) * (i + k) / n
            d = np.hypot(nx, ny) / r
            m = d < melhor
            melhor[m], luz[m] = d[m], (-(.6 * nx + .8 * ny) / r)[m]
        self.pinta(melhor <= 1, material, np.select([luz > .45, luz > 0, luz > -.45], [6, 4, 3], 1), borda)

    def poligono(self, pts, material, tom, borda=True):
        m = np.zeros(self.x.shape, bool)
        for (x1, y1), (x2, y2) in zip(pts, pts[1:] + pts[:1]):
            if y1 != y2:
                m ^= ((y1 > self.y) != (y2 > self.y)) & (self.x < (x2 - x1) * (self.y - y1) / (y2 - y1) + x1)
        self.pinta(m, material, tom, borda)

    def estrela(self, cx, cy, r, material, miolo=.44, tons=(6, 3), borda=True):
        """Estrela lapidada: cada ponta tem um lado claro e um escuro."""
        def p(i):
            a, d = math.radians(i * 36), r if i % 2 == 0 else r * miolo
            return cx + math.sin(a) * d, cy - math.cos(a) * d
        self.poligono([p(i) for i in range(10)], material, 4, borda)
        for i in range(10):
            a = math.radians(i * 36 + 18)
            luz = -math.sin(a) * .6 + math.cos(a) * .8  # para onde a face olha
            claro = i % 2 == 1
            tom = tons[0] - (luz < 0) if claro else tons[1] - (luz < -.3) + (luz > .5)
            self.poligono([(cx, cy), p(i), p(i + 1)], material, tom, False)

    def gema(self, cx, cy, r, material):
        self.poligono([(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)], material, 3)
        self.poligono([(cx, cy - r), (cx, cy), (cx - r, cy)], material, 5, False)
        self.poligono([(cx, cy + r), (cx, cy), (cx + r, cy)], material, 1, False)

    def folha(self, x, y, ang, tam, material):
        """Uma folha com a nervura no meio: um lado na luz, o outro na sombra."""
        a = math.radians(ang)
        u = (self.x - x) * math.sin(a) - (self.y - y) * math.cos(a)
        v = (self.x - x) * math.cos(a) + (self.y - y) * math.sin(a)
        larga = tam * .32 * np.sin(np.clip(u / tam, 0, 1) ** .8 * math.pi)
        m = (u >= 0) & (u <= tam) & (np.abs(v) <= np.maximum(larga, .5))
        cima = (v < 0) == (math.cos(a) * -.6 + math.sin(a) * -.8 < 0)
        self.pinta(m, material, np.where(cima, 3, 5))

    def base(self, meia=13, pe=MADEIRA, metal=OURO):
        """O pedestal de madeira, com a plaquinha. O troféu pousa em y = -13."""
        self.torno([(-3, meia + 2), (0, meia + 2)], pe, liso=True)
        self.torno([(-11, meia - 1), (-3, meia)], pe, liso=True)
        self.torno([(-13, meia + 1), (-11, meia + 1)], pe, liso=True)
        for y, t in ((-13, 1), (-3, 1)):
            f = (np.floor(self.y) == y) & (self.mat == pe)
            self.tom[f] += t
        self.poligono([(-7, -9), (7, -9), (7, -4), (-7, -4)], metal, 4)
        self.poligono([(-7, -9), (7, -9), (7, -8), (-7, -8)], metal, 6, False)
        self.poligono([(-5, -7), (5, -7), (5, -6), (-5, -6)], metal, 1, False)

    def quadro(self, k):
        """O quadro `k`: no 0, parado; nos outros, com a faixa de luz no caminho."""
        tom = self.tom.copy()
        if k:
            faixa = (self.x + CX) + (self.y + CHAO) * .45 - k / QUADROS * (LARGURA + ALTURA * .45 + 10) + 5
            tom += np.where(np.abs(faixa) < 2.5, 2, 0) + np.where(np.abs(faixa + 6) < 1, 1, 0)
        tom = np.clip(tom, 0, 6)
        a = np.zeros((*self.mat.shape, 4), np.uint8)
        for i, tons in enumerate(MATERIAIS):
            m = self.mat == i
            a[m, :3] = np.array(tons, np.uint8)[tom[m]]
        cheio = self.mat >= 0
        a[cheio, 3] = 255
        volta = np.zeros_like(cheio)
        volta[1:] |= cheio[:-1]
        volta[:-1] |= cheio[1:]
        volta[:, 1:] |= cheio[:, :-1]
        volta[:, :-1] |= cheio[:, 1:]
        a[volta & ~cheio] = (*CONTORNO, 255)
        return Image.fromarray(a)


def boca(t, y, r, material):
    """A borda aberta de uma taça, com o fundo escuro."""
    t.elipse(0, y, r, 3, material, 5)
    t.elipse(0, y + .3, r - 1.6, 1.8, material, 1, False)
    t.pinta((np.hypot((t.x) / r, (t.y - y) / 3) <= 1) & (t.y > y + 1.4), material,
            np.select([t.x < -r * .3, t.x < r * .4], [6, 5], 4), False)


def taca():
    """A taça de campeão, de duas alças, com um rubi na estrela."""
    t = Peca()
    t.base()
    for s in (-1, 1):
        t.tubo(bez((s * 13, -51), (s * 27, -56), (s * 27, -36), (s * 9, -35)), 1.9, 1.5, OURO)
        t.bola(s * 14, -51, 2.2, OURO)
    t.torno([(-17, 5), (-15, 9), (-13, 10)], OURO)
    t.torno([(-29, 3), (-25, 2.2), (-20, 2.6), (-17, 5)], OURO)
    t.torno([(-56, 15), (-48, 14.6), (-42, 13), (-36, 9.6), (-31, 5), (-28, 3)], OURO)
    t.torno([(-26, 4.2), (-24, 4.2)], OURO)
    boca(t, -56, 15.5, OURO)
    t.estrela(0, -43.5, 7.5, PRATA)
    t.bola(0, -43.5, 1.9, RUBI)
    return t


def calice():
    """O cálice de prata, com tampa, friso de ouro e safiras."""
    t = Peca()
    t.base()
    t.torno([(-17, 4), (-15, 8.5), (-13, 9.5)], PRATA)
    t.torno([(-31, 3), (-28, 2), (-20, 2.2), (-17, 4)], PRATA)
    t.bola(0, -24, 3.6, OURO)
    t.torno([(-48, 11), (-42, 11.4), (-37, 9.6), (-33, 6), (-30, 3)], PRATA)
    # Caneluras no pé do bojo
    for k in (-.72, -.28, .28, .72):
        r = np.interp(t.y, (-39, -33, -30), (10.4, 6, 3))
        t.tom[(np.abs(t.x - k * r) < .55) & (t.y > -38.5) & (t.y < -31) & (t.mat == PRATA)] = 1
    t.torno([(-61, 2), (-59, 4), (-56, 8), (-52, 11)], PRATA)
    t.torno([(-52, 12.8), (-50, 12.8)], OURO)
    t.torno([(-48.5, 12), (-47.5, 12)], OURO)
    for x in (-7.4, 0, 7.4):
        t.gema(x, -43.4, 3 if x == 0 else 2.4, SAFIRA)
    t.torno([(-63, 3), (-61, 3)], OURO)
    t.bola(0, -65.4, 2.9, SAFIRA)
    return t


def louros():
    """A coroa de louros em volta de um escudo esmaltado."""
    t = Peca()
    t.base()
    t.torno([(-17, 4), (-15, 8.5), (-13, 9.5)], OURO)
    t.torno([(-25, 2), (-20, 2.2), (-17, 4)], OURO)
    cy, r = -43, 17
    for s in (-1, 1):
        def p(g, d=r):
            a = math.radians(g)
            return s * math.sin(a) * d, cy + math.cos(a) * d
        t.tubo([p(g) for g in range(4, 156, 8)], 1.2, .8, OURO)
        for i, g in enumerate(range(22, 160, 19)):
            x, y = p(g)
            rumo = s * (90 - g)  # tangente, subindo pelo ramo
            tam = 10 - i * .35
            t.folha(x, y, rumo + s * 34, tam, OURO)
            t.folha(x, y, rumo - s * 38, tam * .82, OURO)
    t.torno([(-36, 1.6), (-25, 1.8)], OURO)
    escudo = [(-9, -53), (0, -55.5), (9, -53), (9, -43), (6, -36), (0, -31), (-6, -36), (-9, -43)]
    t.poligono(escudo, OURO, 5)
    t.poligono([(x * .78, (y + 43.5) * .8 - 43.5) for x, y in escudo], ESMERALDA, 3)
    meio = [(x * .78, (y + 43.5) * .8 - 43.5) for x, y in escudo if x <= 0]
    t.poligono(meio, ESMERALDA, 4, False)
    t.estrela(0, -44.5, 5.4, OURO)
    # O laço que prende os ramos
    for s in (-1, 1):
        t.poligono([(0, -26), (s * 6, -29.5), (s * 6.5, -23)], RUBI, 4 if s < 0 else 3)
    t.bola(0, -26, 2.2, RUBI)
    return t


def asas():
    """A estrela alada, em cima de uma esfera de ametista."""
    t = Peca()
    t.base()
    t.torno([(-17, 4), (-15, 8.5), (-13, 9.5)], OURO)
    t.torno([(-22, 3.4), (-20, 2.4), (-17, 4)], OURO)
    t.torno([(-42, 1.8), (-29, 2)], OURO)
    for s in (-1, 1):
        # A asa aberta: cada pena é uma lâmina curva, e a de cima é a mais comprida.
        for i, (x, y) in enumerate(((13, -33), (18.5, -36.5), (23, -42), (26.5, -49.5), (28.5, -60))):
            baixo = bez((s * 3, -36 - i), (s * (9 + i * .6), -31 - i * 2), (s * x * .86, y + 8 + i * .8), (s * x, y), 12)
            cima = bez((s * x, y), (s * x * .78, y + 4 + i * .7), (s * (8 + i), -40 - i * 2.4), (s * 3, -40 - i * 1.6), 12)
            t.poligono(baixo + cima, PRATA, 4)
            t.poligono(cima + [(px, py + 1.7) for px, py in reversed(cima)], PRATA, 6, False)
        # As coberteiras, curtas, em cima do ombro
        for x, y in ((11, -38), (14.5, -42), (17, -47.5)):
            t.poligono(bez((s * 3, -38), (s * 8, -36), (s * x, y + 5), (s * x, y), 8)
                       + bez((s * x, y), (s * x * .7, y + 1), (s * 6, -44), (s * 3, -43), 8), PRATA, 3)
    t.bola(0, -26, 5.4, AMETISTA)
    t.torno([(-21.6, 4.6), (-20, 4.6)], OURO)
    t.torno([(-32, 3.4), (-30.6, 3.4)], OURO)
    t.estrela(0, -49, 14.5, OURO, .46)
    t.bola(0, -49, 2.8, AMETISTA)
    return t


# Na ordem em que os bosses aparecem no ano.
TROFEUS = {"preguica": taca, "hidra": calice, "dragao": louros, "relogio": asas}


def icone():
    """A taça em miniatura, para o botão do refúgio."""
    t = Peca(28, 28, 14, 26)
    for s in (-1, 1):
        t.tubo(bez((s * 7, -21.5), (s * 14.5, -24), (s * 13.5, -12.5), (s * 4.5, -13)), 1.3, 1.1, OURO)
    t.torno([(-3, 8), (0, 8)], MADEIRA, liso=True)
    t.torno([(-11, 1.6), (-7, 1.4), (-5, 3), (-3, 5.6)], OURO)
    t.torno([(-23, 8), (-18, 7.4), (-14, 5), (-11, 1.6)], OURO)
    t.torno([(-25, 9), (-23, 9)], OURO)
    return t.quadro(0)


def gerar():
    icone().save(IMAGENS / "icone_trofeus.png")
    for nome, desenha in TROFEUS.items():
        t = desenha()
        folha = Image.new("RGBA", (LARGURA * QUADROS, ALTURA))
        for k in range(QUADROS):
            folha.paste(t.quadro(k), (k * LARGURA, 0))
        folha.save(IMAGENS / f"trofeu_{nome}.png", optimize=True)


if __name__ == "__main__":
    gerar()
