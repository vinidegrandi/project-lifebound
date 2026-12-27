# Strivebound

RPG idle de celular em pixel art medieval. O que a pessoa faz na vida real (academia, leitura, trabalho) fortalece um avatar, que luta sozinho contra monstros medievais e enfrenta um boss por semana.

O design completo está aqui, leia antes de propor ou programar algo:

@docs/design.md

A pesquisa de repositórios parecidos, assets gratuitos e regras das lojas fica em `docs/pesquisa.md`. Consulte quando for escolher uma biblioteca, um asset ou uma integração.

## Como trabalhar neste projeto

- O jogo se chama Strivebound desde 26/12/2026. O nome antigo, Lifebound, continua no repositório, no endereço da página, no pacote do Dart e na chave do progresso salvo (`lifebound.v1`). Não troque esses: outra chave perderia o progresso de quem já joga, e outro endereço quebraria o ícone na tela de início.
- Converse em português do Brasil.
- Tecnologia: Flutter + Flame.
- Primeira versão enxuta: siga a lista de "Primeira versão" do design e não adiante o que está em "Fica para depois".
- Use só ferramentas e assets gratuitos ou open source.
- Antes de usar código ou arte de terceiros, confira a licença. A do código e a da arte costumam ser diferentes. Registre a origem e o crédito de cada asset.
- As ideias ainda estão abertas. Quando uma decisão mudar, atualize `docs/design.md`.

## Situação em 26/12/2026

