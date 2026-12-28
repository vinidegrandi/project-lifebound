"""O Carcereiro, o chefe da última sala da masmorra: capuz de couro, máscara de grade e
uma chave do tamanho de um machado. É maior que os outros monstros, mas a folha
tem os mesmos 23 quadros deles.
"""
import math

from gerar_arte import ACO, ACO_ESCURO, CONTORNO, COURO, FERRO, OURO, Tela, anda, cor, folha, tomba

L, A = 192, 132
X, Y = 72, 112  # ponto do chão sob ele, sem a margem
PELE = [cor(c) for c in ("4a3448", "7d5a66", "ad8480", "d8b49c")]
PELE_ESCURA = [cor(c) for c in ("32243a", "573f50", "7d5a66", "9c7674")]
CAPUZ = [cor(c) for c in ("1a1426", "2b2138", "42334f", "5f4b6b")]
AVENTAL = [cor(c) for c in ("2a1a1e", "4a2d2a", "6e4636", "946549")]
CALCA = [cor(c) for c in ("1c1a30", "2c2a48", "403d62", "5b5882")]
BRASA = [cor(c) for c in ("8a2a1a", "d6503f", "f2ab5c", "fff0b0")]


def chave(t, m, ang):
    """A mão em `m`; a argola fica atrás dela e os dentes, na ponta."""
    fim, ponta = anda(m, ang + 180, 15), anda(m, ang, 37)
    t.membro(fim, ponta, 2.4, 2.4, ACO)
    # A argola, com três furos
    aro = anda(fim, ang + 180, 6)
    t.elipse(aro, 8.6, 8.6, ACO)
    t.elipse(aro, 5, 5, ACO_ESCURO)
    t.elipse(aro, 3.4, 3.4, [CONTORNO] * 4)
    t.membro(anda(m, ang, 8), anda(m, ang, 10), 3.6, 3.6, OURO)
    # Os dentes ficam do lado que acerta o herói.
    for d, n in ((24, 11), (30, 7), (36, 12)):
        o = anda(m, ang, d)
        t.membro(o, anda(o, ang + 90, n), 2.7, 2.7, ACO)
    t.elipse(ponta, 3.4, 3.4, ACO)


