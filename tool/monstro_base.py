"""O que os monstros têm em comum: cores, o boneco que se dobra e os objetos.

Todos olham para a esquerda e pisam em (X, Y). As folhas têm 23 quadros: parado,
andando, ataque, ferido e queda. Cada desenho recebe a fase do movimento:
  s     respiração, de -1 a 1
  passo fase da caminhada em radianos, ou None parado
  atq   de -1 (preparando) a 1 (acertando)
  dor   de 0 a 1

São monstros medievais. A tarefa da vida real que cada um enfrenta aparece só em
pistas discretas, na arma, na roupa ou na pose, e nunca no nome.
"""
import math
from contextlib import contextmanager

import boss_base
from gerar_arte import CONTORNO, COURO, OSSO, OURO, Tela, anda, cor, tomba

X, Y = 46, 78
QUADRO = (boss_base.LARGURA, boss_base.ALTURA, *boss_base.PE)  # o dos bosses


def r4(*c):
    return [cor(x) for x in c]


FERRUGEM = r4("1e1c28", "3b3a48", "646270", "a39c9c")
FERRUGEM_T = r4("16151f", "2a2934", "474551", "6d6870")
TRAPO = r4("260c18", "4a1522", "74222c", "9c3a38")
BRASA = r4("a8341c", "f0701c", "ffc040", "fff4b8")
MADEIRA = r4("2a1716", "4c2b20", "744628", "a56f3c")
CARNE = r4("3a0c18", "6e1a28", "a8323c", "dc6a60")
PALIDO = r4("4a3f4c", "7a6a6c", "ab9886", "d8c8a4")
VERDE = r4("1c6a3c", "3cc060", "a0f490", "f0ffe0")
AZUL = r4("2468b0", "50b0f0", "b0ecff", "ffffff")
LAMINA = r4("3b4154", "6a7288", "a4aec0", "e4ecf0")
MUSGO = r4("1f3a24", "356033", "5a8c3c", "93bd58")
LOURO = r4("38461c", "66752c", "a3a43e", "e2d67a")
PERGAMINHO = r4("6e5438", "b09064", "dcc494", "fff0cc")
CERA = r4("5a0e18", "961c24", "d03a34", "ff8a70")
FUNDO = [cor("0b0812")] * 4


class Boneco(Tela):
    """Uma [Tela] em que um grupo de peças pode andar e girar junto."""

    def __init__(self, *medidas):
        super().__init__(*(medidas or (128, 92, 16, 12)))
        self._m = (1, 0, 0, 0)  # cosseno, seno e deslocamento

    @contextmanager
    def junto(self, dx=0, dy=0, ang=0, eixo=(0, 0)):
        """Gira em volta do [eixo] e anda. Positivo é no sentido do relógio."""
        antes = self._m
        co, se = math.cos(math.radians(ang)), math.sin(math.radians(ang))
        ex, ey = eixo
        tx, ty = ex + dx - ex * co + ey * se, ey + dy - ex * se - ey * co
        a, b, c, d = antes
        self._m = (a * co - b * se, b * co + a * se, a * tx - b * ty + c, b * tx + a * ty + d)
        yield
        self._m = antes

    def p(self, q):
        """Onde o ponto fica na tela."""
        a, b, c, d = self._m
        return a * q[0] - b * q[1] + c, b * q[0] + a * q[1] + d

    def membro(self, a, b, ra, rb, rampa):
        super().membro(self.p(a), self.p(b), ra, rb, rampa)

    def elipse(self, c, rx, ry, rampa, ang=0.0):
        super().elipse(self.p(c), rx, ry, rampa, ang + math.atan2(self._m[1], self._m[0]))

    def poligono(self, pts, rampa, luz=0.4):
        super().poligono([self.p(q) for q in pts], rampa, luz)

    def ponto(self, x, y, c):
        super().ponto(*self.p((x, y)), c)

    def pontos(self, pts, c):
        for x, y in pts:
            self.ponto(x, y, c)

    def tubo(self, pts, r0, r1, rampa, meio=None):
        boss_base.tubo(self, [self.p(q) for q in pts], r0, r1, rampa, meio)

    def faceta(self, pts, c):
        """Um plano de luz, sem a linha escura em volta."""
        antes = self.px.copy()
        self.poligono(pts, [c] * 4)
        dentro = (self.px[..., :3] == c).all(-1) & (antes[..., 3] > 0)
        self.px[:] = antes
        self.px[dentro, :3] = c


