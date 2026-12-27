"""Refúgios do rogue: da gruta escondida ao salão da guilda."""
from refugio_base import *

UMIDA = rampa("12131f", "20233a", "343a55", "505a78", "7a88a0")


def gruta(m):
    """Uma caverna na encosta, com a boca aberta para o mar."""
    rng = np.random.default_rng(21)
    fora = ceu(m, {AMANHECER: (206, 254), DIA: (196, 214), ENTARDECER: (212, 262), NOITE: (204, 226)}, 286, raio=16,
               tufos=((176, 236, 40), (236, 214, 40)), faixas=False)
    mar = {AMANHECER: ("5a5a86", "8a7a9c", "e8b0a0"), DIA: ("2a6a9a", "3f8cb8", "bfe4ee"),
           ENTARDECER: ("4a2f56", "84465c", "f2ab5c"), NOITE: ("101c34", "1d3352", "6f8d90")}[m]
    agua(fora, caixa(0, 286, W, CHAO + 4), [cor(c) for c in mar])
    ilha = (yy > 286 - 12 * np.clip(1 - np.abs(xx - 236) / 26, 0, 1) ** .6) & (yy < 287)
    fora[ilha] = (np.array(cor(mar[0])) * .8).astype(np.uint8)

    a = np.zeros((H, W, 3), np.uint8)
    d = np.hypot((xx - 200) / 1.05, (yy - 262) * .62)
    ang = np.arctan2(yy - 262, xx - 200)
    boca = d < 44 + 4 * np.sin(ang * 5 + 1) + 3 * np.sin(ang * 9) + 2 * np.sin(ang * 17)
    boca &= yy < 334 + 3 * np.sin(xx * .3)
    # Quanto mais longe da boca, mais escura a pedra
    luz = np.clip(.1 - (d - 50) / 300, -.4, .1)
    rocha(a, np.ones((H, W), bool), UMIDA, 4, 26, 1.15, luz)
    # Teto baixo, com estalactites, mais perto de quem olha
    x = np.arange(W)
    teto = 158 + 14 * np.sin(x * .021 + .4) + 3 * np.sin(x * .13)
    for px, larg, comp in ((52, 9, 58), (74, 6, 30), (96, 8, 46), (122, 5, 22), (146, 7, 34), (236, 7, 34),
                           (260, 10, 60), (284, 7, 40), (30, 8, 34)):
        teto = np.maximum(teto, 158 + 14 * math.sin(px * .021 + .4) + comp * (1 - np.abs(x - px) / larg) ** 1.0)
    frente = yy < teto
    rocha(a, frente, rampa("0c0d16", "161828", "242840", "363c58"), 12, 20, .7, -.02)
    a[frente & ~np.roll(frente, -1, 1)] = cor("0c0d16")
    a[frente & ~np.roll(frente, 1, 1)] = cor("505a78")
    borda = moldura(a, boca, 5, "2a3048", "7a88a0", "12131f")
    rocha(a, borda, UMIDA, 9, 9, 1, .16)
    a[boca] = fora[boca]
    a[~boca] = ilumina(a[~boca], LUZ_INTERNA[m])

    piso = yy >= CHAO + 2 * np.sin(xx * .11) + 1.5 * np.sin(xx * .31)
    chao = np.zeros_like(a)
    chao_de_terra(chao, ("4a4f66", "3d4258", "323649", "282b3c", "1e2030", "161724", "10111b", "0c0d15"), rng)
    a[piso] = ilumina(chao[piso], LUZ_INTERNA[m])
    a[piso & ~np.roll(piso, 1, 0)] = cor("6a7490")
    # Poça que devolve a luz da boca da gruta
    poca = ((xx - 214) / 30) ** 2 + ((yy - 384) / 5) ** 2 < 1
    agua(a, poca, [cor(c) for c in mar])
    contorna(a, poca, "161724", "6a7490")
    # Estalagmites no fundo
    for px, larg, alt in ((36, 12, 46), (54, 8, 26), (290, 14, 52), (272, 7, 24), (142, 5, 14)):
        t = np.clip((CHAO + 4 - yy) / alt, 0, 1)
        m2 = (np.abs(xx - px) < larg * (1 - t) ** .8) & (yy >= CHAO + 4 - alt) & (yy < CHAO + 4)
        pinta(a, m2, ilumina(UMIDA, LUZ_INTERNA[m]), .55 - (xx - px) / larg * .4, .4)
    # Escada de corda na boca, por onde se entra
    for lado in (0, 11):
        for y in range(206, 338):
            a[y, 168 + lado + round(math.sin(y * .06))] = cor("a9744a")
    for y in range(214, 336, 9):
        a[y, 168 + round(math.sin(y * .06)):180 + round(math.sin(y * .06))] = cor("d0a068")
        a[y + 1, 168:180] = cor("4a2c1c")
    a = pendura(a, 68, 178, 262)
    # O que ele roubou até agora
    a = poe(a, 44, 34, 250, 362, bau)
    a = poe(a, 24, 26, 226, 364, saco)
    a = poe(a, 24, 26, 66, 356, lambda t, r: caixote_pequeno(t, r))
    a = poe(a, 10, 18, 66, 338, vela)
    brilho(a, 66, 325, 16)
    a = roda_de_fogo(a, rng)
    aquece(a, FOGO, m, ~boca & ~poca, 125)
    return com_topo(a, tuple(int(v) for v in a[0].mean(0) * .7))


