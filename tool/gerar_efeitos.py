"""Sintetiza os sons dos golpes do Lifebound. São originais deste projeto.

Uso, na raiz do repositório:  python tool/gerar_efeitos.py   (precisa de numpy e ffmpeg)
"""
import subprocess
from pathlib import Path

import numpy as np

SONS = Path(__file__).resolve().parent.parent / "assets" / "sons"
SR = 44100
rng = np.random.default_rng(7)


def tempo(d):
    return np.arange(int(d * SR)) / SR


def varre(t, f0, f1, curva=1.0):
    """Tom que vai de f0 a f1 hertz."""
    k = (t / t[-1]) ** curva
    return np.sin(2 * np.pi * np.cumsum(f0 * (f1 / f0) ** k) / SR)


def ruido(t, f0, f1, largura=.6):
    """Chiado em volta de uma frequência que vai de f0 a f1, bloco a bloco."""
    n, bloco = len(t), 1024
    y = np.zeros(n + 2 * bloco)
    janela = np.hanning(bloco)
    freq = np.fft.rfftfreq(bloco, 1 / SR) + 1
    for i in range(0, n, bloco // 2):
        centro = f0 * (f1 / f0) ** (i / n)
        e = np.fft.rfft(rng.uniform(-1, 1, bloco))
        e *= np.exp(-(np.log2(freq / centro) / largura) ** 2)
        y[i:i + bloco] += np.fft.irfft(e) * janela
    y = y[:n]
    return y / np.abs(y).max()


def sobe_e_some(t, pico, queda):
    """Cresce até o instante pico e depois cai."""
    return np.where(t < pico, (t / pico) ** 1.5, np.exp(-(t - pico) / queda))


def vento():
    t = tempo(.3)
    return ruido(t, 500, 3000, .8) * sobe_e_some(t, .07, .06)


def estrondo():
    t = tempo(1.1)
    grave = varre(t, 150, 30, .4) * np.exp(-t / .3)
    return np.tanh(1.8 * grave + .8 * ruido(t, 700, 70, 1.1) * np.exp(-t / .22))


def carga():
    t = tempo(1.2)
    k = t / t[-1]
    tom = varre(t, 90, 720) + .5 * varre(t, 180, 1446) + .3 * varre(t, 271, 2170)
    treme = .75 + .25 * np.sin(2 * np.pi * (8 * t + 9 * t ** 2))
    return (tom * treme + 1.1 * ruido(t, 250, 5000)) * k ** 1.6 * np.clip((1 - k) / .04, 0, 1)


def sino():
    t = tempo(1.1)
    partes = ((1760, 1, .4), (2643, .6, .25), (4210, .35, .14), (5310, .2, .08))
    return sum(v * np.sin(2 * np.pi * f * t) * np.exp(-t / q) for f, v, q in partes)


def trovao():
    t = tempo(1.4)
    estalo = ruido(t, 5000, 900, 1.6) * np.exp(-t / .05)
    eco = np.zeros_like(t)
    for quando, volume in ((.03, 1), (.09, .7), (.17, .8), (.3, .5), (.46, .4)):
        i = int(quando * SR)
        eco[i:] += volume * np.exp(-t[:len(t) - i] / .16)
    return np.tanh(2.2 * estalo + 1.5 * ruido(t, 260, 60, 1.2) * eco)


def gelo():
    """Cristais que se partem: muitos sininhos curtos e agudos."""
    t = tempo(.9)
    y = .8 * ruido(t, 7000, 3500) * np.exp(-t / .05)
    for _ in range(26):
        i = int(rng.exponential(.12) * SR)
        if i >= len(t) - 400:
            continue
        r = t[:len(t) - i]
        y[i:] += rng.uniform(.1, .5) * np.sin(2 * np.pi * rng.uniform(2400, 8200) * r) * np.exp(-r / rng.uniform(.02, .09))
    return y


def labareda():
    t = tempo(1)
    crepita = np.repeat(rng.uniform(.55, 1, len(t) // 900 + 1), 900)[:len(t)]
    sopro = ruido(t, 300, 900, 1.1) + .5 * ruido(t, 2400, 1200, .9)
    return sopro * crepita * sobe_e_some(t, .09, .26)


def magia():
    t = tempo(.5)
    tom = varre(t, 1300, 420) + .6 * varre(t, 1960, 640) + .3 * np.sin(2 * np.pi * 26 * t) * varre(t, 2600, 900)
    return tom * np.exp(-t / .12) + .4 * ruido(t, 4000, 1500) * np.exp(-t / .08)


def corda():
    """A corda do arco e a flecha que sai."""
    t = tempo(.4)
    corda = varre(t, 210, 120, .5) + .5 * varre(t, 430, 250, .5)
    return corda * np.exp(-t / .05) + .7 * ruido(t, 1800, 4200) * sobe_e_some(t, .05, .07)


for som in (vento, estrondo, carga, sino, trovao, gelo, labareda, magia, corda):
    y = som()
    y = y / np.abs(y).max() * .85
    y[-400:] *= np.linspace(1, 0, 400)
    destino = SONS / f"{som.__name__}.mp3"
    subprocess.run(
        ["ffmpeg", "-y", "-loglevel", "error", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-",
         "-b:a", "96k", str(destino)],
        input=y.astype("<f4").tobytes(), check=True)
    print(destino.name, f"{destino.stat().st_size / 1024:.0f} KB")
