# Lifebound (nome provisório)

RPG idle em pixel art medieval: o que você faz na vida real fortalece o herói, que luta sozinho.

**Jogar:** https://vinidegrandi.github.io/project-lifebound/

O herói descansa no santuário, o ponto de partida do jogo. Toque em "Academia" e ele enfrenta o Brutamontes, ganha força e sobe de nível. Em "Atributos", distribua os pontos de cada nível. O progresso fica só no aparelho.

## Colocar na tela de início do iPhone

1. Abra o link no Safari.
2. Toque em Compartilhar e depois em "Adicionar à Tela de Início".
3. Abra pelo ícone. O progresso do ícone é separado do progresso no Safari, então registre os treinos sempre pelo ícone.

## Desenvolver

- Rodar: `flutter run -d edge`
- Testar: `flutter test`
- Refazer a arte: `python tool/gerar_arte.py` (precisa de numpy e Pillow)
- Publicar: tudo que entra na `main` vai para o site, por `.github/workflows/publicar.yml`

O design está em [docs/design.md](docs/design.md), e a origem da arte e das fontes em [docs/creditos.md](docs/creditos.md).
