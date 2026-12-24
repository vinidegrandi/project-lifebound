"""Compõe e sintetiza a trilha do Lifebound. A música é original deste projeto.

Uso, na raiz do repositório:  python tool/gerar_musica.py   (precisa de numpy e ffmpeg)

Tudo é somado num círculo: o fim de cada nota e o eco passam para o começo, e a
música repete sem emenda. O arquivo leva FOLGA segundos a mais de cada lado,
porque o mp3 acrescenta silêncio; o jogo repete só o miolo (ver lib/som.dart).
"""
import subprocess
from pathlib import Path

import numpy as np

SONS = Path(__file__).resolve().parent.parent / "assets" / "sons"
SR = 44100
FOLGA = .5
rng = np.random.default_rng(12)
NOTAS = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


def hz(nota):
    """'C#5' ou 'Bb4' em hertz."""
    passo = NOTAS[nota[0]] + nota.count("#") - nota[1:].count("b")
    return 440 * 2 ** ((passo + 12 * (int(nota[-1]) + 1) - 69) / 12)


def tempo(n):
    return np.arange(n) / SR


def corda(f, dur, brilho=.5):
    """Corda dedilhada (Karplus-Strong), como harpa ou alaúde."""
    n = int(dur * SR)
    periodo = max(2, round(SR / f))
    onda = rng.uniform(-1, 1, periodo)
    for _ in range(int((1 - brilho) * 6) + 1):
        onda = (onda + np.roll(onda, 1)) / 2
    onda -= onda.mean()
    onda /= np.abs(onda).max()
    voltas = int(n * f / SR) + 2
    perda = .5 ** (1 / (f * dur * .3))
    partes = []
    for _ in range(voltas):
        partes.append(onda)
        onda = perda * (.72 * onda + .28 * np.roll(onda, 1))
    crua = np.concatenate(partes)
    # O período inteiro desafina; a leitura fracionada corrige.
    y = np.interp(np.arange(n) * f * periodo / SR, np.arange(len(crua)), crua)
    return y * np.minimum(1, (n - np.arange(n)) / (.05 * SR))


def envelope(n, ataque, solta):
    t = tempo(n)
    return np.clip(t / ataque, 0, 1) * np.clip((n / SR - t) / solta, 0, 1)


def flauta(f, dur):
    n = int((dur + .12) * SR)
    t = tempo(n)
    vibrato = 1 + .004 * np.sin(2 * np.pi * 5 * t) * np.clip((t - .3) * 3, 0, 1)
    fase = 2 * np.pi * np.cumsum(f * vibrato) / SR
    sopro = np.convolve(rng.normal(0, 1, n), np.ones(12) / 12, "same") * .05
    y = np.sin(fase) + .22 * np.sin(2 * fase) + .1 * np.sin(3 * fase) + sopro
    return y * envelope(n, .07, .14)


def cordas(f, dur, brilho=1.7, ataque=.25, solta=.3):
    """Naipe: três vozes levemente desafinadas."""
    n = int((dur + solta * .6) * SR)
    t = tempo(n)
    y = np.zeros(n)
    for desvio in (-.0035, 0, .004):
        fase = rng.uniform(0, 6.28)
        for h in range(1, 13):
            if f * h < 9000:
                y += np.sin(2 * np.pi * f * (1 + desvio) * h * t + fase * h) / h ** brilho
    return y / 3 * envelope(n, ataque, solta)


def tambor(f=62, dur=.5, pele=.25):
    n = int(dur * SR)
    t = tempo(n)
    grave = np.sin(2 * np.pi * (f * t + f * .9 * .04 * (1 - np.exp(-t / .04)))) * np.exp(-t / .13)
    estalo = np.convolve(rng.normal(0, 1, n), np.ones(5) / 5, "same") * np.exp(-t / .025)
    return grave + pele * estalo


def guizo():
    n = int(.12 * SR)
    ruido = rng.normal(0, 1, n)
    return np.diff(ruido, prepend=0) * np.exp(-tempo(n) / .03)


