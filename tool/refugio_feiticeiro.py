"""Refúgios do feiticeiro: da biblioteca ao alto da torre arcana."""
from refugio_base import *

ESTANTE = rampa("1c1218", "3a2420", "5e3a2a", "8a5a3a")
FOGO_AZUL = (1.25, 1.7, 2.15)
FOGO_ROXO = (1.8, 1.25, 2.1)


def estante(a, x0, x1, y0, y1, rng, passo=20, falhas=.12):
    """Estante cheia, do chão ao alto."""
    m = caixa(x0, y0, x1, y1)
    a[m] = ESTANTE[0]
    for y in range(y1, y0, -passo):
        livros(a, x0 + 3, x1 - 3, y, rng, (9, passo - 3), falhas)
        a[max(y0, y - passo):max(y0, y - passo) + 3, x0:x1] = ESTANTE[0]
        a[y:y + 2, x0:x1] = ESTANTE[2]
        a[y, x0:x1] = ESTANTE[3]
    for x in (x0, x1 - 4):
        a[y0:y1, x:x + 4] = ESTANTE[1]
        a[y0:y1, x] = ESTANTE[3]
        a[y0:y1, x + 3] = ESTANTE[0]


def globo(t, r):
    t.membro((13, 24), (13, 31), 1.4, 1.4, BRONZE)
    t.membro((7, 32), (19, 32), 1.6, 1.6, BRONZE)
    t.elipse((13, 13), 10, 10, AZUL)
    t.elipse((9, 10), 4, 3.4, VERDE)
    t.elipse((16, 17), 4, 3, VERDE)
    for i in range(18):
        ang = -1.9 + i * .21
        t.ponto(13 + 11.4 * math.cos(ang), 13 + 11.4 * math.sin(ang), BRONZE[3])


