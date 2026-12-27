"""Refúgios do samurai: do santuário na montanha ao castelo do xogum."""
from refugio_base import *

LACA = rampa("4a1218", "8c1f26", "c83c30", "f07850")
CEREJA = rampa("8a4a72", "c87898", "f0a8bc", "ffd8e0", "fff4f4")
BAMBU = rampa("2a4a2a", "4a7a3a", "7aa84c", "b4d070")
PAPEL = rampa("b8a888", "dcd0b0", "f4ecd4", "fffcf0")
ESCURA = rampa("1c1418", "3a2620", "5a3c2c", "80583c")
PALHA = rampa("6a6238", "8c8448", "b0a85e", "d0c87e")


def fuji(a, cx, base, alto, larg, m, ate=CHAO):
    corpo, sombra, neve = {
        AMANHECER: ("8c7aa4", "746892", "fbe0d4"), DIA: ("7aa4c8", "6490b8", "ffffff"),
        ENTARDECER: ("7a4a70", "643c66", "fcc8a0"), NOITE: ("28446c", "203a60", "b4c8d8")}[m]
    topo = base - alto * np.clip(1 - np.abs(xx - cx) / larg, 0, 1) ** 1.6
    topo = np.maximum(topo, base - alto * .8 + np.sin(xx * .9))
    s = (yy > topo) & (yy < ate) & (np.abs(xx - cx) < larg)
    a[s] = cor(corpo)
    a[s & (xx > cx + (yy - base + alto) * .12)] = cor(sombra)
    linha = base - alto * .52 + 5 * np.abs((xx / 6) % 2 - 1) + 4 * np.sin(xx * .3)
    a[s & (yy < linha)] = cor(neve)
    a[s & (yy < linha) & (xx > cx + (yy - base + alto) * .12)] = (np.array(cor(neve)) * .8 + np.array(cor(sombra)) * .2).astype(np.uint8)


def nevoa(a, y, c, forca=.6, alto=16):
    k = np.exp(-((yy - y - 4 * np.sin(xx * .03 + y)) / alto) ** 2)
    n = (TRAMA < k * forca) & (k > .08)
    a[n] = (a[n] * .45 + np.array(cor(c)) * .55).astype(np.uint8)


def lanterna_de_pedra(acesa):
    def desenha(t, r):
        p = r(rampa("343a40", "565e62", "80888a", "acb2b0"))
        t.membro((6, 46), (20, 46), 2.6, 2.6, p)
        t.membro((13, 28), (13, 44), 3, 3.6, p)
        t.poligono([(5, 24), (21, 24), (19, 29), (7, 29)], p, .3)
        t.poligono([(7, 14), (19, 14), (19, 24), (7, 24)], p, .1)
        t.poligono([(10, 16), (16, 16), (16, 23), (10, 23)], [cor("ffcf70" if acesa else "24282c")] * 4)
        t.poligono([(1, 15), (6, 8), (20, 8), (25, 15)], p, .6)
        t.membro((13, 4), (13, 8), 2, 2.4, p)
    return desenha


def petalas(a, rng, n, tons, y0=200, y1=CHAO + 50):
    for _ in range(n):
        x, y = int(rng.integers(0, W - 2)), int(rng.integers(y0, y1))
        a[y, x:x + 2] = tons[int(rng.integers(2, len(tons)))]


