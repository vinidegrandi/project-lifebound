# Lifebound (nome provisório)

RPG idle de celular em pixel art medieval. O que a pessoa faz na vida real (academia, leitura, trabalho) fortalece um avatar, que luta sozinho contra monstros temáticos e enfrenta um boss por semana.

O design completo está aqui, leia antes de propor ou programar algo:

@docs/design.md

A pesquisa de repositórios parecidos, assets gratuitos e regras das lojas fica em `docs/pesquisa.md`. Consulte quando for escolher uma biblioteca, um asset ou uma integração.

## Como trabalhar neste projeto

- Converse em português do Brasil.
- Tecnologia: Flutter + Flame.
- Primeira versão enxuta: siga a lista de "Primeira versão" do design e não adiante o que está em "Fica para depois".
- Use só ferramentas e assets gratuitos ou open source.
- Antes de usar código ou arte de terceiros, confira a licença. A do código e a da arte costumam ser diferentes. Registre a origem e o crédito de cada asset.
- As ideias ainda estão abertas. Quando uma decisão mudar, atualize `docs/design.md`.

## Situação em 24/12/2026

- Há um protótipo de uma tela: tocar em "Academia" faz o herói lutar e ganhar força. Regras em `lib/progresso.dart` e `lib/luta.dart`, animação em `lib/arena.dart`, tela em `lib/main.dart`.
- A arte é gerada por `tool/gerar_arte.py`. Mude o script, não os PNGs.
- O repositório é público e a `main` é publicada no GitHub Pages. Não coloque aqui nada privado nem arte que proíba redistribuição. Registre a origem de cada asset em `docs/creditos.md`.
- Computador do Vini: Windows 11, com VS Code (extensão do Flutter), Git e Flutter 3.50.4 em `%USERPROFILE%\develop\flutter`. Dá para rodar no Edge com `flutter run -d edge`. Para Android, falta instalar o Android Studio e gerar a pasta com `flutter create --platforms=android .`.
