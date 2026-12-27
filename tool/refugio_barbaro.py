"""Refúgios do bárbaro: do acampamento na neve ao salão do Rei do Norte."""
from refugio_base import *

GELO = rampa("1e3a5e", "3a6a96", "6aa4c8", "b4dcec", "f0fcff")
NEVE = rampa("6a86a8", "9ab4cc", "c8dce8", "eef6fa")
PELAGEM = rampa("2e2018", "543a28", "80603f", "b0906a")
# Nuvens e montanhas do norte
NOITE_DO_NORTE = ("081226", "0c1c38", "102a4a", "173c5c", "22506c", "34667c", "527e8c", "7c9a9c")


def aurora(a, y0, faixas=(("2fae8a", 0, 34), ("58d8a0", 9, 24), ("7a6ad8", -14, 26))):
    """Luzes do norte, que só aparecem à noite."""
    x = np.arange(W)
    for c, dy, alto in faixas:
        base = y0 + dy + 12 * np.sin(x * .031 + dy) + 5 * np.sin(x * .083 + 1)
        k = (base - yy) / alto
        m = (k > 0) & (k < 1) & (TRAMA < (1 - k) * (.5 + .25 * np.sin(x * .19 + dy)))
        a[m] = (a[m] * .45 + np.array(cor(c)) * .55).astype(np.uint8)


def neve_caindo(a, rng, n, m):
    for _ in range(n):
        x, y = int(rng.integers(0, W)), int(rng.integers(100, CHAO + 70))
        a[y, x] = cor("ffffff") if m == DIA else cor("d8e8f0")


def chao_de_neve(a, rng, m, trilha=True):
    a[CHAO:] = degrade([cor(c) for c in ("e4eef4", "cfdfea", "b6cbdc", "9cb4ca", "7f99b4", "627c9a", "48607e",
                                         "324866")], W, H - CHAO, 1)
    for _ in range(26):  # ondas da neve
        x, y, l = int(rng.integers(-20, W)), int(rng.integers(CHAO + 6, CHAO + 100)), int(rng.integers(18, 60))
        onda = np.abs(yy - y - 2 * np.sin((xx - x) / l * 3.1)) < .7
        onda &= (xx > x) & (xx < x + l)
        a[onda] = (a[onda] * .88).astype(np.uint8)
    if trilha:  # terra à mostra, onde a neve derreteu com o fogo
        d = ((xx - 136) / 74) ** 2 + ((yy - 378) / 14) ** 2 + (TRAMA - .5) * .2 + .07 * np.sin(xx * .4)
        a[d < 1] = cor("8a9aac")
        a[d < .9] = cor("5a5450")
        a[(d < .9) & (TRAMA > .6)] = cor("4c4644")
    a[CHAO:] = ilumina(a[CHAO:], LUZ_DE_FORA[m] if m != NOITE else (1.35, (.68, .8, 1.0), .7))


def pele_esticada(t, r):
    """Couro de bicho num bastidor, para secar."""
    for a, b in (((4, 4), (4, 50)), ((38, 4), (38, 50)), ((2, 8), (40, 8)), ((2, 42), (40, 42))):
        t.membro(a, b, 1.3, 1.3, r(MADEIRA))
    t.poligono([(9, 12), (17, 14), (21, 10), (25, 14), (33, 12), (31, 24), (34, 38), (26, 34), (21, 39), (16, 34),
                (8, 38), (11, 24)], r(PELAGEM), .4)