- O jogo abre na tela inicial (`lib/tela_inicial.dart`), com a logo, que sai de `tool/arte_logo.py`, sobre um cenário próprio, de `tool/arte_abertura.py`. Enquanto ele carrega, `web/index.html` mostra a mesma logo e a mesma fogueira nos mesmos lugares: ao mudar uma medida em um, mude no outro. O aviso de que está pronto sai de `lib/carregamento.dart`.
- Depois dela, na primeira vez, o protótipo abre no formulário inicial (`lib/formulario.dart`), que monta a rotina da pessoa: o que ela pode registrar e em quais dias (`lib/rotina.dart`). Depois, abre no santuário (hub), com nome, nível e XP no alto. Os botões do dia a dia ficam em `lib/painel_santuario.dart`, e o resto, no menu (`lib/painel_menu.dart`), onde entra tudo o que for novo. O que se usa pouco fica em `lib/painel_ajustes.dart`. Dali se registram as atividades, que viram lutas, se distribuem os atributos e se abre a loja. Regras em `lib/progresso.dart`, `lib/atividades.dart`, `lib/refugios.dart`, `lib/ficha.dart` (o que os atributos, a classe, o equipamento e os monstros valem na luta) e `lib/luta.dart`, cenários em `lib/santuario.dart` e `lib/arena.dart` (base em `lib/cena.dart`, hora do dia em `lib/momento.dart`), telas em `lib/jogo.dart` e `lib/painel_*.dart`.
- As cores, as letras, os botões e as molduras ficam em `lib/visual.dart`, e as peças que as telas repetem (cabeçalho, ladrilho, fileira, janela), em `lib/pecas.dart`. Monte telas novas com elas e siga as regras de "Interface", no design.
- Cada classe tem quatro refúgios, nos níveis 1, 8, 16 e 25, e a pessoa alterna entre os que já abriu (`lib/painel_refugios.dart`, com a escolha em `Salvo.refugio`). A lista fica em `lib/refugios.dart` (nome, classe, nível, assento e fogo), os assentos, em `lib/assentos.dart`, e o que o herói faz sentado, em `descansosDe`, de `lib/avatar_arte.dart`. A arte sai de um `tool/refugio_*.py` por classe, com as peças comuns em `tool/refugio_base.py`: para gerar só os refúgios, rode `python3 arte_refugios.py` dentro de `tool/`. O arquivo de cada um tem o nome do valor em `Refugio`, que é também o da função em Python e é gravado no aparelho: não renomeie. O fogo e o assento são desenhados pelo jogo, e o cenário só deixa o lugar deles. O assento e o fogo precisam combinar com o cenário (pedido do autor).
- O herói é criado em `lib/painel_heroi.dart` e desenhado na hora por `lib/avatar_arte.dart`, em peças que podem ser trocadas. As opções e as classes, com o bônus de cada uma, ficam em `lib/avatar.dart`.
- As coreografias das lutas ficam em `lib/ataques.dart` (golpes comuns) e `lib/especiais.dart`, com um arquivo por classe em `lib/especiais/`. Elas usam as poses de `lib/poses.dart`, os efeitos de `lib/efeitos.dart` e os nomes e forças de `lib/golpes.dart`. `tool/previa.dart` abre o jogo já adiantado, na versão de teste, para mostrar algo antes de publicar. O endereço escolhe a classe e o nível: `?classe=samurai&nivel=25`.
- Ao mexer em um número da luta, dos monstros, dos níveis ou da loja, rode `flutter test test/balanco_test.dart`, que simula milhares de lutas. A tabela está em "Balanceamento", no design.
- O dia do jogo vem de `tempoDoJogo`, em `lib/rotina.dart`, e vira às 4h. Use sempre ele nas regras, e nunca `DateTime.now()`.
- Com `--dart-define=teste=true` (`lib/versao.dart`), a engrenagem do menu deixa alternar entre a versão final e a de teste. A de teste tem nível à escolha, com os pontos que a pessoa teria nele (`Progresso.comPontosDoNivel`), tudo da loja, tochas infinitas, qualquer boss, "Pular um dia" e "Recomeçar". Ela é um jogo à parte, salvo em `lifebound.v1.teste`, e as regras perguntam por `Progresso.teste`. A página publicada tem a engrenagem, pela linha de `.github/workflows/publicar.yml`.
- O jogo é só vertical. `lib/orientacao.dart` gira o jogo de volta quando o navegador do celular vira a tela.
- O boss da semana fica em `lib/boss.dart`: quando ele vem, a força dele e a agenda. A tela é `lib/painel_boss.dart`, a luta é `Luta.contraBoss`, e a cena, `Arena(boss: ...)`. Os golpes ficam em `lib/golpes_dos_bosses.dart`. A arte sai de `tool/arte_bosses.py`, com um `tool/boss_*.py` por boss. Os valores de `Boss` guardam os nomes antigos (`preguica` é o Urso Ancestral, e `relogio`, o Ceifador), porque são gravados no aparelho, e a ordem dos quadros e as medidas de cada um ficam em `lib/arte_bosses.dart`. Para criar outro, acrescente um valor em `Boss`, o desenho, o golpe pesado e o troféu, e confira `test/boss_test.dart` e `test/golpes_test.dart`.
- A sala de troféus fica em `lib/tela_trofeus.dart`, com a arte de `tool/arte_sala.py` (armário, nichos e lustre) e `tool/arte_trofeus.py`. Os troféus são genéricos, sem nada do boss. O armário tem quatro nichos: para um quinto boss, ele precisa crescer nos dois arquivos.
- A expedição do dia tem as regras em `lib/expedicao.dart` (portas, bênçãos, tochas e profundidade), a tela em `lib/tela_expedicao.dart`, as peças dela em `lib/painel_expedicao.dart` e a arte em `tool/arte_masmorra.py`. São dez salas, e o Carcereiro, na quinta, é desenhado por `tool/arte_carcereiro.py`. Cada passo é salvo antes da cena, e todo sorteio sai da semente salva. Ao mexer nos números, rode `flutter test test/expedicao_test.dart`.
- As armas e as roupas da loja ficam em `lib/equipamento.dart` (nome, preço e poder) e `lib/arte_itens.dart` (desenho e cores). Cada lugar do corpo dá sempre o mesmo atributo (`Peca.atributo`), e a conta fica em `lib/ficha.dart`. Os nomes dos valores são gravados no aparelho: não renomeie. A loja é `lib/painel_loja.dart`. Toda classe usa todas as armas e roupas, se tiver o atributo que elas pedem (`Item.requisitoPara`, com a conta em `Progresso.podeUsar`). O que já está vestido nunca é tirado. O dano sai do tipo da arma (`TipoDeArma.atributoDoDano`), e não da classe: ao criar um golpe, uma pose ou uma ocupação do refúgio, conte com qualquer arma em qualquer classe.
- Metade dos pontos das atividades é livre: `Atividade.pontosEm` diz o que vai para o atributo, e `livresEm`, o que a pessoa distribui.
- O som usa a Web Audio do navegador (`lib/som_web.dart`). Fora da web o jogo fica mudo: a versão de loja vai precisar de outra implementação de `Som`.
- Já existe progresso salvo no iPhone do Vini. Mudanças no formato salvo precisam continuar lendo o antigo.
- Os monstros são medievais, e a vida real aparece só em pistas no desenho, nunca no nome (decisão do autor, em "Monstros medievais", no design). Eles ficam em `tool/arte_monstros.py` e `tool/arte_rotina.py`, com as peças comuns em `tool/monstro_base.py`.
- A arte, menos a do herói, é gerada por `tool/gerar_arte.py`, que chama os outros `tool/arte_*.py`. Mude o script, não os PNGs. A música é gerada por `tool/gerar_musica.py`, e os sons dos golpes, por `tool/gerar_efeitos.py`.
- O repositório é público e a `main` é publicada no GitHub Pages. Não coloque aqui nada privado nem arte que proíba redistribuição. Registre a origem de cada asset em `docs/creditos.md`.
- Computador do Vini: Windows 11, com VS Code (extensão do Flutter), Git e Flutter 3.50.4 em `%USERPROFILE%\develop\flutter`. Dá para rodar no Edge com `flutter run -d edge --dart-define=teste=true`. Para Android, falta instalar o Android Studio e gerar a pasta com `flutter create --platforms=android .`.