class Mesa:
    def __init__(self, segundos):
        self.n = int(round(segundos * SR))
        self.seco = np.zeros((self.n, 2))
        self.eco = np.zeros((self.n, 2))

    def poe(self, som, quando, volume, lado=0.0, eco=.3):
        """lado: -1 esquerda, 1 direita."""
        i = (int(round(quando * SR)) + np.arange(len(som))) % self.n
        par = som[:, None] * volume * np.array([np.sqrt((1 - lado) / 2), np.sqrt((1 + lado) / 2)])
        np.add.at(self.seco, i, par)
        np.add.at(self.eco, i, par * eco)

    def grava(self, nome, cauda):
        m = int(cauda * 2 * SR)
        sala = rng.normal(0, 1, (m, 2)) * np.exp(-tempo(m) / cauda * 3)[:, None]
        for c in range(2):
            sala[:, c] = np.convolve(sala[:, c], np.ones(8) / 8, "same")
        sala /= np.sqrt((sala ** 2).sum(0))
        f = np.fft.rfft(self.eco, axis=0) * np.fft.rfft(sala, self.n, axis=0)
        y = self.seco + np.fft.irfft(f, self.n, axis=0)
        y = np.tanh(y / np.abs(y).max() * 1.3) * .82
        k = int(FOLGA * SR)
        y = np.vstack([y[-k:], y, y[:k]])
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-",
                        "-b:a", "96k", str(SONS / nome)], input=(y * 32767).astype("<i2").tobytes(), check=True)
        print(nome, "miolo:", self.n / SR, "s")


def melodia(texto):
    """'A4:2 D5:1 -:3' vira [(nota, início, duração)], em tempos."""
    t, saida = 0.0, []
    for item in texto.split():
        nota, dur = item.split(":")
        if nota != "-":
            saida.append((nota, t, float(dur)))
        t += float(dur)
    return saida, t


def refugio():
    """Valsa lenta em ré dórico: harpa, flauta e um naipe distante."""
    b = 60 / 80
    acordes = {  # baixo, quinta, oitava e terça de cima
        "Dm": ("D3", "A3", "D4", "F4"), "C": ("C3", "G3", "C4", "E4"), "F": ("F3", "C4", "F4", "A4"),
        "G": ("G2", "D3", "G3", "B3"), "Am": ("A2", "E3", "A3", "C4")}
    a1 = "A4:2 D5:1 C5:1.5 B4:.5 A4:1 G4:2 E4:1 G4:3 A4:1 C5:1 A4:1 G4:1.5 F4:.5 E4:1 D4:3 -:3 "
    a2 = "A4:2 D5:1 C5:1.5 B4:.5 A4:1 G4:2 E4:1 G4:3 A4:1 C5:1 F5:1 D5:2 B4:1 D5:3 -:3 "
    meio = "C5:1.5 D5:.5 C5:1 A4:3 G4:1 C5:1 E5:1 D5:1 C5:2 B4:1.5 C5:.5 B4:1 G4:3 A4:1 B4:1 C5:1 A4:3 "
    fila = ("Dm Dm C C F C Dm Dm " "Dm Dm C C F G Dm Dm " "F F C C G G Am Am " "Dm Dm C C F C Dm Dm").split()
    m = Mesa(len(fila) * 3 * b)
    for i, ac in enumerate(fila):
        n = acordes[ac]
        t0 = i * 3 * b
        for j, (k, v) in enumerate(((0, 1), (1, .6), (2, .7), (3, .75), (2, .6), (1, .5))):
            atraso = rng.normal(0, .006)
            m.poe(corda(hz(n[k]), 2.6, .45), t0 + j * b / 2 + .02 + atraso, .34 * v, -.35, .45)
        if i % 2 == 0:
            for k, nota in enumerate((n[0], n[1], n[3])):
                m.poe(cordas(hz(nota), 5.6 * b, 2.2, 1.2, 1.4), t0, .05, (-.5, .1, .5)[k], .8)
    notas, total = melodia(a1 + a2 + meio + a1)
    assert total == len(fila) * 3, total
    for nota, t, d in notas:
        m.poe(flauta(hz(nota), d * b * .96), t * b + .03, .17, .2, .75)
        if 48 <= t < 72:  # na parte do meio, a harpa dobra a flauta
            m.poe(corda(hz(nota) * 2, 1.6, .3), t * b + .03, .1, .45, .6)
    m.grava("musica_refugio.mp3", 1.8)