def caixote_pequeno(t, r):
    t.poligono([(2, 6), (22, 6), (22, 24), (2, 24)], r(MADEIRA_CLARA), 0)
    t.membro((3, 7), (21, 7), 1.3, 1.3, r(MADEIRA_CLARA))
    t.membro((3, 23), (21, 23), 1.3, 1.3, r(MADEIRA_CLARA))
    t.membro((4, 21), (20, 9), 1.2, 1.2, r(MADEIRA_CLARA))


def telhados(m):
    """Um terraço entre os telhados da cidade."""
    luz = LUZ_DE_FORA[m]
    a = ceu(m, {AMANHECER: (132, 262), DIA: (168, 176), ENTARDECER: (176, 252), NOITE: (166, 212)}, raio=26,
            noite=("0b0f22", "121a36", "1b274a", "283a60", "3a5074", "506a84", "6d8792", "8c9f98"))
    # A cidade, em três fileiras
    rng = np.random.default_rng(8)
    fundo, meio, perto, janela = {
        AMANHECER: ("a68cab", "7f6d95", "5c5278", "ffe0a0"), DIA: ("9dbfd6", "7ea3bd", "5f85a2", "3f5f7c"),
        ENTARDECER: ("9c5668", "74405e", "4e2e50", "ffcf70"), NOITE: ("31466a", "24345a", "192546", "ffcf70")}[m]

    def casario(base, c, larg, alto, acesas):
        x = -6
        while x < W:
            l, h = int(rng.integers(*larg)), int(rng.integers(*alto))
            corpo = caixa(x, base - h, x + l, CHAO)
            ponta = l // 2 + 3
            telha = (yy < base - h) & (yy > base - h - ponta * 1.1 + np.abs(xx - x - l / 2) * 1.1)
            a[corpo | telha] = cor(c)
            a[telha & ~np.roll(telha, 1, 1)] = np.minimum(np.array(cor(c)) + 24, 255)
            for jy in range(base - h + 5, base, 11):
                for jx in range(x + 4, x + l - 4, 8):
                    if rng.random() < acesas:
                        a[jy:jy + 4, max(jx, 0):max(jx + 3, 0)] = cor(janela)
            x += l + int(rng.integers(0, 3))

    casario(296, fundo, (16, 26), (6, 28), .2)
    # A catedral, com duas torres e a rosácea acesa
    for cx in (76, 108):
        a[caixa(cx - 8, 222, cx + 8, CHAO)] = cor(meio)
        agulha = (yy < 222) & (yy > 180) & (np.abs(xx - cx) < (yy - 180) * .22)
        a[agulha] = cor(meio)
        a[170:181, cx] = cor(meio)
        for y in (232, 252):
            a[y:y + 9, cx - 3:cx - 1] = cor(janela)
            a[y:y + 9, cx + 2:cx + 4] = cor(janela)
    a[caixa(76, 250, 108, CHAO)] = cor(meio)
    a[np.hypot(xx - 92, yy - 264) < 6] = cor(janela)
    a[(np.hypot(xx - 92, yy - 264) < 6) & ((xx == 92) | (yy == 264))] = cor(meio)
    casario(318, meio, (20, 32), (4, 26), .3)
    casario(340, perto, (24, 38), (2, 20), .4)

    telha = ilumina(rampa("3a1a22", "6a2c2c", "9a4a38", "c87850"), luz)
    parede = ilumina(rampa("5a4a40", "8a7560", "b8a080", "dcc8a0"), luz)
    pedra = ilumina(rampa("2e2c38", "4c4a58", "6e6c78", "96949c"), luz)
    viga = ilumina(MADEIRA, luz)

    def telhado(m2, inclina):
        """Telhas curvas, em fileiras que acompanham a queda do telhado."""
        v = yy - np.abs(xx - inclina) * .0
        fila = v // 7
        curva = ((xx + fila % 2 * 4) % 8 - 4) / 4
        pinta(a, m2, telha, np.where(v % 7 == 6, .05, .62 - curva * .3 - (v % 7) * .04), .4)
        a[m2 & ~np.roll(m2, 1, 0)] = telha[3]

    # Casa da direita, com a janela do sótão acesa
    corpo = caixa(236, 262, W, CHAO + 10)
    a[corpo] = parede[1]
    pinta(a, corpo, parede, .5 - (xx - 236) / 260 + (TRAMA - .5) * .1, .5)
    for x0 in (236, 262, 300):
        retangulo(a, x0, 262, x0 + 5, CHAO + 10, "000000")
        a[262:CHAO + 10, x0:x0 + 5] = viga[1]
        a[262:CHAO + 10, x0] = viga[3]
    a[262:266, 236:] = viga[1]
    a[300:304, 236:] = viga[1]
    vao = ogiva(283, 9, 316, 338, 0)
    moldura(a, vao, 2, "47291f", "94633d", "2a1a18")
    acesa = m != DIA
    a[vao] = cor("f0a848" if acesa else "3a4a68")
    a[vao & (yy < 318)] = cor("ffd980" if acesa else "5a7090")
    a[vao & ((xx == 283) | (yy == 322))] = cor("47291f")
    telhado(poligono([(226, 266), (262, 206), (W + 30, 206), (W + 30, 266)]), 262)
    # Trapeira
    t2 = poligono([(262, 256), (262, 232), (278, 216), (294, 232), (294, 256)])
    a[t2] = parede[1]
    v2 = ogiva(278, 6, 236, 250, 0)
    a[dilata(v2, 2)] = viga[1]
    a[v2] = cor("ffcf70" if acesa else "3a4a68")
    a[v2 & (xx == 278)] = viga[1]
    beiral = poligono([(256, 236), (278, 211), (300, 236), (300, 241), (278, 217), (256, 241)])
    telhado(beiral, 278)
    # Cata-vento em forma de gato
    a[186:207, 262] = CONTORNO
    for i, l in enumerate((".#.#........", ".###.......#", ".####.....#.", "..#########.", "..########..", "..#.#..#.#..",
                           "..#.#..#.#..")):
        for j, ch in enumerate(l):
            if ch == "#":
                a[180 + i, 257 + j] = CONTORNO
    # Chaminé à esquerda, com fumaça
    cham = caixa(40, 268, 70, CHAO + 6)
    alvenaria(a, cham, ilumina(rampa("4a2420", "7a3e30", "a25c44", "c88868"), luz), 12, 6)
    a[cham & (xx == 40)] = telha[3]
    topo = caixa(36, 262, 74, 269)
    a[topo] = pedra[2]
    contorna(a, topo, "a0a0a8" if m != NOITE else "6a7a98", "24222e")
    for x0 in (43, 58):
        a[caixa(x0, 250, x0 + 9, 262)] = telha[1]
        a[caixa(x0, 250, x0 + 2, 262)] = telha[3]
        a[caixa(x0 - 1, 249, x0 + 10, 252)] = telha[2]
    fumo = np.array(ilumina(cor("c8c4cc"), luz))
    for i in range(7):
        fx, fy, r = 63 + i * 3 + 5 * math.sin(i), 243 - i * 13, 5 + i * 1.7
        f = (np.hypot(xx - fx, yy - fy) < r) & (TRAMA < .62 - i * .075)
        a[f] = (a[f] * .4 + fumo * .6).astype(np.uint8)

    # Terraço de lajotas, com um parapeito baixo
    chao_em_perspectiva(a, ("7a5a50", "694c46", "583f3e", "473335", "36282c", "281e24", "1c161c", "131016"), .7, 26)
    a[CHAO:] = ilumina(a[CHAO:], luz)
    muro = caixa(0, 332, 236, CHAO + 3)
    alvenaria(a, muro & ~cham, pedra, 22, 8)
    tampa = caixa(0, 327, 236, 333) & ~cham
    a[tampa] = pedra[2]
    a[tampa & (yy == 327)] = pedra[3]
    a[tampa & (yy == 332)] = pedra[0]
    # Varal com um pano, e a corda com gancho
    for x in range(74, 236):
        y = 292 - round(26 * ((x - 74) / 162)) + round(14 * math.sin((x - 74) / 162 * math.pi))
        a[y, x] = viga[0]
        for x0, l, h, c in ((186, 13, 19, "8c1f33"), (204, 10, 14, "d8d0c0"), (218, 12, 22, "2f5f9a")):
            if x0 <= x < x0 + l:
                tons = ilumina([np.array(cor(c)) * k for k in (.6, .85, 1.05)], luz)
                a[y + 1:y + h + int((x - x0) % 5 == 2), x] = tons[1]
                a[y + 1:y + h, x] = tons[2 if (x - x0) % 5 < 2 else 1 if (x - x0) % 5 < 4 else 0]
    a = poe(a, 32, 30, 262, 372, caixote, luz)
    a = poe(a, 22, 24, 262, 344, lambda t, r: vaso(t, r, VERDE), luz)
    a = poe(a, 24, 26, 238, 374, saco, luz)
    a = braseiro(a, luz=luz)
    aquece(a, NO_BRASEIRO, m, yy >= 327, dentro=False)
    return com_topo(a, a[0, 0])


