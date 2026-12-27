"""Refúgios do arqueiro: da beira do riacho à cidadela élfica."""
from refugio_base import *

FOLHA = rampa("1c3a26", "2f5a30", "548040", "8cb050", "c0d470")
CASCA = rampa("2a1e1c", "4a342a", "6e5038", "94724e")
MARFIM = rampa("6a7088", "a0a6b8", "d4d6dc", "fbf8ee")
PRATA = rampa("3a4260", "7280a0", "aebccc", "f0f6fa")


def samambaia(t, r):
    for g in range(-70, 71, 20):
        for k in range(3, 17):
            x, y = 17 + math.sin(math.radians(g)) * k, 21 - math.cos(math.radians(g)) * k + k * k * .03
            t.ponto(x, y, r(FOLHA)[2 if abs(g) < 40 else 1])
            if k % 2:
                t.ponto(x + 1, y + 1, r(FOLHA)[1])
                t.ponto(x - 1, y - 1, r(FOLHA)[3])


def cogumelos(t, r):
    for x, y, k in ((7, 12, 4), (15, 9, 5.4), (22, 13, 3.4)):
        t.membro((x, y), (x, 19), 1.3, 1.5, r(OSSO))
        t.elipse((x, y), k, k * .6, r(CAPA))
        t.ponto(x - 1, y - 1, r(OSSO)[3])
        t.ponto(x + 2, y, r(OSSO)[3])


def alvo(t, r):
    """Alvo de palha com duas flechas cravadas."""
    t.membro((8, 30), (3, 50), 1.6, 1.6, r(MADEIRA))
    t.membro((26, 30), (31, 50), 1.6, 1.6, r(MADEIRA))
    for k, tons in ((15, rampa("6a4a20", "a07a38", "d0a858", "f0d088")), (11, CAPA), (7.4, OSSO), (3.6, CAPA)):
        t.elipse((17, 18), k, k, r(tons))
    for x, y in ((15, 16), (22, 23)):
        t.membro((x, y), (x + 9, y - 7), .6, .6, r(MADEIRA_CLARA))
        t.membro((x + 8, y - 8), (x + 11, y - 9), 1.2, .8, r(OSSO))


