"""Gera toda a arte em pixel do Lifebound (herói, monstro, cenário e ícones).

A arte é original deste projeto: nenhum sprite de terceiros é usado.
Uso, na raiz do repositório:  python tool/gerar_arte.py   (precisa de numpy e Pillow)

Os personagens são bonecos articulados: cada quadro é uma pose (ângulos dos
membros), desenhada em baixa resolução com poucas cores e contorno escuro.
"""
import math
from pathlib import Path

import numpy as np
from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent
IMAGENS = RAIZ / "assets" / "images"
WEB = RAIZ / "web"


def cor(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


# Rampas de cor, da sombra para a luz.
ACO = [cor(c) for c in ("2b3145", "4b566f", "7f8ea6", "c3d0dc")]
ACO_ESCURO = [cor(c) for c in ("1d2133", "343c54", "566179", "8593a8")]
CAPA = [cor(c) for c in ("4a1026", "7a1a2f", "ad2c36", "d6503f")]
COURO = [cor(c) for c in ("2e1a1c", "4e2e26", "764a33", "a06f45")]
OURO = [cor(c) for c in ("6b3d1c", "a8692a", "dca03f", "ffdf83")]
LAMINA = [cor(c) for c in ("5b6b88", "9fb2c8", "dbe8ee", "ffffff")]
PELE = [cor(c) for c in ("28402f", "41663a", "6b9443", "a3c257")]
PELE_ESCURA = [cor(c) for c in ("1c2c2a", "2d4a33", "4a6f3a", "759346")]
CALCA = [cor(c) for c in ("2a1b2e", "46293f", "693c4c", "8f5757")]
FERRO = [cor(c) for c in ("17192a", "2b2f45", "4a5068", "7e879c")]
OSSO = [cor(c) for c in ("77604e", "b39a73", "e2d0a0", "fff4d0")]
CONTORNO = cor("0f0b18")
LUZ = np.array([-0.55, -0.83])


class Tela:
    """Quadro em branco. (ox, oy) é a margem somada a todas as coordenadas."""

    def __init__(self, w, h, ox=0, oy=0):
        self.w, self.h, self.ox, self.oy = w, h, ox, oy
        self.px = np.zeros((h, w, 4), np.uint8)
        self.yy, self.xx = np.mgrid[-oy:h - oy, -ox:w - ox].astype(float)

    def _pinta(self, mask, rampa, luz):
        if not mask.any():
            return
        nivel = np.digitize(luz, [-0.35, 0.25, 0.78])
        cores = np.array(rampa, np.uint8)[nivel]
        # Linha escura onde a peça cobre outra: separa braço de tronco, etc.
        borda = np.zeros_like(mask)
        borda[1:] |= mask[:-1]
        borda[:-1] |= mask[1:]
        borda[:, 1:] |= mask[:, :-1]
        borda[:, :-1] |= mask[:, 1:]
        borda &= ~mask & (self.px[..., 3] > 0)
        self.px[borda, :3] = (self.px[borda, :3] * 0.45).astype(np.uint8)
        self.px[mask, :3] = cores[mask]
        self.px[mask, 3] = 255

    def membro(self, a, b, ra, rb, rampa):
        """Cápsula de a até b, com raio que varia de ra a rb."""
        ax, ay = a
        dx, dy = b[0] - ax, b[1] - ay
        t = ((self.xx - ax) * dx + (self.yy - ay) * dy) / (dx * dx + dy * dy + 1e-6)
        t = np.clip(t, 0, 1)
        nx, ny = self.xx - ax - t * dx, self.yy - ay - t * dy
        d, r = np.hypot(nx, ny), ra + (rb - ra) * t
        self._pinta(d <= r, rampa, (nx * LUZ[0] + ny * LUZ[1]) / np.maximum(r, .1))

    def elipse(self, c, rx, ry, rampa, ang=0.0):
        co, se = math.cos(ang), math.sin(ang)
        x, y = self.xx - c[0], self.yy - c[1]
        u, v = (x * co + y * se) / rx, (-x * se + y * co) / ry
        nx, ny = u * co - v * se, u * se + v * co
        self._pinta(u * u + v * v <= 1, rampa, nx * LUZ[0] + ny * LUZ[1])

    def poligono(self, pts, rampa, luz=0.4):
        m = np.zeros((self.h, self.w), bool)
        n = len(pts)
        for i in range(n):
            (x1, y1), (x2, y2) = pts[i], pts[(i + 1) % n]
            if y1 == y2:
                continue
            cruza = (y1 > self.yy) != (y2 > self.yy)
            m ^= cruza & (self.xx < (x2 - x1) * (self.yy - y1) / (y2 - y1) + x1)
        self._pinta(m, rampa, np.full((self.h, self.w), luz))

    def ponto(self, x, y, c):
        x, y = round(x) + self.ox, round(y) + self.oy
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[y, x] = (*c, 255)

    def fecha(self):
        a = self.px[..., 3] > 0
        o = np.zeros_like(a)
        o[1:] |= a[:-1]
        o[:-1] |= a[1:]
        o[:, 1:] |= a[:, :-1]
        o[:, :-1] |= a[:, 1:]
        self.px[o & ~a] = (*CONTORNO, 255)
        return Image.fromarray(self.px)


def anda(p, ang, dist):
    """Ponto a `dist` de p. Ângulo em graus: 0 = para baixo, 90 = para a frente (direita)."""
    r = math.radians(ang)
    return p[0] + math.sin(r) * dist, p[1] + math.cos(r) * dist


# --------------------------------------------------------------------- herói
def heroi(quadril=(30, 43), tronco=0, perna_f=(8, -4), perna_t=(-12, -18),
          braco_f=(20, 70), braco_t=(10, 60), espada=150, capa=0, rastro=None):
    t = Tela(92, 80, 8, 16)
    q = quadril
    peito = anda(q, 180 - tronco, 10)
    ombro = anda(q, 180 - tronco, 14)
    cabeca = anda(q, 180 - tronco * 1.1, 21)
    # Capa
    cx, cy = ombro
    t.poligono([(cx - 1, cy - 1), (cx - 5, cy + 1), (cx - 10 - capa, cy + 22),
                (cx - 5 - capa * .6, cy + 25), (cx - 2, cy + 21), (cx + 2, cy + 8)], CAPA, 0)
    t.poligono([(cx - 1, cy), (cx - 5, cy + 2), (cx - 8 - capa, cy + 20),
                (cx - 6 - capa * .8, cy + 20)], CAPA, 0.5)

    def perna(p, rampa):
        j = anda(q, p[0], 8.5)
        pe = anda(j, p[1], 8.5)
        t.membro(q, j, 3.4, 2.8, rampa)
        t.membro(j, pe, 2.7, 2.2, rampa)
        t.membro((pe[0] - .5, pe[1] + 1), (pe[0] + 3, pe[1] + 1.4), 1.7, 1.4, rampa)

    # Braço de trás, com escudo
    c = anda(ombro, braco_t[0], 6.5)
    m = anda(c, braco_t[1], 6)
    t.membro(ombro, c, 2.6, 2.2, ACO_ESCURO)
    t.membro(c, m, 2.2, 2.0, ACO_ESCURO)
    perna(perna_t, ACO_ESCURO)
    ex, ey = m
    t.poligono([(ex - 2, ey - 7), (ex + 6, ey - 7), (ex + 6.4, ey + 2), (ex + 2, ey + 8),
                (ex - 2.4, ey + 2)], OURO, 0)
    t.poligono([(ex - 1, ey - 6), (ex + 5, ey - 6), (ex + 5.2, ey + 1.6), (ex + 2, ey + 6),
                (ex - 1.2, ey + 1.6)], CAPA, 0.5)
    perna(perna_f, ACO)
    # Tronco, cinto e saiote
    t.membro(q, peito, 4.2, 5.6, ACO)
    t.membro((q[0] - 3, q[1] - .5), (q[0] + 3, q[1] - .5), 1.5, 1.5, COURO)
    t.ponto(q[0] + 2, q[1] - 1, OURO[3])
    # Elmo com fresta e penacho
    hx, hy = cabeca
    t.membro((hx - 1, hy - 6), (hx - 8 - capa * .5, hy - 4 + abs(capa) * .2), 1.9, 1.0, CAPA)
    t.elipse((hx, hy), 5.2, 6, ACO)
    t.poligono([(hx + 1, hy - 1), (hx + 6, hy - 1), (hx + 5.5, hy + 5), (hx + 1, hy + 6)], ACO, 0.5)
    for i in range(1, 6):
        t.ponto(hx + i, hy - 1, CONTORNO)
    t.ponto(hx + 4, hy - 1, OURO[3])
    for i in range(3):
        t.ponto(hx + 3, hy + 1 + i, ACO[0])
    # Braço da frente e espada
    c = anda(ombro, braco_f[0], 6.5)
    m = anda(c, braco_f[1], 6)
    if rastro:
        de, ate = rastro
        ps = [anda(m, de + (ate - de) * i / 10, 23) for i in range(11)]
        pi = [anda(m, de + (ate - de) * i / 10, 12 + 9 * (1 - i / 10)) for i in range(11)]
        t.poligono(ps + pi[::-1], LAMINA, 0.5)
    ponta = anda(m, espada, 21)
    t.membro(anda(m, espada, 3), anda(m, espada, 18), 1.6, 1.4, LAMINA)
    t.membro(anda(m, espada, 18), ponta, 1.2, 0.5, LAMINA)
    g1, g2 = anda(anda(m, espada, 2.5), espada + 90, 3.4), anda(anda(m, espada, 2.5), espada - 90, 3.4)
    t.membro(g1, g2, 1.0, 1.0, OURO)
    t.membro(m, anda(m, espada + 180, 3), 1.0, 1.2, COURO)
    t.membro(ombro, c, 2.6, 2.3, ACO)
    t.membro(c, m, 2.3, 2.1, ACO)
    t.elipse((ombro[0], ombro[1] + .5), 3.7, 3.3, ACO)
    return t.fecha()


def quadros_heroi():
    q = []
    for i in range(4):  # 0-3 parado
        s = math.sin(i / 4 * math.tau)
        q.append(heroi(quadril=(30, 43 + .5 * s), tronco=2, perna_f=(12, 2 - 4 * s),
                       perna_t=(-14, -16 - 4 * s), braco_f=(18 + 3 * s, 75), braco_t=(25, 70),
                       espada=140 + 3 * s, capa=1 + s))
    for i in range(6):  # 4-9 correndo
        f = i / 6 * math.tau
        a, b = math.sin(f), math.sin(f + math.pi)
        q.append(heroi(quadril=(30, 42.5 - abs(math.cos(f)) * 1.5), tronco=14,
                       perna_f=(38 * a + 6, 38 * a - 18 - 26 * max(0, math.cos(f))),
                       perna_t=(38 * b + 6, 38 * b - 18 - 26 * max(0, -math.cos(f))),
                       braco_f=(-25 * a, 55 - 20 * a), braco_t=(25 * a + 10, 80),
                       espada=118 - 12 * a, capa=7 + 2 * math.sin(2 * f)))
    # 10-15 ataque: prepara, ergue, corta, segue, segura, volta
    q.append(heroi(quadril=(28, 43.5), tronco=-8, perna_f=(16, 4), perna_t=(-14, -22),
                   braco_f=(-60, -110), braco_t=(40, 80), espada=-160, capa=0))
    q.append(heroi(quadril=(28, 44), tronco=-12, perna_f=(20, 4), perna_t=(-12, -26),
                   braco_f=(-140, -170), braco_t=(45, 80), espada=-130, capa=-1))
    q.append(heroi(quadril=(34, 45), tronco=16, perna_f=(48, 0), perna_t=(-30, -38),
                   braco_f=(95, 90), braco_t=(-10, 30), espada=98, capa=8, rastro=(200, 98)))
    q.append(heroi(quadril=(35, 45.5), tronco=22, perna_f=(52, 0), perna_t=(-34, -40),
                   braco_f=(60, 50), braco_t=(-20, 20), espada=50, capa=9, rastro=(120, 50)))
    q.append(heroi(quadril=(34, 45), tronco=18, perna_f=(46, 0), perna_t=(-30, -36),
                   braco_f=(50, 50), braco_t=(-10, 40), espada=56, capa=5))
    q.append(heroi(quadril=(31, 43.5), tronco=8, perna_f=(24, 0), perna_t=(-18, -24),
                   braco_f=(25, 70), braco_t=(15, 60), espada=110, capa=2))
    # 16-17 leva golpe
    q.append(heroi(quadril=(27, 44), tronco=-18, perna_f=(30, 10), perna_t=(-4, -26),
                   braco_f=(-20, 40), braco_t=(60, 110), espada=110, capa=-3))
    q.append(heroi(quadril=(28, 43.5), tronco=-9, perna_f=(22, 6), perna_t=(-8, -20),
                   braco_f=(0, 60), braco_t=(50, 100), espada=125, capa=-1))
    # 18-19 vitória, espada para o alto
    for s in (0, 1):
        q.append(heroi(quadril=(30, 43 - s * .6), tronco=-3, perna_f=(12, 0), perna_t=(-14, -14),
                       braco_f=(165, 178), braco_t=(20, 60), espada=180, capa=2 + 2 * s))
    return q


# ------------------------------------------------------------------- monstro
def bruto(quadril=(46, 60), tronco=0, perna_f=(-14, 4), perna_t=(16, 2),
          braco_f=(-25, -60), braco_t=(30, 10), clava=-150, raiva=0, gira=0, some=0):
    """Brutamontes, virado para a esquerda. Ângulos: negativo = para a frente dele."""
    t = Tela(128, 92, 16, 12)
    q = quadril
    peito = anda(q, 180 + tronco, 17)
    ombro_f = (peito[0] + 6, peito[1] - 3)
    ombro_t = (peito[0] - 9, peito[1] - 3)
    cab = (peito[0] - 6 + tronco * -.05, peito[1] - 11)

    def perna(o, p, rampa, calca):
        j = anda(o, p[0], 9)
        pe = anda(j, p[1], 9)
        t.membro(j, pe, 3.6, 3.0, rampa)
        t.membro((pe[0] + 1, pe[1] + 1), (pe[0] - 4, pe[1] + 1.5), 2.6, 2.0, rampa)
        t.membro(o, j, 5.4, 4.6, calca)

    def braco(o, p, rampa):
        c = anda(o, p[0], 11)
        m = anda(c, p[1], 11)
        t.membro(o, c, 5.6, 5.4, rampa)
        t.elipse(((o[0] + c[0]) / 2, (o[1] + c[1]) / 2), 5.8, 6.4, rampa)
        t.membro(c, m, 5.0, 3.6, rampa)
        t.membro(anda(c, p[1], 7), anda(c, p[1], 9), 4.2, 4.0, COURO)
        t.elipse(m, 3.6, 3.6, rampa)
        return m

    # Braço de trás
    braco(ombro_t, braco_t, PELE_ESCURA)
    perna((q[0] - 4, q[1]), perna_f, PELE_ESCURA, CALCA)
    perna((q[0] + 5, q[1]), perna_t, PELE, CALCA)
    # Tronco em V: cintura fina, peito enorme
    t.membro(q, anda(q, 180 + tronco, 10), 7.6, 9.5, PELE)
    t.elipse(peito, 15, 10.5, PELE)
    # Peitorais e abdômen
    t.elipse((peito[0] - 6, peito[1] + 1), 6.6, 5.2, PELE)
    t.elipse((peito[0] + 5, peito[1] + 1), 6.2, 5.2, PELE)
    for i in range(3):
        y = q[1] - 9 + i * 3
        for x in (-4, -3, -2, 1, 2, 3):
            t.ponto(q[0] - 1 + x + (3 - i) * tronco * -.03, y, PELE[1])
    # Cinto de campeão
    t.membro((q[0] - 7, q[1] - 1), (q[0] + 7, q[1] - 1), 2.2, 2.2, COURO)
    t.elipse((q[0] - 1, q[1] - 1), 3.4, 2.8, OURO)
    # Trapézio e cabeça pequena
    t.membro((peito[0] - 9, peito[1] - 6), (peito[0] + 7, peito[1] - 6), 4, 4.4, PELE)
    t.elipse(cab, 5.6, 6, PELE)
    t.membro((cab[0] - 3, cab[1] + 3.4), (cab[0] + 1, cab[1] + 3.6), 2.9, 2.6, PELE)
    # Faixa de academia, chifres, olhos e presas
    t.membro((cab[0] - 5, cab[1] - 2.6), (cab[0] + 5, cab[1] - 2.6), 1.1, 1.1, CAPA)
    t.membro((cab[0] + 3, cab[1] - 4), (cab[0] + 6, cab[1] - 9), 1.8, .5, OSSO)
    t.membro((cab[0] - 3, cab[1] - 4), (cab[0] - 6, cab[1] - 9), 1.8, .5, OSSO)
    olho = cor("ff5a3c") if raiva else cor("ffd34d")
    for x in (-4, -3, 0):
        t.ponto(cab[0] + x, cab[1], olho)
    t.ponto(cab[0] - 2, cab[1], CONTORNO)
    for x in (-5, -4, -3, -2, -1, 0):
        t.ponto(cab[0] + x, cab[1] + 4, CONTORNO)
    for x in (-5, 0):
        t.ponto(cab[0] + x, cab[1] + 3, OSSO[3])
        t.ponto(cab[0] + x, cab[1] + 4, OSSO[2])
    # Braço da frente com o halter-clava
    c = anda(ombro_f, braco_f[0], 11)
    m = anda(c, braco_f[1], 11)
    t.membro(anda(m, clava + 180, 6), anda(m, clava, 17), 1.4, 1.4, FERRO)
    for d, r in ((13, 6.5), (17, 5)):
        p = anda(m, clava, d)
        t.membro(anda(p, clava + 90, r), anda(p, clava - 90, r), 2, 2, FERRO)
    braco(ombro_f, braco_f, PELE)
    img = t.fecha()
    if gira:
        img = img.rotate(-gira, Image.NEAREST, center=(q[0] + 20, 60), translate=(-gira * .1, 0))
        base = img.getbbox()[3]  # apoia o corpo no chão
        img = img.transform(img.size, Image.AFFINE, (1, 0, 0, 0, 1, base - 91))
    if some:  # desfaz em pontinhos
        a = np.array(img)
        bayer = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]])
        a[np.tile(bayer, (23, 32)) < some * 16] = 0
        img = Image.fromarray(a)
    return img


