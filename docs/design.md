# Strivebound: design do jogo

Resumo da conversa por voz de 23/12/2026. As ideias são iniciais: nas palavras do autor, nada está 100% decidido.
O que veio do autor e o que foi sugestão do Claude está separado, para ficar fácil mudar.

## A ideia

Um jogo de celular que mostra o progresso da sua vida acontecendo em tempo real.

É difícil perceber que você está evoluindo quando nada "clica". O jogo é essa ajuda visual: você vê a caminhada que fez e tudo por que passou. O que você faz na vida real fortalece um personagem de RPG medieval, que luta sozinho na tela.

- **Gênero:** tracker de progresso + RPG idle. Ninguém joga ativamente, só registra e assiste.
- **Plataforma:** celular, com publicação na App Store e no Google Play como objetivo final.
- **Só na vertical:** "jamais no horizontal" (decisão do autor em 25/12/2026). Se a pessoa vira o celular, o jogo não vira junto. No navegador do iPhone, que não deixa travar a tela, o jogo gira de volta. Em um tablet ou computador, ele fica em uma coluna em pé, no meio da tela.
- **Visual:** pixel art medieval, na linha de Dark Souls, mas talvez não tão sombrio.

## Como funciona

1. **Criar o avatar.** O personagem é customizável.
2. **Responder um formulário.** Com o que trabalha, se treina, pratica esporte ou estuda. As respostas decidem o que dá para registrar.
3. **Registrar o dia.** Parte manual, parte automática, para a pessoa não ter que anotar tudo.
4. **Ganhar recompensas.** Experiência, níveis, moedas e pontos de atributo.
5. **Assistir às lutas.** O personagem enfrenta monstros medievais. Cada atividade tem o seu, com uma pista dela no desenho.
6. **Enfrentar o boss da semana.** O resultado depende de como foi a semana.

### Logo e tela inicial

Pedido do autor em 26/12/2026: uma logo para o jogo e uma tela inicial, com "PRESS TO START ou algo assim", no lugar da tela escrita "Carregando...". O desenho e os detalhes são proposta do Claude:

- **Logo:** letras de ferro, frias em cima e em brasa embaixo, como se saíssem da forja. O "I" de STRIVE é uma espada que atravessa BOUND, e o pano vermelho amarrado no punho é o "bound", o que prende a pessoa ao próprio esforço.
- **Carregando:** só a logo e a fogueira acesa no escuro. Quando o jogo fica pronto, o cenário aparece em volta delas.
- **Tela inicial:** um cenário só dela. O autor não quis o refúgio no fundo e pediu algo "introdutório", talvez parecido com o Firelink Shrine, "só que vazio". É um santuário na beira de um penhasco, sem ninguém: a fogueira acesa, duas estátuas de cavaleiros e, no fim da estrada, o castelo contra o sol nascendo. É sempre a mesma hora. "Toque para começar" pisca embaixo, qualquer lugar da tela serve, e o refúgio entra depois do toque. Havia também a espada da logo fincada ao lado da fogueira, que o autor pediu para tirar.
- Ela aparece sempre que o jogo abre do zero, e não ao voltar de outro app. O toque também libera a música no iPhone.

### Santuário (hub)

Pedido do autor em 24/12/2026: um hub principal, a área segura do jogo, com o clima do Firelink Shrine de Dark Souls 1. A arte é própria.

- O personagem fica no centro, com um cenário de fundo. A câmera é afastada e ele aparece sem o elmo, sentado, alternando pequenas atividades, que dependem da classe.
- O cenário muda conforme a classe e o nível, e a pessoa alterna entre os que já abriu: ver "Refúgios de cada classe".
- O fundo segue a hora do celular, no santuário e na luta (pedido do autor em 24/12/2026): sol nascendo de manhã, sol forte ao meio-dia, sol se pondo no fim da tarde e lua à noite. Nos refúgios fechados, isso aparece pelas janelas. Horários iguais o ano todo: amanhecer às 5h, dia às 8h, entardecer às 16h e noite às 18h. O autor pediu o sol se pondo por volta das 18h; os outros são sugestão do Claude.
- Uma barra no alto mostra o nome que a pessoa deu ao personagem e o nível.
- Uma aba de atributos permite pôr os pontos livres no atributo que a pessoa quiser.
- O botão "Lutar" abre a lista de atividades na metade de baixo da tela, com rolagem. Ao tocar em uma, o monstro dela aparece na metade de cima e a luta acontece ali. Em telas baixas, a lista desce durante a luta para o golpe caber (sugestão do Claude).
- Música e efeitos sonoros fazem parte do jogo. Há um botão para desligar o som.
- Um botão "2x", durante a luta, faz ela passar em dobro, e a escolha fica salva. Ele também vale na expedição, mas não no boss (pedido do autor em 26/12/2026).
- Os outros botões entram aos poucos.

Botões do refúgio, pedido do autor em 24/12/2026: um ícone de lojinha animado para a loja e mais destaque para "Meu herói" e "Minha rotina", ou um menu à parte. Em 27/12/2026, por voz, ele achou que a tela ia ficar "muito poluída" com os troféus, o cenário e o que ainda vem, e aprovou a ideia de mostrar só o essencial e o que é temporário. O arranjo é proposta do Claude:

- **Na tela, só o que se usa todo dia:** "Lutar", "Expedição", a loja e o "Menu". O ouro vai para o que ainda falta fazer no dia: primeiro as lutas e, com tudo registrado, a expedição.
- A loja é uma barraca com toldo listrado, e o vendedor joga uma moeda para o alto. O desenho inteiro é o botão, com o nome no balcão. Se o celular pede menos movimento, ela fica parada.
- **O que é temporário aparece sobre o cenário e depois some,** como o rosto do boss.
- **O menu guarda o resto,** em botões com desenho: "Meu herói", "Atributos", "Minha rotina", "Cenário", "Troféus" e "Boss", com os dias que faltam para ele chegar. O que o jogo ganhar entra ali, em mais uma fileira, e o cenário continua limpo. A seta de cada tela volta para o menu, e tocar no cenário o fecha.
- O número de pontos livres aparece no botão "Menu" e, dentro dele, em "Atributos".
- A engrenagem, no alto do menu, abre os "Ajustes". Hoje eles só têm a troca entre a versão final e a de teste, e por isso ela não vai aparecer no jogo das lojas. As próximas configurações entram ali.
- A frase do refúgio diz quantas lutas ainda esperam hoje, ou que está tudo feito.

#### Refúgios de cada classe

Pedido do autor em 24/12/2026: cada classe tem o seu refúgio, que continua evoluindo com o nível. O guerreiro fica com os que já existiam, o rogue começa em uma caverna, e o feiticeiro, em um lugar de estudo, cheio de livros. Em 26/12/2026, completou: a fogueira e o tronco aparecerem até no castelo "não faz o menor sentido". O assento, o fogo e o que há em volta precisam combinar com o cenário. Os refúgios do bárbaro, do arqueiro e do samurai, os outros níveis do rogue e do feiticeiro e todos os nomes são sugestão do Claude.

| Classe | Nível 1 | Nível 25 | Nível 50 | Nível 75 |
|---|---|---|---|---|
| Guerreiro | Santuário em Ruínas: coluna caída, fogueira | Clareira: tronco, fogueira | Taverna: banco, lareira | Salão do Castelo: cadeira do rei, lareira |
| Rogue | Gruta do Mar: rocha, fogueira | Telhados da Cidade: caixote, braseiro | Cais dos Contrabandistas: barril, braseiro | Salão da Guilda: poltrona, lareira |
| Feiticeiro | Biblioteca Antiga: pilha de livros, lareira | Laboratório de Alquimia: banquinho, fogo do caldeirão | Observatório: cadeira de bronze, braseiro de fogo azul | Torre Arcana: cristal, braseiro de fogo roxo |
| Bárbaro | Acampamento na Neve: tronco com pele, fogueira | Ossada do Gigante: vértebra, fogueira | Casa do Clã: banco com pele, fogo no chão | Salão do Rei do Norte: trono de peles, braseiro |
| Arqueiro | Beira do Riacho: tronco com musgo, fogueira | Casa na Árvore: toco, braseiro | Cabana da Patrulha: cadeira, lareira | Cidadela Élfica: banco de mármore, braseiro |
| Samurai | Portal da Montanha: banco dobrável, fogueira | Bambuzal: rocha, fogueira | Dojô: almofada, fogo no chão | Castelo do Xogum: almofada do xogum, braseiro |

O que o herói faz sentado também depende da classe, porque ninguém afia um cajado nem um arco ("muito importante", nas palavras do autor). As atividades são sugestão do Claude:

| Classe | Atividades |
|---|---|
| Guerreiro | Descasca batata, come, afia a arma, atiça o fogo |
| Rogue | Joga uma moeda para o alto, come maçã na ponta da faca, pinga veneno na lâmina, afia a arma, atiça o fogo |
| Feiticeiro | Lê, faz um orbe flutuar, prepara uma poção, lança magia no fogo |
| Bárbaro | Come, bebe no chifre, afia a arma, atiça o fogo |
| Arqueiro | Põe penas em uma flecha, dá comida a um passarinho, limpa o arco, atiça o fogo |
| Samurai | Medita, toma chá, toca flauta, limpa a lâmina com um pano |

Níveis e escolha, pedido do autor em 27/12/2026: o primeiro refúgio, o mais básico, já vem aberto, e os outros precisam ser "bem espaçados". A pessoa pode alternar entre os que já desbloqueou. Em 28/12/2026, por voz, ele escolheu os níveis: 1, 25, 50 e 75. O arranjo é sugestão do Claude:

- Quanto demora depende da rotina e do quanto ela é cumprida. A conta é do Claude:

| Rotina | XP por semana | Nível 25 | Nível 50 | Nível 75 |
|---|---:|---:|---:|---:|
| Trabalho, três treinos e leitura, tudo cumprido | 480 | 5 meses | 10 meses | 1 ano e 4 meses |
| A mesma, com 70% cumprido | 336 | 7 meses | 1 ano e 3 meses | 1 ano e 10 meses |
| Trabalho e três treinos, com 70% cumprido | 190 | 1 ano | 2 anos e 2 meses | 3 anos e 4 meses |

- Até 28/12/2026, eles se abriam nos níveis 8, 16 e 25 da conta antiga. O que já estava aberto continua aberto, em toda classe.
- O botão "Cenário", no menu, abre os quatro refúgios da classe. Tocar em um já aberto leva o herói para lá na hora. Os outros aparecem no escuro, com o nível em que se abrem.
- Cada classe guarda a sua escolha. Quando um refúgio novo se abre, o herói vai para ele, e dá para voltar ao anterior.
- Trocar de classe troca o refúgio na hora.

### Interface

Em 24/12/2026 o autor pôs arrumar a interface no alto do roadmap e, depois, pediu para usar a skill de design [Hallmark](https://www.usehallmark.com/). O estilo em pixel art não mudou. As regras abaixo são a proposta do Claude a partir dela:

- **Ouro só para três coisas:** a ação principal da tela (um botão por tela), as moedas e o XP.
- **O que está escolhido fica aceso pela fogueira:** fundo cor de brasa, moldura de bronze e um clarão atrás do desenho.
- **Um pixel da interface mede o mesmo que um pixel do cenário**, 2 pontos, em bordas, ícones e letras.
- **Quatro tamanhos de texto**, em `Letras`. A letra gótica fica só no título de um painel, de uma ou duas palavras.
- Listas são linhas separadas por um fio. Nada de cartão dentro de cartão nem faixa colorida na lateral.
- Voltar é uma seta no alto da tela, e o botão grande fica para o que a pessoa foi fazer ali.
- Quando a lista continua, a borda dela escurece e aparece uma seta.
- Nada depende só da cor: os dias da semana têm um desenho para feito, marcado e perdido, e a escolha única (losango) é diferente da múltipla (caixa).
- Se o celular pede menos movimento, as transições somem.

### Avatar e classes

Pedido do autor em 24/12/2026. Aparece uma vez ao abrir o jogo, também para quem já jogava, e pode ser mudado depois em "Meu herói".

- **Aparência:** homem ou mulher, altura, largura do corpo, cor da pele, estilo e cor do cabelo. A barba é sugestão do Claude.
- **Elmo, capuz ou chapéu:** é um equipamento, sempre vestido e valendo na luta. Dá para escolher só se ele aparece (decisão do autor em 24/12/2026).
- **Classes:** guerreiro, rogue e feiticeiro foram pedidos pelo autor, que deixou o Claude incluir outras: bárbaro e arqueiro. O samurai foi pedido pelo autor em 25/12/2026.
- Cada classe luta do seu jeito. O feiticeiro lança magia e nunca bate com o cajado.

| Classe | Traje | Arma | Alcance |
|---|---|---|---|
| Guerreiro | Armadura de aço, capa e elmo | Espada e escudo | Perto |
| Rogue | Tecido, capuz e lenço | Adaga envenenada | Perto |
| Feiticeiro | Manto e chapéu pontudo | Cajado, que lança magia | Longe |
| Bárbaro | Peles e elmo de chifres | Machado de duas mãos | Perto |
| Arqueiro | Túnica, gorro e aljava | Arco e flecha | Longe |
| Samurai | Armadura de laca, calça larga e elmo de chifres dourados | Katana | Perto |

- O golpe comum do samurai começa no saque, com a espada na bainha, e o crítico é um corte só. A naginata, que não tem bainha, tem a sua própria preparação. Traje, armas e golpes são sugestão do Claude.
- A classe decide com quais armas e roupas o herói começa, um bônus em alguns atributos, com um contraponto em outros, e com quais armas ele bate mais forte. Todas podem usar tudo: ver "Moedas, loja e arsenal". Dá para trocar de classe à vontade, e cada uma guarda o que estava vestindo.
- O herói é desenhado pelo jogo em peças separadas (corpo, cabelo, traje, chapéu e arma). Uma peça nova já se move em todas as animações, como as da loja.

Bônus de classe, pedido do autor em 24/12/2026: guerreiro com mais força e mais resistente, mago com mais inteligência e menos resistente, rogue e arqueiro com mais destreza e menos resistentes ainda. O rogue "vai dar ataques mais rápidos, mas não tão poderosos". Os números e as linhas do bárbaro e do samurai são sugestão do Claude. O samurai é o do golpe crítico: acerta mais críticos que todos, com pouco mais de força e de destreza, mas não aguenta muito.

| Classe | Força | Destreza | Inteligência | Estamina | Sorte |
|---|---:|---:|---:|---:|---:|
| Guerreiro | +20% | −20% | −20% | +20% | |
| Rogue | −20% | +80% | −20% | −30% | |
| Feiticeiro | | −10% | +30% | −20% | |
| Bárbaro | +50% | −25% | | | |
| Arqueiro | | +40% | | −30% | +5% |
| Samurai | +10% | +10% | | −20% | +10% |

As porcentagens valem sobre uma base que todo herói tem, como o autor pediu, e sobre os pontos da pessoa. No nível 1, sem equipamento, cada classe começa assim:

| Classe | Vida | Dano | Velocidade | Crítico |
|---|---:|---:|---:|---:|
| Guerreiro | 180 | 22 | 12 | 15% |
| Rogue | 105 | 16 | 27 | 15% |
| Feiticeiro | 120 | 24 (mágico) | 14 | 15% |
| Bárbaro | 150 | 27 | 11 | 15% |
| Arqueiro | 105 | 18 | 21 | 20% |
| Samurai | 120 | 20 | 17 | 24% |

- O dano vem da arma, em qualquer classe: ver "Dano mágico e sorte".
- A velocidade é um número que só cresce, como a vida e o dano (27/12/2026). Antes, era uma porcentagem que caía a cada nível de quem não punha pontos em destreza.
- **O rogue ganha pela quantidade de golpes,** e não pela força deles (pedido do autor em 26/12/2026). Por isso, nele cada ponto de destreza vale 20% a mais, e cada ponto de força ou de inteligência vale metade. Assim, a destreza rende o dobro da força.
- O bônus é em porcento, e não em pontos fixos, porque uma semana comum já rende uns 30 pontos: um "+3" sumiria logo.
- Ele não muda os pontos da pessoa, e nada disso é salvo. O que mais deve acontecer ao trocar de classe ainda está em aberto.
- "Meu herói" mostra a vida, o dano, a velocidade e o crítico de cada classe, em barras, com os pontos que a pessoa já tem.

#### Dano mágico e sorte

Decisão do autor em 28/12/2026, por voz: a inteligência vira dano mágico, e o golpe crítico passa para um atributo novo, a sorte. Antes, a inteligência era crítico para todos e magia só com cajado, e para quem não usava cajado ela valia bem menos que os outros atributos. A magia é de qualquer arma, e não só dos cajados. O resto é sugestão do Claude:

- **Armas mágicas:** todo cajado e toda arma de fogo, gelo, raio ou dreno. As outras causam dano físico: sem condição, com veneno, com sangramento e as do Carcereiro, menos a Lanterna da Cela, que é um cajado.
- **De onde sai o dano:** o físico, da força. O mágico, sempre da inteligência, em qualquer tipo de arma (decisão do autor em 28/12/2026). "Uma espada mágica não pode ser adaptativa": a ideia é haver samurais e guerreiros mágicos, "onde não focam em força". A arma mágica também pede só inteligência para ser usada.
- **A arma inicial aceita os dois** (pedido do autor em 28/12/2026): "a partir dali, a pessoa tem o direito de escolher o caminho que ela vai seguir sem perder nada no início". Antes, quem ia para a magia começava com um cajado emprestado, e uma em cada quatro lutas do primeiro mês só acabava na "Última força!". Ela usa o maior entre força e inteligência, sem somar os dois, e o golpe é físico ou mágico conforme o atributo. Somados, ela bateria mais que as armas da loja. A conta é sugestão do Claude.
- **O bônus de classe acompanha a arma:** com uma arma da própria classe, o atributo que dá o dano leva o bônus que ela tem com as suas armas. No guerreiro com uma espada mágica, a inteligência leva o da força. Sem isso, o guerreiro e o bárbaro mágicos bateriam um terço mais fraco. Com uma de outra classe, vale o bônus de inteligência mesmo.
- O elmo dá força, então quem luta com magia usa um chapéu de feiticeiro, que dá inteligência e serve a qualquer classe. Dá para esconder o chapéu.
- **Sorte:** a chance de crítico começa em 15% para todos, e a sorte soma até 60%. Os primeiros pontos rendem quase como os de força, e cada um rende menos que o anterior.
- A sorte vem da calça, de "Dormir bem" e dos pontos livres. Nenhum afazer nem trabalho dá sorte.
- **Quem já jogava:** os pontos que a pessoa tinha posto na inteligência voltam a ser livres, e um aviso conta isso uma vez, com o botão "Distribuir". Quem tinha comprado uma arma que era de força e virou mágica recebe de volta também os pontos postos na força e as moedas que pagou, e fica com a arma. Sem mexer em nada, um guerreiro de força perderia de 4% a 54% do dano com ela, conforme a rotina. O que veio do sono vira sorte, e o que veio do trabalho e do estudo continua na inteligência.
- O número do dano mágico sai azul-claro na luta.
- As classes ficaram a menos de 3% do que eram, na média de cinco rotinas em três níveis.

**Resistências na expedição,** onde a pessoa escolhe com quem luta. Cinco monstros resistem ao dano físico, cinco ao mágico, e os outros não ligam. Quem resiste a um é fraco ao outro:

| Resiste a | Monstros |
|---|---|
| Dano físico | Alma Penada, Lodo Voraz, Barqueiro dos Mortos, Espantalho, Troll da Ponte |
| Dano mágico | Golem da Muralha, Gárgula, Cavaleiro Negro, Grimório Faminto, Olho Vigilante |

- Contra quem resiste, a arma tira 30% menos, e a porta paga metade a mais, para cima. Contra o fraco, tira 15% mais. Ninguém é imune.
- A porta mostra um escudo vermelho ou um alvo verde, e o risco já conta a resistência. Na luta, o mesmo desenho fica em cima da barra de vida.
- O Condenado e o Carcereiro não resistem a nada, porque não há outra porta para escolher. As lutas das atividades também ignoram as resistências.

**Fraqueza dos bosses da semana** (aprovada pelo autor em 28/12/2026). Os tipos e os números são sugestão do Claude:

| Boss | Fraco a |
|---|---|
| O Urso Ancestral | Dano mágico |
| A Hidra Negra | Dano físico |
| O Dragão das Cinzas | Dano mágico |
| O Ceifador | Dano físico |

- A arma do tipo certo tira 5% mais, e a outra não perde nada. Até 28/12/2026 eram 10% a mais e 5% a menos, e o autor achou muito: quer "incentivar a diversidade de build", e perder para um boss que resiste à sua magia, depois de cumprir quase toda a rotina, "é frustrante".
- A tela do boss diz a fraqueza desde a semana de espera e, se a arma do herói tem a vantagem, mostra quanto. Na luta, o alvo fica ao lado da barra de vida.

### Formulário inicial

Pedido do autor em 24/12/2026. É obrigatório ao abrir o jogo, também para quem já jogava, e pode ser revisto depois em "Minha rotina". Só aparece na lista de lutas o que a pessoa marcou.

1. **Trabalho:** lista de profissões, com "Desempregado" e a opção de escrever. Quem escreve diz se o trabalho exige força, fôlego ou cabeça. Quem tem dois empregos escolhe os dois, e cada um vira uma luta.
   - Quem é aposentado ou marca "Não trabalho no momento" conta o que ocupa os seus dias: ver "Afazeres de quem não trabalha".
2. **Treino:** musculação, cardio ou misto.
3. **Esporte:** lista, com a opção de escrever.
4. **Estudo:** escola, faculdade, outra língua, curso ou concurso. Rende um pouco mais que o trabalho, e só o primeiro do dia rende tudo.
5. **Hábito, opcional:** ler, comer bem ou dormir bem. Só um (pedido do autor em 27/12/2026, que achou os três "muito").

A semana da pessoa (proposta do Claude, a pedido do autor):

- Cada atividade tem seus dias da semana e só abre neles. A semana vai de segunda a domingo.
- Um dia perdido não volta, nem dá para adiantar: "se perdeu, perdeu, faz parte do jogo" (decisão do autor em 24/12/2026). Dias anteriores à primeira resposta não contam como perdidos.
- Mudar as respostas em "Minha rotina" só vale na segunda-feira seguinte. Assim, trocar de treino, de esporte ou de dias não rende registros a mais na mesma semana, e o que já foi ganho fica. Antes do primeiro registro, a mudança vale na hora, para corrigir um erro. O autor pediu um limite; este é sugestão do Claude.
- Quem marca "Meus dias variam" informa só quantas vezes por semana. Nesse caso, treinos e esportes têm descanso: até 3 vezes, um dia depois de cada registro; com 4, depois de dois dias seguidos; com 5 ou mais, nenhum.
- Mais para frente, a agenda do celular ou o Outlook pode preencher os mesmos dias.

### Atividades, atributos e monstros

| Na vida real | Pontos por registro | XP | Moedas | Monstro |
|---|---|---:|---:|---|
| Musculação | 2 de força | 40 | 10 | Ogro da Montanha |
| Cardio | 2 de estamina | 40 | 10 | Lobo Atroz |
| Musculação e cardio | 1 de força e 1 de estamina | 40 | 10 | Ogro da Montanha |
| Esporte | 2 de força, de destreza ou de estamina, conforme o esporte | 40 | 10 | Campeão Caído |
| Trabalho braçal | 2 de força | 30 | 8 | Golem da Muralha |
| Trabalho em pé, com gente ou na rua | 2 de estamina | 30 | 8 | Morto Errante |
| Trabalho mental | 2 de inteligência | 30 | 8 | Gárgula |
| Procurar emprego | 2 de estamina | 30 | 8 | Mímico |
| Cuidar da casa | 2 de estamina | 30 | 8 | Bruxa do Pântano |
| Afazer de força | 2 de força | 30 | 8 | Mandrágora |
| Afazer das mãos | 1 de destreza e 1 de inteligência | 30 | 8 | Aranha da Cripta |
| Afazer de fôlego | 2 de estamina | 30 | 8 | Troll da Ponte |
| Afazer da cabeça | 2 de inteligência | 30 | 8 | Rei Esquecido |
| Estudar, o primeiro do dia | 2 de inteligência | 35 | 9 | Necromante |
| Estudar, do segundo em diante | 1 de inteligência | 17 | 4 | Necromante |
| Ler um livro | 2 de inteligência | 30 | 8 | Serpente Anciã |
| Comer bem | 2 de força | 30 | 8 | Carniçal |
| Dormir bem | 2 de sorte | 30 | 8 | Alma Penada |

**Metade dos pontos é livre** (decisão do autor em 27/12/2026, depois de comparar com deixar todos livres): nas atividades de 2 pontos, 1 vai para o atributo da tabela, e o outro, a pessoa põe onde quiser. As de 1 ponto e o treino misto não têm livre. A base que todo herói tem continua. Vale também para o que já foi registrado: metade do que estava no atributo vira ponto livre.

O autor pediu academia, trabalho e leitura. Também decidiu, em 24/12/2026, usar só pontos inteiros: 2 na musculação, 2 no cardio e 1 em cada no misto. O resto da tabela é sugestão do Claude.

A destreza foi pedida pelo autor em 24/12/2026, para dar velocidade de ataque. Ela vem dos pontos livres e, por sugestão do Claude, de basquete, dança, tênis e vôlei, que antes davam estamina. O que já foi registrado fica como estava. Pontos livres em destreza aceleram o ataque de qualquer classe (confirmado pelo autor em 25/12/2026).

**Estudo e hábitos rendem menos desde 27/12/2026.** O estudo dava 45 XP e 12 moedas, e o autor achou 50% a mais "muita coisa". Pior era a soma: três estudos no mesmo dia rendiam 135 XP. Agora rendem 69. Os números são sugestão do Claude, aceita pelo autor, e a metade é arredondada para baixo.

- Os estudos já registrados continuam valendo 45 XP, 12 moedas e 2 pontos: o que foi ganho fica.
- Os três hábitos rendem o mesmo (decisão do autor em 27/12/2026). Antes, comer e dormir bem davam 20 XP, 5 moedas e 1 ponto e, com um hábito só, ler seria sempre a melhor escolha. A mudança vale também para os registros antigos, que sobem.
- Quem tinha mais de um hábito fica com todos até o fim da semana. Na segunda-feira, sobra o que a pessoa mais registrou, e antes disso ela pode escolher outro em "Minha rotina" (sugestão do Claude).

#### Afazeres de quem não trabalha

Em 27/12/2026, por voz, o autor perguntou se não trabalhar limita o jogo. Limitava: quem não marca trabalho, busca de emprego, casa nem estudo, como um aposentado, tinha por semana umas 40 moedas, 150 XP e cinco tochas a menos que quem trabalha de segunda a sexta. Ele aprovou criar atividades próprias para esse perfil. O resto é sugestão do Claude:

- Aparecem no formulário para quem marca "Aposentado" ou "Não trabalho no momento", que é uma opção nova. São opcionais, e cabem até dois, em até cinco dias da semana ao todo.
- **Quem procura emprego também escolhe um** (pedido do autor em 27/12/2026: "senão ela só vai ficar ganhando vida infinitamente"). Ele vale para até dois dias da semana e entra no lugar da procura neles.
- **Quem cuida da casa segue a mesma regra** (decisão do autor em 27/12/2026). Antes, a casa contava os sete dias e rendia por semana 60 XP, 16 moedas e duas tochas a mais que um emprego. Agora são cinco dias, de segunda a sexta, e até dois podem virar um afazer.
- Cada um rende o mesmo que um dia de trabalho. O primeiro já vem com segunda, quarta e sexta, e o segundo, com terça e quinta: os dois juntos igualam um emprego.
- Há dois para cada atributo, para ninguém ficar preso a um jeito de montar o herói. Quem não acha o seu escreve e diz o que ele exige.
- Eles e a casa contam como trabalho para o boss: ele vem na folga.

| Atributo | Afazeres |
|---|---|
| Força | Horta ou jardim, consertos em casa |
| Destreza e inteligência | Artesanato ou costura, tocar um instrumento |
| Estamina | Netos ou família, trabalho voluntário |
| Inteligência | Escrever ou desenhar, xadrez ou cartas |

**Mentir no formulário não pode ser "o meta secreto"** (o autor, em 27/12/2026). Por isso, quem não trabalha registra no máximo o mesmo que cinco dias de trabalho, com os mesmos XP, moedas e tochas. Se o afazer somasse à procura, em vez de entrar no lugar dela, o herói ficaria de 12% a 28% mais forte que o de quem trabalha. Como está, ele empata com o do melhor emprego para a classe. A exceção é o feiticeiro com afazeres das mãos: até 4% a mais para quem procura emprego ou cuida da casa e até 6% para o aposentado.

As mãos dão 1 de cada porque a destreza é o atributo que mais rende na luta: com 2 de destreza todo dia, o aposentado passaria de quem trabalha. Em um ano simulado, com 70% da rotina, ele vence o boss de 68% a 89% das vezes, conforme a classe e o afazer. Quem trabalha em escritório e tem os mesmos treinos, de 61% a 87%.

#### Monstros medievais, com a vida real só nas pistas

Decisão do autor em 26/12/2026. Os monstros e os bosses eram coisas da vida real, como uma bola de futebol e um dragão de boletos, e o autor repensou: "eu não sei se é tão interessante". Depois de comparar três versões, escolheu o meio-termo: monstros medievais, no clima de Dark Souls, com pistas sutis da tarefa na arma, na roupa e na pose. "A parte da vida real tem que ser uma sutileza no design", e nunca no nome. Os desenhos, os nomes e as pistas são sugestão do Claude.

| Monstro | Pistas no desenho |
|---|---|
| Ogro da Montanha | Um tronco com duas mós, erguido como uma barra de pesos |
| Lobo Atroz | A corrida, as faixas nas patas e a corrente que ele arrebentou |
| Campeão Caído | Um mangual com bola de couro, a medalha e os louros |
| Golem da Muralha | O peito de alvenaria, a corda e a marreta |
| Morto Errante | As botas de ferro, o cajado, a mochila e o sino |
| Gárgula | Uma pena de escrever como lança, e livros de contas no cinto |
| Mímico | As cartas lacradas nos dentes e as chaves que não abrem nada |
| Bruxa do Pântano | A vassoura, o caldeirão que espuma e o avental |
| Mandrágora | O vaso quebrado que ela veste, as flores e o forcado |
| Aranha da Cripta | A barriga é um novelo, e as patas da frente, agulhas |
| Troll da Ponte | O filhote no cesto das costas e a clava com guizos de chocalho |
| Rei Esquecido | A cruz na coroa, o manto xadrez, a base de peça de tabuleiro e o peão na mão |
| Necromante | As velas derretendo na coroa e o livro aberto |
| Serpente Anciã | O desenho de óculos no capelo e o livro que ela guarda |
| Carniçal | O guardanapo, o cutelo e o pernil |
| Alma Penada | O capuz que cai como uma touca, a lanterna de lua e as olheiras |
| Minotauro | Carrega nos ombros um tronco com um bloco de pedra em cada ponta, agachado |
| Arauto dos Ossos | A tocha de revezamento, as asas nos pés e as medalhas |
| Cavaleiro Negro | A lança de torneio, a fita de uma torcida e as vitórias riscadas no escudo |
| Ferreiro Maldito | O avental, as ferramentas no cinto e a bigorna que leva nas costas |
| Barqueiro dos Mortos | O remo, o lampião e as moedas da passagem |
| Olho Vigilante | Os olhos vermelhos de tanto olhar, a pena, a vela no fim e o carimbo |
| Espantalho | As cartas pregadas no peito, o chapéu estendido e o corvo com mais uma carta |
| Lodo Voraz | O prato, a colher e a bota que engoliu, e a escova espetada nele |
| Coruja Sombria | A ampulheta no pescoço, a pena na orelha e o pergaminho na garra |
| Grimório Faminto | O marcador de página que virou língua e as folhas soltas |
| Javali Infernal | A maçã na boca, as ervas no pescoço e o espeto nas costas |
| Mariposa Lunar | As fases da lua nas asas, os olhos quase fechados e o pó que dá sono |
| O Urso Ancestral | Dormiu tanto que a floresta cresceu nas costas dele |
| A Hidra Negra | As gemas vermelhas que não param de piscar e os sinos |
| O Dragão das Cinzas | O ouro, as cobranças lacradas e a lista do que se deve |
| O Ceifador | A ampulheta no peito, a auréola de mostrador e o pêndulo |

#### Dois monstros por atividade, e às vezes um raro

O autor aceitou, em 27/12/2026, as sugestões do relatório de testes, e uma delas era variar os monstros: em um ano, eram mais de 500 lutas contra os mesmos três. Os pares, os nomes e os números são sugestão do Claude.

| Atividade | O primeiro | O segundo |
|---|---|---|
| Musculação, e musculação com cardio | Ogro da Montanha | Minotauro |
| Cardio | Lobo Atroz | Arauto dos Ossos |
| Esporte | Campeão Caído | Cavaleiro Negro |
| Trabalho braçal | Golem da Muralha | Ferreiro Maldito |
| Trabalho em pé | Morto Errante | Barqueiro dos Mortos |
| Trabalho mental | Gárgula | Olho Vigilante |
| Procurar emprego | Mímico | Espantalho |
| Cuidar da casa | Bruxa do Pântano | Lodo Voraz |
| Estudar | Necromante | Coruja Sombria |
| Ler um livro | Serpente Anciã | Grimório Faminto |
| Comer bem | Carniçal | Javali Infernal |
| Dormir bem | Alma Penada | Mariposa Lunar |

- Os dois se revezam fora de ordem, e o mesmo nunca vem três vezes seguidas. Todos aparecem também na expedição.
- A partir da quarta luta de cada atividade, uma em dez é contra um raro, violeta. Ele tem 25% mais vida e 20% mais dano, e paga o dobro de moedas. A vitória continua garantida.

### Balanceamento

Pedido do autor em 24/12/2026: os bichos não podem ser "incrivelmente fáceis de se derrotar", a força deles deve seguir o nível da pessoa, e o nível estava subindo rápido demais. As fórmulas e os números são sugestão do Claude.

- **O herói sempre vence a luta de um registro.** Quem fez a atividade já ganhou aquela batalha na vida real (decisão do autor em 24/12/2026). A força do monstro aparece em quanto a luta é apertada: quanto dura, quanta vida sobra. Perder só é possível no boss.
- Se o monstro deixa o herói por um fio, ele dá a "Última força!", um golpe que encerra a luta. Com uma rotina comum isso quase não acontece. Com os pontos mal distribuídos, acontece bastante.
- **Base do nível:** porte × porte + 4. O porte é o nível que a pessoa teria se subir custasse sempre 150 XP vezes o nível, sem teto: até o nível 3, os dois são iguais, e no nível 53, por exemplo, o porte é 18. Assim, os níveis vêm no mesmo ritmo e a dificuldade não muda. É perto do que cada atributo teria se os pontos fossem repartidos por igual. O herói e os monstros crescem com ela.
- **Valor de cada atributo na luta:** duas vezes a base, mais os pontos da pessoa, tudo com a porcentagem da classe e a das roupas. Assim, ninguém fica sem chance por ter pouco de um atributo, e cada ponto vale sempre o mesmo.

| Na luta | Conta |
|---|---|
| Dano | O valor da força ou, com uma arma mágica, da inteligência, mais a porcentagem da arma e a da classe com ela |
| Vida | 10 vezes o valor da estamina |
| Velocidade | O valor da destreza. O monstro comum do nível tem o que todo herói tem sem pontos |
| Crítico | 15% para quem tem só a base da sorte, e até 60% a mais, cada vez mais devagar |

O monstro tem sempre o nível do herói. Um monstro comum tem 17 bases de vida e tira 4,7 bases por golpe, tudo vezes 1,25 no nível 1 e mais 0,1 a cada ponto de porte, até o 16. É o que os pontos e o equipamento de uma rotina comum somam ao herói. Cada um tem o seu jeito:

| Monstro | Vida | Ataque | Velocidade |
|---|---:|---:|---:|
| Ogro da Montanha | 110% | 125% | 80% |
| Gárgula | 120% | 90% | 90% |
| Golem da Muralha | 135% | 110% | 70% |
| Morto Errante | 100% | 125% | 80% |
| Mímico | 150% | 70% | 90% |
| Bruxa do Pântano | 85% | 100% | 115% |
| Mandrágora | 125% | 95% | 80% |
| Aranha da Cripta | 90% | 85% | 125% |
| Troll da Ponte | 140% | 105% | 70% |
| Rei Esquecido | 100% | 115% | 90% |
| Campeão Caído | 90% | 95% | 130% |
| Necromante | 110% | 115% | 100% |
| Serpente Anciã | 105% | 120% | 75% |
| Lobo Atroz | 140% | 95% | 80% |
| Carniçal | 95% | 80% | 90% |
| Alma Penada | 75% | 85% | 115% |
| Minotauro | 125% | 115% | 75% |
| Arauto dos Ossos | 80% | 95% | 135% |
| Cavaleiro Negro | 125% | 100% | 85% |
| Ferreiro Maldito | 115% | 120% | 75% |
| Barqueiro dos Mortos | 110% | 100% | 90% |
| Olho Vigilante | 95% | 100% | 105% |
| Espantalho | 105% | 90% | 100% |
| Lodo Voraz | 150% | 85% | 75% |
| Coruja Sombria | 95% | 105% | 115% |
| Grimório Faminto | 110% | 95% | 95% |
| Javali Infernal | 110% | 85% | 80% |
| Mariposa Lunar | 80% | 75% | 120% |

- **Subida de nível:** tem uma animação própria (pedido do autor em 27/12/2026). O herói vai para o meio da cena, flutua com raios dourados girando atrás dele e cai comemorando. Embaixo, a vida e o dano sobem até o valor novo, e "Distribuir" leva direto aos pontos. O desenho é proposta do Claude.
- **Níveis:** o primeiro custa 150 XP, o segundo, 300, e todos os outros, 450. Cada um dá 5 pontos livres. Quem cumpre toda uma rotina comum sobe a cada 7 dias, e com 70% dela, a cada 10. Em um ano, chega perto do nível 57 no primeiro caso e do 40 no segundo.
- Antes, cada nível custava 150 XP a mais que o anterior, e no fim do primeiro ano a pessoa passava quase dois meses no mesmo nível. O autor pediu, em 28/12/2026, por voz: "Isso não pode acontecer". O começo ficou igual, porque em 24/12/2026 ele tinha achado a subida rápida demais. Os números são sugestão do Claude.
- O nível é recalculado para quem já jogava, e nunca desce. Os pontos livres dos níveis a mais vêm juntos.
- Com mais níveis, há mais pontos livres, e os inimigos crescem um pouco mais para compensar (de 0,09 para 0,1).
- `test/balanco_test.dart` simula milhares de lutas, com várias rotinas, classes e níveis. Rode ao mexer em qualquer número daqui.

### Expedição do dia

O autor pediu, em 25/12/2026, algo no dia a dia além de "registrar uma atividade e assistir a uma luta que a gente sabe que sempre ganha". Aprovou o modelo e pediu para incluir no jogo em 26/12/2026: "Eu adorei, inclui isso no jogo". As regras e os números são sugestão do Claude.

- **A masmorra tem dez salas.** Eram cinco, e o autor achou rápido demais, uns 3 minutos por tocha (26/12/2026, por voz). Agora uma tocha dura perto do dobro. Em cada sala, a pessoa escolhe uma de três portas, vendo antes o que há atrás e o risco. A vida não volta entre as lutas, e aqui o herói pode cair.
- **O que há nas portas:** monstros comuns e raros (os raros, violeta, pagam mais), fogueira, baú, altar e mercador. A fogueira aparece nas salas 3, 4, 6, 8 e 9. Depois de uma sala sem luta, a seguinte só tem monstros: senão, o melhor caminho seria sempre fugir das lutas.
- **Dois chefes, cada um na única porta da sala dele:** ou a pessoa o enfrenta, ou vai para casa. Eles são maiores que os outros monstros e, de tantos em tantos golpes, dão um bem mais forte.
  - **O Condenado, na quinta sala:** um prisioneiro gigante que quebrou metade da canga e usa como arma a bola de ferro que o prendia. A cada quatro golpes, dá o "Peso da Culpa", que vale 2 golpes comuns. Proposta do Claude, aprovada pelo autor em 28/12/2026.
  - **O Carcereiro, na última** (decisão do autor em 28/12/2026; antes, ele ficava na quinta, e a última tinha três guardiões à escolha). Usa uma chave gigante como arma e, a cada três golpes, dá a "Trancada", que vale 1,8 golpe comum. É dele que saem as chaves. O nome, o desenho e o golpe são sugestão do Claude.
- **Depois do Condenado, a masmorra é outra:** pedra fria e tochas de fogo azul. A sexta sala sempre tem uma fogueira.
- **Cada vitória dá uma bênção,** à escolha entre três, que vale até o fim da expedição. São 15, para sobrar escolha até a última sala.
- **Dá para ir para casa** em qualquer porta, com tudo o que foi achado. Quem cai perde metade das moedas que achou ali, e nada mais. A expedição não rende XP.
- **Chaves:** o Carcereiro deixa uma cada vez que cai, e 70 se trocam por uma arma do Carcereiro: ver "Itens exclusivos".
- **Tochas:** cada atividade registrada dá uma, e entrar gasta uma. Ficam guardadas até três, para os dias de folga.
- **Só as tochas limitam:** dá para gastar as três de uma vez (decisão do autor em 26/12/2026; antes, era uma expedição por dia). Com outra tocha guardada, a tela do fim tem o botão "De novo".
- **Profundidade:** vencer deixa a masmorra um degrau mais funda, com monstros 5% mais fortes, e o Carcereiro paga 1 moeda a mais, até a profundidade 6. Cair a deixa um degrau mais rasa. Assim ela acompanha o equipamento, a classe e o jeito de cada pessoa. Desistir na porta do Carcereiro conta como vencer, para ninguém ficar para sempre na parte fácil.
- **O refúgio avisa** quando ela ficou pela metade: em que sala parou e que espera só até as 4h.
- **Fechar o jogo no meio** não perde nada nem sorteia de novo: a expedição continua da mesma sala até o dia virar. Depois disso, o herói volta para casa com o que achou.

| Sala | Monstro comum | Monstro raro |
|---|---|---|
| 1 | força 60%, 1 moeda | força 81%, 1 moeda |
| 2 | 68%, 1 | 91%, 2 |
| 3 | 77%, 1 | 101%, 2 |
| 4 | 86%, 1 | 112%, 2 |
| 5 | Condenado: 100%, 3 moedas | |
| 6 | 98%, 1 | 127%, 2 |
| 7 | 110%, 1 | 141%, 3 |
| 8 | 122%, 2 | 155%, 3 |
| 9 | 134%, 2 | 170%, 3 |
| 10 | Carcereiro: 133%, 7 moedas e 1 chave | |

A força é em relação ao monstro comum do nível do herói, na profundidade 1. O Condenado tem 150% da vida, 85% do ataque e 95% da velocidade de um monstro comum. O Carcereiro tem 170% da vida e 75% da velocidade. A fogueira e o frasco do mercador (3 moedas) curam 40% da vida, e a bênção dele custa 3. O baú tem 4 moedas, mas é armadilha uma vez em cada três. A armadilha e o altar custam 20% da vida.

- No primeiro mês, quem escolhe com atenção vence um pouco mais da metade das vezes ou, com poucas expedições por semana, perto de 80%. Depois, a profundidade leva todo mundo para perto da metade. Quem abre portas ao acaso vence bem menos.
- Uma expedição rende em média 13 a 15 moedas. Com cinco salas, eram umas 10: a masmorra dobrou, mas os prêmios não, para a vida real continuar sendo o principal. Com todas as tochas gastas, quem cumpre 70% da rotina passa de umas 125 para umas 265 moedas por semana, e quem cumpre tudo, de umas 170 para umas 365. Comprar tudo o que é da própria classe leva 33 semanas no primeiro caso e 23 no segundo.
- **As expedições antigas continuam valendo:** a que ficou pela metade, de cinco salas, segue da mesma sala na masmorra maior.

### Boss semanal

Pedido do autor em 24/12/2026: um boss no fim do ciclo de atividades de cada pessoa, difícil, mas possível. É o único que pode derrotar o herói. O plano foi aprovado em 25/12/2026, menos a ideia de o boss perder vida conforme as atividades: ele começa sempre com a vida cheia, e "os atributos que a pessoa ganha durante a semana já deviam ser o suficiente". Os números e a regra do nível são sugestão do Claude.

- **Quando vem:** no primeiro dia da folga, que é a maior sequência de dias da semana sem trabalho, casa, afazer nem estudo. No empate, vale a que tem o domingo. Fica até a folga acabar, por no máximo cinco dias. Sem trabalho nem estudo, valem os treinos. Sem folga nenhuma, vem no domingo.
- **Com dias que variam,** vem no dia seguinte ao último registro de trabalho e estudo da semana, de quinta em diante, ou no domingo, e fica até o domingo acabar.
- Quem respondeu o formulário há menos de três dias espera a próxima folga.
- **Uma tentativa por visita.** O resultado fica salvo quando a luta começa: fechar o jogo no meio não dá outra.
- **Pontos parados:** se ainda há pontos para distribuir, a tela do boss avisa antes da luta, e o botão em ouro passa a ser "Distribuir". Dá para enfrentar assim mesmo (sugestão do Claude, aceita pelo autor em 27/12/2026).
- **Quem perde** não perde nada do que ganhou e encontra o mesmo boss na folga seguinte, mesmo que o mês já tenha virado: é a revanche.
- **Quem vence** ganha 50 moedas e, na primeira vez, um troféu para a sala de troféus. O boss não rende XP.
- **Um por mês,** igual para todas as classes: o Urso Ancestral em janeiro, a Hidra Negra em fevereiro, o Dragão das Cinzas em março e o Ceifador em abril. Em maio, a lista recomeça, até haver outros. Até 26/12/2026, eles eram a Grande Preguiça, a Hidra das Notificações, o Dragão dos Boletos e o Devorador de Horas, com os mesmos números.
- No refúgio, o rosto do boss aparece no alto, à direita, só enquanto ele está esperando (pedido do autor em 27/12/2026). Antes de ele chegar e depois da luta, ele fica no menu, com os dias que faltam.

O boss tem nível próprio. Sem isso, uma semana inteira de atividades mudaria pouco a luta: no nível 17, depois de uns três meses, ela soma uns 7% aos atributos.

| O que aconteceu | Força do próximo boss |
|---|---|
| Primeiro boss | A de um herói que fez a semana inteira, sem faltas |
| Vitória | Sobe 0,9 semana inteira de XP |
| Derrota | A mesma |
| Terceira derrota seguida em diante | Desce uma semana inteira de XP |

Cada boss luta do seu jeito. Os números são em relação a 18 bases de vida e 5 de ataque do nível dele, com o mesmo crescimento dos monstros, e a força sobe sem degraus dentro de cada nível.

| Boss | Vida | Ataque | Velocidade | Golpe pesado | Quando sai | Força, em golpes comuns |
|---|---:|---:|---:|---|---|---:|
| O Urso Ancestral | 340% | 68% | 80% | Queda do Gigante: urra, salta e cai de barriga | A cada 4 golpes | 1,8 |
| A Hidra Negra | 335% | 48% | 110% | Três Presas: as gemas acendem e as três cabeças mordem em sequência | A cada 4 golpes | 1,8 |
| O Dragão das Cinzas | 350% | 72% | 72% | Sopro de Cinzas: sopra fogo, mais forte a cada vez | A cada 2 golpes | 1,3, e mais 0,4 a cada vez |
| O Ceifador | 410% | 53% | 80% | Última Badalada: o sino toca, um dia inteiro passa no céu, e a foice dá a volta como um ponteiro e desce | A cada 4 golpes | 1,8 |

- O especial da arma sai duas vezes: no terceiro ataque e quando o boss chega a 35% da vida.
- Enquanto o boss não chega, a tela dele diz em uma frase como ele luta, para a pessoa se preparar.
- O veneno para de crescer em oito doses, e não existe "Última força!".
- Uma luta tem uns dez ataques do herói e dura de 25 a 50 segundos.

**Quem cumpre a rotina quase nunca perde** (28/12/2026). O autor achou frustrante perder com "70, 80, 100%" da rotina feita. O que decidia isso não era a fraqueza, e sim o quanto o boss cresce a cada vitória: com 1,2 semana inteira, nem a rotina toda bastava para acompanhá-lo. Com 0,9, basta. O número é sugestão do Claude, falta o autor confirmar. Em um ano simulado, com 176 heróis de todas as classes, de força e de magia:

| Rotina cumprida | Vencia antes | Com a arma errada, antes | Vence agora | Com a outra arma, agora |
|---|---:|---:|---:|---:|
| 50% | 52% | 43% | 63% | 61% |
| 70% | 64% | 53% | 77% | 74% |
| 80% | 69% | 60% | 86% | 85% |
| 100% | 83% | 75% | 95% | 95% |

Força e magia ficam, em média, a menos de 6 pontos uma da outra. `test/boss_test.dart` confere isso e as regras de quando ele vem. Os números de vitórias em outras partes deste documento são de antes desse ajuste.

Milestones e eventos ficam para depois.

### Sala de troféus

Pedido do autor em 26/12/2026: os troféus saem do refúgio, onde não ficavam bonitos, e ganham uma página própria. Também pediu troféus mais genéricos, no lugar dos que lembravam cada boss, e avisou: "Genérico não quer dizer feio". O resto é sugestão do Claude.

- A sala se abre pelo botão com a taça, no menu.
- É um armário de madeira com um nicho por boss. O troféu ganho fica com o nicho aceso, e o que falta aparece só na sombra.
- Tocar em um nicho mostra de qual boss ele é, o dia da primeira vitória e quantas já foram. Se falta, mostra em que meses o boss aparece. O escolhido tem moldura de bronze, e um brilho passa por ele de tempos em tempos.
- São quatro: taça de ouro, cálice de prata, coroa de louros e estrela alada. Nenhum tem algo do boss, então eles continuam servindo se os bosses mudarem.

### Moedas, loja e arsenal

Pedido do autor em 24/12/2026: moedas por atividade, várias armas de níveis de poder diferentes para cada classe, algumas com condições especiais, e quatro peças de roupa (cabeça, torso, calça e botas) para misturar como quiser. Os nomes, os números e os preços são sugestão do Claude.

- **Moedas:** cada registro rende as da tabela de atividades, também os de antes de a loja existir. Uma semana comum rende perto de 130, e vencer o boss, mais 50. As expedições somam umas 13 por tocha gasta.
- **Loja:** fica no santuário. É uma só, com as armas e as roupas de todas as classes: as da classe do herói vêm primeiro, e as outras, mais embaixo. É uma vitrine com todos os itens da peça escolhida, cada um com o preço, uma gema na cor da raridade e, se faltam pontos para usá-lo, um cadeado. Tocar em um item o veste no herói sem comprar, para provar. Comprar já equipa. Nada é vendido de volta.
- Na arma escolhida, o botão "Ver golpe" mostra o especial na tela toda, também antes de comprar (sugestão do Claude).
- **Itens:** cada classe tem de 8 a 11 armas e 6 conjuntos de 4 peças, contando os iniciais, que são de graça. São 58 armas e 144 peças, em `lib/equipamento.dart`, sem contar as do Carcereiro.
- **Mistura:** as peças de todos os conjuntos combinam entre si, também as de classes diferentes. As armas e as roupas iniciais das outras classes também são de graça.
- No feiticeiro, a calça é a saia do manto, para aparecer.
- O fio das armas de um lado só, como os machados simples do bárbaro, fica virado para o monstro. O Kukri, a Foice Rubra e a Gazua cortam de cima para baixo, com a curva de dentro (pedidos do autor em 24 e 28/12/2026).

**Requisitos** (pedido do autor em 27/12/2026): cada arma e cada roupa pede um tanto de um atributo, como no Dark Souls, e em troca toda classe pode usar todas. A ideia é diversificar: um mago de machado é possível, mas precisa dos pontos para isso. Os números são sugestão do Claude:

- Espadas, maças, machados e marretas pedem força. Adagas, arcos e katanas, destreza. Toda arma mágica, inteligência.
- As roupas pedem força, conforme o peso: as pesadas (armaduras de metal), 80% do que pede uma arma do mesmo nível, as médias, 50%, e as leves (mantos e tecidos), 20%.
- As da própria classe pedem metade, e as iniciais dela, nada.

| Nível | Arma de outra classe | Da própria | Roupa pesada de outra | Da própria |
|---|---:|---:|---:|---:|
| Inicial | 10 | 0 | 10 | 0 |
| Comum | 20 | 10 | não existe | não existe |
| Incomum | 40 | 20 | 30 | 15 |
| Raro | 90 | 45 | 70 | 35 |
| Épico | 180 | 90 | 145 | 70 |
| Lendário | 320 | 160 | 255 | 130 |

- **Quem é da classe bate mais forte com as armas dela:** 30% a mais no rogue com adagas, 25% no feiticeiro com cajados e 20% nas outras. Fora da classe, a adaga dá 12% a menos, e o cajado, 15%, porque o veneno e a magia ajudam qualquer um. Assim, a arma da classe é sempre a melhor, e as outras chegam a 75 a 95% dela, com os pontos no lugar certo. O cajado na mão do guerreiro ou do bárbaro fica perto de 60%.
- **A pesada protege mais, e a leve deixa mais solto:** a pesada dá um décimo a mais no elmo e no peitoral e um décimo a menos na calça e nas botas. A leve é o contrário. Na mesma classe, a peça de um nível é sempre melhor que a do nível abaixo, e `test/regras_test.dart` confere isso.
- O que a pessoa já estava usando continua nela, mesmo sem os pontos. Para vestir de novo depois de tirar, precisa deles.

**Cada lugar do corpo tem sempre o mesmo atributo** (pedido do autor em 26/12/2026): o elmo dá força, o peitoral dá vida, a calça dá sorte e as botas dão destreza. Até 28/12/2026, a calça dava inteligência, que era o crítico. Os números são sugestão do Claude.

| Nível | Dano da arma | Elmo: força | Peitoral: vida | Calça: sorte | Botas: destreza | Preço da arma | Preço do peitoral |
|---|---:|---:|---:|---:|---:|---:|---:|
| Comum | +5% | +2% | +3% | +2% | +2% | 60 | 40 |
| Incomum | +15% | +4% | +5% | +4% | +3% | 150 | 100 |
| Raro | +25% | +6% | +8% | +6% | +5% | 350 | 220 |
| Épico | +40% | +8% | +12% | +8% | +7% | 700 | 450 |
| Lendário | +60% | +12% | +18% | +11% | +9% | 1400 | 900 |

- **Os chapéus do feiticeiro dão inteligência,** e não força, que não muda o cajado (sugestão do Claude, falta o autor confirmar).
- A tabela é a da roupa de peso médio.
- A loja mostra o atributo de cada peça e o que ele faz na luta. Nas armas, mostra o dano que o herói teria com ela e o de agora, como "Dano 312 (agora 264)". Antes era uma porcentagem, e o autor não sabia em relação a quê (28/12/2026, sugestão do Claude).

O equipamento também é em porcento, para uma arma boa continuar boa em qualquer nível. Os itens iniciais não somam nada. A arma com condição tem 5% a menos e custa um quinto a mais. No rogue, o veneno é o normal, porque a adaga inicial já é envenenada: ele não tira dano nem encarece, e as armas com outra condição têm um terço de dano a mais, para compensar o veneno que perdem. O Punhal de Ferro e o Florete também são envenenados, senão deixariam o herói mais fraco (corrigido em 25/12/2026). Em relação ao torso, a cabeça custa 70%, a calça 60% e as botas 50%.

| Condição | O que faz na luta | No golpe especial, sempre |
|---|---|---|
| Veneno | Dano extra depois de cada golpe, maior a cada um. Cada dose tira de 5 a 9% do golpe, conforme a raridade | Envenena com 2 a 6 doses, conforme a raridade, e o monstro cai pelo veneno |
| Sangramento | 35% de chance de tirar de 35 a 70% do dano a mais, conforme a raridade | Passa a sangrar em toda rodada |
| Fogo | Todo golpe queima, com 15 a 30% do dano a mais, conforme a raridade | O fogo dobra até o fim da luta |
| Gelo | 15% de chance de o monstro perder a vez. No boss, 5%. Quem ataca mais rápido tem menos chance por golpe | Congela por uma vez |
| Raio | 15% a mais de chance de crítico | É crítico |
| Dreno | Tira um sexto do dano a mais e cura o herói com isso | Drena metade do dano |

**Um ícone no lugar do aviso escrito** (pedido do autor em 28/12/2026, por voz): em vez de "Sangrando!" no meio da tela, um ícone pequeno embaixo do nome do boss. A gota verde é o veneno, a gota vermelha, o sangramento, e o floco de neve, o congelamento. O resto é sugestão do Claude:

- O fogo segue a mesma regra, com uma chama, e a corrente, com dois elos. Raio e dreno não deixam nada no monstro e não têm ícone.
- No boss, ele fica embaixo da barra de vida, à esquerda, porque o meio é do nome do golpe pesado. Nos outros monstros, que não têm nome na tela, em cima da barra.
- O ícone fica enquanto o efeito durar e salta a cada vez que ele age. O sangramento, antes do golpe especial, abre e fecha em seguida, e o floco sai quando o monstro perde a vez.
- As duas gotas também têm formas diferentes, para quem não distingue verde de vermelho: a verde solta uma bolha, e a vermelha pinga.

| Classe | Conjuntos, do inicial ao lendário |
|---|---|
| Guerreiro | Aço, Recruta, Templário, Leão, Obsidiana, Dragão |
| Rogue | Sombra, Andarilho, Corsário, Médico da Peste, Assassino, Fantasma |
| Feiticeiro | Cinzento, Aprendiz, Piromante, Astrólogo, Necromante, Arquimago |
| Bárbaro | Peles, Pintura de Guerra, Lobo, Urso, Xamã, Rei do Norte |
| Arqueiro | Bosque, Caçador, Patrulheiro, Deserto, Élfico, Falcão |
| Samurai | Laca, Ronin, Monge, Raposa, Oni, Xogum |

**Dez armas físicas** (28/12/2026, sugestão do Claude, falta o autor confirmar). Quando a magia passou a usar só a inteligência, quem luta com força ficou sem arma forte para comprar: as melhores eram quase todas mágicas, e o guerreiro de força vencia 66% dos bosses, contra 86% do mágico. Agora, do raro ao lendário, toda classe menos o feiticeiro tem uma física em cada nível, e as sem condição ganharam de 5 a 10% a mais de dano.

| Classe | Arma | Nível | Condição | Especial |
|---|---|---|---|---|
| Guerreiro | Espada Bastarda | Raro | | Guarda Quebrada |
| Guerreiro | Mata-Gigantes | Épico | Sangramento | Queda do Titã |
| Guerreiro | Último Juramento | Lendário | Sangramento | Promessa Cumprida |
| Rogue | Viúva-Negra | Lendário | Veneno | Teia da Viúva |
| Bárbaro | Quebra-Ossos | Épico | Sangramento | Fome de Lobo |
| Bárbaro | Machado do Primeiro Rei | Lendário | | Terra Partida |
| Arqueiro | Arco de Marfim | Épico | Sangramento | Caçada Final |
| Arqueiro | Olho da Águia | Lendário | | Mergulho da Águia |
| Samurai | Tachi do Vento | Raro | | Corte do Vento |
| Samurai | Odachi do Corvo | Épico | Sangramento | Revoada |

Acerto de 26/12/2026, pedido pelo autor: em toda classe, a arma de um nível é melhor que qualquer uma do nível abaixo. Antes, o gelo raro vencia armas épicas, e a Cerejeira Eterna empatava com a Muramasa. `test/balanco_test.dart` confere isso.

**Existe um "meta"?** O autor pediu para descobrir. A conta é de 26/12/2026, antes dos requisitos e dos pontos livres. Foram comparadas, contra os quatro bosses, as seis classes em três níveis e cinco rotinas, com 35 jeitos de dividir os pontos livres. A medida é o quanto o boss pode ser mais forte e ainda perder metade das lutas.

- **Classe:** na média das rotinas, a diferença entre a melhor e a pior é de 5% sem equipamento e de 14% com tudo lendário, com o bárbaro e o feiticeiro na frente. O que pesa é a rotina: quem trabalha com a cabeça ou estuda rende mais de feiticeiro, e quem faz trabalho braçal, de bárbaro.
- **Pontos livres** (antes da sorte)**:** pôr tudo em destreza é a melhor escolha, ou quase, em toda classe, mas só uns 5% acima de dividir entre os que a classe usa (no rogue, uns 10%). A pior é inteligência em quem não é feiticeiro.
- **Moedas:** a arma rende bem mais que a roupa pelo mesmo preço, então vale comprar a arma primeiro.

### Itens exclusivos

Aprovado pelo autor em 27/12/2026, a partir do relatório de testes: depois de meio ano, a loja acaba, e faltava um motivo para lutar. São as "relíquias", que não se compram com moedas. Os nomes, os desenhos, os números e o jeito de ganhar são sugestão do Claude.

**Armas do Carcereiro.** O Carcereiro, na última sala da expedição, deixa uma chave cada vez que cai. As expedições vencidas antes de ele ir para lá também contam. Na loja, 70 chaves se trocam por uma arma. Há uma por classe, com o dano de uma lendária com condição, o mesmo requisito e um golpe especial só dela.

- A condição delas é a **Corrente**: cada golpe do herói tira 10% da força dos golpes do monstro, até 50%. O especial prende de uma vez.

| Classe | Arma | Especial |
|---|---|---|
| Guerreiro | Chave-Mestra | Trancafiar |
| Rogue | Gazua | Arrombamento |
| Feiticeiro | Lanterna da Cela | Luz da Masmorra |
| Bárbaro | Bola de Ferro | Pena Perpétua |
| Arqueiro | Arco dos Grilhões | Mil Elos |
| Samurai | Rompe-Grades | Grande Fuga |

- Na loja, elas têm uma seção própria, logo depois das armas da classe do herói. Têm perto da força das lendárias, e `test/reliquias_test.dart` confere isso.
- **Quantas chaves se ganha** (medido em 28/12/2026, a pedido do autor, em um ano simulado com as seis classes): 86% das expedições passam da quinta sala, 75% chegam à última e metade vence. Com o Carcereiro no fim e o Condenado no meio, os números ficaram iguais. No primeiro mês, são 44%. É quase igual em toda classe e em todo nível, porque a profundidade acompanha cada pessoa. Na rotina comum, de 480 XP por semana, quem gasta todas as tochas ganha umas 5 chaves por semana cumprindo 70% dela, 7 cumprindo tudo e 4 cumprindo metade. Quem registra menos atividades, ou esquece tochas, ganha menos.
- **O preço era de 20 chaves,** que se juntavam em 7 semanas, muito antes de a pessoa ter os pontos para usar a arma. Com 70, elas se juntam perto da semana 14 para quem cumpre 70% da rotina comum e gasta todas as tochas. É quando quem põe quase tudo no atributo da arma já tem os pontos que ela pede. Quem divide os pontos por igual só chega neles perto da semana 26. Eram 80 antes de os níveis ficarem mais rápidos. (Conta refeita no teste de 28/12/2026: a anterior supunha menos tochas.) Se o ritmo dos níveis mudar, confira este preço de novo.

#### Guardadas para a torre: as armaduras dos bosses

Decisão do autor em 28/12/2026: elas só entram no jogo junto com a torre de bosses. Estão prontas, com desenhos, efeitos e testes, mas fora do jogo. Para trazer de volta, desfaça com `git revert` o commit "Guarda as armaduras dos bosses para a torre".

- **Cada peça é um drop bem raro,** de 1 a 2% por vitória contra o boss, e nunca garantida: "é para elas serem um recurso raro de endgame". O que está guardado usa 2%, sem peça repetida, e as vitórias antigas não contam (sugestão do Claude).
- **Na torre,** os bosses de hoje voltam em vários andares, como inimigos de passagem, porque virão outros mais fortes. Ela terá uma tocha ou chave própria, e com isso as peças ficam "um pouco mais farmáveis". Só com o boss da semana, 2% daria menos de uma peça por ano.
- São lendárias, servem para qualquer classe e pedem metade da força, como as da própria classe. Com a mesma arma, deixam o herói até 16% mais forte que o conjunto lendário da classe. Com as quatro peças do mesmo boss, ele luta um pouco como ele:

| Armadura | Peso | Efeito com as quatro peças |
|---|---|---|
| Urso Ancestral | Pesada | Hibernação: uma vez por luta, abaixo de 30% da vida, recupera 35% |
| Hidra Negra | Média | Três Cabeças: a cada três ataques, uma mordida que vale um golpe comum |
| Dragão das Cinzas | Pesada | Cinzas Vivas: cada ataque sai 4% mais forte que o anterior, até 32% |
| Ceifador | Leve | Badalada Final: derruba na hora quem tem até 30% da vida. Nas lutas comuns, espera o especial |

### Golpes e golpes especiais

Pedido do autor em 24/12/2026, depois de comparar outros estilos e manter o atual: lutas com golpes animados em todas as classes e um golpe especial para cada arma.

- O especial é da arma, e não da roupa nem do nível. Ele segue a condição dela: arma de gelo, golpe de gelo; lâmina que sangra, sai sangue; adaga envenenada, "tem que envenenar garantido".
- Quanto mais rara a arma, "melhor e mais legal": o golpe é mais forte, mais longo e muda mais o cenário. A partir das raras, uma faixa com o rosto do herói mostra o nome do golpe.
- No Lua Crescente, a lua é mesmo crescente. A lua cheia do cenário some enquanto isso (pedido do autor).
- Kukri, Foice Rubra e Gazua cortam sempre de cima para baixo, com o lado de dentro da curva, em todos os golpes, também no segundo da sequência. Na corrida, elas vão na frente do corpo (corrigido em 28/12/2026, a pedido do autor).
- Os nomes, os números e as cenas são sugestão do Claude: o especial sai uma vez por luta, no terceiro ataque ou antes, quando o monstro está fraco. O jogo guarda um terço da vida do monstro para ele.

| Raridade | Força, em golpes comuns | Sem condição |
|---|---:|---:|
| Comum | 1,5 | 1,75 |
| Incomum | 1,75 | 2 |
| Raro | 2 | 2,25 |
| Épico | 2,5 | 2,75 |
| Lendário | 3 | 3,25 |

| Classe | Especiais, na ordem das armas da loja |
|---|---|
| Guerreiro | Lua Crescente, Quebra-Elmo, Dança do Deserto, Abalo, Guarda Quebrada, Inverno Súbito, Corte em Brasa, Queda do Titã, Juízo do Trovão, Promessa Cumprida, Banquete de Almas |
| Rogue | Beijo Venenoso, Pelas Costas, Marca do Caçador, Estocada Perfeita, Bote da Víbora, Mordida do Inverno, Colheita Rubra, Teia da Viúva, Mil Sussurros |
| Feiticeiro | Estilhaço Arcano, Faísca Travessa, Bola de Fogo, Lanças de Gelo, Abraço da Serpente, Chamado da Tempestade, Sol do Meio-Dia, Fim da Luz |
| Bárbaro | Giro do Norte, Pancada Bruta, Talho Fundo, Racha-Chão, Fúria do Clã, Avalanche, Fome de Lobo, Erupção, Terra Partida, Martelo dos Céus |
| Arqueiro | Tiro Certeiro, Flecha Perfurante, Chuva de Espinhos, Rajada, Ninho de Víboras, Nevasca, Caçada Final, Voo da Fênix, Mergulho da Águia, Céu Partido |
| Samurai | Saque Veloz, Lição do Mestre, Moinho de Vento, Lírio Vermelho, Corte do Vento, Primeira Neve, Dragão Ascendente, Revoada, Cem Demônios, Última Primavera |

Se o celular pede menos movimento, a câmera não treme nem se aproxima, e os clarões ficam fracos.

### Builds

- A profissão não pode prender a build. Exemplo: um pedreiro ganha muita força pelo trabalho, mas quer jogar de mago e precisa de inteligência.
- *Resolvido em 27/12/2026:* metade dos pontos das atividades é livre, e toda classe usa toda arma. Um pedreiro que joga de feiticeiro, com cajado, chega a perto de 85% do que faria de guerreiro com espada. Antes, ficava perto de 60%.

### Anti-trapaça

- Soft lock: limite de registros por período. Três academias no mesmo dia não contam.
- O limite sai da rotina de cada pessoa: uma vez por dia, nos dias que ela marcou no formulário.
- Registro feito não se desfaz, nem quando a pessoa tocou sem querer (decisão do autor em 27/12/2026).
- Em aberto: nada impede de mentir no formulário ou de registrar o que não foi feito. O limite só reduz o ganho.

### Registro sem chatice

Ficar registrando tudo é o maior risco de abandono.

- *Sugestão do Claude:* registro em um toque.
- Mais para frente, integrações: agenda e Outlook (uma reunião muito longa poderia dar bônus), Spotify e apps de academia.

## Primeira versão

Escopo sugerido pelo Claude:

- [x] Criação de personagem com poucas opções de visual e uma classe inicial
- [x] Questionário curto que já sugere as atividades da pessoa
- [ ] Registro manual em um toque, com 5 ou 6 tipos de atividade, cada um ligado a um atributo
- [ ] Experiência, níveis e limite anti-trapaça
- [ ] Idle simples: um cenário, o personagem e 3 ou 4 monstros
- [x] Boss semanal simples, comparando os atributos e mostrando a luta
- [ ] Tudo salvo no próprio celular, sem servidor e sem login

### Protótipo (24/12/2026)

Formulário, hub, atributos, loja e luta, com as atividades da tabela. Valores provisórios, escolhidos pelo Claude:

- O dia do jogo vira às 4h, e não à meia-noite, para quem treina à noite e registra tarde não perder o dia (sugestão do Claude, 25/12/2026). Só o cenário segue o relógio do celular.
- Cada registro dá os pontos da tabela, metade deles livre. Mudar a tabela vale também para os registros antigos. Os níveis estão em "Balanceamento".
- Os cinco atributos começam em 5. Força é o dano, destreza é a velocidade de ataque, inteligência é o dano das armas mágicas, estamina é a vida e sorte é a chance de golpe crítico.
- Velocidade de ataque: sem pontos em destreza, um herói sem bônus de classe e um monstro comum se alternam. Com 50% a mais, o herói ataca três vezes a cada duas do monstro, com um "Golpe extra!" na tela. Abaixo disso, às vezes o monstro ataca duas vezes seguidas. A animação dos golpes também acelera.
- Pontos confirmados não voltam. Segurar o botão põe ou tira vários de uma vez. Depois de uns dois segundos ele dispara, para centenas de pontos não levarem um minuto.
- Na versão de teste, um botão dos ajustes pula para o dia seguinte. "Voltar para hoje", que só aparece com dias pulados, desfaz os pulos sem tirar nada do que foi ganho: o que ficou com data no futuro vai para antes da semana passada. 
- **Versão de teste e versão final:** pular um dia, voltar para hoje e recomeçar existem só na de teste (decisão do autor em 25/12/2026). Na final, o que foi feito no dia está feito, e o dia perdido não volta. A página do GitHub deixa alternar entre as duas.
- **A troca fica nos ajustes** (pedido do autor em 26/12/2026). Na versão de teste, o nível é à escolha, de 1 a 99, todas as classes e tudo da loja estão liberados, e as tochas não acabam.
- **Os pontos da versão de teste são os de quem chegou àquele nível de verdade** (pedido do autor em 26/12/2026): "Senão eu vou testar uma coisa que não existe". São os pontos livres de cada nível, que ali podem ser tirados e postos de novo, mais os que as atividades renderiam até ele, com a rotina da pessoa. Descer de nível tira o que passar da conta.
- Sugestões do Claude: a versão de teste é uma cópia salva à parte, que não mexe no jogo final, e nela dá para escolher o boss, que espera sempre, no nível do herói.
- Cada vez que o jogo abre bem, ele guarda uma cópia do progresso. Se os dados se estragarem, volta para ela e avisa. Se nem a cópia abrir, pergunta antes de começar de novo.

A expedição do dia também foi adiantada, a pedido do autor, em 26/12/2026.

**Fica para depois:** integrações, builds flexíveis, milestones e eventos. A loja estava aqui e foi adiantada a pedido do autor em 24/12/2026.

**Ideias do autor em 25/12/2026, ainda sem data:**

- Uma torre ou dungeon no estilo boss rush, para o fim do jogo: um boss por andar, cada vez mais difícil. Em 28/12/2026, o autor completou: os bosses de hoje se repetem em vários andares, a entrada pede uma tocha ou chave própria, e é ali que caem as peças das armaduras dos bosses (ver "Itens exclusivos").
- Um ranking geral e, talvez, PvP. O autor não tem certeza do PvP. Os dois precisam de servidor e login, que a primeira versão não tem.
- A loja deve crescer sempre, com mais armas.
- O dia a dia precisa de algo além de registrar e assistir a uma luta que sempre se vence. Virou a "Expedição do dia".

## Decisões

| Tema | Situação |
|---|---|
| Nome | Strivebound, "ligado ao esforço", escolhido em 26/12/2026 no lugar de Lifebound, que já é um app de hábitos na App Store e na Google Play e uma marca nos EUA |
| Tecnologia | Flutter + Flame, escolhida por voz em 23/12/2026 |
| Visual | O pixel art atual, com golpes animados. Decidido em 24/12/2026, depois de comparar com outros dez estilos e com o neon |
| Custo | Ferramentas e assets gratuitos ou open source; uso do Claude dentro do limite mensal |
| Dados | Locais na primeira versão (sugestão do Claude) |
| Publicação | Repositório público e página no GitHub Pages, instalada pela tela de início do iPhone. Decidido em 24/12/2026 |
| App Store | Fica para depois. Primeiro, fazer a ideia funcionar |

## Em aberto

- Dano mágico e sorte: quais armas são mágicas, o bônus de classe com elas, de onde vem a sorte, os limites dela, quais monstros resistem e a que cada boss é fraco são sugestão do Claude, falta o autor jogar e confirmar.
- As armas do Carcereiro, com o preço em chaves, os nomes e os números: o autor gostou da ideia, mas o preço de 70 chaves é sugestão do Claude, falta o autor jogar e confirmar.
- Os afazeres de quem não trabalha, com os atributos e os quatro monstros: são sugestão do Claude, falta o autor confirmar.
- Nome: em 26/12/2026 não havia nada igual a Strivebound na App Store (Brasil e EUA), na Google Play (EUA), na Steam, no itch.io, na web nem nos registros de marca do Brasil (INPI), dos EUA (USPTO) e da União Europeia (EUIPO). Falta a busca por marcas parecidas, com um advogado, antes de publicar nas lojas. O strivebound.com já tem dono.
- Os atributos das atividades são sugestão; falta o autor confirmar.
- O custo de cada nível, 450 XP a partir do terceiro: é sugestão do Claude, falta o autor confirmar.
- Os refúgios do bárbaro, do arqueiro e do samurai, os níveis seguintes do rogue e do feiticeiro e o que cada classe faz sentada: são sugestão do Claude, falta o autor confirmar.
- Os números dos requisitos, a metade para a própria classe, a vantagem da classe com as armas dela, o que muda entre roupa pesada e leve e a força nova dos monstros e dos bosses (27/12/2026): são sugestão do Claude, falta o autor jogar e confirmar.
- Preços e poder da loja: são a primeira proposta. Vestir o conjunto inteiro deve dar um bônus?
- O que acontece ao trocar de classe: os atributos ficam iguais, se adaptam ou zeram? Há um limite, ou nasce um personagem novo? Por enquanto a troca é livre e os pontos ficam onde estavam.
- O nível próprio do boss, que sobe 0,9 semana a cada vitória, e a vantagem de 5% da fraqueza: são sugestão do Claude, falta o autor jogar e confirmar.
- As tochas, a profundidade, os prêmios da expedição e os números dos dois chefes: são sugestão do Claude, falta o autor jogar e confirmar.
- Spotify: a política deles proíbe jogos (ver `pesquisa.md`). Sugestão do Claude: tirar do plano.
- Backup: com tudo só no celular, perder o aparelho apaga o progresso, mesmo com a cópia. Sugestão do Claude: exportar e importar um arquivo já na primeira versão.
- Mais para frente, como gerar a versão de iPhone: compilar para iOS exige macOS, e o computador do projeto é Windows. Um serviço de build na nuvem pode resolver.
