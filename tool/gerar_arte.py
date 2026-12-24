"""Gera toda a arte em pixel do Lifebound (herói, monstro, cenários e ícones).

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
    return tomba(t.fecha(), (q[0] + 20, 60), gira, some)


def tomba(img, centro, gira=0, some=0):
    """Gira o monstro que cai e, com `some`, desfaz o corpo em pontinhos."""
    if gira:
        img = img.rotate(-gira, Image.NEAREST, center=centro, translate=(-gira * .1, 0))
        base = img.getbbox()[3]  # apoia o corpo no chão
        img = img.transform(img.size, Image.AFFINE, (1, 0, 0, 0, 1, base - 91))
    if some:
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


# Cada cenário tem uma versão por momento do dia, lado a lado no mesmo PNG.
# A ordem é a mesma de `Momento`, em lib/momento.dart.
MOMENTOS = AMANHECER, DIA, ENTARDECER, NOITE = "amanhecer", "dia", "entardecer", "noite"

CEUS = {
    AMANHECER: ("2e3a66", "464c80", "6d6296", "a07aa2", "d3949d", "f0b293", "fad29c", "fff0c4"),
    DIA: ("2a68b2", "367ac2", "4a90d0", "64a6db", "82bce4", "a1d0ec", "c0e0f0", "deeff2"),
    ENTARDECER: ("231a38", "3a2347", "5c2f56", "87405a", "b65a55", "dd8150", "f2ab5c", "fbd488"),
}

# Marca, durante o desenho, os pontos por onde se vê o céu.
VAZIO = (255, 0, 255)

# Como a luz do sol muda a arte desenhada à noite: (gama, tinta, saturação).
LUZ_DO_SOL = {
    AMANHECER: (.76, (1.15, .98, 1.0), .9),
    DIA: (.53, (1.14, 1.08, .93), .6),
    ENTARDECER: (.8, (1.3, .92, .85), .9),
    NOITE: None,
}


def ilumina(cores, luz, sat=None):
    """Aplica uma luz (gama, tinta, saturação) às cores. Sem luz, nada muda."""
    c = np.asarray(cores, float)
    if luz is None:
        return c.astype(np.uint8)
    gama, tinta, s = luz
    s = s if sat is None else sat
    c = 255 * (c / 255) ** gama
    cinza = c.mean(-1, keepdims=True)
    return np.clip((cinza + (c - cinza) * s) * tinta, 0, 255).astype(np.uint8)


def sol(a, m, x, y):
    """Sol baixo e alaranjado nas pontas do dia, alto e com raios ao meio-dia."""
    yy, xx = np.mgrid[0:H, 0:W]
    trama = np.tile(BAYER, (H // 4, W // 4))
    d = np.hypot(xx - x, yy - y)
    if m == DIA:
        ang = np.degrees(np.arctan2(yy - y, xx - x)) % 30
        raio = np.where(np.abs(ang - 15) < 5, 58, 36)
        for c, k in (("cfe8ee", 1), ("fff0b0", .72)):
            a[(d < raio * k) & (trama < (raio * k - d) / raio * 1.3)] = cor(c)
        a[d < 19] = cor("ffd95e")
        a[d < 16.5] = cor("fff3a8")
        a[d < 13] = cor("ffffff")
        return
    halo, borda, centro = (("ffe3b0", "ffe9a8", "fffbe4") if m == AMANHECER else ("fbd488", "ffdf83", "fff4d0"))
    a[(d < 52) & (trama < (52 - d) / 42)] = cor(halo)
    a[d < 22] = cor(borda)
    a[d < 20] = cor(centro)


def lua(a, x, y, r, halo):
    yy, xx = np.mgrid[0:H, 0:W]
    trama = np.tile(BAYER, (H // 4, W // 4))
    d = np.hypot(xx - x, yy - y)
    a[(d < r * 1.8) & (trama < (r * 1.8 - d) / (r * 1.8) * .7)] = cor(halo)
    a[d < r] = cor("e9d9b0")
    a[(d < r) & (np.hypot(xx - x + 4, yy - y + 4) > r)] = cor("bfa58f")
    for dx, dy, k in ((-6, -5, 4), (6, 6, 3), (1, -10, 2)):
        a[np.hypot(xx - x - dx, yy - y - dy) < k] = cor("d2bd9b")


def nuvens(a, lista, claro="ffffff", sombra="cfe3f0"):
    """Nuvens fofas de dia. Cada uma é (x, base, largura)."""
    yy, xx = np.mgrid[0:H, 0:W]
    for x, base, larg in lista:
        m = np.zeros((H, W), bool)
        for dx, dy, k in ((-.34, .02, .14), (-.14, .08, .2), (.1, .13, .24), (.32, .04, .16)):
            m |= np.hypot(xx - x - dx * larg, (yy - base + dy * larg) * 1.15) < k * larg
        m &= yy < base
        a[m] = cor(claro)
        a[m & (yy > base - larg * .07)] = cor(sombra)


def riscos(a, lista):
    """Nuvens finas. Cada uma é (y, x, largura, cor)."""
    for cy, x0, l, c in lista:
        for i, k in enumerate((.4, .8, 1, .7, .3)):
            m = int(l * (1 - k) / 2)
            a[cy + i, max(0, x0 + m):min(W, x0 + l - m)] = cor(c)


def estrelas(a, rng, n, expoente, alto, cores, m):
    """Sorteia sempre, para o resto do desenho sair igual em todo momento."""
    for i in range(n):
        x, y, c = rng.integers(0, W), int(rng.random() ** expoente * alto), rng.integers(0, 3)
        if m == NOITE or m == AMANHECER and y < 90 and i % 3 == 0:
            a[y, x] = cor(cores[c])


def salva_momentos(desenha, nome):
    quadros = [desenha(m) for m in MOMENTOS]
    Image.fromarray(np.hstack(quadros)).save(IMAGENS / nome)


def cenario(m):
    rng = np.random.default_rng(7)
    a = np.zeros((H, W, 3), np.uint8)
    ceu = CEUS.get(m, ("0d0b1e", "14112b", "1d1839", "2b2049", "432a58", "653562", "8f4663", "b96060"))
    a[:CHAO] = degrade([cor(c) for c in ceu], W, CHAO, .9)
    yy, xx = np.mgrid[0:H, 0:W]
    estrelas(a, rng, 90, 1.5, 230, ("6f6a9c", "b9b4d8", "fff4d0"), m)
    # O alto do céu fica atrás da barra: sol e lua precisam estar abaixo de y = 180.
    if m == NOITE:
        lua(a, 214, 203, 19, "4b3566")
    else:
        sol(a, m, *{AMANHECER: (172, 226), DIA: (208, 206), ENTARDECER: (232, 244)}[m])
    if m == DIA:
        nuvens(a, ((88, 200, 50), (252, 238, 46), (30, 170, 60)))
    elif m == AMANHECER:
        riscos(a, ((196, 176, 90, "f0b293"), (212, 20, 70, "e8a69a"), (186, 60, 60, "b98aa6")))
    elif m == ENTARDECER:
        riscos(a, ((196, 150, 90, "b65a55"), (214, 200, 90, "f2ab5c"), (188, 40, 80, "87405a")))
    # Montanhas
    serras = {AMANHECER: ("9c7ea0", "75668f"), DIA: ("7fa6c4", "5f8f8c"), ENTARDECER: ("8a4a62", "643a58"),
              NOITE: ("3a2a52", "2a2142")}[m]
    for base, amp, c, f in ((262, 24, serras[0], 1.0), (286, 16, serras[1], 1.9)):
        x = np.arange(W)
        topo = base + amp * (np.sin(x * .021 * f + 1) + .5 * np.sin(x * .057 * f) + .22 * np.sin(x * .19))
        a[(yy > topo) & (yy < CHAO)] = cor(c)

    ceu = a.copy()
    a[:] = VAZIO

    # Castelo
    def bloco(x0, x1, y0, c, ameia=True):
        a[y0:CHAO, x0:x1] = cor(c)
        a[y0:CHAO, x0:x0 + 1] = np.minimum(np.array(cor(c)) + 22, 255)
        if ameia:
            for x in range(x0 - 1, x1 + 1, 6):
                a[y0 - 5:y0, max(x, 0):x + 4] = cor(c)

    def telhado(xc, y, l, c):
        for i in range(l * 2):
            m = i // 2
            a[y - l * 2 + i, xc - m:xc + m + 1] = cor(c)

    bloco(62, 150, 268, "1f1a35")
    bloco(74, 92, 226, "231d3b")
    bloco(108, 134, 206, "231d3b", False)
    telhado(121, 206, 16, "3d1f3d")
    bloco(140, 154, 244, "1d1832")
    janelas = np.zeros((H, W), bool)
    for x, y in ((81, 238), (116, 222), (125, 222), (120, 244), (145, 256), (98, 284)):
        janelas[y:y + 6, x:x + 3] = True
        janelas[y - 1, x + 1] = True
    a[168:176, 121] = cor("5b4a6e")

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
    # Luz do momento em tudo o que é pedra; estandartes e janelas têm cor própria
    vazio = (a == VAZIO).all(-1)
    luz = LUZ_DO_SOL[m]
    a = ilumina(a, luz)
    a[vazio] = ceu[vazio]
    a[janelas] = cor("2b3350" if m == DIA else "f0a848")
    a[janelas & ~np.roll(janelas, 1, 0)] = cor("1d2138" if m == DIA else "b5643a")
    a[168:172, 122:128] = cor("ad2c36")
    pano, ouro, haste = ilumina([cor("7a1a2f"), cor("dca03f"), cor("6b3d1c")], luz and (luz[0], (1, 1, 1), 1))
    # Estandartes
    for bx in (112, 196):
        a[topo + 3:topo + 5, bx - 2:bx + 14] = haste
        for y in range(topo + 5, topo + 33):
            corte = max(0, y - topo - 26)
            for x in range(bx, bx + 12):
                if abs(x - bx - 5.5) >= 5.5 - (5.5 - corte) and y >= topo + 27 and abs(x - bx - 5.5) < corte:
                    continue
                a[y, x] = pano if bx < x < bx + 11 else ouro
        for i, l in enumerate(("..##..", ".####.", "######", ".####.", "..##..")):
            for j, ch in enumerate(l):
                if ch == "#":
                    a[topo + 12 + i, bx + 3 + j] = ouro
    return a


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


# ----------------------------------------------------------------- santuário
def fogueira():
    """6 quadros de 40x56. A base da chama fica em y = 50."""
    q = []
    for i in range(6):
        f = i / 6 * math.tau
        img = np.zeros((56, 40, 4), np.uint8)
        for r, c, alt, fase in ((9, "ad2c36", 40, 0), (7.6, "d6503f", 34, .5),
                                (5.8, "f58a3c", 26, 1.1), (3.6, "ffdf83", 16, 1.8)):
            for dx, k, sub in ((0, 1, 0), (-6, .55, 2), (6, .62, 4)):
                a = alt * k * (1 + .1 * math.sin(f + fase + sub))
                for y in range(int(a)):
                    p = y / a
                    larg = r * (.62 if dx else 1) * math.sin(min(1, (1 - p) * 1.3) * math.pi / 2) * min(1, .6 + y * .12)
                    xc = 20 + dx * (1 - p * .5) + math.sin(f + fase + sub - p * 4) * 3.2 * p
                    for x in range(40):
                        if abs(x - xc) <= larg:
                            img[50 - y, x] = (*cor(c), 255)
        q.append(Image.fromarray(img))
    return q


FOGO = (104, 376)  # onde a fogueira fica em todos os refúgios


PEDREGULHO = ("1c242e", "36424c", "505f69", "76868d")


def pedregulho(a, cx, cy, rx, ry, rampa=None):
    yy, xx = np.mgrid[0:H, 0:W]
    nx, ny = (xx - cx) / rx, (yy - cy) / ry
    m = nx * nx + ny * ny < 1
    luz = np.digitize(nx * LUZ[0] + ny * LUZ[1], [-.3, .3, .75])
    if rampa is None:
        rampa = [cor(c) for c in PEDREGULHO]
    a[m] = np.array(rampa, np.uint8)[luz][m]


def cola(a, tela, x, y):
    """Desenha uma Tela sobre o cenário, com o canto em (x, y)."""
    img = Image.fromarray(a)
    peca = tela.fecha()
    img.paste(peca, (x, y), peca)
    return np.array(img)


def roda_de_fogo(a, rng, luz=None):
    """Roda de pedras com brasas e lenha. As pedras recebem a luz do momento."""
    pedras = ilumina([cor(c) for c in PEDREGULHO], luz)
    fx, fy = FOGO
    yy, xx = np.mgrid[0:H, 0:W]
    for g in range(180, 361, 30):
        pedregulho(a, fx + 19 * math.cos(math.radians(g)), fy + 6 * math.sin(math.radians(g)), 5, 4, pedras)
    m = ((xx - fx) / 16) ** 2 + ((yy - fy) / 6) ** 2 < 1
    a[m] = cor("1b1216")
    a[m & (rng.random((H, W)) < .3)] = cor("ad2c36")
    a[m & (rng.random((H, W)) < .12)] = cor("f58a3c")
    t = Tela(48, 24)
    t.membro((9, 17), (36, 9), 2.4, 2, COURO)
    t.membro((39, 17), (12, 9), 2.4, 2, COURO)
    a = cola(a, t, fx - 24, fy - 14)
    for g in range(0, 181, 30):
        pedregulho(a, fx + 19 * math.cos(math.radians(g)), fy + 7 * math.sin(math.radians(g)), 5.4, 4.4, pedras)
    return a


# Quanto a luz do fogo aparece em cada momento.
FORCA_DO_FOGO = {AMANHECER: .6, DIA: .25, ENTARDECER: .8, NOITE: 1}


def luz_quente(a, solido, alcance=105, forca=1):
    """Luz do fogo sobre o que é sólido, em degraus pontilhados."""
    yy, xx = np.mgrid[0:H, 0:W]
    trama = np.tile(BAYER, (H // 4, W // 4))
    d = np.hypot(xx - FOGO[0], (yy - FOGO[1]) * np.where(yy > 346, 1.9, 1.0))
    f = np.clip((1 - d / alcance) * 4 + trama - .5, 0, 3).astype(int)
    ganho = np.array([[1, 1, 1], [1.22, 1.06, .92], [1.55, 1.18, .88], [1.95, 1.32, .86]])[f]
    ganho = 1 + (ganho - 1) * forca
    quente = np.clip(a * ganho, 0, 255).astype(np.uint8)
    a[solido] = quente[solido]


def com_topo(a, topo, rng=None):
    """Acrescenta 80 linhas em cima, para telas altas. O herói pisa em y = 452."""
    extra = np.zeros((80, W, 3), np.uint8)
    extra[:] = topo
    if rng is not None:
        for _ in range(26):
            extra[rng.integers(0, 80), rng.integers(0, W)] = cor("6f8aa0")
    return np.vstack([extra, a])


def ruinas(m):
    """Primeiro refúgio: ruína a céu aberto, com a lua ou o sol baixo atrás do arco."""
    rng = np.random.default_rng(11)
    yy, xx = np.mgrid[0:H, 0:W]
    trama = np.tile(BAYER, (H // 4, W // 4))
    chao = 346
    a = np.zeros((H, W, 3), np.uint8)
    ceu = [cor(c) for c in CEUS.get(
        m, ("0b1020", "101a30", "162840", "1f3a50", "2f5160", "4a6b70", "76897f", "b3a585"))]
    a[:chao] = degrade(ceu, W, chao, .9)
    estrelas(a, rng, 80, 1.4, 210, ("50708a", "9fc0c8", "fff4d0"), m)
    if m == NOITE:
        # Lua cheia atrás do herói, como auréola
        lx, ly = 160, 232
        d = np.hypot(xx - lx, yy - ly)
        a[(d < 66) & (trama < (66 - d) / 66)] = cor("4a6b70")
        a[(d < 50) & (trama < (50 - d) / 34)] = cor("76897f")
        a[d < 33] = cor("e9dfc0")
        a[(d < 33) & (np.hypot(xx - lx + 5, yy - ly + 5) > 33)] = cor("c4b99c")
        for cx, cy, r in ((148, 222, 6), (172, 214, 4), (176, 238, 5), (152, 246, 3)):
            a[np.hypot(xx - cx, yy - cy) < r] = cor("d4c9a8")
        for cy, x0, l, c in ((168, 20, 90, "2f5160"), (186, 210, 100, "2f5160"), (250, 0, 120, "5c7a7a"),
                             (243, 176, 90, "8b9a88"), (276, 190, 130, "5c7a7a")):
            for i, k in enumerate((.5, 1, .8, .35)):
                n = int(l * (1 - k) / 2)
                a[cy + i, x0 + n:min(W, x0 + l - n)] = cor(c)
    else:
        sol(a, m, *{AMANHECER: (138, 262), DIA: (160, 138), ENTARDECER: (180, 258)}[m])
    if m == DIA:
        nuvens(a, ((70, 176, 72), (262, 150, 60), (150, 262, 56), (290, 252, 50)))
    elif m == AMANHECER:
        riscos(a, ((168, 20, 100, "b98aa6"), (186, 200, 110, "e8a69a"), (226, 0, 120, "f6c69c"),
                   (236, 150, 90, "fbdcae")))
    elif m == ENTARDECER:
        riscos(a, ((150, 20, 110, "87405a"), (176, 190, 120, "b65a55"), (214, 0, 100, "dd8150"),
                   (232, 130, 110, "f2ab5c")))
    # Serras com neblina entre elas
    x = np.arange(W)
    longe, meio, perto, neblina = {
        AMANHECER: ("a78aa8", "7e6d92", "5a5278", "e6b8a8"), DIA: ("8fb6cc", "6a9ca0", "4f8268", "bcd8e0"),
        ENTARDECER: ("9a5468", "6e3d5c", "4a2c4e", "d0795a"), NOITE: ("3a5a64", "28444f", "1b313c", "4a6b70")}[m]
    for base, amp, f, c in ((282, 20, 1.0, longe), (302, 14, 1.8, meio), (322, 8, 2.9, perto)):
        topo = base - amp * (np.sin(x * .02 * f + 2.4) + .5 * np.sin(x * .061 * f) + .25 * np.sin(x * .23))
        serra = (yy > topo) & (yy < chao)
        a[serra] = cor(c)
        a[serra & (trama < (yy - base) / 90)] = cor(neblina)

    ceu_pronto = a.copy()
    a[:] = VAZIO

    pedra = [cor(c) for c in ("2b3440", "323d49", "384450", "2f3945")]
    musgo = [cor(c) for c in ("2b4032", "3b5a3c", "56793f")]

    def alvenaria(mask, claro=0):
        """Blocos de pedra dentro da máscara, com luz na beirada de cima e da esquerda."""
        fiada = yy // 9
        col = (xx + (fiada % 2) * 9) // 18
        cores = np.array(pedra)[(fiada * 7 + col * 5 + fiada * col) % 4] + claro
        junta = (yy % 9 == 0) | ((xx + (fiada % 2) * 9) % 18 == 0)
        cores[junta] = np.array(cor("1a212b")) + claro
        a[mask] = np.clip(cores, 0, 255)[mask]
        cima = mask & ~np.roll(mask, 1, 0)
        esq = mask & ~np.roll(mask, 1, 1)
        dire = mask & ~np.roll(mask, -1, 1)
        a[dire] = cor("161c26")
        a[esq] = cor("5a6975")
        a[cima] = cor("6e7f88")

    # Muro do fundo: baixo e quebrado, com vãos em arco nas pontas
    quebra = np.interp(x, [0, 26, 40, 64, 78, 104, 105, 215, 216, 240, 262, 284, 300, 319],
                       [226, 220, 238, 232, 262, 268, 318, 320, 262, 250, 262, 226, 214, 220])
    quebra = (quebra // 5 * 5 + (x // 9 % 2) * 3)
    muro = (yy > quebra) & (yy < chao)
    for cx in (34, 286):
        muro &= ~((np.abs(xx - cx) < 15) & (yy > 276) & (yy < 338))
        muro &= ~((np.hypot(xx - cx, (yy - 277) * .8) < 15.5) & (yy <= 277))
    alvenaria(muro, -8)
    # Arco central: aro de aduelas, quebrado à direita
    r = np.hypot(xx - 160, (yy - 246) * .92)
    aro = (r > 52) & (r < 67) & (yy <= 246)
    ang = np.degrees(np.arctan2(246 - yy, xx - 160))
    aro &= ~((ang > 28) & (ang < 72 + 3 * np.sin(yy * .9)))
    a[aro] = np.array(pedra)[((ang // 11).astype(int) * 3) % 4][aro] + 8
    a[aro & (np.abs(ang % 11) < 1.1)] = cor("1a212b")
    a[aro & (r < 53.4)] = cor("161c26")
    a[aro & (r > 65.6)] = cor("6e7f88")
    # Pilares do arco, com capitel e base
    for x0 in (93, 212):
        alvenaria((xx >= x0) & (xx < x0 + 15) & (yy >= 246) & (yy < chao + 4), 8)
        for y0, y1, e in ((242, 248, 3), (chao - 4, chao + 6, 4)):
            faixa = (xx >= x0 - e) & (xx < x0 + 15 + e) & (yy >= y0) & (yy < y1)
            a[faixa] = cor("4b5965")
            a[faixa & (yy == y0)] = cor("7f9098")
            a[faixa & (yy == y1 - 1)] = cor("161c26")

    # Árvore seca atrás do muro da direita
    def galho(x, y, ang, comp, esp):
        for i in range(int(comp)):
            ang += rng.normal(0, 3.2)
            x += math.sin(math.radians(ang))
            y -= math.cos(math.radians(ang))
            e = esp * (1 - .45 * i / comp)
            x0, x1 = int(round(x - e)), int(round(x + e))
            for px in range(max(0, x0), min(W, x1 + 1)):
                if 0 <= y < H:
                    a[int(y), px] = cor("3c3a3f") if px == x0 and e > 1 else cor("1c1f28")
        if esp > .7:
            for _ in range(3 if esp > 2 else 2):
                galho(x, y, ang + rng.uniform(-48, 48), comp * rng.uniform(.55, .8), esp * .55)

    galho(250, chao, -6, 74, 6)

    # Chão de lajes, com mato nas juntas
    terra = [cor(c) for c in ("4c5654", "424c4d", "374145", "2b343b", "202830", "171d26", "11151d", "0d1018")]
    a[chao:] = degrade(terra, W, H - chao, .8)
    a[chao:chao + 2] = cor("65706a")
    y, passo, l = chao + 8, 9, 0
    while y < H:
        a[y] = (a[y] * .66).astype(np.uint8)
        for px in range(-30 + (l % 2) * 17, W + 30, 34):
            k = int(160 + (px - 160) * (1 + l * .16))
            if 0 <= k < W:
                a[max(y - passo, chao + 2):y, k] = (a[max(y - passo, chao + 2):y, k] * .7).astype(np.uint8)
        passo += 3
        y += passo
        l += 1

    def mato(px, py, n=5):
        for _ in range(n):
            bx, alt = px + rng.integers(-4, 5), rng.integers(2, 7)
            inc = rng.uniform(-.5, .5)
            for i in range(alt):
                gx = int(bx + inc * i)
                if 0 <= gx < W:
                    a[py - i, gx] = musgo[min(2, i // 2)]

    # Era no muro e nos pilares
    for px, y0, comp in ((97, 250, 40), (103, 249, 24), (216, 250, 52), (222, 250, 30),
                         (62, 236, 34), (270, 254, 30), (12, 226, 44), (304, 218, 50)):
        gx = px
        for i in range(comp):
            gx += rng.integers(-1, 2)
            for e in range(-1, 2):
                if 0 <= gx + e < W and rng.random() < .75 - .5 * i / comp:
                    a[y0 + i, gx + e] = musgo[rng.integers(0, 3)]
    for px in (4, 18, 50, 66, 84, 114, 206, 236, 254, 274, 306, 314):
        mato(px, chao + rng.integers(1, 5), 7)
    for px, py in ((72, 366), (130, 356), (196, 358), (244, 372), (262, 356), (40, 372), (290, 380)):
        mato(px, py, 4)
    # Coluna tombada e pedras à direita, com o escudo apoiado
    pedregulho(a, 238, 364, 13, 8)
    pedregulho(a, 224, 369, 7, 5)
    pedregulho(a, 253, 370, 8, 5)
    luz = LUZ_DO_SOL[m]
    vazio = (a == VAZIO).all(-1)
    a = ilumina(a, luz)
    a[vazio] = ceu_pronto[vazio]
    t = Tela(24, 32)
    t.poligono([(3, 3), (20, 5), (20, 17), (11, 28), (2, 16)], OURO, .4)
    t.poligono([(5, 5), (18, 7), (18, 16), (11, 25), (4, 15)], CAPA, .4)
    t.membro((11, 8), (11, 20), 1, 1, OURO)
    t.membro((7, 12), (15, 13), 1, 1, OURO)
    img = Image.fromarray(a)
    esc = t.fecha()
    img.paste(esc, (207, 346), esc)
    a = np.array(img)

    a = roda_de_fogo(a, rng, luz)
    solido = (yy >= chao) | muro | aro | ((np.abs(xx - 100) < 12) & (yy > 242))
    luz_quente(a, solido, forca=FORCA_DO_FOGO[m])
    return com_topo(a, ceu[0], rng if m == NOITE else None)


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
    salva_momentos(cenario, "cenario.png")
    tocha()
    folha(fogueira(), "fogueira.png")
    salva_momentos(ruinas, "refugio_ruinas.png")
    import arte_heroi
    import arte_monstros
    import arte_refugios
    import arte_rotina
    arte_heroi.gerar()
    arte_monstros.gerar()
    arte_rotina.gerar()
    arte_refugios.gerar()
    icone()