def quadros_bruto():
    q = []
    for i in range(4):  # 0-3 parado
        s = math.sin(i / 4 * math.tau)
        q.append(bruto(quadril=(46, 58 + .5 * s), tronco=2 + s, braco_f=(38 + 2 * s, 118),
                       braco_t=(-28 - 2 * s, -70), clava=158 + 3 * s))
    for i in range(6):  # 4-9 andando
        f = i / 6 * math.tau
        a = math.sin(f)
        q.append(bruto(quadril=(46, 58 - abs(math.cos(f))), tronco=6,
                       perna_f=(24 * a - 4, 24 * a + 8 + 14 * max(0, -math.cos(f))),
                       perna_t=(-24 * a - 4, -24 * a + 8 + 14 * max(0, math.cos(f))),
                       braco_f=(36 + 6 * a, 118), braco_t=(-20 + 16 * a, -60), clava=158))
    # 10-15 ataque: marreta de cima para baixo
    q.append(bruto(quadril=(49, 58), tronco=-6, braco_f=(60, 130), braco_t=(-40, -90), clava=150, raiva=1))
    q.append(bruto(quadril=(50, 57.5), tronco=-10, braco_f=(140, 170), braco_t=(-60, -100), clava=150, raiva=1))
    q.append(bruto(quadril=(43, 59), tronco=18, perna_f=(-40, 0), perna_t=(26, 30),
                   braco_f=(-80, -85), braco_t=(10, -20), clava=-88, raiva=1))
    q.append(bruto(quadril=(42, 59.5), tronco=26, perna_f=(-44, 0), perna_t=(30, 34),
                   braco_f=(-50, -50), braco_t=(30, 10), clava=-60, raiva=1))
    q.append(bruto(quadril=(43, 59), tronco=20, perna_f=(-38, 0), perna_t=(26, 28),
                   braco_f=(-40, -50), braco_t=(20, -10), clava=-66, raiva=1))
    q.append(bruto(quadril=(45, 58.5), tronco=8, perna_f=(-22, 0), perna_t=(20, 14),
                   braco_f=(10, -40), braco_t=(-10, -50), clava=-110))
    # 16-17 leva golpe
    q.append(bruto(quadril=(50, 58.5), tronco=-16, braco_f=(50, 10), braco_t=(-70, -40), clava=-170))
    q.append(bruto(quadril=(48, 58), tronco=-8, braco_f=(40, -10), braco_t=(-50, -60), clava=-160))
    # 18-22 cai e some
    for g, s, y in ((14, 0, 0), (44, 0, 0), (80, 0, 0), (82, .45, 0), (82, .8, 0)):
        q.append(bruto(quadril=(46, 58 + y), tronco=-14, braco_f=(60, 30), braco_t=(-70, -40),
                       clava=170, gira=g, some=s))
    return q