def biblioteca(m):
    """Uma sala de estudos com livros até o teto."""
    rng = np.random.default_rng(51)
    a = np.zeros((H, W, 3), np.uint8)
    alvenaria(a, np.ones((H, W), bool), rampa("241c24", "3a2e36", "52444a", "6e5e60"), 20, 10, 0, 3)
    estante(a, 0, 56, 96, CHAO, rng)
    estante(a, 206, 262, 96, CHAO, rng)
    estante(a, 262, W, 96, CHAO, rng)
    estante(a, 56, 146, 96, 248, rng)
    estante(a, 146, 206, 96, 176, rng)
    escurece_o_alto(a, 226, .72)
    a = ilumina(a, LUZ_INTERNA[m])
    # Janela em arco, funda na parede
    fora = ceu(m, {AMANHECER: (170, 262), DIA: (184, 226), ENTARDECER: (182, 260), NOITE: (178, 236)}, raio=12,
               tufos=((168, 262, 34), (190, 250, 26)), faixas=False)
    serra(fora, 300, 34, 1.7, {AMANHECER: "a78aa8", DIA: "86b0c8", ENTARDECER: "8a4a62", NOITE: "2b4a6c"}[m], 40)
    serra(fora, 306, 22, 2.6, {AMANHECER: "7e6d92", DIA: "5f958c", ENTARDECER: "643a58", NOITE: "1c3350"}[m], 10)
    vao = ogiva(176, 21, 222, 296)
    moldura(a, vao, 5, "6b5a5c", "9a8886", "2e242a")
    a[vao] = fora[vao]
    dx, dy = np.abs(xx - 176), yy - 222
    a[vao & (((dy + dx) % 14 == 0) | ((dy - dx) % 14 == 0))] = cor("2a2230")
    retangulo(a, 148, 300, 204, 306, "6b412b", "a9744a", "2a1a18")
    inclina, tinta, forca = FEIXE[m]
    chao_em_perspectiva(a, ("6a4636", "583a30", "48302a", "382624", "2a1e1e", "1e1719", "151115", "0f0d12"), .6, 28)
    a[CHAO:CHAO + 3] = cor("1c1218")
    piso = yy >= CHAO + 3
    a[piso] = ilumina(a[piso], LUZ_INTERNA[m])
    # Lareira pequena, com o retrato de uma coruja
    a, boca = lareira(a, ilumina(rampa("2c2430", "4a3e4c", "6c5e6a", "90828a"), LUZ_INTERNA[m]), 38, 270, 25, 312)
    t = Tela(34, 40)
    t.poligono([(2, 2), (31, 2), (31, 37), (2, 37)], OURO, .4)
    t.poligono([(5, 5), (28, 5), (28, 34), (5, 34)], rampa("1c2436", "26344c", "34486a", "46608a"), .1)
    t.elipse((16, 23), 7, 9, COURO)
    t.elipse((16, 13), 6.4, 5.4, COURO)
    for x in (13, 19):
        t.elipse((x, 13), 2.4, 2.4, OURO)
        t.ponto(x, 13, CONTORNO)
    t.ponto(16, 16, OURO[3])
    t.membro((8, 32), (25, 32), 1, 1, MADEIRA)
    retangulo(a, 78, 214, 132, 262, "3a2420", "8a5a3a", "1c1218")
    a = cola(a, t, 88, 218)
    for x in (70, 138):
        a = poe(a, 10, 18, x, 261, vela)
        brilho(a, x, 249, 15)
    # Escada da biblioteca, encostada na estante da direita
    for lado in (0, 16):
        for y in range(196, CHAO + 8):
            x = 232 + lado + (y - 196) // 14
            a[y, x:x + 3] = [MADEIRA_CLARA[3], MADEIRA_CLARA[2], MADEIRA_CLARA[0]]
    for y in range(206, CHAO + 4, 14):
        x = 234 + (y - 196) // 14
        a[y:y + 2, x:x + 16] = MADEIRA_CLARA[2]
        a[y + 2, x:x + 16] = MADEIRA_CLARA[0]

    tapete(a, 170, 378, 62, 14, "dca03f", "24477a", "2f5f9a")
    feixe(a, 158, 194, 222, 306, inclina, tinta, forca)
    # Livros que não couberam nas estantes, e o globo
    a = poe(a, 26, 30, 214, 360, pilha_de_livros(6, 5))
    a = poe(a, 26, 42, 48, 364, pilha_de_livros(9, 8))
    a = poe(a, 10, 18, 48, 326, vela)
    brilho(a, 48, 314, 18)
    a = poe(a, 26, 22, 68, 372, pilha_de_livros(4, 12))
    a = poe(a, 28, 36, 262, 366, globo)
    a = poe(a, 26, 26, 240, 376, pilha_de_livros(5, 21))
    aquece(a, NA_LAREIRA, m, ~vao & ~boca, 125)
    return com_topo(a, tuple(int(v) for v in a[0].mean(0) * .8))


def frasco(tons, forma=0):
    def desenha(t, r):
        t.membro((7, 3), (7, 8), 1.5, 1.5, rampa("3a5060", "5a7888", "8ab0bc", "d8f0f4"))
        if forma == 0:
            t.elipse((7, 14), 5.4, 5.4, tons)
        elif forma == 1:
            t.poligono([(5, 7), (10, 7), (14, 19), (1, 19)], tons, .4)
        else:
            t.membro((7, 9), (7, 17), 3, 3, tons)
        t.ponto(5, 12, cor("ffffff"))
        t.membro((6, 2), (8, 2), 1.2, 1.2, COURO)
    return desenha


BRILHANTES = [rampa("1c5a3a", "2f9a56", "6be07a", "d0ffc0"), rampa("5a1c5a", "a03aa0", "e070d8", "ffd0f8"),
              rampa("1c3f7a", "2f7ac8", "6ac0f0", "d0f4ff"), rampa("7a3a10", "c87420", "ffb84a", "fff0b0"),
              rampa("6a1626", "b02c3a", "f0605a", "ffc0b0")]


