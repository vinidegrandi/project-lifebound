"""Os bosses da semana, um por mês. Olham para a esquerda, como os monstros.

Cada quadro é grande, então a folha tem várias linhas de `COLUNAS` quadros. A
ordem dos movimentos está em lib/arte_bosses.dart: se mudar aqui, mude lá. Cada
boss é desenhado em um boss_*.py. O nome dos arquivos é o do valor em `Boss`,
que fica gravado no aparelho e por isso não muda, mesmo que o boss mude.
"""
from PIL import Image

import boss_dragao
import boss_hidra
import boss_relogio
import boss_urso
from boss_base import ALTURA, COLUNAS, LARGURA
from gerar_arte import IMAGENS

# Os quadros e o canto do rosto, de 56 x 60, no primeiro quadro
BOSSES = {
    "preguica": (boss_urso.quadros, (90, 58)),
    "hidra": (boss_hidra.quadros, (102, 38)),
    "dragao": (boss_dragao.quadros, (68, 46)),
    "relogio": (boss_relogio.quadros, (122, 20)),
}


def gerar():
    for nome, (quadros, (x, y)) in BOSSES.items():
        q = quadros()
        q[0].crop((x, y, x + 56, y + 60)).save(IMAGENS / f"boss_{nome}_rosto.png")
        img = Image.new("RGBA", (LARGURA * COLUNAS, ALTURA * -(-len(q) // COLUNAS)))
        for i, quadro in enumerate(q):
            img.paste(quadro, (i % COLUNAS * LARGURA, i // COLUNAS * ALTURA))
        img.save(IMAGENS / f"boss_{nome}.png", optimize=True)


if __name__ == "__main__":
    gerar()
