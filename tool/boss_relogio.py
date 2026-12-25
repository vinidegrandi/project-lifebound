"""O Devorador de Horas: um relógio de pêndulo que ganhou pernas e fome."""
import math

from boss_base import esmaga, giro, pedestal, quadro, some
from gerar_arte import OSSO, OURO, anda, cor

MADEIRA = [cor(c) for c in ("2c1420", "57282c", "8a4a34", "bf7a48")]
MADEIRA_T = [cor(c) for c in ("1f0f1a", "3c1c24", "5e3029", "865034")]
MOSTRADOR = [cor(c) for c in ("a88c68", "dcc69a", "f6e9c6", "fffbea")]
ACO = [cor(c) for c in ("1d2133", "3e4763", "707d99", "b9c6d8")]
FUNDO = [cor(c) for c in ("0c0812", "180e1e", "24152a", "341f38")]
BRASA = [cor(c) for c in ("c8321c", "f47a1c", "ffc83c", "fff6b0")]
TINTA = cor("24182a")
BRASA_T = [cor(c) for c in ("451424", "86251f", "d2571f")]


def engrenagem(t, c, r, dentes, ang, rampa, furo=True):
    for i in range(dentes):
        a = math.radians(ang + i * 360 / dentes)
        t.membro((c[0] + math.cos(a) * (r - 1), c[1] + math.sin(a) * (r - 1)),
                 (c[0] + math.cos(a) * (r + 3), c[1] + math.sin(a) * (r + 3)), 2.2, 1.8, rampa)
    t.elipse(c, r, r, rampa)
    if furo:
        t.elipse(c, r * .58, r * .58, FUNDO)
        for i in range(3):
            a = math.radians(ang + i * 60)
            d = (math.cos(a) * r * .6, math.sin(a) * r * .6)
            t.membro((c[0] - d[0], c[1] - d[1]), (c[0] + d[0], c[1] + d[1]), 1.5, 1.5, rampa)
        t.elipse(c, r * .28, r * .28, rampa)


def ponteiro(t, a, ang, comp, rampa=ACO, larg=2.2):
    """Um ponteiro de relógio: haste, anel e ponta de espada."""
    m = anda(a, ang, comp * .5)
    t.membro(a, m, larg, larg * .7, rampa)
    e = anda(a, ang, comp * .62)
    lado = giro(e[0], e[1], -ang)
    t.poligono([lado(-larg * 1.9, -1), lado(0, -comp * .16), lado(larg * 1.9, -1), lado(0, comp * .4)], rampa, .6)
    t.poligono([lado(0, -comp * .16), lado(larg * 1.9, -1), lado(0, comp * .4)], rampa, -.1)


def braco(t, ombro, a, frente, comp=(30, 30), gira=0, abre=20):
    r = OURO
    cot = anda(ombro, a[0], comp[0])
    mao = anda(cot, a[1], comp[1])
    escuro = [cor(c) for c in ("4a2a18", "7a4c22", "a87830", "d2a850")]
    if not frente:
        r = escuro
    # Corrente no braço, latão no antebraço
    n = 5
    for i in range(n + 1):
        q = anda(ombro, a[0], comp[0] * i / n)
        t.elipse(q, 4.4 if i % 2 else 3.2, 3.2 if i % 2 else 4.4, ACO)
        t.elipse(q, 1.6, 1.2, FUNDO)
    for i in range(3):
        ang = a[2] + (i - 1) * abre
        ponteiro(t, anda(mao, ang, 4), ang, 36 if i == 1 else 30, ACO, 3)
    t.membro(cot, mao, 6.6, 8.4, r)
    for k in (.25, .8):
        q = anda(cot, a[1], comp[1] * k)
        g = giro(q[0], q[1], -a[1])
        t.membro(g(-8 - k, 0), g(8 + k, 0), 1.8, 1.8, r)
    t.elipse(mao, 6.6, 6.6, r)
    t.elipse(cot, 6, 6, r)
    engrenagem(t, ombro, 11 if frente else 9, 9, gira, r)


