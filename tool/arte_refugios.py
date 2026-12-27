"""Os refúgios de todas as classes. Cada classe tem os seus em um `refugio_*.py`."""
from multiprocessing import Pool

import refugio_arqueiro
import refugio_barbaro
import refugio_feiticeiro
import refugio_guerreiro
import refugio_rogue
import refugio_samurai
from gerar_arte import salva_momentos

CLASSES = refugio_guerreiro, refugio_rogue, refugio_feiticeiro, refugio_barbaro, refugio_arqueiro, refugio_samurai


def _salva(desenha):
    salva_momentos(desenha, f"refugio_{desenha.__name__}.png")


def gerar():
    # São muitos: cada processador desenha uma parte.
    with Pool() as p:
        p.map(_salva, [r for c in CLASSES for r in c.REFUGIOS], chunksize=1)


if __name__ == "__main__":
    gerar()