def carcereiro(quadril=(X, 82), tronco=0, perna_f=(-14, 2), perna_t=(16, 2), braco_f=(-28, -70),
               braco_t=(34, 4), arma=-168, raiva=0, balanco=0, gira=0, some=0):
    """Virado para a esquerda. Ângulos: negativo = para a frente dele."""
    t = Tela(L, A, 24, 14)
    q = quadril
    peito = anda(q, 180 + tronco, 28)
    ombro_f = (peito[0] + 11, peito[1] - 4)
    ombro_t = (peito[0] - 15, peito[1] - 5)
    cab = (peito[0] - 8 - tronco * .12, peito[1] - 17)

    def perna(o, p, rampa):
        j = anda(o, p[0], 14)
        pe = anda(j, p[1], 13)
        t.membro(j, pe, 6, 5, COURO)
        t.membro((pe[0] + 2, pe[1] + 1), (pe[0] - 7, pe[1] + 2), 4.2, 3.4, COURO)
        t.membro((j[0] - 1, j[1] + 3), (j[0] - 1, j[1] + 4), 6.6, 6.4, FERRO)
        t.membro(o, j, 9.4, 7.4, rampa)

    def braco(o, p, rampa):
        c = anda(o, p[0], 17)
        m = anda(c, p[1], 17)
        t.membro(o, c, 8.4, 7.4, rampa)
        t.membro(c, m, 7.2, 5.2, rampa)
        return c, m

    # Braço de trás, com a corrente enrolada
    c, m = braco(ombro_t, braco_t, PELE_ESCURA)
    for k in (.25, .5, .75):
        p = (c[0] + (m[0] - c[0]) * k, c[1] + (m[1] - c[1]) * k)
        t.membro(anda(p, braco_t[1] + 80, 6.4), anda(p, braco_t[1] - 80, 6.4), 1.5, 1.5, ACO_ESCURO)
    t.elipse(m, 5.4, 5.4, PELE_ESCURA)
    for i in range(4):
        x, y = m[0] + math.sin(balanco + i * .5) * i * .8, m[1] + 6 + i * 5
        t.elipse((x, y), 2 if i % 2 else 2.8, 3, ACO_ESCURO)

    perna((q[0] - 8, q[1]), perna_f, CALCA)
    perna((q[0] + 9, q[1]), perna_t, CALCA)
    # Barriga enorme, coberta pelo avental
    t.elipse((q[0] - 1, q[1] - 10), 20, 17, PELE)
    t.elipse(peito, 21, 15, PELE)
    alto = (peito[0] - 7, peito[1] - 3)
    t.poligono([(alto[0] - 10, alto[1]), (alto[0] + 9, alto[1]), (q[0] + 9, q[1] - 8), (q[0] + 8, q[1] + 15),
                (q[0] - 5, q[1] + 18), (q[0] - 18, q[1] + 13), (q[0] - 20, q[1] - 9)], AVENTAL, .4)
    t.poligono([(alto[0] + 1, alto[1] + 2), (alto[0] + 8, alto[1] + 2), (q[0] + 8, q[1] - 8), (q[0] + 7, q[1] + 13),
                (q[0] + 1, q[1] + 15)], AVENTAL, 0)
    for dx, dy in ((-13, 6), (-10, 9), (-12, 10), (-6, 4), (-15, 1)):  # manchas velhas
        t.ponto(q[0] + dx, q[1] + dy, AVENTAL[0])
    for lado in (-1, 1):
        t.membro((alto[0] + 9 * lado, alto[1]), (alto[0] + 13 * lado, alto[1] - 10), 1.6, 1.6, COURO)
    # Cinto e o molho de chaves
    t.membro((q[0] - 19, q[1] - 2), (q[0] + 18, q[1] - 3), 2.8, 2.8, COURO)
    t.elipse((q[0] - 9, q[1] - 2), 4.6, 4.2, OURO)
    t.elipse((q[0] - 9, q[1] - 2), 2, 1.8, [CONTORNO] * 4)
    aro = (q[0] + 9, q[1] + 3)
    t.elipse(aro, 4.4, 4.4, OURO)
    t.elipse(aro, 2.4, 2.4, [CONTORNO] * 4)
    for i, (a, n) in enumerate(((-24, 11), (4, 13), (30, 10))):
        a += math.sin(balanco + i) * 9
        fim = anda(aro, a, n)
        t.membro(anda(aro, a, 4), fim, 1.1, 1.1, OURO)
        t.membro(fim, anda(fim, a - 90, 2.6), 1.1, 1.1, OURO)
    # Capuz de carrasco, que cai sobre os ombros
    t.membro((peito[0] - 15, peito[1] - 8), (peito[0] + 13, peito[1] - 8), 6.6, 7, CAPUZ)
    t.elipse((cab[0] + 1, cab[1]), 12.6, 13, CAPUZ)
    t.membro((cab[0] + 6, cab[1] - 8), (cab[0] + 16, cab[1] - 5 + math.sin(balanco)), 5, 1.4, CAPUZ)
    # A máscara de ferro, com a brasa dos olhos atrás da grade
    t.poligono([(cab[0] - 11, cab[1] - 7), (cab[0] + 4, cab[1] - 7), (cab[0] + 5, cab[1] + 5), (cab[0] - 3, cab[1] + 13),
                (cab[0] - 10, cab[1] + 6)], FERRO, .6)
    t.poligono([(cab[0] - 9.5, cab[1] - 4), (cab[0] + 2.5, cab[1] - 4), (cab[0] + 2.5, cab[1] + 1), (cab[0] - 9.5, cab[1] + 1)],
               [CONTORNO] * 4)
    olho = BRASA[3] if raiva else BRASA[2]
    for x in (-8, -1):
        for d in range(2):
            t.ponto(cab[0] + x + d, cab[1] - 2, olho)
            t.ponto(cab[0] + x + d, cab[1] - 1, BRASA[2] if raiva else BRASA[1])
            if raiva:
                t.ponto(cab[0] + x + d, cab[1] - 3, BRASA[1])
    for x in (-9, -5, -3, 1):  # as barras da grade
        for y in range(-4, 2):
            t.ponto(cab[0] + x, cab[1] + y, FERRO[2])
    for x in (-7, -5, -3, -1):  # os furos da boca
        for y in (5, 7):
            t.ponto(cab[0] + x, cab[1] + y, CONTORNO)
    # Braço da frente e a chave
    c = anda(ombro_f, braco_f[0], 17)
    m = anda(c, braco_f[1], 17)
    chave(t, m, arma)
    braco(ombro_f, braco_f, PELE)
    t.membro(anda(c, braco_f[1], 9), anda(c, braco_f[1], 12), 6.6, 6, FERRO)
    t.elipse(m, 5.8, 5.8, PELE)
    t.elipse(ombro_f, 8.6, 6.6, CAPUZ)
    return tomba(t.fecha(), (q[0] + 26, 82), gira, some, chao=128)