def mistura(k, antes, parado, depois):
    """Do ataque [k]: `antes` ao preparar, `depois` ao acertar. Aceita pontos."""
    alvo, q = (antes, -k) if k < 0 else (depois, k)
    if isinstance(parado, tuple):
        return tuple(a + (b - a) * q for a, b in zip(parado, alvo))
    return parado + (alvo - parado) * q


def passada(passo, larg=7, alto=4):
    """Quanto o pé anda e quanto sai do chão."""
    if passo is None:
        return 0, 0
    return larg * math.sin(passo), alto * max(0, -math.cos(passo))


def junta(o, m, l1, l2, lado=1):
    """O cotovelo ou o joelho entre `o` e `m`. `lado` diz para onde dobra."""
    dx, dy = m[0] - o[0], m[1] - o[1]
    d = max(1e-3, math.hypot(dx, dy))
    e = min(d, (l1 + l2) * .999)
    a = (l1 * l1 - l2 * l2 + e * e) / (2 * e)
    h = math.sqrt(max(0, l1 * l1 - a * a)) * lado
    return o[0] + dx / d * a - dy / d * h, o[1] + dy / d * a + dx / d * h


def dobra(t, o, m, comp, raios, rampa, lado=1):
    """Um braço ou uma perna de `o` até `m`."""
    j = junta(o, m, *comp, lado)
    t.membro(o, j, raios[0], raios[1], rampa)
    t.membro(j, m, raios[1], raios[2], rampa)
    return j


def trapos(t, a, b, alt, n, rampa, luz, semente, vento=0):
    """Barra rasgada entre `a` e `b`, que desce até `alt`."""
    import random
    s = random.Random(semente)
    for i in range(n):
        q = [tuple(a[e] + (b[e] - a[e]) * k for e in (0, 1)) for k in (i / n, (i + 1) / n)]
        h = alt * s.uniform(.55, 1)
        meio = (q[0][0] + q[1][0]) / 2 + s.uniform(-1, 2) + vento * h / alt
        t.poligono([(q[0][0] - .6, q[0][1]), (q[1][0] + .6, q[1][1]), (meio, max(q[0][1], q[1][1]) + h)], rampa,
                   luz if i % 2 else luz - .5)


def chama(t, c, r, alt, rampa, fase=0):
    """Fogo em camadas, que sobe sempre reto. A cor vai de fora para dentro."""
    c = t.p(c)
    for cor_, k in zip(rampa, (1, .74, .5, .26)):
        for y in range(int(alt * k) + 1):
            f = y / (alt * k)
            larg = r * k * math.sin(min(1, (1 - f) * 1.35) * math.pi / 2)
            xc = c[0] + 1.8 * math.sin(f * 4 + 1 + fase) * f
            for x in range(-int(larg), int(larg) + 1):
                Tela.ponto(t, xc + x, c[1] + r * .4 - y, cor_)


def carta(t, c, ang, w=9, h=6, lacre=True, linhas=True):
    """Um pergaminho escrito, com lacre de cera."""
    with t.junto(c[0], c[1], ang):
        t.poligono([(-w, -h), (w, -h + 1), (w - 1, h), (-w + 1, h)], PERGAMINHO, .9 if lacre else .4)
        if linhas:
            for v in range(int(-h) + 2, int(h) - 1, 2):
                for u in range(int(-w) + 2, int(w) - 2 - (v % 4)):
                    t.ponto(u, v, PERGAMINHO[1])
        if lacre:
            t.elipse((w * .45, h * .5), 2.4, 2.4, CERA)


def caveira(t, c, r=2.6):
    t.elipse(c, r, r, OSSO)
    t.ponto(c[0] - 1, c[1], CONTORNO)
    t.ponto(c[0] + 1, c[1], CONTORNO)


def livro(t, a, b, rampa):
    """Um livro deitado, com a lombada à esquerda."""
    (x0, y0), (x1, y1) = a, b
    t.poligono([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], rampa, .4)
    t.poligono([(x0 + 3, y0 + 1.6), (x1 + .6, y0 + 1.6), (x1 + .6, y1 - 1.4), (x0 + 3, y1 - 1.4)], PERGAMINHO, .4)
    t.membro((x0 + 1, y0 + 1), (x0 + 1, y1 - 1), 1, 1, OURO)


def quadros(desenho):
    q = [desenho(s=math.sin(i / 4 * math.tau)) for i in range(4)]
    q += [desenho(passo=i / 6 * math.tau) for i in range(6)]
    q += [desenho(atq=k) for k in (-.6, -1, 1, .85, .5, 0)]
    q += [desenho(dor=k) for k in (1, .5)]
    q += [tomba(desenho(dor=1), (X + 20, 60), g, d) for g, d in ((14, 0), (44, 0), (80, 0), (82, .45), (82, .8))]
    return q