def montanha(m):
    """Um portal vermelho no alto da serra, com cerejeiras."""
    rng = np.random.default_rng(161)
    luz = LUZ_DE_FORA[m]
    a = ceu(m, {AMANHECER: (124, 252), DIA: (166, 172), ENTARDECER: (212, 252), NOITE: (164, 202)}, raio=22)
    fuji(a, 166, 340, 96, 132, m)
    bruma = {AMANHECER: "fbdcc8", DIA: "e4f2f8", ENTARDECER: "f0a07c", NOITE: "5c7a94"}[m]
    nevoa(a, 306, bruma, .8, 11)
    mata = {AMANHECER: rampa("5a5a78", "7c7490"), DIA: rampa("3f7a68", "5a9878"), ENTARDECER: rampa("4c3450", "6e4658"),
            NOITE: rampa("14283a", "20404e")}[m]
    for px in range(-4, W + 8, 11):
        h = 22 + (px * 7) % 15
        c = (yy > CHAO - h + np.abs(xx - px) * 2.8) & (yy < CHAO)
        a[c] = mata[0]
        a[c & (xx < px)] = mata[1]
    nevoa(a, 340, bruma, .8, 9)
    # Pátio de lajes com musgo
    chao_em_perspectiva(a, ("8a8c7c", "74786c", "5e645c", "4a504c", "383e3e", "282e30", "1c2226", "14181e"), .74, 38)
    capim(a, rng, 420, CHAO + 1, CHAO + 100, rampa("6e8a48", "4e6e3c", "36522e"), (1, 4))
    a[CHAO:] = ilumina(a[CHAO:], luz)
    a[CHAO:CHAO + 2] = ilumina(cor("a8aa94"), luz)
    # O portal
    laca, preta = ilumina(LACA, luz), ilumina(rampa("16141c", "2c2832", "484450", "6c6874"), luz)
    for cx in (112, 220):
        p = (np.abs(xx - cx + (yy - 280) * (.04 if cx > 160 else -.04) * -1) < 6) & (yy > 214) & (yy < CHAO + 6)
        pinta(a, p, laca, .85 - (xx - cx + 7) / 14 * .7, .4)
        base = p & (yy > CHAO - 14)
        pinta(a, dilata(base, 1), preta, .6 - (xx - cx + 7) / 14 * .4, .3)
    curva = 7 * np.abs((xx - 166) / 86.0) ** 2.4
    for y0, y1, meia, tons in ((200, 208, 88, preta), (208, 217, 84, laca), (238, 247, 68, laca)):
        c = curva if y0 < 230 else 0
        viga = (np.abs(xx - 166) < meia) & (yy >= y0 - c) & (yy < y1 - c)
        pinta(a, viga, tons, .8 - (yy - y0 + c) / (y1 - y0) * .55, .3)
    retangulo(a, 158, 217, 174, 238, "2c2832", "dca03f", "dca03f")
    a[222:233, 164:168] = OURO[2]
    # Corda de palha com papéis dobrados
    for px in range(112, 221):
        y = 252 + round(9 * math.sin((px - 112) / 108 * math.pi))
        a[y:y + 3, px] = [ilumina(PALHA, luz)[3 if px % 4 < 2 else 1]] * 3
    for px in (134, 156, 178, 200):
        y = 255 + round(9 * math.sin((px - 112) / 108 * math.pi))
        for i, dx in enumerate((0, 3, 0, 3)):
            a[y + i * 4:y + i * 4 + 4, px + dx:px + dx + 4] = ilumina(PAPEL, luz)[3 if i % 2 == 0 else 2]
    # Cerejeiras
    casca = ilumina(rampa("241a22", "40303a", "5e4a50", "806a68"), luz)
    madeirame(a, [(34, CHAO + 8, 10), (42, 300, 7), (34, 250, 6), (52, 206, 4)], casca, 1)
    madeirame(a, [(38, 268, 4), (70, 232, 3), (92, 222, 1.6)], casca, 2)
    madeirame(a, [(300, CHAO + 4, 9), (290, 290, 7), (296, 230, 5)], casca, 3)
    madeirame(a, [(291, 280, 4), (264, 248, 2.6)], casca, 4)
    flor = ilumina(CEREJA, luz)
    copa(a, [(20, 214, 26), (62, 204, 22), (86, 216, 15), (38, 186, 28), (102, 224, 9), (300, 218, 26), (268, 238, 17),
             (252, 246, 10), (282, 198, 24), (310, 184, 24)], flor, 21, .06)
    for x in (72, 256):
        a = poe(a, 28, 50, x, 366, lanterna_de_pedra(m != DIA), luz)
        if m != DIA:
            brilho(a, x, 337, 20)
    a = roda_de_fogo(a, rng, luz)
    petalas(a, rng, 60, flor)
    aquece(a, FOGO, m, yy >= CHAO, 120, dentro=False)
    return com_topo(a, a[0, 0], rng if m == NOITE else None)