def quadros():
    q = []
    for i in range(4):  # 0-3 parado
        s = math.sin(i / 4 * math.tau)
        q.append(carcereiro(quadril=(X, 82 + .7 * s), tronco=2 + s, braco_f=(-50 - 2 * s, -92), braco_t=(30 + 2 * s, 2),
                            arma=-176 + 2 * s, balanco=s))
    for i in range(6):  # 4-9 andando
        f = i / 6 * math.tau
        a = math.sin(f)
        q.append(carcereiro(quadril=(X, 82 - 1.6 * abs(math.cos(f))), tronco=6,
                            perna_f=(22 * a - 4, 22 * a + 6 + 14 * max(0, -math.cos(f))),
                            perna_t=(-22 * a - 4, -22 * a + 6 + 14 * max(0, math.cos(f))),
                            braco_f=(-46 + 6 * a, -90), braco_t=(26 - 14 * a, 0), arma=-172, balanco=a * 2))
    # 10-15 ataque: a chave desce de trás da cabeça até o chão
    q.append(carcereiro(quadril=(X + 3, 82), tronco=-7, braco_f=(-100, -150), braco_t=(40, 20), arma=150, raiva=1))
    q.append(carcereiro(quadril=(X + 5, 82), tronco=-13, braco_f=(-150, 172), braco_t=(50, 30), arma=112, raiva=1, balanco=2))
    q.append(carcereiro(quadril=(X - 5, 84), tronco=18, perna_f=(-38, 0), perna_t=(26, 28), braco_f=(-78, -84),
                        braco_t=(20, -10), arma=-82, raiva=1, balanco=-2))
    q.append(carcereiro(quadril=(X - 6, 85), tronco=25, perna_f=(-42, 0), perna_t=(30, 32), braco_f=(-50, -56),
                        braco_t=(30, 10), arma=-62, raiva=1, balanco=-3))
    q.append(carcereiro(quadril=(X - 5, 84), tronco=19, perna_f=(-36, 0), perna_t=(26, 26), braco_f=(-42, -54),
                        braco_t=(26, 0), arma=-68, raiva=1, balanco=-1))
    q.append(carcereiro(quadril=(X - 2, 83), tronco=8, perna_f=(-22, 0), perna_t=(20, 12), braco_f=(-46, -76),
                        braco_t=(28, 0), arma=-130))
    # 16-17 leva golpe
    q.append(carcereiro(quadril=(X + 5, 83), tronco=-14, braco_f=(-20, -84), braco_t=(60, 40), arma=-140, balanco=3))
    q.append(carcereiro(quadril=(X + 3, 82), tronco=-7, braco_f=(-36, -88), braco_t=(44, 20), arma=-158, balanco=2))
    # 18-22 cai e some
    for g, s in ((12, 0), (40, 0), (78, 0), (82, .45), (82, .8)):
        q.append(carcereiro(tronco=-12, braco_f=(20, -20), braco_t=(60, 30), arma=-176, balanco=3, gira=g, some=s))
    return q


def gerar():
    folha(quadros(), "carcereiro.png")