def totem(t, r):
    """Três cabeças de bicho entalhadas num tronco."""
    for i, (y, tons) in enumerate(((14, CAPA), (38, AZUL), (62, OURO))):
        t.poligono([(6, y - 10), (30, y - 10), (29, y + 12), (7, y + 12)], r(MADEIRA_CLARA), .3 - i * .1)
        for x in (12, 24):
            t.elipse((x, y - 2), 3.4, 3, r(tons))
            t.elipse((x, y - 2), 1.4, 1.4, [CONTORNO] * 4)
        t.poligono([(12, y + 5), (24, y + 5), (22, y + 10), (14, y + 10)], [CONTORNO] * 4)
        for x in (14, 18, 22):
            t.ponto(x, y + 6, r(OSSO)[3])
        t.poligono([(15, y), (21, y), (18, y + 5)], r(tons), .9)
    for lado in (-1, 1):  # asas
        t.poligono([(18 + lado * 12, 4), (18 + lado * 17, 0), (18 + lado * 16, 14), (18 + lado * 12, 18)], r(CAPA), .4)
    t.poligono([(6, 72), (30, 72), (30, 84), (6, 84)], r(MADEIRA_CLARA), 0)


def neve(m):
    """Acampamento no alto da serra gelada."""
    rng = np.random.default_rng(81)
    luz = LUZ_DE_FORA[m]
    a = ceu(m, {AMANHECER: (126, 254), DIA: (164, 176), ENTARDECER: (182, 258), NOITE: (176, 196)}, raio=18,
            noite=NOITE_DO_NORTE)
    if m == NOITE:
        aurora(a, 238)
    longe, perto, pico = {
        AMANHECER: ("a890b4", "7c7298", "fbe0d4"), DIA: ("9cc0dc", "6e98bc", "ffffff"),
        ENTARDECER: ("94587a", "643e66", "fcc8a0"), NOITE: ("2c4a6a", "1c3450", "a8c4d4")}[m]
    serra(a, 330, 92, .8, longe, 52, neve=pico)
    serra(a, 344, 52, 1.5, perto, 10, neve=pico)
    # Pinheiros carregados de neve
    mata, folha_ = ilumina(rampa("1c3a3c", "2c5450"), luz), ilumina(NEVE, luz)

    def pinheiro(px, base, alt):
        for i in range(alt):
            y, larg = base - alt + i, alt * .24 * (i / alt) * (.6 + .4 * ((i % 12) / 12))
            x0, x1 = max(0, int(px - larg)), max(0, min(W, int(px + larg) + 1))
            a[y, x0:x1] = mata[0] if i % 12 > 6 else mata[1]
            if i % 12 < 5:
                a[y, x0:x0 + max(1, int(larg * 1.2))] = folha_[3 - (i % 12) // 2]
    for px, base, alt in ((30, 346, 78), (62, 344, 56), (286, 346, 92), (258, 344, 60), (12, 352, 122), (306, 354, 150)):
        pinheiro(px, base, alt)
    chao_de_neve(a, rng, m)
    # Barraca de couro, com o fogo de dentro aceso
    t = Tela(96, 96)
    couro = ilumina(rampa("4a3428", "7a5a40", "a88460", "d8b890"), luz)
    for x in (40, 47, 54):
        t.membro((47, 14), (x + (x - 47) * 1.2, 1), 1.2, 1, ilumina(MADEIRA, luz))
    t.poligono([(47, 10), (90, 90), (4, 90)], couro, .3)
    t.poligono([(47, 10), (90, 90), (62, 90)], couro, -.2)
    t.poligono([(46, 34), (60, 90), (30, 90)], [cor("2a1a18")] * 4)
    t.poligono([(46, 44), (55, 90), (35, 90)], [cor("8a6440" if m == DIA else "d98a3c")] * 4)
    t.poligono([(46, 34), (42, 62), (28, 90), (36, 60)], couro, 1)
    for x, y in ((66, 66), (72, 74), (22, 72), (18, 80)):
        t.poligono([(x, y - 4), (x + 4, y), (x, y + 4), (x - 4, y)], ilumina(CAPA, luz), .4)
    t.membro((44, 15), (30, 40), 2.4, 1, ilumina(NEVE, luz))
    a = cola(a, t, 206, CHAO - 74)
    a = poe(a, 40, 86, 60, 366, totem, luz)
    a = poe(a, 34, 26, 272, 376, lambda t, r: (t.membro((6, 16), (28, 20), 3, 3, r(MADEIRA_CLARA)),
                                               t.membro((8, 20), (27, 13), 3, 3, r(MADEIRA_CLARA)),
                                               t.membro((7, 9), (26, 10), 2, 2, r(NEVE))), luz)
    a = roda_de_fogo(a, rng, luz)
    neve_caindo(a, rng, 90, m)
    aquece(a, FOGO, m, yy >= CHAO, 120, dentro=False)
    return com_topo(a, a[0, 0], rng if m == NOITE else None)


def ossada(m):
    """Abrigo debaixo das costelas de um gigante."""
    rng = np.random.default_rng(91)
    luz = LUZ_DE_FORA[m]
    a = ceu(m, {AMANHECER: (148, 262), DIA: (160, 200), ENTARDECER: (166, 262), NOITE: (160, 276)}, raio=24,
            noite=NOITE_DO_NORTE, tufos=((110, 246, 44), (206, 236, 40)))
    if m == NOITE:
        aurora(a, 214)
    longe, perto, pico = {
        AMANHECER: ("a890b4", "7c7298", "f0ccc8"), DIA: ("9cc0dc", "7aa0be", "ffffff"),
        ENTARDECER: ("94587a", "643e66", "f0a888"), NOITE: ("2c4a6a", "1c3450", "8caabc")}[m]
    serra(a, 338, 52, .9, longe, 70, neve=pico)
    serra(a, 348, 26, 1.7, perto, 30, neve=pico)
    chao_de_neve(a, rng, m)
    osso = ilumina(rampa("6a5a52", "a0907c", "d4c6a8", "f4ecd4"), luz)
    osso_longe = ilumina(rampa("5a5458", "857a78", "ac9f94", "c8bcac"), luz)
    # As costelas vistas de dentro: arcos que se encontram na coluna, do fundo para a frente
    for i, (rx, ry, esp) in enumerate(((50, 112, 3.6), (70, 142, 4.8), (94, 176, 6.4), (124, 214, 8.4))):
        k = i / 3
        tons = [tuple(int(u * (1 - k) + v * k) for u, v in zip(c1, c2)) for c1, c2 in zip(osso_longe, osso)]
        cy = CHAO + 6 + i * 4
        for lado in (-1, 1):
            quebrada = 7 if (i, lado) == (2, 1) else 15
            pts = []
            for j in range(15):
                g = j / 14 * 1.52 if lado < 0 or quebrada == 15 else j / 14 * .8
                pts.append((160 + lado * rx * math.cos(g) ** .8, cy - ry * math.sin(g), esp * (.5 + .5 * j / 14)))
            madeirame(a, pts, tons, i + 3)
        for ex, ey, dy in ((esp * .9, esp * 1.7, -esp * 1.3), (esp * 1.9, esp * 1.3, 0)):
            m2 = ((xx - 160) / ex) ** 2 + ((yy - cy + ry - dy) / ey) ** 2 < 1
            pinta(a, m2, tons, .62 - ((xx - 160) * .3 + (yy - cy + ry - dy) * .8) / esp * .22, .4)
            a[dilata(m2, 1) & ~m2 & (yy > cy - ry - esp * 3.4)] = tons[0]
    # Peles penduradas entre as costelas da direita, contra o vento
    pele = poligono([(232, 206), (252, 214), (276, 204), (284, 262), (276, 312), (262, 300), (248, 314), (236, 298)])
    pinta(a, pele, ilumina(PELAGEM, luz), .5 + .3 * np.sin(xx * .3 + yy * .05) - (yy - 206) / 400, .6)
    contorna(a, pele, "b0906a" if m != NOITE else "6a7890", "2e2018")
    # O crânio, caído à esquerda
    t = Tela(86, 74)
    t.poligono([(66, 30), (84, 6), (80, 34), (70, 42)], osso, .5)
    t.poligono([(20, 24), (4, 2), (28, 14)], osso, .5)
    t.elipse((50, 36), 26, 24, osso)
    t.poligono([(6, 34), (40, 22), (46, 56), (8, 60)], osso, .5)
    t.elipse((46, 34), 7, 8, [CONTORNO, CONTORNO, cor("1e1622"), cor("2a2030")])
    t.elipse((14, 42), 3, 4, [CONTORNO] * 4)
    for i in range(6):
        t.poligono([(9 + i * 6, 56), (14 + i * 6, 56), (11 + i * 6, 66)], osso, .9)
    t.poligono([(12, 64), (60, 58), (66, 66), (18, 72)], osso, .1)
    a = cola(a, t, 18, CHAO - 58)
    a = poe(a, 40, 54, 262, 370, pele_esticada, luz)
    a = roda_de_fogo(a, rng, luz)
    neve_caindo(a, rng, 60, m)
    aquece(a, FOGO, m, yy >= CHAO, 120, dentro=False)
    return com_topo(a, a[0, 0])


def escudo_redondo(tons, tons2):
    def desenha(t, r):
        t.elipse((15, 15), 13, 13, r(tons))
        for i in range(4):
            g = i * math.pi / 2 + .4
            t.poligono([(15, 15), (15 + 12 * math.cos(g), 15 + 12 * math.sin(g)),
                        (15 + 12 * math.cos(g + .7), 15 + 12 * math.sin(g + .7))], r(tons2), .4)
        t.elipse((15, 15), 4, 4, r(ACO))
        for i in range(8):
            g = i * math.pi / 4
            t.ponto(15 + 11 * math.cos(g), 15 + 11 * math.sin(g), r(ACO)[3])
    return desenha


def galhada(t, r):
    """Cabeça de alce na parede."""
    for s in (-1, 1):
        t.membro((28 + s * 4, 18), (28 + s * 14, 10), 1.8, 1.8, r(OSSO))
        t.membro((28 + s * 14, 10), (28 + s * 25, 12), 3, 1, r(OSSO))
        for x, y in ((10, 3), (16, 1), (22, 3), (26, 6)):
            t.membro((28 + s * 14, 10), (28 + s * x, y), 1.4, .7, r(OSSO))
    t.elipse((28, 22), 6, 7, r(PELAGEM))
    t.membro((28, 26), (28, 33), 4, 3.4, r(PELAGEM))
    for x in (25, 31):
        t.ponto(x, 22, CONTORNO)
        t.ponto(x, 21, CONTORNO)
    t.membro((26, 35), (30, 35), 1, 1, [CONTORNO] * 4)


def casa_comunal(m):
    """O casarão do clã, com o fogo no meio do salão."""
    rng = np.random.default_rng(101)
    a = np.zeros((H, W, 3), np.uint8)
    tabuas(a, np.ones((H, W), bool), rampa("20161a", "3e2820", "5e3e2a", "86603c"), 12, 0, 4, deitadas=True)
    # O telhado de palha, que desce dos dois lados
    x = np.abs(xx - 166)
    telhado = yy < 120 + x * .9
    palha = np.random.default_rng(3).random((H, W))[yy, (xx + yy // 5) % W]
    pinta(a, telhado, rampa("1c1412", "3a2a1a", "5e4626", "8a6a38"), .42 + (palha - .5) * .5 - ((yy - (x * .9).astype(int)) % 16 < 3) * .3, .3)
    escurece_o_alto(a, 236, .6)
    a = ilumina(a, LUZ_INTERNA[m])
    viga = ilumina(rampa("20141a", "47291f", "6b412b", "a9744a"), LUZ_INTERNA[m])
    # Empena aberta, por onde sai a fumaça e entra o céu
    fora = ceu(m, {AMANHECER: (170, 244), DIA: (158, 214), ENTARDECER: (164, 244), NOITE: (166, 222)}, raio=14,
               noite=NOITE_DO_NORTE, tufos=((150, 240, 34), (190, 232, 30)), faixas=False)
    if m == NOITE:
        aurora(fora, 240)
    serra(fora, 266, 26, 1.8, {AMANHECER: "8a7aa0", DIA: "7aa0be", ENTARDECER: "74406a", NOITE: "1c3450"}[m], 40,
          neve={AMANHECER: "f0ccc8", DIA: "ffffff", ENTARDECER: "f0a888", NOITE: "8caabc"}[m])
    vao = poligono([(166, 172), (212, 226), (212, 252), (120, 252), (120, 226)])
    a[dilata(vao, 5) & ~vao] = viga[1]
    contorna(a, dilata(vao, 5) & ~vao, "a9744a", "20141a")
    a[vao] = fora[vao]
    a[vao & (np.abs(xx - 166) < 2.5)] = viga[1]
    # Caibros cruzados, com cabeças de dragão nas pontas
    for s in (-1, 1):
        madeirame(a, [(166 + s * 8, 150, 5), (166 - s * 90, 236, 6), (166 - s * 170, 322, 7)], viga, 5)
    retangulo(a, 0, 258, W, 268, "47291f", "a9744a", "20141a")
    for i in range(2, W, 12):  # entalhes em trança
        a[262:264, i:i + 6] = viga[0]
        a[260:262, i + 6:i + 10] = viga[0]
    for x0 in (40, 214, 288):
        retangulo(a, x0, 258, x0 + 13, CHAO + 4, "5a3626", "a9744a", "20141a")
        for y in range(272, CHAO - 4, 14):
            for d in range(4):
                a[y + d, x0 + 3 + d] = viga[0]
                a[y + d, x0 + 9 - d] = viga[0]
    for x, tons, tons2 in ((72, CAPA, OURO), (190, AZUL, OSSO), (250, VERDE, OURO), (140, OURO, CAPA)):
        a = poe(a, 32, 32, x, 306 if x != 140 else 306, escudo_redondo(tons, tons2))
    a = poe(a, 58, 38, 257, 256, galhada)
    a = poe(a, 58, 38, 76, 256, galhada)

    a[CHAO:] = degrade([cor(c) for c in ("6a4e38", "5a4230", "4a362a", "3a2b24", "2b201d", "1f1818", "161214",
                                         "0f0d11")], W, H - CHAO, 1)
    for _ in range(380):  # palha espalhada
        px, py, l = int(rng.integers(0, W - 7)), int(rng.integers(CHAO + 3, CHAO + 80)), int(rng.integers(3, 7))
        a[py, px:px + l] = [cor("a08048"), cor("7a5e36"), cor("4a3420")][int(rng.integers(0, 3))]
    a[CHAO:CHAO + 3] = cor("20141a")
    piso = yy >= CHAO + 3
    a[piso] = ilumina(a[piso], LUZ_INTERNA[m])
    # Mesa comprida, com o banquete
    retangulo(a, 226, 326, W, 333, "6b412b", "a9744a", "2a1a18")
    for x0 in (232, 296):
        retangulo(a, x0, 333, x0 + 7, 360, "47291f", "6b412b", "1d1214")
    t = Tela(76, 26)
    t.elipse((22, 20), 14, 3, ACO)
    t.elipse((22, 13), 11, 7, rampa("5a2417", "8f4222", "c06a30", "e39a4e"))
    t.membro((31, 10), (38, 5), 1.6, 1.4, OSSO)
    for x in (48, 62):
        t.membro((x, 12), (x, 20), 4, 4, MADEIRA_CLARA)
        t.membro((x + 5, 13), (x + 5, 18), 1.2, 1.2, MADEIRA_CLARA)
        t.membro((x - 3, 9), (x + 3, 9), 2, 2, CERA)
    a = cola(a, t, 228, 304)
    a = poe(a, 28, 34, 56, 362, barril)
    a = poe(a, 28, 34, 36, 372, barril)
    a = poe(a, 28, 34, 266, 382, barril)
    # Fogo comprido, no chão de pedra do meio do salão
    cinza = ((np.abs(xx - 104) < 36) & (np.abs(yy - 377) < 7))
    a[cinza] = cor("2a2226")
    a[cinza & (TRAMA < .35)] = cor("4a3c3c")
    brasas = np.random.default_rng(4).random((H, W))
    a[cinza & (np.abs(xx - 104) < 30) & (brasas < .16)] = cor("ad2c36")
    a[cinza & (np.abs(xx - 104) < 26) & (brasas < .06)] = cor("f58a3c")
    for px in range(68, 142, 12):
        pedregulho(a, px, 369, 6, 3.6)
    a = lenha(a, *FOGO)
    for px in range(66, 146, 13):
        pedregulho(a, px, 386, 6.6, 4.4)
    aquece(a, FOGO, m, ~vao, 135)
    return com_topo(a, tuple(int(v) for v in a[0].mean(0) * .8))


def trono_do_norte(m):
    """O salão do Rei do Norte, dentro da geleira."""
    rng = np.random.default_rng(111)
    a = np.zeros((H, W, 3), np.uint8)
    escuro = rampa("10203c", "1c3a60", "2f5c8a", "5a92b8", "9ccce0")
    rocha(a, np.ones((H, W), bool), escuro, 14, 34, .62, np.clip((yy - 330) / 700, -.3, 0))
    a = ilumina(a, LUZ_INTERNA[m])
    # A abertura na geleira
    fora = ceu(m, {AMANHECER: (166, 262), DIA: (166, 216), ENTARDECER: (166, 260), NOITE: (168, 236)}, raio=16,
               noite=NOITE_DO_NORTE, tufos=((136, 250, 34), (200, 240, 34)), faixas=False)
    if m == NOITE:
        aurora(fora, 214, (("2fae8a", 0, 44), ("58d8a0", 14, 34), ("7a6ad8", -20, 30)))
    serra(fora, 330, 62, 1.1, {AMANHECER: "a890b4", DIA: "9cc0dc", ENTARDECER: "94587a", NOITE: "2c4a6a"}[m], 66,
          neve={AMANHECER: "fbe0d4", DIA: "ffffff", ENTARDECER: "fcc8a0", NOITE: "a8c4d4"}[m])
    serra(fora, 344, 26, 2.1, {AMANHECER: "7c7298", DIA: "6e98bc", ENTARDECER: "643e66", NOITE: "1c3450"}[m], 20)
    vao = poligono([(118, 316), (112, 262), (126, 214), (146, 184), (166, 168), (190, 186), (208, 222), (220, 264),
                    (214, 316)])
    borda = dilata(vao, 7) & ~vao
    rocha(a, borda, GELO, 5, 11, 1, .18)
    a[vao] = fora[vao]
    # Pilares de gelo, com runas acesas
    for cx, l in ((70, 15), (252, 15)):
        pilar = (np.abs(xx - cx) < l + 4 * (np.abs(yy - 250) / 110) ** 2) & (yy > 96) & (yy < CHAO + 4)
        k = (xx - cx + l) / (2 * l)
        pinta(a, pilar, ilumina(GELO, LUZ_INTERNA[m]), .82 - k * .7 + .16 * (np.abs(k - .3) < .06), .5)
        a[pilar & ~np.roll(pilar, -1, 1)] = GELO[0]
        for i, runa in enumerate(("#.#.#.#.##.#", "##.#.##.#.#.", ".#.#######.#", "#..##.#.##.#")):
            for j, ch in enumerate(runa):
                if ch == "#":
                    y, x = 206 + i * 22 + (j // 3) * 3, cx - 5 + (j % 3) * 3
                    a[y:y + 3, x:x + 3] = cor("eaffff")
            brilho(a, cx, 211 + i * 22, 13, .6, (1.05, 1.3, 1.4), (4, 18, 24))
    # Pingentes de gelo no alto
    x = np.arange(W)
    teto = 150 + 10 * np.sin(x * .04)
    for px, larg, comp in ((40, 7, 44), (56, 5, 26), (92, 7, 52), (108, 5, 26), (138, 5, 22), (196, 5, 24), (216, 7, 46),
                           (234, 5, 28), (276, 8, 58), (292, 6, 34)):
        teto = np.maximum(teto, 150 + 10 * math.sin(px * .04) + comp * (1 - np.abs(x - px) / larg))
    gelo_ = yy < teto
    rocha(a, gelo_, ilumina(GELO, LUZ_INTERNA[m]), 8, 18, .5, -.35 + np.clip((yy - 110) / 90, 0, .7))
    a[gelo_ & ~np.roll(gelo_, -1, 1)] = GELO[1]

    # Chão de gelo polido, que devolve a luz
    a[CHAO:] = degrade([cor(c) for c in ("7ab0cc", "5c94b8", "447aa2", "30608a", "224870", "183456", "10243e",
                                         "0b1a2e")], W, H - CHAO, 1)
    reflexo = yy > CHAO + 2
    ref = fora[np.clip(2 * CHAO - yy - 26, 0, H - 1), xx]
    dentro = reflexo & (np.abs(xx - 166) < 46) & (yy < CHAO + 60) & (yy % 3 != 0) & (TRAMA < .7)
    a[dentro] = (a[dentro] * .55 + ref[dentro] * .45).astype(np.uint8)
    for x0, y0, x1, y1 in ((20, 352, 84, 400), (232, 350, 292, 392), (150, 398, 230, 420), (60, 402, 40, 430)):
        for k in range(80):
            u = k / 80
            px, py = int(x0 + (x1 - x0) * u + 6 * abs((u * 3) % 2 - 1)), int(y0 + (y1 - y0) * u)
            if 0 <= px < W:
                a[py, px] = GELO[3]
    a[CHAO:CHAO + 2] = GELO[3]
    a[CHAO:] = ilumina(a[CHAO:], LUZ_INTERNA[m])
    # Pele de urso branco no chão
    urso = rampa("8a98a8", "b8c4cc", "dce6ea", "ffffff")
    pele = ((xx - 168) / 50) ** 2 + ((yy - 380) / 11) ** 2 + .1 * np.sin(xx * .9) < 1
    for px, py in ((126, 370), (128, 392), (212, 370), (212, 392)):
        pele |= ((xx - px) / 15) ** 2 + ((yy - py) / 5) ** 2 < 1
    pinta(a, pele, urso, .62 + .2 * np.sin(xx * .8 + yy), .7)
    a[pele & ~np.roll(pele, -1, 0)] = urso[0]
    # Machados cruzados e o tesouro do clã
    t = Tela(64, 70)
    for s in (-1, 1):
        t.membro((32 - s * 20, 64), (32 + s * 18, 12), 1.8, 1.8, MADEIRA)
        t.poligono([(32 + s * 12, 8), (32 + s * 26, 4), (32 + s * 30, 20), (32 + s * 20, 24)], LAMINA, .4)
        t.poligono([(32 + s * 14, 10), (32 + s * 6, 14), (32 + s * 11, 24), (32 + s * 18, 20)], ACO, .2)
    t.elipse((32, 36), 11, 11, CAPA)
    t.elipse((32, 36), 8, 8, OURO)
    t.elipse((32, 36), 4, 4, ACO)
    a = cola(a, t, 212, 282)
    a = poe(a, 44, 34, 246, 374, bau)
    a = poe(a, 28, 34, 44, 368, barril)
    a = poe(a, 20, 18, 44, 338, caveira)
    a = braseiro(a, rampa("1a1c2c", "343a52", "5c647e", "98a2b8"))
    aquece(a, NO_BRASEIRO, m, ~vao, 120)
    return com_topo(a, tuple(int(v) for v in a[0].mean(0)))


REFUGIOS = neve, ossada, casa_comunal, trono_do_norte