def bambuzal(m):
    """Uma casa de chá no meio dos bambus."""
    rng = np.random.default_rng(171)
    luz = LUZ_DE_FORA[m]
    a = ceu(m, {AMANHECER: (150, 256), DIA: (162, 190), ENTARDECER: (160, 252), NOITE: (152, 222)}, raio=24)
    bruma = {AMANHECER: "f8d0c0", DIA: "d8f0dc", ENTARDECER: "f4b07c", NOITE: "4a7484"}[m]
    # Três fileiras de bambu; as do fundo se perdem na bruma
    for camada, (passo, l, k) in enumerate(((9, 1.6, .7), (15, 2.6, .4), (27, 4.2, 0))):
        tons = [tuple(int(u * (1 - k) + v * k) for u, v in zip(c, cor(bruma))) for c in ilumina(BAMBU, luz)]
        for px in range(-4, W + 8, passo):
            px += int(rng.integers(-3, 4))
            if camada == 2 and 92 < px < 222:
                continue
            if camada == 1 and 128 < px < 196:
                continue
            inc = rng.uniform(-.05, .05)
            c = px + (CHAO - yy) * inc
            haste = (np.abs(xx - c) < l) & (yy < CHAO + 4 + camada)
            pinta(a, haste, tons, .8 - (xx - c + l) / (2 * l) * .7, .3)
            no = haste & ((yy + px * 5) % (26 + camada * 8) < 2)
            a[no] = tons[0]
            a[np.roll(no, 2, 0) & haste] = tons[3]
            for _ in range(7 + camada * 2):  # folhas compridas
                y = int(rng.integers(100, 262))
                x0, s, n = int(px + (CHAO - y) * inc), rng.choice([-1, 1]), int(rng.integers(7, 15))
                for i in range(n):
                    x1, y1 = int(x0 + s * i), int(y + i * i * .05 + i * .25)
                    if 0 <= x1 < W:
                        a[y1:y1 + (2 if 2 < i < n - 3 else 1), x1] = tons[int(rng.integers(1, 4)) if i else 1]
        if camada < 2:
            nevoa(a, 330 - camada * 6, bruma, .75, 20)
    # Jardim de areia riscada
    a[CHAO:] = degrade([cor(c) for c in ("6a7a44", "5a6a3e", "4a5836", "3a462e", "2b3626", "1e281f", "151e1a",
                                         "0f1616")], W, H - CHAO, 1)
    capim(a, rng, 500, CHAO + 1, CHAO + 90, rampa("8aa050", "62803e", "42602e"), (1, 4))
    d = ((xx - 150) / 104) ** 2 + ((yy - 380) / 17) ** 2
    areia = d < 1 + .02 * np.sin(xx * .7)
    a[areia] = cor("c8bc98")
    a[areia & ((np.sqrt(d) * 11 % 1) < .34)] = cor("a89c7c")
    a[CHAO:] = ilumina(a[CHAO:], luz)
    # A casa de chá à direita
    madeira, papel, palha = ilumina(ESCURA, luz), ilumina(PAPEL, luz), ilumina(PALHA, luz)
    a[caixa(222, 264, W, CHAO + 2)] = madeira[1]
    acesa = m != DIA
    for x0 in (228, 254, 280):
        a[caixa(x0, 272, x0 + 23, 336)] = cor("ffd890") if acesa else papel[3]
        if acesa:
            a[caixa(x0, 272, x0 + 23, 336) & (TRAMA < (330 - yy) / 90)] = cor("f8bc64")
        for x in range(x0 + 7, x0 + 23, 8):
            a[272:336, x] = madeira[2]
        for y in range(284, 336, 13):
            a[y, x0:x0 + 23] = madeira[2]
    a[caixa(218, 336, W, 346)] = madeira[2]  # varanda
    a[336, 218:] = madeira[3]
    a[345, 218:] = madeira[0]
    for x0 in (222, 270, 312):
        a[caixa(x0, 346, x0 + 5, 356)] = madeira[1]
    a[caixa(224, 262, 229, 336)] = madeira[2]
    teto = poligono([(204, 268), (230, 232), (258, 212), (W + 20, 206), (W + 20, 268)])
    fio = np.random.default_rng(4).random((H, W))[yy // 3, (xx * 2 - yy) % W]
    pinta(a, teto, palha, .55 + (fio - .5) * .5 - (yy - 206) / 200, .3)
    a[teto & ~np.roll(teto, -1, 0)] = palha[0]
    a[teto & ~np.roll(teto, 1, 0)] = palha[3]
    a[caixa(250, 208, W, 213)] = madeira[2]
    if acesa:
        brilho(a, 262, 306, 60, .4)
    a = cola(a, objeto(16, 26, lambda t, r: (t.elipse((7, 12), 6, 8, LACA), t.membro((4, 3), (10, 3), 1, 1, FERRO),
                                             t.membro((4, 21), (10, 21), 1, 1, FERRO))), 208, 268)
    a[262:270, 215] = CONTORNO
    # Pedras do jardim, com musgo, e a fonte de bambu
    pedra = ilumina(rampa("2e3438", "4c5658", "74807e", "a0aaa4"), luz)
    for px, py, rx, ry in ((58, 356, 17, 14), (40, 364, 11, 8), (76, 366, 8, 5), (240, 372, 12, 7)):
        pedregulho(a, px, py, rx, ry, pedra)
    copa(a, [(54, 346, 8), (64, 348, 6), (38, 359, 5)], ilumina(BAMBU, luz), 4)
    a = poe(a, 28, 50, 268, 376, lanterna_de_pedra(acesa), luz)
    if acesa:
        brilho(a, 268, 347, 20)
    a = roda_de_fogo(a, rng, luz)
    # A chaleira de ferro num tripé, sobre o fogo
    t = Tela(56, 64)
    for x in (4, 51):
        t.membro((28, 4), (x, 60), 1.3, 1.3, ilumina(BAMBU, luz))
    t.membro((28, 5), (28, 20), .6, .6, FERRO)
    t.membro((20, 26), (24, 20), .8, .8, FERRO)
    t.membro((24, 20), (32, 20), .8, .8, FERRO)
    t.membro((32, 20), (36, 26), .8, .8, FERRO)
    t.elipse((28, 30), 10, 7, FERRO)
    t.membro((37, 29), (43, 25), 2, 1.2, FERRO)
    t.membro((24, 24), (32, 24), 1.2, 1.2, FERRO)
    a = cola(a, t, 76, 312)
    aquece(a, FOGO, m, yy >= CHAO, 120, dentro=False)
    return com_topo(a, a[0, 0])


def shoji(a, x0, y0, x1, y1, m, madeira):
    """Porta de papel, que deixa passar a cor do céu lá fora."""
    c = {AMANHECER: ("f0c8b8", "fbe4d0"), DIA: ("e8ecdc", "fffcf0"), ENTARDECER: ("ec9c68", "fcc88c"),
         NOITE: ("5a6c94", "8494b4")}[m]
    v = caixa(x0, y0, x1, y1)
    a[v] = cor(c[1])
    a[v & (TRAMA < (yy - y0) / (y1 - y0))] = cor(c[0])
    for x in np.linspace(x0, x1 - 2, 4).astype(int):
        a[y0:y1, x:x + (3 if x in (x0, x1 - 2) else 1)] = madeira[1]
    for y in np.linspace(y0, y1 - 2, 6).astype(int):
        a[y:y + 1, x0:x1] = madeira[1]
    a[y1 - 16:y1, x0:x1] = madeira[2]
    a[y1 - 16, x0:x1] = madeira[3]


def katana(tons):
    def desenha(t, r):
        for i in range(30):
            y = 6 + 3 * (i / 29 - .5) ** 2 * 4
            t.membro((3 + i * 1.5, y), (4 + i * 1.5, y), 1.6, 1.6, tons)
        t.membro((49, 8), (50, 9), 2.4, 2.4, OURO)
        t.membro((52, 9), (63, 12), 1.5, 1.4, rampa("2c2832", "484450", "e2d0a0", "fff4d0"))
    return desenha


def dojo(m):
    """Dojô de madeira escura, com um braseiro embutido no chão."""
    rng = np.random.default_rng(181)
    a = np.zeros((H, W, 3), np.uint8)
    madeira = ilumina(ESCURA, LUZ_INTERNA[m])
    parede = ilumina(rampa("5a5040", "8a7c60", "b8a884", "d8caa4"), LUZ_INTERNA[m])
    pinta(a, np.ones((H, W), bool), parede, .6 + (np.random.default_rng(1).random((H, W)) - .5) * .12, .3)
    escurece_o_alto(a, 236, .7)
    # A janela redonda, com um bambu do lado de fora
    fora = ceu(m, {AMANHECER: (184, 252), DIA: (180, 236), ENTARDECER: (184, 254), NOITE: (178, 240)}, raio=16,
               tufos=((164, 262, 34),), faixas=False)
    fuji(fora, 160, 296, 40, 70, m, 300)
    folha_ = ilumina(BAMBU, LUZ_DE_FORA[m])
    for px, inc in ((148, .06), (200, -.05)):
        c = px + (290 - yy) * inc
        h = np.abs(xx - c) < 2.4
        pinta(fora, h, folha_, .8 - (xx - c + 2.4) / 5 * .7, .3)
        fora[h & (yy % 22 < 2)] = folha_[0]
        for i in range(9):
            y, s = 208 + i * 9, 1 if i % 2 else -1
            for j in range(9):
                fora[y + j // 2, int(px + (290 - y) * inc) + s * j] = folha_[1 + i % 3]
    vao = np.hypot(xx - 172, yy - 248) < 33
    moldura(a, vao, 4, "3a2620", "80583c", "1c1418")
    a[vao] = fora[vao]
    a[vao & (np.abs(xx - 172) < .6)] = madeira[1]
    # Portas de papel dos dois lados
    for x0 in (-10, 26, 238, 274, 310):
        shoji(a, max(x0, 0), 208, min(x0 + 34, W), CHAO, m, madeira)
    # Vigas
    for y in (150, 198):
        retangulo(a, 0, y, W, y + 10, "3a2620", "80583c", "1c1418")
    for x0 in (60, 128, 208):
        retangulo(a, x0, 100, x0 + 9, CHAO, "3a2620", "80583c", "1c1418")
    lambri = caixa(137, 300, 208, CHAO)
    tabuas(a, lambri, madeira, 12, 0, 3)
    a[298:301, 137:208] = madeira[3]
    # Rolo com um círculo a pincel
    t = Tela(38, 78)
    t.poligono([(3, 4), (33, 4), (33, 70), (3, 70)], AZUL, .1)
    t.poligono([(6, 8), (30, 8), (30, 66), (6, 66)], PAPEL, .4)
    for y in (4, 71):
        t.membro((1, y), (35, y), 1.7, 1.7, ESCURA)
    for i in range(150):
        g = -1.1 + i / 150 * 5.7
        for k in range(int(3 - i / 75)):
            t.ponto(18 + (8 - k) * math.cos(g), 32 + (8 - k) * math.sin(g), cor("1c1820"))
    t.poligono([(16, 56), (20, 56), (20, 60), (16, 60)], LACA, .3)
    a = cola(a, t, 82, 212)
    # Suporte com as espadas
    retangulo(a, 218, 318, 274, 322, "3a2620", "80583c", "1c1418")
    for x in (224, 262):
        retangulo(a, x, 268, x + 5, CHAO + 8, "3a2620", "80583c", "1c1418")
    for y, tons in ((270, LACA), (284, rampa("16141c", "2c2832", "484450", "8c8894")), (298, AZUL)):
        a = cola(a, objeto(78, 20, katana(tons)), 218, y - 6)

    # Tatames
    a[CHAO:] = degrade([cor(c) for c in ("b8b070", "a09a62", "868254", "6a6846", "4e4e38", "36382c", "242622",
                                         "181a1a")], W, H - CHAO, .8)
    trama = (xx + yy) % 2 == 0
    a[(yy >= CHAO) & trama] = (a[(yy >= CHAO) & trama] * .93).astype(np.uint8)
    for y in (CHAO + 1, CHAO + 22, CHAO + 58):
        a[y:y + 3, :] = cor("22402e")
    for x0, y0, y1 in ((70, CHAO, CHAO + 22), (214, CHAO, CHAO + 22), (150, CHAO + 24, CHAO + 58), (30, CHAO + 60, H),
                       (268, CHAO + 60, H)):
        for y in range(y0, y1):
            x = int(160 + (x0 - 160) * (1 + (y - CHAO) * .006))
            if 0 <= x < W - 3:
                a[y, x:x + 3] = cor("22402e")
    piso = yy >= CHAO
    a[piso] = ilumina(a[piso], LUZ_INTERNA[m])
    # Fogo embutido no chão, com moldura de madeira e cinza
    q = (np.abs(xx - 104) < 34) & (np.abs(yy - 377) < 11)
    a[q] = madeira[2]
    a[q & (yy == 367)] = madeira[3]
    a[q & (yy == 387)] = madeira[0]
    cinza = (np.abs(xx - 104) < 28) & (np.abs(yy - 377) < 7.5)
    a[cinza] = cor("8a8680")
    a[cinza & (TRAMA < .4)] = cor("a8a49c")
    a[cinza & (yy < 372)] = cor("3a3634")
    a = lenha(a, *FOGO)
    a = poe(a, 20, 24, 48, 366, lambda t, r: vaso(t, r, AZUL))
    a[318:344, 48] = ESCURA[2]
    copa(a, [(42, 330, 5), (52, 322, 6), (46, 314, 5)], CEREJA, 6)
    aquece(a, FOGO, m, ~vao, 125)
    return com_topo(a, tuple(int(v) for v in a[0].mean(0) * .8))


def tenshu(a, cx, base, k, m):
    """O castelo ao longe, com os telhados curvos."""
    luz = LUZ_DE_FORA[m]
    branco, telha, pedra = (ilumina(t, luz) for t in (rampa("8a8a98", "c8c8d0", "f0f0f0", "ffffff"),
                                                       rampa("1c2838", "304458", "4c6478", "708a98"),
                                                       rampa("3c4048", "5a606a", "808890", "a8aeb0")))
    saia = (yy >= base - 16 * k) & (yy < base) & (np.abs(xx - cx) < 34 * k + (yy - base + 16 * k) * .5)
    alvenaria(a, saia, pedra, 8, 5)
    y = base - 16 * k
    for i, (meia, alto) in enumerate(((30, 17), (22, 15), (14, 14))):
        meia, alto = meia * k, alto * k
        corpo = (np.abs(xx - cx) < meia) & (yy >= y - alto) & (yy < y)
        a[corpo] = branco[2]
        a[corpo & (xx > cx + meia * .4)] = branco[1]
        for jx in np.arange(cx - meia + 5, cx + meia - 4, 8 * k):
            a[int(y - alto * .55):int(y - alto * .25), int(jx):int(jx) + 3] = cor("ffcf70" if m != DIA else "3c4048")
        aba = 7 * k
        t = (yy >= y - alto - aba) & (yy < y - alto + 3) & (
            np.abs(xx - cx) < meia * .6 + (yy - y + alto + aba) / (aba + 3) * (meia * .4 + 8 * k))
        a[t] = telha[1]
        a[t & (xx % 3 == 0)] = telha[2]
        a[t & ~np.roll(t, -1, 0)] = telha[3]
        y -= alto + aba * .7
    cume = (yy >= y - 9 * k) & (yy < y + 2) & (np.abs(xx - cx) < 3 + (yy - y + 9 * k) * 1.2)
    a[cume] = telha[1]
    a[cume & ~np.roll(cume, 1, 1)] = telha[3]
    for s in (-1, 1):
        a[int(y - 12 * k):int(y - 8 * k), int(cx + s * 3):int(cx + s * 3) + 2] = OURO[3]


def xogum(m):
    """A sala do xogum, com biombos de ouro e a varanda aberta."""
    rng = np.random.default_rng(191)
    a = np.zeros((H, W, 3), np.uint8)
    laca, ouro = ilumina(rampa("16101a", "2e1a22", "4e2a2c", "7a4438"), LUZ_INTERNA[m]), ilumina(OURO, LUZ_INTERNA[m])
    a[:] = laca[1]
    # Teto em quadros, com flores pintadas
    teto = yy < 176
    a[teto & ((xx % 26 < 3) | (yy % 20 < 3))] = laca[2]
    a[teto & ((xx % 26 == 0) | (yy % 20 == 0))] = laca[3]
    d = np.hypot(xx % 26 - 14, (yy % 20 - 11) * 1.2)
    a[teto & (d < 5)] = ouro[1]
    a[teto & (d < 2)] = LACA[2]
    escurece_o_alto(a, 200, .55)
    # O vão da varanda
    fora = ceu(m, {AMANHECER: (134, 254), DIA: (146, 214), ENTARDECER: (146, 254), NOITE: (142, 222)}, raio=18,
               tufos=((130, 246, 40), (214, 226, 40)), faixas=False)
    fuji(fora, 140, 322, 52, 92, m)
    copa(fora, [(x, 326 + 5 * math.sin(x), 13) for x in range(90, 240, 13)], ilumina(CEREJA, LUZ_DE_FORA[m]), 5, -.1)
    tenshu(fora, 196, 326, 1.0, m)
    copa(fora, [(x, 338 + 4 * math.sin(x * 2), 12) for x in range(90, 240, 12)], ilumina(CEREJA, LUZ_DE_FORA[m]), 8)
    vao = caixa(136, 196, 232, CHAO)
    a[vao] = fora[vao]
    for y, h in ((322, 4), (332, 3)):  # parapeito
        g = vao & (yy >= y) & (yy < y + h)
        a[g] = LACA[2]
        a[g & (yy == y)] = LACA[3]
    for x in range(140, 232, 18):
        a[322:CHAO, x:x + 3] = LACA[1]
        a[320:322, x:x + 3] = OURO[3]
    # Biombos dourados: um pinheiro de um lado, um tigre do outro
    for x0, x1 in ((-4, 136), (232, 324)):
        b = caixa(max(x0, 0), 196, min(x1, W), CHAO)
        nuv = np.sin(xx * .05 + yy * .02) + np.sin(yy * .09 + xx * .021)
        pinta(a, b, ouro, .62 + nuv * .1 - (yy - 196) / 700, .5)
    pinho, tronco = ilumina(rampa("12302a", "1e4a3a", "34664a", "5a8a58"), LUZ_INTERNA[m]), ilumina(ESCURA, LUZ_INTERNA[m])
    madeirame(a, [(22, CHAO, 9), (40, 300, 7), (28, 264, 6), (58, 236, 4), (96, 232, 2)], tronco, 2)
    for x, y, l in ((58, 226, 26), (98, 224, 18), (26, 244, 22), (62, 286, 16), (14, 214, 18)):
        m2 = (((xx - x) / l) ** 2 + ((yy - y) / 8) ** 2 < 1) & (yy < y + 4 + 2 * np.sin(xx * .8)) & (xx < 134)
        pinta(a, m2, pinho, .5 - (yy - y) / 16 + .2 * np.sin(xx * 1.3), .5)
    # Garças
    for x, y in ((256, 238), (284, 262)):
        t = Tela(36, 30)
        t.poligono([(16, 14), (2, 2), (20, 8), (30, 1), (24, 14)], PAPEL, .5)
        t.membro((20, 14), (8, 20), 2.6, 1.4, PAPEL)
        t.membro((8, 20), (2, 18), 1.2, .8, PAPEL)
        t.membro((22, 14), (33, 22), 1.6, .6, rampa("16141c", "2c2832", "484450", "6c6874"))
        t.ponto(3, 17, LACA[2])
        a = cola(a, t, x - 18, y - 15)
    for x in list(range(20, 136, 29)) + [232, 261, 290]:  # dobras
        a[196:CHAO, x:x + 2] = laca[0]
        a[196:CHAO, x + 2] = ouro[3]
    for y, h in ((176, 12), (188, 8)):
        retangulo(a, 0, y, W, y + h, "2e1a22", "dca03f" if h == 12 else "7a4438", "16101a")
    for x0 in (132, 230):
        retangulo(a, x0, 176, x0 + 8, CHAO, "8c1f26", "f07850", "4a1218")
        for y in (196, 330):
            retangulo(a, x0 - 1, y, x0 + 9, y + 6, "dca03f", "ffdf83", "6b3d1c")

    # Assoalho de laca, que reflete, com um tapete
    chao_em_perspectiva(a, ("5a2e2a", "4a2626", "3b1f22", "2e191e", "22141a", "191016", "120d13", "0d0a10"), .7, 58)
    ref = a[np.clip(2 * CHAO - yy, 0, H - 1), xx]
    espelho = (yy > CHAO + 2) & (yy < CHAO + 62) & (TRAMA < .62 - (yy - CHAO) / 110)
    a[espelho] = (a[espelho] * .62 + ref[espelho] * .38).astype(np.uint8)
    a[CHAO:CHAO + 3] = ouro[2]
    a[CHAO + 2] = ouro[0]
    piso = yy >= CHAO + 3
    a[piso] = ilumina(a[piso], LUZ_INTERNA[m])
    # Armadura no suporte
    t = Tela(56, 84)
    t.membro((10, 80), (46, 80), 2.4, 2.4, ESCURA)
    t.membro((28, 50), (28, 78), 2, 2, ESCURA)
    for i in range(4):
        t.poligono([(12 - i, 50 + i * 5), (44 + i, 50 + i * 5), (45 + i, 55 + i * 5), (11 - i, 55 + i * 5)],
                   LACA if i % 2 == 0 else OURO, .3)
    t.poligono([(13, 28), (43, 28), (41, 50), (15, 50)], LACA, .2)
    for y in (34, 40, 46):
        t.membro((15, y), (41, y), .7, .7, OURO)
    for s in (-1, 1):
        for i in range(4):
            t.poligono([(28 + s * 15, 28 + i * 5), (28 + s * 25, 30 + i * 5), (28 + s * 25, 34 + i * 5),
                        (28 + s * 15, 33 + i * 5)], LACA if i % 2 == 0 else OURO, .3)
    t.elipse((28, 19), 9, 8, rampa("16141c", "2c2832", "484450", "6c6874"))
    t.poligono([(18, 19), (38, 19), (43, 27), (13, 27)], LACA, .3)
    t.poligono([(22, 20), (34, 20), (33, 28), (23, 28)], [cor("1c1218")] * 4)
    for s in (-1, 1):
        t.membro((28 + s * 3, 13), (28 + s * 9, 7), 1.5, 1.3, OURO)
        t.membro((28 + s * 9, 7), (28 + s * 10, 1), 1.3, .7, OURO)
    a = cola(a, t, 232, 290)
    a = poe(a, 26, 30, 48, 370, lambda t, r: (vaso(t, r, LACA)))
    copa(a, [(38, 338, 7), (50, 332, 9), (44, 326, 8), (56, 340, 5)], CEREJA, 6)
    a = braseiro(a, BRONZE)
    aquece(a, NO_BRASEIRO, m, ~vao | (yy > 320), 120)
    petalas(a, rng, 14, CEREJA, 230)
    return com_topo(a, tuple(int(v) for v in a[0].mean(0) * .8))


REFUGIOS = montanha, bambuzal, dojo, xogum