def cais(m):
    """Armazém de contrabandistas, aberto para o porto."""
    rng = np.random.default_rng(31)
    fora = ceu(m, {AMANHECER: (150, 258), DIA: (150, 246), ENTARDECER: (156, 262), NOITE: (152, 244)}, 296, raio=15,
               tufos=((130, 232, 50), (206, 218, 56)), faixas=False)
    serra(fora, 298, 20, .9, {AMANHECER: "9a80a4", DIA: "86b0c8", ENTARDECER: "8a4a62", NOITE: "24385a"}[m], 20, 297)
    mar = {AMANHECER: ("5a5a86", "8a7a9c", "f0b8a0"), DIA: ("2a6a9a", "3f8cb8", "c8e8f0"),
           ENTARDECER: ("5a3458", "94505c", "f8b868"), NOITE: ("0e1a32", "1d3352", "7f9d9c")}[m]
    agua(fora, caixa(0, 296, W, CHAO + 4), [cor(c) for c in mar])
    brilhante = caixa(0, 298, W, CHAO) & (np.abs(xx - {AMANHECER: 150, DIA: 150, ENTARDECER: 156, NOITE: 152}[m])
                                          < 5 + (yy - 296) * .25) & (yy % 3 == 0) & (TRAMA < .6)
    fora[brilhante] = cor(mar[2])
    # O navio, de velas pretas recolhidas pela metade
    casco = ilumina(rampa("1a1016", "35201e", "54342a", "7a5238"), LUZ_DE_FORA[m])
    vela_ = ilumina(rampa("1c1622", "322a3c", "4a4056", "6a5e78"), LUZ_DE_FORA[m])
    corpo = poligono([(168, 302), (176, 316), (232, 316), (246, 292), (234, 298), (178, 300)])
    pinta(fora, corpo, casco, .7 - (yy - 292) / 40, .4)
    for x, y0 in ((190, 226), (214, 216)):
        fora[y0:302, x:x + 2] = casco[1]
        for vy, l, h in ((y0 + 8, 11, 20), (y0 + 34, 14, 26)):
            v = (yy >= vy) & (yy < vy + h) & (np.abs(xx - x) < l + 2 * np.sin((yy - vy) / h * 3.1))
            pinta(fora, v, vela_, .75 - (xx - x + l) / (2 * l) * .5, .5)
            fora[vy, x - l:x + l] = casco[3]
    fora[212:217, 216:226] = cor("ad2c36")
    for x in range(246, 214, -1):
        fora[292 - (246 - x) * 2 if 292 - (246 - x) * 2 > 226 else 226, x] = casco[1]

    a = np.zeros((H, W, 3), np.uint8)
    tabuas(a, np.ones((H, W), bool), rampa("1e1a22", "33292c", "4a3a36", "665044"), 13, 0, 5)
    escurece_o_alto(a, 236, .68)
    vao = ogiva(176, 62, 246, CHAO + 4, 0)
    vao &= yy > 206
    a[~vao] = ilumina(a[~vao], LUZ_INTERNA[m])
    # Batente de vigas
    viga = ilumina(MADEIRA, LUZ_INTERNA[m])
    aro = dilata(vao, 7) & ~vao & (yy < CHAO)
    pinta(a, aro, viga, .55, .5)
    contorna(a, aro, "94633d", "1d1214")
    a[vao] = fora[vao]
    # Porta erguida por correntes, no alto do vão
    grade = vao & (yy < 218)
    a[grade] = viga[0]
    a[grade & ((xx - 176) % 9 < 2)] = viga[2]
    # Polia com corda e gancho
    for x0 in (0,):
        a[188:198, :] = viga[1]
        a[188, :] = viga[3]
        a[197, :] = viga[0]
    a = cola(a, objeto(20, 20, lambda t, r: (t.elipse((9, 9), 7, 7, MADEIRA_CLARA), t.elipse((9, 9), 2.4, 2.4, FERRO))),
             120, 192)
    a[208:262, 135] = cor("a9744a")
    a[208:262:4, 135] = cor("4a2c1c")
    a = cola(a, objeto(12, 14, lambda t, r: (t.membro((6, 0), (6, 5), 1, 1, FERRO), t.membro((6, 5), (9, 9), 1, 1, FERRO),
                                             t.membro((9, 9), (5, 11), 1, 1, FERRO), t.membro((5, 11), (2, 8), 1, .6, FERRO))),
             129, 260)
    # Rede de pesca na parede da direita
    rede = poligono([(246, 214), (300, 208), (306, 262), (282, 276), (252, 262)])
    corda = ((xx + yy) % 9 == 0) | ((xx - yy) % 9 == 0)
    a[rede & corda] = ilumina(cor("a08a64"), LUZ_INTERNA[m])
    for x, y in ((252, 262), (268, 270), (282, 276), (296, 268)):
        a = cola(a, objeto(8, 8, lambda t, r: t.elipse((3, 3), 2.6, 2.6, CAPA)), x - 3, y - 3)
    # Mapa do tesouro na da esquerda
    a = cola(a, objeto(38, 30, mapa), 50, 248)

    chao_em_perspectiva(a, ("6a5040", "5a4336", "4a372e", "3a2c28", "2b2222", "1e191b", "151216", "0f0e13"), .55, 60)
    a[CHAO:CHAO + 3] = cor("2a1a18")
    piso = yy >= CHAO
    a[piso] = ilumina(a[piso], LUZ_INTERNA[m])
    inclina, tinta, forca = FEIXE[m]
    luz_do_mar = (yy > CHAO + 3) & (yy < CHAO + 40) & (np.abs(xx - 176 - (yy - CHAO) * inclina) < 56 - (yy - CHAO) * .3) & (TRAMA < .55)
    a[luz_do_mar] = np.clip(a[luz_do_mar] * (1 + np.array(tinta) * forca * .8), 0, 255).astype(np.uint8)
    # Mercadoria
    a = poe(a, 32, 30, 266, CHAO + 8, caixote)
    a = poe(a, 32, 30, 262, CHAO - 21, caixote)
    a = poe(a, 28, 34, 292, CHAO + 12, barril)
    a = poe(a, 28, 34, 48, CHAO + 8, barril)
    a = poe(a, 28, 34, 70, CHAO + 4, barril)
    a = poe(a, 28, 34, 58, CHAO - 26, barril)
    a = poe(a, 24, 26, 240, 366, saco)
    a = poe(a, 40, 20, 236, 378, lambda t, r: moedas(t, r, 34, 14))
    a = pendura(a, 236, 196, 238)
    a = pendura(a, 100, 196, 234)
    a = braseiro(a)
    aquece(a, NO_BRASEIRO, m, ~vao | (yy > CHAO), 125)
    return com_topo(a, tuple(int(v) for v in a[0].mean(0) * .8))