def laboratorio(m):
    """Laboratório de alquimia, debaixo de abóbadas."""
    rng = np.random.default_rng(61)
    a = np.zeros((H, W, 3), np.uint8)
    tijolo = rampa("16201f", "263836", "3a5450", "587a70")
    alvenaria(a, np.ones((H, W), bool), tijolo, 20, 10, -.04, 6)
    # Abóbadas com nervuras
    for cx in (60, 172, 284):
        r = np.hypot(xx - cx, (yy - 210) * .9)
        a[(r < 48) & (yy < 210) | (np.abs(xx - cx) < 48) & (yy >= 210)] = (
            a[(r < 48) & (yy < 210) | (np.abs(xx - cx) < 48) & (yy >= 210)] * .82).astype(np.uint8)
        aro = (r > 48) & (r < 57) & (yy < 212)
        pinta(a, aro, tijolo, .7 + .2 * np.sin(np.arctan2(yy - 210, xx - cx) * 16), .3)
        a[aro & (r < 49.4)] = tijolo[0]
    for cx in (116, 228):
        col = (np.abs(xx - cx) < 8) & (yy >= 204)
        pinta(a, col, tijolo, .75 - (xx - cx + 8) / 16 * .6, .4)
        for y0, y1, e in ((200, 208, 11), (CHAO - 8, CHAO + 4, 11)):
            retangulo(a, cx - e, y0, cx + e, y1, "3a5450", "7a9a8c", "16201f")
    escurece_o_alto(a, 236, .7)
    a = ilumina(a, LUZ_INTERNA[m])
    # Vigia redonda de vidro grosso
    fora = ceu(m, {AMANHECER: (180, 252), DIA: (176, 236), ENTARDECER: (184, 250), NOITE: (176, 238)}, raio=11,
               tufos=((166, 256, 30),), faixas=False)
    vao = np.hypot(xx - 172, yy - 242) < 22
    moldura(a, vao, 4, "7a4a22", "e8b860", "3d2416")
    a[vao] = fora[vao]
    r, ang = np.hypot(xx - 172, yy - 242), np.degrees(np.arctan2(yy - 242, xx - 172)) % 60
    a[vao & ((np.abs(r - 9) < 1) | (r > 9) & (np.abs(ang - 30) < 30 / np.maximum(r, 1)))] = BRONZE[1]
    # Prateleiras de frascos que brilham
    for x0, x1, y in ((238, 300, 252), (238, 300, 284), (14, 66, 262)):
        retangulo(a, x0, y, x1, y + 4, "6b412b", "a9744a", "2a1a18")
        x = x0 + 8
        while x < x1 - 5:
            tons = BRILHANTES[int(rng.integers(0, 5))]
            a = poe(a, 16, 22, x, y, frasco(tons, int(rng.integers(0, 3))))
            c = np.array(tons[2]) / 255
            brilho(a, x, y - 8, 12, .55, tuple(1 + c * .7), tuple(c * 22))
            x += int(rng.integers(12, 17))
    # Ervas secando na viga
    retangulo(a, 0, 172, W, 180, "3a231c", "94633d", "1d1214")
    for x, tons, h in ((112, VERDE, 24), (126, ROXO, 20), (142, VERDE, 28), (204, CAPA, 20), (218, VERDE, 26)):
        a[180:186, x] = cor("a9744a")
        for i in range(h):
            l = 1.5 + 4 * math.sin(min(1, i / h * 1.2) * 2.4)
            for px in range(int(x - l), int(x + l) + 1):
                if rng.random() < .85:
                    a[186 + i, px] = tons[int(rng.integers(0, 4))]
    # Mesa com o destilador
    retangulo(a, 222, 318, 300, 324, "6b412b", "a9744a", "2a1a18")
    for x in (226, 290):
        retangulo(a, x, 324, x + 6, 356, "47291f", "6b412b", "1d1214")
    a = poe(a, 16, 22, 232, 318, frasco(BRILHANTES[1], 1))
    t = Tela(56, 40)
    vidro = rampa("3a5a66", "5f8a94", "9cc8cc", "e8ffff")
    t.elipse((12, 28), 9, 9, BRILHANTES[0])
    t.membro((12, 18), (14, 9), 3, 2, vidro)
    t.membro((14, 8), (40, 17), 1.8, 1.1, vidro)
    t.membro((40, 17), (43, 24), 1.1, .9, vidro)
    t.poligono([(38, 24), (48, 24), (52, 37), (34, 37)], BRILHANTES[3], .3)
    a = cola(a, t, 244, 280)
    brilho(a, 256, 308, 18, .5, (1.1, 1.5, 1.1), (6, 22, 8))
    a = poe(a, 26, 18, 262, 372, pilha_de_livros(3, 4))
    # Diagrama a giz na parede
    giz = cor("9ab0b8")
    r = np.hypot(xx - 60, yy - 222)
    d = np.abs(r - 18) < .7
    for g in (90, 210, 330):
        g2 = math.radians(g)
        nx, ny = math.cos(g2), math.sin(g2)
        d |= (np.abs((xx - 60) * nx + (yy - 222) * ny + 9) < .7) & (r < 18)
    a[d] = giz

    chao_em_perspectiva(a, ("5a5a50", "4b4c46", "3b3e3b", "2d3130", "212626", "181c1e", "111417", "0c0e12"), .66, 32)
    a[CHAO:CHAO + 2] = cor("7a9a8c")
    piso = yy >= CHAO + 2
    a[piso] = ilumina(a[piso], LUZ_INTERNA[m])
    # Pentagrama no chão, sob o caldeirão
    r = np.hypot(xx - 104, (yy - 376) * 3.4)
    a[(np.abs(r - 34) < 1.6)] = giz
    a = poe(a, 26, 30, 44, 366, pilha_de_livros(6, 9))
    a = poe(a, 20, 18, 44, 338, caveira)
    # O caldeirão, preso por correntes: a chama lambe o fundo dele
    a[172:312, 104] = CONTORNO
    a[172:312:4, 104] = FERRO[3]
    a = roda_de_fogo(a, rng)
    t = Tela(56, 44)
    t.membro((27, 2), (9, 14), .8, .8, FERRO)
    t.membro((27, 2), (45, 14), .8, .8, FERRO)
    t.elipse((27, 26), 20, 15, FERRO)
    t.membro((9, 15), (45, 15), 2.4, 2.4, FERRO)
    t.elipse((27, 14), 16, 2.6, BRILHANTES[0])
    for x, y, k in ((20, 12, 2.4), (30, 11, 3), (36, 13, 1.8)):
        t.elipse((x, y), k, k, BRILHANTES[0])
    a = cola(a, t, 77, 304)
    brilho(a, 104, 312, 40, .6, (1.05, 1.45, 1.1), (4, 22, 8))
    for i in range(6):  # vapor
        f = (np.hypot(xx - 104 - 6 * math.sin(i * 1.3), yy - 300 + i * 13) < 6 + i * 1.5) & (TRAMA < .5 - i * .07)
        a[f] = (a[f] * .6 + np.array(cor("7ae08a")) * .4).astype(np.uint8)
    aquece(a, FOGO, m, ~vao, 120)
    return com_topo(a, tuple(int(v) for v in a[0].mean(0) * .8))


