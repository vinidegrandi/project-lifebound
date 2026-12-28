"""O Condenado, o chefe do meio da masmorra: um gigante magro que quebrou metade
da canga e usa como arma a bola de ferro que o prendia. Tem o tamanho e os mesmos
23 quadros do Carcereiro, que o deixou aqui.
"""
import math

from gerar_arte import ACO, ACO_ESCURO, CONTORNO, FERRO, Tela, anda, cor, folha, tomba

L, A = 192, 132
X, Y = 74, 112  # ponto do chão sob ele, sem a margem
RAIO = 10.5  # da bola
PELE = [cor(c) for c in ("2f3040", "5a6068", "8e978f", "c9ccb0")]
PELE_ESCURA = [cor(c) for c in ("232433", "40444f", "656d6e", "868e85")]
TRAPO = [cor(c) for c in ("2a1c1c", "4f3529", "7a5638", "a47d50")]
TRAPO_ESCURO = [cor(c) for c in ("1f1519", "382521", "553a2b", "70523a")]
MADEIRA = [cor(c) for c in ("2c1a16", "583322", "8a5830", "bd8a50")]
CABELO = [cor(c) for c in ("33303f", "615d69", "9a958f", "d6cfb8")]
OLHO = [cor(c) for c in ("8a2a1a", "f2ab5c", "fff0b0")]


def corrente(t, a, b, folga=0):
    """Elos de `a` até `b`, que pesam para baixo quando sobra corrente."""
    n = max(3, round(math.hypot(b[0] - a[0], b[1] - a[1]) / 4))
    for i in range(1, n):
        k = i / n
        p = (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k + folga * 4 * k * (1 - k))
        t.elipse(p, 2.8 if i % 2 else 1.9, 1.9 if i % 2 else 2.8, ACO if i % 2 else ACO_ESCURO)


def bola(t, c):
    t.elipse(c, RAIO, RAIO, FERRO)
    t.membro((c[0] - RAIO + 2, c[1] + 2), (c[0] + RAIO - 2, c[1] + 2), 1.8, 1.8, ACO_ESCURO)
    for dx in (-5, 0, 5):
        t.ponto(c[0] + dx, c[1] + 2, ACO[3])
    t.membro((c[0] - 4, c[1] - 5), (c[0] - 3, c[1] - 6), 1.4, 1.4, ACO)