def mapa(t, r):
    """Um mapa do tesouro, com o caminho pontilhado até o X."""
    t.poligono([(2, 3), (35, 1), (34, 27), (3, 26)], OSSO, .2)
    for x, y, rx, ry in ((11, 10, 6, 4), (26, 18, 6, 5)):
        t.elipse((x, y), rx, ry, VERDE)
    for x, y in ((8, 21), (11, 20), (14, 18), (16, 15), (19, 13), (22, 13)):
        t.ponto(x, y, CAPA[2])
    for d in (-2, -1, 0, 1, 2):
        t.ponto(26 + d, 16 + d, CAPA[2])
        t.ponto(26 + d, 16 - d, CAPA[2])


def guilda(m):
    """Salão da guilda dos ladrões, com tudo o que ela juntou."""
    rng = np.random.default_rng(41)
    a = np.zeros((H, W, 3), np.uint8)
    # Papel de parede verde escuro, com lambris embaixo
    a[:] = cor("1f3a38")
    d = (np.abs((xx % 20) - 10) + np.abs((yy % 24) - 12) * .8)
    a[d < 5] = cor("2a4d46")
    a[d < 2] = cor("6b5a34")
    a[(np.abs(d - 8) < .7)] = cor("264540")
    lambri = yy > 290
    tabuas(a, lambri, rampa("22141a", "3d2424", "5c3830", "80543c"), 22, .02, 2)
    a[caixa(0, 286, W, 292)] = MADEIRA[2]
    a[286] = MADEIRA_CLARA[2]
    a[291] = MADEIRA[0]
    escurece_o_alto(a, 236, .7)
    for x0 in (22, 206, 292):
        retangulo(a, x0, 100, x0 + 11, CHAO, "3a231c", "94633d", "1d1214")
    retangulo(a, 0, 168, W, 180, "3a231c", "94633d", "1d1214")
    a = ilumina(a, LUZ_INTERNA[m])

    # Janela redonda, no nível da rua
    fora = ceu(m, {AMANHECER: (172, 246), DIA: (166, 228), ENTARDECER: (180, 246), NOITE: (172, 232)}, raio=11,
               tufos=((160, 252, 34),), faixas=False)
    casa = {AMANHECER: "7f6d95", DIA: "7ea3bd", ENTARDECER: "74405e", NOITE: "24345a"}[m]
    for x0, y0 in ((146, 254), (164, 260), (182, 250)):
        fora[(yy > y0 - 6 + np.abs(xx - x0 - 8)) & (xx >= x0 - 2) & (xx < x0 + 18)] = cor(casa)
    vao = np.hypot(xx - 172, yy - 240) < 23
    moldura(a, vao, 4, "6b412b", "a9744a", "2a1a18")
    a[vao] = fora[vao]
    a[vao & (((xx - 172) % 12 == 0) | (yy == 240))] = CONTORNO

    # Cortinas de veludo nas pontas
    for x0, x1, lado in ((228, 292, 1), (-6, 22, -1)):
        k = (xx - x0) / (x1 - x0)
        pano = (xx >= x0) & (xx < x1) & (yy >= 180) & (yy < 216 + 26 * np.abs(np.sin(k * 3.14 * 2)) - 8)
        pinta(a, pano, ilumina(ROXO, LUZ_INTERNA[m]), .45 + .35 * np.sin(xx * .55 + yy * .02), .5)
        a[pano & ~np.roll(pano, -1, 0)] = OURO[2]
    # Quadro torto, de moldura dourada
    t = Tela(46, 44)
    t.poligono([(5, 3), (42, 7), (38, 41), (1, 37)], OURO, .5)
    t.poligono([(8, 7), (38, 10), (35, 37), (5, 34)], AZUL, .1)
    t.poligono([(12, 34), (16, 25), (28, 26), (31, 36)], CAPA, .2)
    t.elipse((22, 19), 5, 6, OSSO)
    t.membro((17, 13), (27, 14), 2, 2, COURO)
    t.membro((19, 21), (25, 22), .7, .7, COURO)
    a = cola(a, t, 236, 226)
    # Cofre aberto, com barras de ouro
    retangulo(a, 246, 296, 290, CHAO + 4, "2b2f45", "7e879c", "17192a")
    retangulo(a, 252, 302, 284, CHAO - 2, "0f0b18")
    for i, (l, y) in enumerate(((4, 340), (3, 333), (2, 326))):
        for j in range(l):
            x = 268 - l * 4 + j * 8
            retangulo(a, x, y - 5, x + 7, y + 2, "dca03f", "ffdf83", "6b3d1c")
    a = cola(a, objeto(12, 52, lambda t, r: (t.poligono([(1, 1), (10, 5), (10, 48), (1, 51)], FERRO, .1),
                                             t.elipse((5, 24), 3, 4, OURO))), 288, 296)
    chao_em_perspectiva(a, ("5a3a34", "4c302e", "3e2829", "302124", "24191e", "1a1318", "120e13", "0d0a0f"), .6, 30)
    a[CHAO:CHAO + 3] = cor("1d1214")
    piso = yy >= CHAO + 3
    a[piso] = ilumina(a[piso], LUZ_INTERNA[m])
    a, boca = lareira(a, ilumina(rampa("1d2a30", "31464a", "4c6666", "74908a"), LUZ_INTERNA[m]), 46, 264,
                      prateleira=MADEIRA_CLARA, chamine=30)
    # Brasão da guilda: duas adagas e uma moeda
    t = Tela(40, 44)
    t.poligono([(6, 4), (34, 4), (34, 24), (20, 40), (6, 24)], OURO, 0)
    t.poligono([(8, 6), (32, 6), (32, 23), (20, 37), (8, 23)], ROXO, .1)
    for s in (-1, 1):
        t.membro((20 - s * 7, 26), (20 + s * 6, 10), 1.2, .8, LAMINA)
        t.membro((20 - s * 8, 28), (20 - s * 10, 31), 1.2, 1.2, COURO)
    t.elipse((20, 19), 4.4, 4.4, OURO)
    a = cola(a, t, 84, 206)
    for x in (62, 70, 140):
        a = poe(a, 10, 18, x, 255, vela)
        brilho(a, x, 243, 15)
    a = poe(a, 20, 18, 126, 255, caveira)

    tapete(a, 172, 378, 66, 15, "a8692a", "472a68", "6d4596")
    if m != DIA:
        a = pendura(a, 226, 180, 214, raio=30)
    a = poe(a, 64, 30, 262, 376, lambda t, r: moedas(t, r, 60, 26))
    a = poe(a, 44, 34, 246, 364, bau)
    a = poe(a, 20, 24, 46, 366, lambda t, r: vaso(t, r, OURO))
    aquece(a, NA_LAREIRA, m, ~vao & ~boca, 130)
    return com_topo(a, tuple(int(v) for v in a[0].mean(0) * .8))


REFUGIOS = gruta, telhados, cais, guilda