def observatorio(m):
    """Cúpula aberta para o céu, com um telescópio de bronze."""
    a = np.zeros((H, W, 3), np.uint8)
    metal = rampa("141a30", "222c4a", "344468", "506490")
    # Gomos da cúpula, que se encontram no alto
    ang = np.degrees(np.arctan2(yy - 60, (xx - 160) * 1.0))
    gomo = ang % 12
    pinta(a, np.ones((H, W), bool), metal, .55 - gomo / 12 * .3, .5)
    a[gomo < 1.1] = metal[3]
    a[(gomo > 10.8)] = metal[0]
    for raio in (120, 190):
        d = np.hypot(xx - 160, yy - 60)
        aro = np.abs(d - raio) < 3
        a[aro & (yy < 256)] = BRONZE[1]
        a[(np.abs(d - raio + 2) < .8) & (yy < 256)] = BRONZE[3]
    a = ilumina(a, LUZ_INTERNA[m])
    # A fenda por onde se vê o céu
    fora = ceu(m, {AMANHECER: (166, 262), DIA: (170, 200), ENTARDECER: (178, 262), NOITE: (176, 214)}, raio=17,
               noite=("080b1c", "0c1230", "141c48", "202c62", "34427c", "4e5c94", "7078a8", "9a94b8"),
               tufos=((150, 250, 40), (196, 230, 34)), faixas=False)
    if m == NOITE:  # a Via Láctea e umas constelações
        rng = np.random.default_rng(2)
        for _ in range(420):
            k = rng.random()
            x, y = int(132 + 70 * k + rng.normal(0, 9)), int(290 - 190 * k + rng.normal(0, 8))
            if 0 <= x < W and 0 <= y < 290:
                fora[y, x] = [cor("6a6aa8"), cor("a8a0d8"), cor("fff4d0"), cor("8ac0e8")][int(rng.integers(0, 4))]
    vao = poligono([(142, 60), (182, 60), (212, 292), (134, 292)])
    moldura(a, vao, 5, "7a4a22", "e8b860", "3d2416")
    a[vao] = fora[vao]
    # Parede de baixo, com mapas do céu
    pedra = ilumina(rampa("241f38", "3a3454", "544c72", "786f98"), LUZ_INTERNA[m])
    muro = yy >= 286
    alvenaria(a, muro, pedra, 24, 12, 0, 4)
    faixa = caixa(0, 280, W, 288)
    a[faixa] = BRONZE[1]
    a[280] = BRONZE[3]
    a[287] = BRONZE[0]
    for x in range(6, W, 16):
        a[283:285, x:x + 2] = BRONZE[3]
    for x0, x1 in ((52, 82), (214, 250)):
        t = Tela(x1 - x0 + 4, 40)
        l = x1 - x0
        t.poligono([(2, 3), (l, 3), (l, 35), (2, 35)], rampa("12183a", "1c2654", "283670", "3a4a8c"), .1)
        t.membro((2, 3), (l, 3), 1.6, 1.6, BRONZE)
        t.membro((2, 36), (l, 36), 1.6, 1.6, BRONZE)
        pontos = ((.2, 12), (.4, 9), (.55, 17), (.8, 14), (.7, 27), (.35, 26))
        for (u, y), (u2, y2) in zip(pontos, pontos[1:]):
            for k in range(0, 12, 2):
                t.ponto(2 + l * (u + (u2 - u) * k / 12), y + (y2 - y) * k / 12, cor("6a7ac0"))
        for u, y in pontos:
            t.ponto(2 + l * u, y, cor("fff4d0"))
        a = cola(a, t, x0, 294)

    chao_em_perspectiva(a, ("4e4668", "423a5a", "35304c", "29253c", "1f1c2e", "171523", "11101a", "0c0c14"), .7, 40)
    a[CHAO:CHAO + 2] = cor("786f98")
    piso = yy >= CHAO + 2
    a[piso] = ilumina(a[piso], LUZ_INTERNA[m])
    # Rosa dos ventos no chão
    dx, dy = xx - 168, (yy - 382) * 3.2
    r = np.hypot(dx, dy)
    a[(np.abs(r - 62) < 2.4) | (np.abs(r - 54) < 1.4)] = BRONZE[2]
    for gira, alto, c in ((22.5, 34, BRONZE[1]), (0, 50, BRONZE[2])):
        pontas = []
        for i in range(16):
            g, k = math.radians(i * 22.5 + gira), 11 if i % 2 else alto if i % 4 == 0 else alto * .62
            pontas.append((168 + k * math.cos(g), 382 + k * math.sin(g) / 3.2))
        a[poligono(pontas)] = c
    # Telescópio, apontado para a fenda
    t = Tela(110, 150)
    for x in (52, 82):
        t.membro((67, 88), (x, 144), 2.4, 2, MADEIRA)
    t.membro((67, 88), (69, 146), 2.2, 1.8, MADEIRA)
    t.membro((56, 120), (79, 120), 1.2, 1.2, BRONZE)
    t.membro((92, 118), (76, 94), 4, 4, BRONZE)
    t.membro((76, 94), (50, 56), 7, 8, BRONZE)
    t.membro((50, 56), (26, 20), 9.4, 10.4, BRONZE)
    t.membro((21, 26), (34, 15), 3.6, 3.6, BRONZE)
    t.membro((44, 58), (59, 47), 2.6, 2.6, BRONZE)
    t.membro((70, 97), (81, 89), 2.4, 2.4, BRONZE)
    t.membro((93, 119), (96, 124), 2.6, 3, FERRO)
    t.elipse((67, 88), 5, 5, FERRO)
    a = cola(a, t, 184, 226)
    # Esfera armilar à esquerda
    t = Tela(44, 64)
    t.membro((21, 40), (21, 56), 1.8, 1.8, BRONZE)
    t.membro((12, 60), (30, 60), 2.6, 2.6, BRONZE)
    t.elipse((21, 22), 4.4, 4.4, OURO)
    for rx, ry, inc in ((18, 18, 0), (18, 6, .5), (7, 18, .3), (18, 6, -.6)):
        for i in range(90):
            g2 = i / 90 * math.tau
            x, y = rx * math.cos(g2), ry * math.sin(g2)
            t.ponto(21 + x * math.cos(inc) - y * math.sin(inc), 22 + x * math.sin(inc) + y * math.cos(inc),
                    BRONZE[3] if g2 > math.pi else BRONZE[2])
    a = cola(a, t, 38, 304)
    a = poe(a, 26, 26, 226, 376, pilha_de_livros(5, 15))
    a = braseiro(a, BRONZE, ("1c3f7a", "2f7ac8", "9ae0ff"))
    aquece(a, NO_BRASEIRO, m, ~vao, 125, tinta=FOGO_AZUL)
    return com_topo(a, tuple(int(v) for v in a[0].mean(0) * .8))