def condenado(quadril=(X, 77), tronco=14, perna_f=(-18, 6), perna_t=(16, 10), braco_f=(-30, -14),
              peso=(X - 38, Y - RAIO), folga=0, cabeca=0, raiva=0, balanco=0, gira=0, some=0):
    """Virado para a esquerda. Ângulos: negativo = para a frente dele. `peso` é o
    lugar da bola."""
    t = Tela(L, A, 24, 14)
    q = quadril
    peito = anda(q, 180 + tronco, 32)
    pescoco = anda(peito, 180 + tronco + 16, 9)
    cab = (pescoco[0] - 7 - cabeca * .1, pescoco[1] - 7 + cabeca * .5)
    inclina = math.radians(-10 + tronco * .5)

    def canga(d, alto=0):
        """Um ponto da tábua, a `d` do pescoço."""
        return (pescoco[0] + d * math.cos(inclina) + alto * math.sin(inclina),
                pescoco[1] + 2 - d * math.sin(inclina) + alto * math.cos(inclina))

    def perna(o, p, pele, pano):
        j = anda(o, p[0], 18)
        pe = anda(j, p[1], 17)
        t.membro((pe[0] + 2, pe[1] - 1), (pe[0] - 8, pe[1] + 1), 3.4, 2.4, pele)
        t.membro(j, pe, 4.4, 3, pele)
        t.membro(anda(j, p[1], 12), anda(j, p[1], 14), 4.6, 4.6, ACO_ESCURO)
        t.membro(o, j, 6.6, 4.8, pele)
        t.membro(o, anda(o, p[0], 11), 7.6, 6.6, pano)

    # O braço de trás ainda está preso na canga.
    ombro_t, mao_t = (peito[0] + 11, peito[1] - 1), canga(25, -1)
    cotovelo = (max(ombro_t[0], mao_t[0]) + 8, max(ombro_t[1], mao_t[1]) + 13)
    t.membro(ombro_t, cotovelo, 5, 3.8, PELE_ESCURA)
    t.membro(cotovelo, mao_t, 3.8, 3, PELE_ESCURA)

    perna((q[0] + 6, q[1]), perna_t, PELE_ESCURA, TRAPO_ESCURO)
    perna((q[0] - 5, q[1]), perna_f, PELE, TRAPO)
    # Barriga funda e costelas à mostra
    t.membro(q, anda(q, 180 + tronco, 14), 8.6, 7.4, PELE)
    t.membro(anda(q, 180 + tronco, 20), peito, 11.5, 13.5, PELE)
    for i in range(4):
        c = anda(q, 180 + tronco, 16 + i * 5)
        for d in range(8 - i % 2):
            t.ponto(c[0] - 9 + d, c[1] + 2 - d * .35, PELE[1])
    # Um pano na cintura e outro que sobrou em um ombro
    t.membro((q[0] - 8, q[1] - 3), (q[0] + 8, q[1] - 4), 4, 4, TRAPO)
    for i, (dx, n) in enumerate(((-9, 13), (-4, 18), (1, 14), (6, 19), (10, 12))):
        v = math.sin(balanco + i) * 1.6
        t.poligono([(q[0] + dx - 4, q[1] - 2), (q[0] + dx + 4, q[1] - 2), (q[0] + dx + 1 + v, q[1] + n)],
                   TRAPO if i % 2 else TRAPO_ESCURO, .3 if i % 2 else .1)
    t.poligono([(peito[0] + 2, peito[1] - 12), (peito[0] + 14, peito[1] - 7), (q[0] + 11, q[1] - 4), (q[0] + 4, q[1] - 4),
                (peito[0] + 5, peito[1] + 9)], TRAPO, .2)

    # A canga: inteira para trás e quebrada na frente
    lascas = [canga(-18, -6), canga(-25, -3), canga(-19, -1), canga(-28, 2), canga(-20, 4), canga(-23, 6)]
    t.poligono([canga(31, -6), canga(31, 6), *reversed(lascas)], MADEIRA, .45)
    t.poligono([canga(31, 3), canga(31, 6), canga(-22, 6), canga(-20, 4)], MADEIRA, -.2)
    for a, b in ((-10, 9), (3, 27)):
        for d in range(b - a):
            t.ponto(*canga(a + d, -2 if a < 0 else 1), MADEIRA[1])
    for d in (16, 30):
        t.membro(canga(d, -6), canga(d, 6), 1.5, 1.5, FERRO)
    t.elipse(mao_t, 5, 4.4, [CONTORNO] * 4)
    t.elipse((mao_t[0] - .5, mao_t[1] - 1), 4, 3.6, PELE_ESCURA)
    for i in range(3):
        t.membro((mao_t[0] - 3 + i * 2.6, mao_t[1] - 2), (mao_t[0] - 4 + i * 2.8, mao_t[1] + 4 + raiva), 1.2, 1, PELE)

    # Cabelo comprido, que cai sobre a canga
    for i in range(4):
        v = math.sin(balanco + i * .8) * 2
        t.membro((cab[0] + 4 + i, cab[1] - 4 + i), (cab[0] + 6 + i * 2.8 + v, cab[1] + 24 - i * 3 + (i % 2) * 3), 3.6, 1.1, CABELO)
    # A cabeça sai por cima da tábua, com a barba caída sobre ela.
    t.elipse(cab, 8, 9, PELE)
    t.membro((cab[0] - 6, cab[1] + 1), (cab[0] - 9, cab[1] + 3), 1.8, 1.3, PELE)
    t.elipse((cab[0] + 3, cab[1] - 4), 7.4, 7, CABELO)
    t.membro((cab[0] - 5, cab[1] - 7), (cab[0] + 2, cab[1] - 8), 2.4, 3, CABELO)
    for i, (dx, n) in enumerate(((-6, 15), (-2, 21), (2, 16))):
        v = math.sin(balanco + i) * 1.5
        t.membro((cab[0] + dx, cab[1] + 6), (cab[0] + dx - 1 + v, cab[1] + n), 3.2, 1, CABELO)
    # Olhos fundos e a boca
    for x in (-6, -2):
        t.elipse((cab[0] + x, cab[1] - .5), 1.9, 1.9, [CONTORNO] * 4)
        t.ponto(cab[0] + x, cab[1] - 1, OLHO[2 if raiva else 1])
        if raiva:
            t.ponto(cab[0] + x - 1, cab[1] - 1, OLHO[1])
    t.membro((cab[0] - 6, cab[1] + 6), (cab[0] - 3, cab[1] + 6 + raiva), 1.2, 1.2 + raiva * .6, [CONTORNO] * 4)

    # O braço livre, a corrente e a bola
    ombro_f = (peito[0] - 8, peito[1] + 1)
    c = anda(ombro_f, braco_f[0], 19)
    m = anda(c, braco_f[1], 19)
    corrente(t, m, peso, folga)
    bola(t, peso)
    t.membro(ombro_f, c, 5.8, 4.4, PELE)
    t.membro(c, m, 4.4, 3.4, PELE)
    t.membro(anda(c, braco_f[1], 12), anda(c, braco_f[1], 15), 4.8, 4.8, ACO)
    t.elipse(m, 4.4, 4.2, PELE)
    return tomba(t.fecha(), (q[0] + 26, 80), gira, some, chao=128)