def luta():
    """Marcha rápida em ré menor: tambores, baixo insistente e trompas."""
    b = 60 / 144
    acordes = {"Dm": ("D2", "A2", "D3", "F3"), "Bb": ("Bb1", "F2", "Bb2", "D3"), "C": ("C2", "G2", "C3", "E3"),
               "Gm": ("G1", "D2", "G2", "Bb2"), "A": ("A1", "E2", "A2", "C#3")}
    parte = "Dm Dm Bb C "
    ponte = "Gm Dm Bb A "
    fila = (parte * 3 + ponte * 2 + parte * 2 + ponte).split()
    a1 = "D5:1.5 A4:.5 D5:1 E5:1 F5:1.5 E5:.5 D5:2 F5:1.5 D5:.5 Bb4:2 E5:1.5 D5:.5 C5:1 E5:1 "
    a2 = "D5:1.5 A4:.5 D5:1 E5:1 F5:1.5 E5:.5 D5:2 F5:1 D5:1 F5:1 G5:1 G5:1.5 E5:.5 C5:2 "
    p1 = "G5:2 F5:1 D5:1 F5:1.5 E5:.5 D5:2 D5:1 C5:1 Bb4:2 C#5:1 E5:1 A4:2 "
    p2 = "G5:1 A5:1 G5:1 F5:1 A5:2 F5:2 F5:1 D5:1 F5:2 E5:2 C#5:2 "
    notas, total = melodia("-:16 " + a1 + a2 + p1 + p2 + a1 + a2 + "-:16")
    assert total == len(fila) * 4, total
    m = Mesa(len(fila) * 4 * b)
    bum, toque, chia = tambor(), tambor(150, .25, .5), guizo()
    for i, ac in enumerate(fila):
        n = acordes[ac]
        t0 = i * 4 * b
        # Baixo em colcheias: tônica insistente com saltos de quinta e oitava
        for j, k in enumerate((0, 0, 2, 0, 1, 0, 2, 1)):
            m.poe(corda(hz(n[k]) * 2, .5, .8), t0 + j * b / 2, .3 if j % 4 == 0 else .2, -.25, .15)
            m.poe(cordas(hz(n[k]), .4 * b, 1.5, .012, .06), t0 + j * b / 2, .13, .15, .15)
        for k, nota in enumerate((n[2], n[1], n[3])):
            m.poe(cordas(hz(nota) * 2, 3.8 * b, 1.9, .12, .2), t0, .06, (-.6, .6, 0)[k], .5)
        # Tambores: marcação forte, com virada a cada quatro compassos
        for t, v in ((0, 1), (1.5, .6), (2, .85), (3.5, .5)):
            m.poe(bum, t0 + t * b, .5 * v, 0, .2)
        for t in (1, 3) if i % 4 < 3 else (1, 2.5, 2.75, 3, 3.25, 3.5, 3.75):
            m.poe(toque, t0 + t * b, .24, .3, .3)
        for j in range(8):
            m.poe(chia, t0 + j * b / 2, .022 if j % 2 else .035, .5, .1)
    for nota, t, d in notas:
        som = cordas(hz(nota) / 2, d * b * .9, 1.25, .04, .1) + .6 * cordas(hz(nota), d * b * .9, 1.7, .05, .1)
        m.poe(som, t * b, .17, .1, .5)
        if t >= 80:  # na volta do tema, uma flauta aguda acompanha
            m.poe(flauta(hz(nota), d * b * .9), t * b, .07, -.4, .5)
    m.grava("musica_luta.mp3", 1.0)


if __name__ == "__main__":
    refugio()
    luta()