def torre(m):
    """O alto da torre, acima das nuvens."""
    a = ceu(m, {AMANHECER: (172, 262), DIA: (176, 212), ENTARDECER: (184, 260), NOITE: (170, 226)}, 420, raio=34,
            noite=("0c0820", "160e34", "24164c", "382264", "50327c", "6c4a90", "8c6aa0", "b494b0"),
            tufos=((120, 226, 40), (226, 246, 44)))
    # Mar de nuvens
    rng = np.random.default_rng(71)
    tons = {AMANHECER: ("c48aa8", "e8aeb0", "fcd4c0"), DIA: ("a8cce4", "d0e6f4", "ffffff"),
            ENTARDECER: ("8a4a72", "c4687a", "f4a478"), NOITE: ("2a1e56", "443078", "6a50a0")}[m]
    for base, c, k in ((290, tons[0], 13), (306, tons[1], 16), (326, tons[2], 18)):
        nuvem = yy > base + 60
        for x in range(-10, W + 20, 17):
            r = k * (.7 + .6 * rng.random())
            nuvem |= np.hypot(xx - x, (yy - base) * 1.1) < r
        nuvem |= yy > base
        a[nuvem] = cor(c)
    fora = a.copy()
    # A roda de pedra que emoldura o céu, com runas
    pedra = ilumina(rampa("2a2248", "453a6c", "685c94", "9a90c0"), LUZ_INTERNA[m])
    r = np.hypot(xx - 170, yy - 250)
    g = np.degrees(np.arctan2(yy - 250, xx - 170))
    parede = np.zeros_like(a)
    alvenaria(parede, np.ones((H, W), bool), rampa("171230", "272048", "3a3162", "54487e"), 24, 12, .02, 7)
    escurece_o_alto(parede, 226, .6)
    parede = ilumina(parede, LUZ_INTERNA[m])
    vao = (r < 82) & (yy < CHAO + 2)
    a[~vao] = parede[~vao]
    aro = (r >= 82) & (r < 100) & (yy < CHAO + 2)
    pinta(a, aro, pedra, .55 - ((xx - 170) * .4 + (yy - 250) * .8) / 260 + ((g // 15) % 2) * .06, .3)
    a[aro & (np.abs(g % 15) < .7)] = pedra[0]
    a[(r >= 82) & (r < 83.6) & (yy < CHAO + 2)] = pedra[0]
    a[(r >= 98.4) & (r < 100) & (yy < CHAO + 2)] = pedra[3]
    runas = ("#.##.##.#", "##.#..##.", ".#.###.#.", "#.#.#.#.#", "###.#..#.", "#..##.#.#")
    for i in range(24):
        g2 = math.radians(i * 15 + 7.5)
        cx, cy = 170 + 91 * math.cos(g2), 250 + 91 * math.sin(g2)
        if cy > CHAO - 6:
            continue
        for j, ch in enumerate(runas[i % 6]):
            if ch == "#":
                x, y = int(cx) + (j % 3) * 2 - 3, int(cy) + (j // 3) * 2 - 3
                a[y:y + 2, x:x + 2] = cor("c8a0ff" if i % 2 else "8ae0ff")
        if m != DIA:
            brilho(a, cx, cy, 10, .5, (1.15, 1.1, 1.4), (10, 6, 24))

    # Ilhas que flutuam lá fora
    for ix, iy, l in ((132, 214, 15), (222, 274, 12)):
        ilha = vao & (yy >= iy) & (yy < iy + l * 1.3) & (np.abs(xx - ix) < l * np.clip(1 - (yy - iy) / (l * 1.3), 0, 1) ** .7)
        rocha(a, ilha, ilumina(rampa("2e2440", "4c3e60", "6e5c80", "9484a0"), LUZ_DE_FORA[m]), 3, 7, 1, .05)
        copa(a, [(ix - l * .4, iy - 2, l * .4), (ix + l * .35, iy - 2, l * .45), (ix, iy - 5, l * .5)],
             ilumina(VERDE, LUZ_DE_FORA[m]), 5)

    chao_em_perspectiva(a, ("5a4e86", "4c4274", "3e3562", "302a4e", "24203c", "1a182c", "131120", "0d0c16"), .7, 44)
    a[CHAO:CHAO + 3] = pedra[3]
    piso = yy >= CHAO + 3
    a[piso] = ilumina(a[piso], LUZ_INTERNA[m])
    # Círculo mágico aceso, em volta do fogo e do herói
    dx, dy = xx - 138, (yy - 380) * 3.6
    r, g = np.hypot(dx, dy), np.arctan2(dy, dx)
    linha = (np.abs(r - 86) < 2.6) | (np.abs(r - 74) < 1.8)
    for i in range(6):
        g2 = i * math.pi / 3
        linha |= (np.abs(dx * math.cos(g2) + dy * math.sin(g2) - 37) < 1.8) & (r < 74)
    linha &= yy > CHAO + 3
    a[linha] = cor("8a6ae0")
    a[linha & (TRAMA < .4)] = cor("c8a8ff")
    a[(r > 76) & (r < 84) & ((g * 14 % 2) < .8) & (yy > CHAO + 3)] = cor("7ac8f0")
    # Estantes baixas dos dois lados
    for x0, x1 in ((26, 66), (262, 304)):
        m2 = caixa(x0, 284, x1, CHAO + 6)
        a[m2] = pedra[0]
        for y in (312, 342):
            livros(a, x0 + 3, x1 - 3, y, rng, (12, 22), .1)
            a[y:y + 3, x0:x1] = pedra[2]
            a[y, x0:x1] = pedra[3]
        a[284:288, x0 - 2:x1 + 2] = pedra[2]
        a[284, x0 - 2:x1 + 2] = pedra[3]
        a[284:CHAO + 6, x0:x0 + 3] = pedra[2]
        a[284:CHAO + 6, x1 - 3:x1] = pedra[1]
    # Cristais e livros que flutuam
    def cristal(tons):
        def desenha(t, r2):
            t.poligono([(8, 1), (13, 10), (10, 27), (6, 27), (2, 10)], tons, .4)
            t.poligono([(8, 1), (8, 27), (6, 27), (2, 10)], tons, 1)
        return desenha
    for x, y, tons in ((46, 278, BRILHANTES[2]), (284, 278, BRILHANTES[1])):
        a = poe(a, 16, 30, x, y, cristal(tons))
        c = np.array(tons[2]) / 255
        brilho(a, x, y - 15, 28, .7, tuple(1 + c * .6), tuple(c * 26))
    for x, y, tons in ((84, 214, CAPA), (250, 222, AZUL), (232, 316, VERDE)):
        t = Tela(26, 18)
        t.poligono([(1, 5), (12, 9), (12, 16), (1, 12)], tons, .3)
        t.poligono([(12, 9), (23, 5), (23, 12), (12, 16)], tons, 0)
        t.poligono([(2, 2), (12, 7), (12, 13), (2, 9)], OSSO, .9)
        t.poligono([(12, 7), (22, 2), (22, 9), (12, 13)], OSSO, .4)
        a = cola(a, t, x - 12, y - 9)
        for i in range(4):
            a[y + 9 + i * 3, x - 6 + (i * 7) % 12] = cor("c8a8ff")
    a = braseiro(a, rampa("2a2248", "54488a", "8a7ac8", "d0c4ff"), ("4a1c7a", "8a3ac8", "e0a0ff"))
    aquece(a, NO_BRASEIRO, m, piso | ~vao & ~aro, 125, tinta=FOGO_ROXO)
    return com_topo(a, tuple(int(v) for v in a[0].mean(0) * .8))


REFUGIOS = biblioteca, laboratorio, observatorio, torre