def quadros():
    q = []
    chao = Y - RAIO
    for i in range(4):  # 0-3 parado, ofegante
        s = math.sin(i / 4 * math.tau)
        q.append(condenado(quadril=(X, 77 + .7 * s), tronco=15 + 1.6 * s, braco_f=(-30 - 2 * s, -12), cabeca=s, balanco=s))
    for i in range(6):  # 4-9 andando, com a bola arrastada atrás dele
        f = i / 6 * math.tau
        a = math.sin(f)
        q.append(condenado(quadril=(X, 77 - 1.6 * abs(math.cos(f))), tronco=20,
                           perna_f=(24 * a - 6, 24 * a + 8 + 16 * max(0, -math.cos(f))),
                           perna_t=(-24 * a - 6, -24 * a + 8 + 16 * max(0, math.cos(f))),
                           braco_f=(14 + 5 * a, 34), peso=(X + 50 + 2 * a, chao), balanco=a * 2))
    # 10-15 ataque: a bola dá a volta por cima da cabeça e cai na frente
    q.append(condenado(quadril=(X + 3, 77), tronco=2, braco_f=(40, 70), peso=(X + 56, 62), raiva=1, balanco=1))
    q.append(condenado(quadril=(X + 5, 77), tronco=-6, braco_f=(-160, 160), peso=(X + 40, 8), raiva=1, balanco=2))
    q.append(condenado(quadril=(X - 4, 79), tronco=20, perna_f=(-40, 2), perna_t=(30, 26), braco_f=(-122, -92),
                       peso=(X - 73, 66), folga=-3, raiva=1, balanco=-2))
    q.append(condenado(quadril=(X - 6, 81), tronco=34, perna_f=(-46, 2), perna_t=(34, 34), braco_f=(-70, -50),
                       peso=(X - 72, chao), folga=-3, cabeca=3, raiva=1, balanco=-3))
    q.append(condenado(quadril=(X - 5, 80), tronco=30, perna_f=(-42, 2), perna_t=(30, 30), braco_f=(-62, -40),
                       peso=(X - 71, chao), folga=2, cabeca=2, raiva=1, balanco=-1))
    q.append(condenado(quadril=(X - 2, 78), tronco=21, perna_f=(-26, 4), perna_t=(22, 18), braco_f=(-44, -24),
                       peso=(X - 54, chao), folga=2))
    # 16-17 leva golpe
    q.append(condenado(quadril=(X + 5, 78), tronco=-8, braco_f=(-54, -70), peso=(X - 30, chao - 4), cabeca=-6, balanco=3))
    q.append(condenado(quadril=(X + 3, 77), tronco=3, braco_f=(-40, -36), peso=(X - 34, chao), cabeca=-2, balanco=2))
    # 18-22 cai e some
    for g, s in ((12, 0), (40, 0), (78, 0), (82, .45), (82, .8)):
        q.append(condenado(tronco=-6, braco_f=(-20, 10), peso=(X - 22, chao - 6), balanco=3, gira=g, some=s))
    return q


def gerar():
    folha(quadros(), "condenado.png")