def riacho(m):
    """A mata fechada, com uma cachoeira."""
    rng = np.random.default_rng(121)
    luz = LUZ_DE_FORA[m]
    a = ceu(m, {AMANHECER: (156, 250), DIA: (164, 196), ENTARDECER: (174, 246), NOITE: (170, 218)}, raio=24)
    serra(a, 330, 60, 1.1, {AMANHECER: "a78aa8", DIA: "86b0c8", ENTARDECER: "8a4a62", NOITE: "2b4a5c"}[m], 58)
    # Mata ao longe, em duas camadas
    longe = {AMANHECER: rampa("5a5a78", "7c7490", "a08ea0"), DIA: rampa("4a8a6e", "68a67c", "94c48c"),
             ENTARDECER: rampa("4c3450", "6e4658", "9a5e5c"), NOITE: rampa("16303c", "20424c", "30586a")}[m]
    copa(a, [(x, 314 + 7 * math.sin(x), 19) for x in range(-6, W + 20, 19)], longe, 4)
    copa(a, [(x, 336 + 5 * math.sin(x * 1.9), 15) for x in range(-6, W + 20, 16)], longe, 9, -.16)
    a[(yy > 340) & (yy < CHAO)] = longe[0]
    # Barranco com a cachoeira à direita
    pedra = ilumina(rampa("28303a", "42505a", "64747a", "90a09c"), luz)
    barranco = (yy > np.interp(xx[0], [196, 208, 226, 252, 280, 320], [CHAO + 4, 300, 262, 246, 236, 226])) & (yy < CHAO + 8) & (xx > 196)
    rocha(a, barranco, pedra, 7, 17, 1, .02)
    contorna(a, barranco & ~np.roll(barranco, 1, 0), "90a09c", "42505a")
    copa(a, [(214, 292, 9), (228, 262, 10), (250, 246, 11), (274, 237, 12), (300, 230, 14)], ilumina(FOLHA, luz), 9)
    tons_agua = ilumina(rampa("2a6080", "4a90b0", "8cc8dc", "f0ffff"), luz)
    queda = (np.abs(xx - 250 - 2 * np.sin(yy * .06)) < 9 + (yy - 246) * .05) & (yy > 247) & (yy < CHAO + 6)
    fio = np.random.default_rng(3).random((H // 13 + 2, W))[(yy + (xx * 5) % 13) // 13, xx]
    pinta(a, queda, tons_agua, .4 + fio * .55, .4)

    # Chão de relva, com o riacho atravessando
    a[CHAO:] = degrade([cor(c) for c in ("5e7a3c", "4e6a38", "3e5832", "2f462c", "223626", "182820", "10201c",
                                         "0c1818")], W, H - CHAO, 1)
    capim(a, rng, 1000, CHAO + 1, CHAO + 110, rampa("7c9a48", "5a7c3c", "3a5a30"))
    a[CHAO:] = ilumina(a[CHAO:], luz)
    leito = np.abs(yy - (358 + (xx - 250) * -.02 + 40 * np.clip((xx - 236) / 80, -.0, 1) + 3 * np.sin(xx * .09))) < 7 + 5 * np.clip((xx - 230) / 60, 0, 1)
    leito &= (xx > 218)
    borda = dilata(leito, 2) & ~leito & (yy > CHAO)
    a[borda] = pedra[1]
    agua(a, leito & (yy > CHAO + 2), tons_agua)
    espuma = (((xx - 250) / 17) ** 2 + ((yy - CHAO - 6) / 4) ** 2 < 1) & (TRAMA < .7)
    a[espuma] = tons_agua[3]
    for px, py, rx, ry in ((226, 362, 6, 4), (232, 372, 8, 5), (276, 354, 8, 6), (262, 388, 9, 5)):
        pedregulho(a, px, py, rx, ry, pedra)
    terra = ((xx - 138) / 78) ** 2 + ((yy - 380) / 14) ** 2 < 1 - (TRAMA - .5) * .3
    a[terra] = np.where((TRAMA[terra] > .5)[:, None], ilumina(cor("5a4c38"), luz), ilumina(cor("4c4030"), luz))
    # Um cervo que veio beber
    t = Tela(44, 46)
    pelo = ilumina(rampa("5a3420", "8a5630", "b87c48", "e0ac74"), luz)
    for x in (14, 18, 31, 34):
        t.membro((x, 28), (x - 1, 43), 1.5, .9, pelo)
    t.elipse((24, 25), 12, 6, pelo)
    t.membro((14, 23), (9, 12), 3.4, 2.4, pelo)
    t.membro((9, 11), (4, 13), 2.6, 1.6, pelo)
    t.ponto(8, 10, CONTORNO)
    for s in (0, 3):
        t.membro((10 + s, 8), (12 + s * 2, 1), .8, .6, ilumina(OSSO, luz))
        t.membro((11 + s, 5), (8 + s, 1), .6, .6, ilumina(OSSO, luz))
    t.elipse((36, 23), 1.8, 2.6, ilumina(OSSO, luz))
    a = cola(a, t, 192, CHAO - 38)
    # Troncos grandes nas duas pontas, com a copa por cima
    for pts, s in (([(40, CHAO + 12, 15), (44, 290, 10), (40, 210, 9), (46, 120, 8)], 1),
                   ([(290, CHAO + 6, 12), (286, 260, 9), (292, 120, 8)], 2)):
        madeirame(a, pts, ilumina(CASCA, luz), s)
    madeirame(a, [(42, 226, 6), (72, 190, 4), (94, 176, 2)], ilumina(CASCA, luz), 5)
    copa(a, [(16, 176, 30), (52, 158, 28), (82, 178, 18), (100, 166, 13), (30, 140, 36), (66, 136, 26), (292, 152, 32),
             (264, 170, 20), (312, 180, 24), (274, 136, 28)], ilumina(FOLHA, luz), 11, -.04)
    for x, y in ((56, 362), (22, 360), (300, 372)):
        a = poe(a, 36, 26, x, y, samambaia, luz)
    a = poe(a, 28, 22, 62, 372, cogumelos, luz)
    a = roda_de_fogo(a, rng, luz)
    if m in (NOITE, ENTARDECER):  # vaga-lumes
        for x, y in ((78, 296), (126, 318), (206, 300), (190, 268), (60, 330), (232, 330), (140, 284)):
            a[y:y + 2, x:x + 2] = cor("f4ff9a")
            brilho(a, x, y, 7, .8, (1.2, 1.3, .9), (20, 26, 0))
    aquece(a, FOGO, m, yy >= CHAO, 120, dentro=False)
    return com_topo(a, a[0, 0], rng if m == NOITE else None)


def casa_na_arvore(m):
    """Um tablado no alto da copa, com pontes de corda."""
    rng = np.random.default_rng(131)
    luz = LUZ_DE_FORA[m]
    a = ceu(m, {AMANHECER: (150, 254), DIA: (168, 206), ENTARDECER: (182, 256), NOITE: (164, 232)}, raio=24)
    longe, meio = {
        AMANHECER: (rampa("8c7a98", "a690a4", "c8a8ac"), rampa("4e5470", "706c84", "94849a")),
        DIA: (rampa("7cb49c", "98c8a4", "bcdcb0"), rampa("44845e", "62a066", "8cc074")),
        ENTARDECER: (rampa("74405a", "985460", "c47862"), rampa("40304c", "603e54", "8a545a")),
        NOITE: (rampa("24485a", "305a68", "44707a"), rampa("12303a", "1c404a", "2a545c"))}[m]
    copa(a, [(x, 322 + 9 * math.sin(x * 2.1), 20) for x in range(-6, W + 20, 21)], longe, 3)
    copa(a, [(x, 344 + 8 * math.sin(x * 1.3), 20) for x in range(-6, W + 20, 23)], meio, 6)
    a[yy > 346] = meio[0]
    # Outra casa, lá longe, com a janela acesa
    casca = ilumina(CASCA, luz)
    madeirame(a, [(208, 350, 7), (206, 240, 6)], ilumina(rampa("33302e", "4a4440", "645a50", "7c7060"), luz), 3)
    m2 = caixa(190, 262, 224, 286)
    a[m2] = casca[2]
    a[m2 & (xx % 6 == 0)] = casca[1]
    a[caixa(200, 268, 210, 278)] = cor("ffcf70" if m != DIA else "3a4a40")
    a[caixa(186, 286, 228, 290)] = casca[1]
    teto = poligono([(182, 264), (207, 242), (232, 264)])
    a[teto] = casca[0]
    a[teto & (yy % 4 == 0)] = casca[2]
    copa(a, [(186, 236, 14), (208, 224, 18), (230, 238, 13)], meio, 8)
    # A ponte de corda que vai até ela
    x = np.arange(W)
    for dy, c in ((0, casca[3]), (13, casca[2])):
        for px in range(112, 190):
            u = (px - 112) / 78
            y = int(292 - 6 * u + 16 * math.sin(u * math.pi)) + dy
            a[y:y + (2 if dy else 1), px] = c
            if px % 7 == 0 and dy == 0:
                a[y:y + 13, px] = casca[2]

    # O tronco gigante em que a casa se apoia
    madeirame(a, [(56, CHAO + 30, 36), (58, 300, 29), (54, 200, 27), (60, 90, 25)], casca, 1)
    madeirame(a, [(70, 236, 12), (112, 196, 8), (150, 180, 5), (178, 184, 2.4)], casca, 2)
    madeirame(a, [(276, 150, 10), (300, 190, 11), (330, 220, 14)], casca, 6)
    # Porta redonda no tronco
    vao = ogiva(56, 15, 304, CHAO + 4, 0)
    moldura(a, vao, 3, "94633d", "d0a068", "2a1a18")
    a[vao] = cor("6a4128")
    a[vao & (xx % 6 == 0)] = cor("47291f")
    a[np.hypot(xx - 56, yy - 306) < 6] = cor("ffcf70" if m != DIA else "46606a")
    a[(np.hypot(xx - 56, yy - 306) < 6) & ((xx == 56) | (yy == 306))] = cor("47291f")
    a[326:329, 65:68] = OURO[3]
    copa(a, [(20, 170, 32), (96, 164, 24), (128, 168, 20), (156, 170, 15), (180, 176, 12), (56, 146, 40), (110, 140, 32),
             (262, 146, 30), (300, 160, 34), (238, 158, 16), (290, 190, 20)], ilumina(FOLHA, luz), 13)

    # Tablado de tábuas, com um parapeito de galhos
    chao_em_perspectiva(a, ("8a6444", "74543a", "5e4431", "493628", "372a21", "281f1a", "1c1715", "131012"), .6, 74)
    a[CHAO:] = ilumina(a[CHAO:], luz)
    a[CHAO:CHAO + 4] = casca[0]
    a[CHAO] = casca[3]
    for px in (92, 142, 192, 242, 292):
        madeirame(a, [(px, CHAO + 4, 3), (px + 1, 310, 2.6)], casca, px)
    for y in (314, 330):
        for px in range(88, W):
            yk = y + round(1.5 * math.sin(px * .09))
            a[yk:yk + 4, px] = [casca[3], casca[2], casca[1], casca[0]]
    # Lanternas penduradas nos galhos
    for px, y0, y in ((128, 188, 226), (236, 168, 236)):
        a = pendura(a, px, y0, y, raio=34 if m != DIA else 14)
    a = poe(a, 36, 52, 268, 368, alvo, luz)
    a = poe(a, 32, 30, 300, 378, caixote, luz)
    a = poe(a, 22, 26, 240, 370, lambda t, r: (t.membro((11, 12), (11, 21), 6, 5, r(MADEIRA_CLARA)),
                                               [t.membro((x, 10), (x + 1, 2), .6, .9, r(OSSO)) for x in (7, 11, 15)]), luz)
    a = braseiro(a, rampa("5a2c1c", "8a4a2c", "b8704a", "e0a078"), luz=luz)
    aquece(a, NO_BRASEIRO, m, (yy >= 308) | (xx < 92), 120, dentro=False)
    return com_topo(a, a[0, 0])


def cabana(m):
    """A cabana de toras da patrulha."""
    rng = np.random.default_rng(141)
    a = np.zeros((H, W, 3), np.uint8)
    # Toras deitadas, roliças
    k = yy % 15
    veio = np.random.default_rng(2).random((H, W // 14 + 16))[yy, (xx + (yy // 15) * 5) // 14]
    pinta(a, np.ones((H, W), bool), rampa("22181a", "4a3024", "74502f", "9c7446"),
          .78 - np.abs(k - 5) / 9 * .8 - (veio < .15) * .2, .4)
    escurece_o_alto(a, 236, .7)
    a = ilumina(a, LUZ_INTERNA[m])
    viga = ilumina(rampa("20141a", "47291f", "6b412b", "a9744a"), LUZ_INTERNA[m])
    for y, x0, x1 in ((178, 0, W),):
        retangulo(a, x0, y, x1, y + 13, "5a3a28", "a9744a", "20141a")
    for x0 in (20, 206, 296):
        retangulo(a, x0, 100, x0 + 12, CHAO + 2, "5a3a28", "a9744a", "20141a")
    # Janela para a floresta
    fora = ceu(m, {AMANHECER: (166, 250), DIA: (186, 230), ENTARDECER: (184, 250), NOITE: (178, 236)}, raio=11,
               tufos=((166, 246, 30),), faixas=False)
    mata = {AMANHECER: ("7e6d92", "4e4a6c"), DIA: ("5a9a78", "35704c"), ENTARDECER: ("6e4058", "40284a"),
            NOITE: ("20405a", "12283a")}[m]
    for base, passo, alto, c in ((292, 9, 34, mata[0]), (294, 14, 24, mata[1])):
        for px in range(140, 214, passo):
            h = alto + (px * 7) % 11
            fora[(yy > base - h + np.abs(xx - px) * 3.4) & (yy < 300)] = cor(c)
    vao = caixa(150, 220, 200, 284)
    moldura(a, vao, 5, "6b412b", "a9744a", "20141a")
    a[vao] = fora[vao]
    a[vao & ((np.abs(xx - 175) < 1.5) | (np.abs(yy - 250) < 1.5))] = viga[1]
    retangulo(a, 142, 289, 208, 295, "6b412b", "a9744a", "20141a")
    chao_em_perspectiva(a, ("7a5638", "664830", "523a29", "402e23", "30231d", "231a18", "191415", "110f12"), .6, 52)
    a[CHAO:CHAO + 3] = cor("20141a")
    piso = yy >= CHAO + 3
    a[piso] = ilumina(a[piso], LUZ_INTERNA[m])
    # Lareira de pedra de rio
    seixo = ilumina(rampa("2c2e36", "50545c", "787c80", "a4a8a4"), LUZ_INTERNA[m])
    a, boca = lareira(a, seixo, 44, 266, 28, 308, prateleira=MADEIRA_CLARA, chamine=30)
    corpo = (np.abs(xx - 104) < 30 + np.clip((yy - 232) * .35, 0, 14)) & (yy < 258) | caixa(60, 267, 148, CHAO + 9) & ~dilata(boca, 4)
    rocha(a, corpo, seixo, 6, 11, 1, .06, 1.2)
    a[corpo & ~np.roll(corpo, 1, 1)] = seixo[3]
    a[corpo & ~np.roll(corpo, -1, 1)] = seixo[0]
    # Galhada grande sobre a lareira
    t = Tela(70, 44)
    for s in (-1, 1):
        ant = (35 + s * 3, 30)
        for x, y in ((12, 22), (21, 14), (27, 4)):
            t.membro(ant, (35 + s * x, y), 1.9, 1.5, OSSO)
            ant = (35 + s * x, y)
        for x0, y0, x, y in ((12, 22, 12, 10), (21, 14, 17, 3), (21, 14, 31, 13)):
            t.membro((35 + s * x0, y0), (35 + s * x, y), 1.4, .7, OSSO)
    t.poligono([(27, 28), (43, 28), (41, 38), (35, 42), (29, 38)], MADEIRA_CLARA, .3)
    a = cola(a, t, 69, 206)
    for x in (64, 144):
        a = poe(a, 10, 18, x, 257, vela)
        brilho(a, x, 245, 15)
    # Suporte de arcos na parede da direita
    retangulo(a, 224, 226, 292, 231, "6b412b", "a9744a", "20141a")
    for x0, tons, l in ((232, MADEIRA_CLARA, 9), (252, CAPA, 11), (274, VERDE, 9)):
        t = Tela(24, 72)
        pts = [(5 + l * math.sin(i / 10 * math.pi), 4 + i * 6.2) for i in range(11)]
        for p, q in zip(pts, pts[1:]):
            t.membro(p, q, 1.5, 1.5, tons)
        for y in range(5, 66):
            t.ponto(5, y, OSSO[2])
        a = cola(a, t, x0 - 6, 224)
    # Mapa da região
    t = Tela(40, 32)
    t.poligono([(2, 2), (36, 3), (35, 28), (3, 27)], OSSO, .2)
    for x, y in ((9, 12), (13, 9), (17, 12), (11, 15)):
        t.poligono([(x - 2, y + 3), (x, y - 2), (x + 2, y + 3)], VERDE, .4)
    for x in range(5, 33):
        t.ponto(x, 20 + 2 * math.sin(x * .4), AZUL[2])
    t.poligono([(26, 13), (29, 8), (32, 13)], CAPA, .4)
    a = cola(a, t, 158, 188)

    tapete(a, 170, 378, 60, 14, "a8692a", "22503c", "3b7a4e")
    feixe(a, 150, 200, 220, 295, *FEIXE[m])
    # Bancada com flechas por terminar
    retangulo(a, 232, 312, W, 319, "8a5a38", "d0a068", "2a1a18")
    for x0 in (238, 296):
        retangulo(a, x0, 319, x0 + 7, 360, "5a3a28", "94633d", "1d1214")
    t = Tela(60, 26)
    for i in range(5):
        t.membro((3, 22 - i * 1.6), (34, 20 - i * 1.6), .6, .6, MADEIRA_CLARA)
        t.membro((3, 22 - i * 1.6), (8, 22 - i * 1.6), 1.3, 1, (CAPA, VERDE, OSSO, AZUL, CAPA)[i])
    t.membro((48, 14), (48, 23), 5, 4.4, rampa("5a2c1c", "8a4a2c", "b8704a", "e0a078"))
    for x in (45, 48, 51):
        t.membro((x, 10), (x + (x - 48) * .6, 2), .8, 1.3, OSSO)
    a = cola(a, t, 240, 290)
    a = poe(a, 36, 52, 262, 380, alvo)
    a = poe(a, 28, 34, 42, 366, barril)
    aquece(a, NA_LAREIRA, m, ~vao & ~boca, 125)
    return com_topo(a, tuple(int(v) for v in a[0].mean(0) * .8))


def cidadela(m):
    """Cidadela élfica, em volta da árvore de prata."""
    rng = np.random.default_rng(151)
    luz = LUZ_DE_FORA[m] if m != NOITE else (1.1, (.72, .84, 1.1), .85)
    a = ceu(m, {AMANHECER: (118, 258), DIA: (126, 192), ENTARDECER: (126, 256), NOITE: (124, 212)}, raio=22,
            noite=("0a1430", "101e42", "182c56", "24406c", "345880", "4c7490", "6c909c", "94aca4"),
            tufos=((92, 238, 40), (232, 236, 50)))
    serra(a, 330, 70, 1.0, {AMANHECER: "a890b4", DIA: "9cc0dc", ENTARDECER: "94587a", NOITE: "2c4a6a"}[m], 6,
          neve={AMANHECER: "fbe0d4", DIA: "ffffff", ENTARDECER: "fcc8a0", NOITE: "9cb8cc"}[m])
    # Torres finas ao longe
    torre, sombra, telha = {
        AMANHECER: ("e0bcbc", "b896ac", "7a6a94"), DIA: ("e8f0f4", "b8ccdc", "5a94ac"),
        ENTARDECER: ("d89484", "a4647c", "5e3a64"), NOITE: ("5c7a98", "3c587c", "203c60")}[m]
    for px, y0, l in ((82, 252, 6), (100, 232, 8), (118, 262, 5), (218, 244, 7), (236, 266, 5)):
        c = (np.abs(xx - px) < l) & (yy >= y0) & (yy < CHAO)
        a[c] = cor(torre)
        a[c & (xx > px + l * .2)] = cor(sombra)
        a[(yy < y0) & (yy > y0 - l * 4.6) & (np.abs(xx - px) < (yy - y0 + l * 4.6) * .27)] = cor(telha)
        a[y0:y0 + 2, px - l - 1:px + l + 1] = cor(torre)
        for y in range(y0 + 7, y0 + 40, 13):
            a[y:y + 5, px - 1:px + 1] = cor("ffcf70" if m != DIA else "7a9ab0")
    copa(a, [(x, 336 + 6 * math.sin(x * 1.7), 15) for x in range(-6, W + 20, 17)],
         {AMANHECER: rampa("5a5a78", "7c7490", "a08ea0"), DIA: rampa("4a8a6e", "68a67c", "94c48c"),
          ENTARDECER: rampa("4c3450", "6e4658", "9a5e5c"), NOITE: rampa("16303c", "20424c", "30586a")}[m], 4)
    # A árvore de prata, no meio da praça, com folhas que brilham
    prata = ilumina(PRATA, luz)
    madeirame(a, [(182, CHAO + 6, 15), (178, 316, 9), (184, 270, 8), (178, 226, 6)], prata, 2)
    for pts in (((180, 270, 5), (146, 238, 3.4), (124, 226, 2)), ((183, 262, 5), (216, 232, 3.4), (238, 224, 2)),
                ((180, 236, 4), (160, 200, 2.4)), ((180, 236, 4), (202, 196, 2.4))):
        madeirame(a, list(pts), prata, 3)
    dourada = {AMANHECER: rampa("9a6a5a", "d49a6a", "f8cc84", "fff0b8"), DIA: rampa("8a8a3a", "c4b048", "f0d868", "fffbc0"),
               ENTARDECER: rampa("8a3e3a", "c8683e", "f4a24c", "ffe08a"),
               NOITE: rampa("2a6a80", "4aa0a8", "8ae0d0", "e8fff0")}[m]
    copa(a, [(136, 214, 22), (226, 212, 24), (160, 186, 26), (204, 182, 28), (182, 166, 26), (116, 226, 14),
             (246, 224, 15), (182, 204, 22)], dourada, 17, .06)
    for _ in range(26):  # folhas que caem
        x, y = int(rng.integers(100, 262)), int(rng.integers(226, CHAO + 30))
        a[y, x:x + 2] = dourada[int(rng.integers(2, 4))]
    if m in (NOITE, ENTARDECER):
        c = np.array(dourada[2]) / 255
        brilho(a, 182, 196, 90, .4, tuple(1 + c * .25), tuple(c * 18))

    # Arcada branca dos dois lados
    marfim = ilumina(MARFIM, luz)
    for cx in (34, 288):
        arco = ogiva(cx, 25, 232, CHAO + 2)
        parede = (np.abs(xx - cx) < 42) & (yy > 100) & (yy < CHAO + 2) & ~arco
        pinta(a, parede, marfim, .72 - (xx - cx + 42) / 84 * .35 - np.clip((190 - yy) / 160, 0, .5), .4)
        aro = dilata(arco, 5) & ~arco & (yy < CHAO + 2)
        a[aro] = marfim[3]
        a[dilata(arco, 2) & ~arco & (yy < CHAO + 2)] = OURO[2]
        a[aro & ~dilata(arco, 4)] = marfim[1]
        for lado in (-1, 1):  # pilares
            pilar = (np.abs(xx - cx - lado * 36) < 6) & (yy > 100) & (yy < CHAO + 4)
            pinta(a, pilar, marfim, .95 - (xx - cx - lado * 36 + 6) / 12 * .75, .4)
            for y0, y1 in ((226, 232), (CHAO - 5, CHAO + 5)):
                b = caixa(cx + lado * 36 - 8, y0, cx + lado * 36 + 8, y1)
                a[b] = OURO[2] if y0 < 300 else marfim[2]
                a[b & (yy == y0)] = OURO[3] if y0 < 300 else marfim[3]
                a[b & (yy == y1 - 1)] = OURO[0] if y0 < 300 else marfim[0]
        # Trepadeira em flor
        rng2 = np.random.default_rng(cx)
        for i in range(120):
            x, y = cx + (36 if cx < 160 else -36) + int(rng2.normal(0, 5)), int(150 + 150 * rng2.random() ** 1.3)
            a[y:y + 2, x:x + 2] = ilumina(FOLHA, luz)[int(rng2.integers(1, 4))]
            if i % 7 == 0:
                a[y:y + 2, x:x + 2] = ilumina(cor("f0b0d0"), luz)
    # Praça de mármore, com um desenho em volta da árvore
    chao_em_perspectiva(a, ("c4c8d0", "a8aebc", "8a92a4", "6c758a", "505a70", "384258", "262e42", "1a2032"), .86, 36)
    a[CHAO:] = ilumina(a[CHAO:], luz)
    a[CHAO:CHAO + 2] = marfim[3]
    r = np.hypot(xx - 160, (yy - 380) * 3.8)
    a[(np.abs(r - 104) < 2.6) | (np.abs(r - 94) < 1.6)] = ilumina(cor("dca03f"), luz)
    g = np.degrees(np.arctan2((yy - 380) * 3.8, xx - 160)) % 30
    a[(r > 96) & (r < 102) & (np.abs(g - 15) < 5)] = ilumina(cor("5a94ac"), luz)
    # Fonte baixa e um vaso
    a = poe(a, 22, 24, 242, 366, lambda t, r: vaso(t, r, PRATA), luz)
    copa(a, [(236, 344, 6), (246, 343, 7), (241, 338, 7)], ilumina(FOLHA, luz), 3)
    for x, y in ((238, 338), (246, 341), (242, 334), (234, 343)):
        a[y:y + 2, x:x + 2] = ilumina(cor("f0b0d0"), luz)
    a = braseiro(a, PRATA, luz=luz)
    aquece(a, NO_BRASEIRO, m, yy >= CHAO, 120, dentro=False)
    return com_topo(a, a[0, 160])


REFUGIOS = riacho, casa_na_arvore, cabana, cidadela