def relogio(sobe=0, tronco=0, braco_f=(-52, -18, -14), braco_t=(58, 128, 150), hora=248, minuto=114, pendulo=0,
            olho=0, porta=1, pes=(0, 0), gira=0, bala=None, sino=0, brasa=0, abre=20):
    t = quadro()
    co, se = math.cos(math.radians(tronco)), math.sin(math.radians(tronco))

    def p(x, y):
        y += 14
        return 14 + x * co - y * se, -14 + x * se + y * co - sobe

    # Braço de trás
    braco(t, p(36, -100), braco_t, False, (24, 25), -gira, abre)
    # Pés de leão
    for x, e, r in ((24, pes[1], MADEIRA_T), (-20, pes[0], MADEIRA)):
        t.membro(p(x, -20), (14 + x - 3, -9 - e), 9, 8, OURO)
        t.elipse((14 + x - 8, -6 - e), 12, 6, OURO)
        for i in range(3):
            t.membro((14 + x - 15 + i * 6, -4 - e), (14 + x - 20 + i * 6, -.8 - e), 2.4, .8, OSSO)

    # O lado do armário, na sombra, e a frente
    def caixa(x0, x1, y0, y1, fundo, luz=.4, rampa=MADEIRA):
        t.poligono([p(x1, y0), p(x1 + fundo, y0 - 3), p(x1 + fundo, y1 - 3), p(x1, y1)], MADEIRA_T, .1)
        t.poligono([p(x0, y0), p(x1, y0), p(x1, y1), p(x0, y1)], rampa, luz)

    caixa(-26, 22, -92, -24, 14)
    # Porta: a boca
    a, b, c, d = -19, 15, -88, -31
    t.poligono([p(a - 3, c - 2), p(b + 3, c - 2), p(b + 3, d + 3), p(a - 3, d + 3)], OURO, .3)
    t.poligono([p(a, c), p(b, c), p(b, d), p(a, d)], FUNDO, -.6)
    # Engrenagens lá dentro, com brasa
    if brasa:
        t.elipse(p(-2, -34), 16 * min(1, brasa), 20 * brasa, [BRASA_T[0]] * 4)
        t.elipse(p(-2, -33), 14 * min(1, brasa), 12 * brasa, [BRASA_T[1]] * 4)
        t.elipse(p(-2, -32), 11 * min(1, brasa), 6 * brasa, [BRASA_T[2]] * 4)
    engrenagem(t, p(-11, -43), 6, 7, gira * 2, MADEIRA_T, False)
    engrenagem(t, p(8, -45), 7, 8, -gira * 2 + 12, MADEIRA_T, False)
    # Pêndulo, a língua
    if bala is None:
        o = p(-2, -88)
        k = anda(o, pendulo, 40)
        t.membro(o, k, 1.3, 1.3, OURO)
        t.elipse(k, 9, 9, OURO)
        t.elipse((k[0] - 1, k[1] - 1), 5.4, 5.4, [OURO[1], OURO[2], OURO[3], OURO[3]])
    # Dentes de madeira e latão
    for i in range(5):
        x = a + 3.4 + i * 6.8
        t.poligono([p(x - 3.4, c - .5), p(x + 3.4, c - .5), p(x, c + (13 if i in (0, 4) else 9))], OSSO, .8)
        t.poligono([p(x - 3.4, d + .5), p(x + 3.4, d + .5), p(x, d - (12 if i in (0, 4) else 8))], OSSO, .3)
    for x, y0, y1 in ((-23, -86, -52), (19, -80, -40), (-24, -46, -34), (28, -84, -50), (32, -60, -34), (18.5, -36, -31)):
        for k in range(int(y1 - y0)):
            t.ponto(*p(x + (k // 9) % 2, y0 + k), MADEIRA[1] if x < 24 else MADEIRA_T[0])
    # Rodapé e degraus
    caixa(-31, 27, -28, -14, 15, .7)
    t.membro(p(-31, -28), p(27, -28), 1.8, 1.8, OURO)
    for x in (-22, -2, 18):
        t.poligono([p(x - 5, -21), p(x, -25), p(x + 5, -21), p(x, -17)], OURO, .5)
    # Cabeça: o mostrador
    caixa(-33, 29, -148, -94, 15, .4)
    t.poligono([p(-37, -94), p(33, -94), p(29, -88), p(-33, -88)], MADEIRA, .9)
    t.membro(p(-37, -94), p(33, -94), 1.8, 1.8, OURO)
    for x, y0, y1 in ((-30, -144, -128), (26, -142, -122), (-29, -112, -98), (25, -112, -97), (34, -140, -104), (39, -130, -100)):
        for k in range(int(y1 - y0)):
            t.ponto(*p(x + (k // 7) % 2, y0 + k), MADEIRA[1] if x < 29 else MADEIRA_T[0])
    for x, y in ((-29, -146), (25, -146), (-29, -97), (25, -97)):
        t.elipse(p(x, y + (3 if y < -120 else -1)), 2.2, 2.2, OURO)
    m = p(-2, -121)
    t.elipse(m, 27, 26, OURO)
    t.elipse(m, 23.5, 22.5, MOSTRADOR)
    for i in range(12):
        f = math.radians(i * 30)
        q = (m[0] + math.sin(f) * 20, m[1] - math.cos(f) * 19)
        if i % 3 == 0:
            t.elipse(q, 1.7, 1.7, [TINTA] * 4)
        else:
            t.ponto(*q, TINTA)
            t.ponto(q[0] + 1, q[1], TINTA)
    # Olhos em brasa, com sobrancelhas de latão
    for lado, ex in ((-1, m[0] - 10), (1, m[0] + 8)):
        ey = m[1] - 3
        t.elipse((ex, ey), 7, 6, FUNDO)
        if olho >= 0:
            t.elipse((ex - 1, ey + .5), 4.2 + olho, 3.8 + olho, BRASA)
        else:
            for k in range(-3, 4):
                t.ponto(ex + k, ey, BRASA[1])
        t.membro((ex - 7, ey - 6 + (lado == 1) * 4.5), (ex + 7, ey - 6 + (lado == -1) * 4.5), 2, 1.5, OURO)
    # Ponteiros: o bigode
    o = (m[0] - 1, m[1] + 6)
    for ang, comp in ((hora, 17), (minuto, 21)):
        ponteiro(t, o, 180 - ang, comp, [TINTA, TINTA, cor("4a3450"), cor("7a6480")], 2)
    t.elipse(o, 2.8, 2.8, OURO)
    # Frontão partido, com o sino
    t.poligono([p(-39, -148), p(35, -148), p(33, -154), p(-37, -154)], MADEIRA, .9)
    t.poligono([p(33, -148), p(48, -151), p(47, -157), p(33, -154)], MADEIRA_T, .2)
    for lado, x0 in ((-1, -36), (1, 32)):
        pts = [p(x0, -154), p(x0 - lado * 2, -166), p(x0 - lado * 14, -172), p(x0 - lado * 24, -160), p(x0 - lado * 26, -154)]
        t.poligono(pts, MADEIRA, .4 if lado < 0 else .1)
        t.elipse(p(x0 - lado * 19, -166), 4.6, 4.6, OURO)
    s = giro(*p(-2, -186), sino)
    t.membro(s(0, -3), s(0, 0), 3, 2, OURO)
    t.poligono([s(-6, 2), s(6, 2), s(8, 14), s(12, 19), s(-12, 19), s(-8, 14)], OURO, .5)
    t.poligono([s(2, 2), s(6, 2), s(8, 14), s(12, 19), s(5, 19)], OURO, -.1)
    t.membro(s(-12, 20), s(12, 20), 1.6, 1.6, OURO)
    t.elipse(s(0, 23), 2.8, 2.8, ACO)
    # Braço da frente
    braco(t, p(-36, -96), braco_f, True, (27, 28), gira, abre)
    if bala:
        # O pêndulo sai pela boca, na ponta da corrente
        o = p(-6, -66)
        n = 15
        for i in range(n):
            k = i / n
            q = (o[0] + (bala[0] - o[0]) * k, o[1] + (bala[1] - o[1]) * k + math.sin(k * math.pi) * bala[2])
            t.elipse(q, 3.6 if i % 2 else 2.4, 2.4 if i % 2 else 3.6, ACO)
        t.elipse(bala[:2], 15, 15, OURO)
        t.elipse((bala[0] - 2, bala[1] - 2), 9, 9, [OURO[1], OURO[2], OURO[3], OURO[3]])
    return t.fecha()


def quadros():
    q = []
    for i in range(6):  # 0-5 parado, no tique-taque
        f = i / 6 * math.tau

        def s(d):
            return math.sin(f + d)

        q.append(relogio(sobe=.8 * max(0, s(0)), tronco=1.4 * s(0), braco_f=(-52 + 2 * s(1), -16 + 4 * s(1.4), -12 + 5 * s(2)),
                         braco_t=(58 + 3 * s(2), 126 + 5 * s(2.4), 148 + 5 * s(3)), pendulo=17 * s(1.57), gira=i * 40 / 6,
                         brasa=.75 + .12 * s(1), olho=-1 if i == 4 else 0, sino=5 * s(0)))
    # 6-11 garrada: ergue os ponteiros e corta para baixo
    q.append(relogio(tronco=6, sobe=1, braco_f=(-112, -168, -176), braco_t=(70, 130, 150), olho=.6, brasa=.9, gira=20, pendulo=14))
    q.append(relogio(tronco=8, sobe=2, braco_f=(-132, -178, -196), braco_t=(76, 134, 152), olho=1, brasa=1, gira=34, pendulo=20))
    q.append(relogio(tronco=-8, braco_f=(-82, -70, -58), braco_t=(66, 120, 140), olho=1, brasa=1, gira=70, pendulo=-22))
    q.append(relogio(tronco=-9, braco_f=(-74, -52, -34), braco_t=(64, 118, 138), olho=1, brasa=.9, gira=78, pendulo=-16))
    q.append(relogio(tronco=-5, braco_f=(-62, -34, -20), braco_t=(62, 122, 142), olho=.4, brasa=.85, gira=60, pendulo=6))
    q.append(relogio(tronco=-2, braco_f=(-55, -20, -14), braco_t=(60, 124, 146), brasa=.8, gira=50, pendulo=14))
    # 12-13 leva golpe
    q.append(relogio(sobe=1, tronco=9, braco_f=(-70, -60, -50), braco_t=(80, 120, 130), olho=-1, brasa=.5, pendulo=24, sino=-20,
                     hora=235, minuto=125))
    q.append(relogio(tronco=4, braco_f=(-60, -36, -28), braco_t=(68, 124, 140), olho=-1, brasa=.6, pendulo=-12, sino=12,
                     hora=235, minuto=125))
    # 14-25 Hora Extra: o sino toca, as horas voam e o pêndulo sai pela boca
    for i in range(6):
        l = 1 if i % 2 else -1
        q.append(relogio(sobe=1 + (i % 2), tronco=2 * l, braco_f=(-70 - 8 * i, -110 - 12 * i, -120 - 12 * i),
                         braco_t=(80 + 4 * i, 140 + 5 * i, 160), hora=248 + 60 * i, minuto=114 + 150 * i, sino=24 * l,
                         olho=.4 + .25 * i, brasa=.8 + .06 * i, pendulo=20 * l, gira=i * 14, abre=26))
    ponto = dict(hora=0, minuto=0, olho=1.8, abre=30)
    q.append(relogio(tronco=9, sobe=2, braco_f=(-118, -160, -170), braco_t=(120, 160, 170), brasa=1.15, pendulo=24, gira=90, **ponto))
    q.append(relogio(tronco=-6, braco_f=(-100, -150, -160), braco_t=(96, 120, 130), brasa=1.15, gira=100, bala=(-70, -40, 0), **ponto))
    q.append(relogio(tronco=-9, braco_f=(-94, -142, -150), braco_t=(100, 126, 130), brasa=1.1, gira=110, bala=(-122, -22, 2), **ponto))
    q.append(relogio(tronco=-5, braco_f=(-90, -120, -120), braco_t=(90, 120, 130), hora=0, minuto=0, olho=1, gira=100, bala=(-88, -16, 10),
                     brasa=1))
    q.append(relogio(tronco=-2, braco_f=(-72, -70, -60), braco_t=(74, 120, 140), hora=300, minuto=60, olho=.4, brasa=.9, gira=60,
                     bala=(-44, -30, 8)))
    q.append(relogio(braco_f=(-56, -24, -18), braco_t=(62, 124, 146), brasa=.8, gira=20, pendulo=-24))
    # 26-31 a corda acaba e ele desmonta
    fim = dict(olho=-1, hora=186, minuto=174)
    q.append(relogio(sobe=2, tronco=12, braco_f=(-96, -130, -140), braco_t=(110, 130, 140), brasa=.6, pendulo=24, sino=-26, **fim))
    q.append(relogio(sobe=-1, tronco=-6, braco_f=(-30, -6, 0), braco_t=(30, 20, 14), brasa=.3, pendulo=-10, sino=18, **fim))
    q.append(esmaga(relogio(sobe=-3, tronco=7, braco_f=(-24, 0, 6), braco_t=(26, 12, 8), sino=-34, **fim), .86))
    chao = esmaga(relogio(sobe=-5, tronco=-10, braco_f=(-40, -30, -20), braco_t=(40, 26, 20), sino=48, **fim), .62)
    q += [chao, some(chao, .4), some(chao, .8)]
    return q


def trofeu():
    """O mostrador, parado na hora em que ele caiu."""
    t = pedestal()
    t.membro((-6, -23), (6, -23), 2, 2, OURO)
    m = (0, -34)
    t.elipse(m, 10.5, 10.5, OURO)
    t.elipse(m, 8, 8, MOSTRADOR)
    for i in range(0, 12, 3):
        f = math.radians(i * 30)
        t.ponto(m[0] + math.sin(f) * 6.4, m[1] - math.cos(f) * 6.4, TINTA)
    t.membro(m, (m[0], m[1] - 5), .9, .6, [TINTA] * 4)
    t.membro(m, (m[0] - 3.6, m[1] + 1.6), .9, .6, [TINTA] * 4)
    t.membro((0, -45), (0, -46), 2, 2, OURO)
    return t.fecha()