def folha(quadros, nome):
    w, h = quadros[0].size
    img = Image.new("RGBA", (w * len(quadros), h))
    for i, q in enumerate(quadros):
        img.paste(q, (i * w, 0))
    img.save(IMAGENS / nome)


# ------------------------------------------------------------------- cenário
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16
W, H, CHAO = 320, 560, 340


def degrade(cores, w, h, forca=1.0):
    y = np.linspace(0, len(cores) - 1.001, h)[:, None] + (np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w] - .5) * forca
    return np.array(cores, np.uint8)[np.clip(np.round(y), 0, len(cores) - 1).astype(int)]


def cenario():
    rng = np.random.default_rng(7)
    a = np.zeros((H, W, 3), np.uint8)
    ceu = [cor(c) for c in ("0d0b1e", "14112b", "1d1839", "2b2049", "432a58", "653562", "8f4663", "b96060")]
    a[:CHAO] = degrade(ceu, W, CHAO, .9)
    yy, xx = np.mgrid[0:H, 0:W]
    for _ in range(90):
        x, y = rng.integers(0, W), int(rng.random() ** 1.5 * 230)
        a[y, x] = [cor("6f6a9c"), cor("b9b4d8"), cor("fff4d0")][rng.integers(0, 3)]
    # Lua
    lx, ly = 206, 150
    d = np.hypot(xx - lx, yy - ly)
    halo = (d < 34) & (np.tile(BAYER, (H // 4, W // 4)) < (34 - d) / 34 * .7)
    a[halo] = cor("4b3566")
    a[d < 19] = cor("e9d9b0")
    a[(d < 19) & (np.hypot(xx - lx + 4, yy - ly + 4) > 19)] = cor("bfa58f")
    for cx, cy, r in ((200, 145, 4), (212, 156, 3), (207, 140, 2)):
        a[np.hypot(xx - cx, yy - cy) < r] = cor("d2bd9b")
    # Montanhas
    for base, amp, c, f in ((262, 24, "3a2a52", 1.0), (286, 16, "2a2142", 1.9)):
        x = np.arange(W)
        topo = base + amp * (np.sin(x * .021 * f + 1) + .5 * np.sin(x * .057 * f) + .22 * np.sin(x * .19))
        a[(yy > topo) & (yy < CHAO)] = cor(c)

    # Castelo
    def bloco(x0, x1, y0, c, ameia=True):
        a[y0:CHAO, x0:x1] = cor(c)
        a[y0:CHAO, x0:x0 + 1] = np.minimum(np.array(cor(c)) + 22, 255)
        if ameia:
            for x in range(x0 - 1, x1 + 1, 6):
                a[y0 - 5:y0, max(x, 0):x + 4] = cor(c)

    def janela(x, y):
        a[y:y + 6, x:x + 3] = cor("f0a848")
        a[y, x:x + 3] = cor("b5643a")
        a[y - 1, x + 1] = cor("b5643a")

    def telhado(xc, y, l, c):
        for i in range(l * 2):
            m = i // 2
            a[y - l * 2 + i, xc - m:xc + m + 1] = cor(c)

    bloco(62, 150, 268, "1f1a35")
    bloco(74, 92, 226, "231d3b")
    bloco(108, 134, 206, "231d3b", False)
    telhado(121, 206, 16, "3d1f3d")
    bloco(140, 154, 244, "1d1832")
    for x, y in ((81, 238), (116, 222), (125, 222), (120, 244), (145, 256), (98, 284)):
        janela(x, y)
    a[168:176, 121] = cor("5b4a6e")
    a[168:172, 122:128] = cor("ad2c36")

    # Muro da arena
    topo = 296
    pedra = [cor(c) for c in ("262338", "2d2a42", "35314b", "2a263d")]
    a[topo:CHAO] = cor("191628")
    for x in range(0, W, 20):
        a[topo - 9:topo, x:x + 12] = cor("2d2a42")
        a[topo - 9, x:x + 12] = cor("56506e")
        a[topo - 9:topo, x + 11] = cor("191628")
    a[topo, :] = cor("4a4562")
    for l, y in enumerate(range(topo + 1, CHAO, 9)):
        for x in range(-(l % 2) * 9, W, 18):
            c = pedra[rng.integers(0, 4)]
            x0, x1 = max(x, 0), min(x + 17, W)
            if x1 <= x0:
                continue
            a[y:min(y + 8, CHAO), x0:x1] = c
            a[y, x0:x1] = np.array(c) + 14
    # Estandartes
    for bx in (112, 196):
        a[topo + 3:topo + 5, bx - 2:bx + 14] = cor("6b3d1c")
        for y in range(topo + 5, topo + 33):
            corte = max(0, y - topo - 26)
            for x in range(bx, bx + 12):
                if abs(x - bx - 5.5) >= 5.5 - (5.5 - corte) and y >= topo + 27 and abs(x - bx - 5.5) < corte:
                    continue
                a[y, x] = cor("7a1a2f") if bx < x < bx + 11 else cor("dca03f")
        for i, l in enumerate(("..##..", ".####.", "######", ".####.", "..##..")):
            for j, ch in enumerate(l):
                if ch == "#":
                    a[topo + 12 + i, bx + 3 + j] = cor("dca03f")

    # Chão: lajes em perspectiva, escurecendo para baixo (atrás do painel)
    terra = [cor(c) for c in ("4a4055", "3f374b", "342e42", "292438", "1f1b2d", "171424", "110f1c", "0f0d19")]
    a[CHAO:] = degrade(terra, W, H - CHAO, .8)
    a[CHAO:CHAO + 2] = cor("6a5c70")
    y, passo, l = CHAO + 7, 8, 0
    while y < H:
        a[y] = (a[y] * .68).astype(np.uint8)
        ant = y - passo
        for x in range(-20 + (l % 2) * 15, W, 30):
            k = 160 + (x - 160) * (1 + l * .16)
            if 0 <= k < W:
                a[max(ant, CHAO + 2):y, int(k)] = (a[max(ant, CHAO + 2):y, int(k)] * .72).astype(np.uint8)
        passo += 3
        y += passo
        l += 1
    for _ in range(170):
        x, y = rng.integers(0, W - 2), rng.integers(CHAO + 3, CHAO + 90)
        a[y, x:x + 2] = np.minimum(a[y, x:x + 2].astype(int) + 16, 255)
    Image.fromarray(a).save(IMAGENS / "cenario.png")


def tocha():
    """4 quadros de 20x40, com suporte de ferro."""
    q = []
    for i in range(4):
        t = Tela(20, 40)
        s = (0, 1.4, .3, -1.2)[i]
        t.membro((10, 22), (10, 34), 1.4, 1.0, COURO)
        t.membro((7, 21), (13, 21), 1.4, 1.4, FERRO)
        img = np.array(t.fecha())
        for r, c, alt in ((4.6, "d6503f", 14), (3.4, "f58a3c", 11), (2.0, "ffdf83", 7)):
            for y in range(alt):
                k = 1 - y / alt
                larg = r * math.sin(min(1, k * 1.25) * math.pi / 2) * (1 if y > 1 else .8)
                xc = 10 + s * (y / alt) ** 1.5 * 1.8
                for x in range(20):
                    if abs(x - xc) <= larg:
                        img[19 - y, x] = (*cor(c), 255)
        q.append(Image.fromarray(img))
    folha(q, "tocha.png")


def icone():
    """Ícone do app: o elmo do herói sobre o céu do jogo."""
    n = 32
    fundo = degrade([cor(c) for c in ("1d1839", "2b2049", "432a58", "653562", "8f4663")], n, n, .9)
    t = Tela(n, n)
    t.membro((15, 6), (4, 10), 3.4, 1.6, CAPA)
    t.membro((10, 27), (21, 27), 5, 5, ACO_ESCURO)
    t.elipse((16, 15), 8.6, 10, ACO)
    t.poligono([(17, 13), (26, 13), (25, 23), (17, 26)], ACO, .5)
    for x in range(16, 26):
        t.ponto(x, 13, CONTORNO)
        t.ponto(x, 14, CONTORNO)
    for x in (21, 22):
        t.ponto(x, 13, OURO[3])
        t.ponto(x, 14, OURO[2])
    for y in range(17, 23, 2):
        for x in (20, 22):
            t.ponto(x, y, ACO[0])
    base = Image.fromarray(fundo).convert("RGBA")
    base.alpha_composite(t.fecha())
    base = base.convert("RGB")
    (WEB / "icons").mkdir(exist_ok=True)
    for tam in (192, 512):
        for nome in ("Icon", "Icon-maskable"):
            base.resize((tam, tam), Image.NEAREST).save(WEB / "icons" / f"{nome}-{tam}.png")
    grande = base.resize((n * 45, n * 45), Image.NEAREST)
    grande.resize((180, 180), Image.LANCZOS).save(WEB / "icons" / "apple-touch-icon.png")
    base.save(WEB / "favicon.png")


if __name__ == "__main__":
    IMAGENS.mkdir(parents=True, exist_ok=True)
    folha(quadros_heroi(), "heroi.png")
    folha(quadros_bruto(), "brutamontes.png")
    cenario()
    tocha()
    icone()
