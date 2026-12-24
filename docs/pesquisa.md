# Pesquisa: projetos parecidos, assets e lojas

Feita em 23/12/2026. Foram 30 buscas no GitHub, com 1.080 repositórios únicos. Os 50 abaixo foram escolhidos por relevância para o jogo e ordenados por estrelas; não são os 50 maiores do GitHub. Um revisor separado reconferiu as afirmações principais nas fontes originais. As notas de licença são leitura dos textos, não parecer jurídico.

## O que muda no projeto

1. **O mais parecido é o [Bati](https://github.com/Guiforge/bati)**, um RPG fitness dark fantasy de celular. O código é MIT, mas em React Native: com Flutter, serve de referência de regras.
2. **Em Flutter, a melhor base de estudo é o [mhabit](https://github.com/FriesI23/mhabit)** (Apache 2.0): funciona offline, usa SQLite e está publicado nas duas lojas.
3. **O Spotify deve sair do plano.** A [política dele](https://developer.spotify.com/policy) proíbe jogos, e o acesso para o público é só para empresas registradas.
4. **Já existe concorrente.** O [Idle Habits RPG](https://apps.apple.com/us/app/idle-habits-rpg/id6736410237) também põe um herói para lutar sozinho a partir de hábitos. O diferencial pode ser o monstro ligado a cada atividade e o visual medieval sombrio. Falta testar os concorrentes.
5. **O app precisa de backup desde o início.** Com tudo salvo só no celular, trocar de aparelho apaga o progresso.

## Regras que valem adaptar

- **Guardar cada registro com o que aconteceu** e calcular nível e total a partir dessa lista. Se o XP for gravado em cada registro, mudar a regra depois exige corrigir o passado.
- **Limite por tipo de atividade.** O Bati paga um registro manual por dia, o que aqui impediria academia, leitura e trabalho no mesmo dia. O Habitica usa outra saída: repetir a mesma tarefa rende cada vez menos.
- **Boss com vida baseada na meta semanal da própria pessoa.** No Bati, a vida do boss é cerca de 90% do dano esperado e não há derrota. Aqui, numa semana ruim, ele poderia fugir ferido e voltar na seguinte.
- **Não castigar demais.** No Habitica, falhar tira vida e zera a sequência. O Bati deixa a "chama" dormir e só apaga a contagem depois de 56 dias sem treino.
- **Mostrar a causa.** "Você treinou, então este monstro caiu."
- **Separar o cálculo da luta da animação.** O [trial-tower](https://github.com/WhiteMinds/trial-tower) simula o combate e devolve a lista de golpes, que a tela só reproduz.
- **Mudar a data do celular burla o limite por período.** Nenhum projeto analisado trouxe uma solução para isso sem servidor.

## Flutter ou Expo

A pesquisa recomendou Expo, principalmente porque facilita testar e publicar no iPhone sem Mac. Como a App Store ficou para depois, esse motivo pesa menos, e o **Flutter com Flame continua sendo a escolha**: ele já traz as animações de sprite prontas.

Quando chegar a hora do iPhone, o Flutter também compila na nuvem. A [Codemagic](https://codemagic.io/pricing/), por exemplo, dá 250 minutos grátis por mês.

## Arte gratuita

| Uso | Pacote | Licença |
|---|---|---|
| Monstros com ataque, dano e morte | [Monsters Creatures Fantasy](https://luizmelo.itch.io/monsters-creatures-fantasy) | CC0 |
| Boss | [Evil Wizard](https://luizmelo.itch.io/evil-wizard), [Evil Wizard 2](https://luizmelo.itch.io/evil-wizard-2) e [Medieval King 2](https://luizmelo.itch.io/medieval-king-pack-2) | CC0 |
| Monstros pequenos, com lesmas | [DungeonTileset II](https://0x72.itch.io/dungeontileset-ii) (sem ataque nem morte) | CC0 |
| Variedade de monstros | [Tiny Creatures](https://clintbellanger.itch.io/tiny-creatures) | CC0 |
| Masmorra e itens | [Tiny Dungeon](https://kenney-assets.itch.io/tiny-dungeon) | CC0 |
| Ícones de equipamento | [Medieval & Fantasy Items](https://newc-42.itch.io/medieval-fantasy-16-x-16-pixel-art-items) | CC0 |
| Interface | [Pixel UI Pack](https://www.kenney.nl/assets/pixel-ui-pack) | CC0 provável; confirmar no download |
| Avatar em camadas, com armaduras e armas | [Gerador LPC](https://github.com/LiberatedPixelCup/Universal-LPC-Spritesheet-Character-Generator) | Varia por arquivo; ver abaixo |
| Avatar de lado, em camadas | [GandalfHardcore](https://gandalfhardcore.itch.io/2d-pixel-art-male-and-female-character) | Própria: uso comercial sim, redistribuir não |
| Avatar com 3 cabelos e roupas, a partir de US$ 8,99 | [elfiem](https://elfiem.itch.io/modular-character-customization-pack) | Própria: uso comercial sim, redistribuir não |
| Fundo de masmorra | [Old Dungeon](https://seeone.itch.io/old-dungeon) | Própria: uso comercial sim, redistribuir não |
| Fundos góticos | [Legacy Collection](https://ansimuz.itch.io/gothicvania-patreon-collection) | Livre para uso comercial; ler o arquivo do zip |
| Fontes | Pixelify Sans e Jacquard 12, no Google Fonts | OFL |

**Cuidados:**

- **Gerador LPC:** use só camadas OGA-BY ou CC0, cerca de 84% dos arquivos. Uma única camada fora disso afeta o avatar inteiro. É preciso ter uma tela de Créditos.
- **Arte só em CC BY, CC BY-SA ou GPL:** evite. A cláusula contra travas técnicas pode conflitar com a proteção das lojas; é um risco em aberto, não uma proibição confirmada.
- **Pacotes de licença própria:** não podem ir para um repositório público no GitHub.
- **Mistura de estilos:** escalas e ângulos variam. Coloque herói, monstro e boss lado a lado antes de decidir.
- **Monstro musculoso:** nenhum foi identificado nas páginas dos pacotes. Pode ser preciso adaptar um sprite CC0.

**Decisão do avatar (24/12/2026):** nenhum pacote de lado, em camadas, que encontramos permite redistribuir. O avatar é desenhado pelo próprio jogo, no mesmo estilo dos monstros.

## Som gratuito

Pesquisado em 23/12/2026.

| Uso | Pacote | Licença |
|---|---|---|
| Efeitos, já em uso | [game-sound-effects](https://www.npmjs.com/package/game-sound-effects), com sons do Kenney e do OpenGameArt | CC0 |
| Música do refúgio | [Medieval: The Old Tower Inn](https://opengameart.org/content/medieval-the-old-tower-inn), de RandomMind | CC0 |
| Música de luta | [Medieval: Battle](https://opengameart.org/content/medieval-battle), de RandomMind | CC0 |
| Vitória | [Medieval: Victory Theme](https://opengameart.org/content/medieval-victory-theme), de RandomMind | CC0 |

O `robots.txt` do OpenGameArt proíbe ferramentas de IA, o Claude incluído. Uma pessoa precisa baixar de lá. Por isso a trilha atual é composta pelo próprio projeto.

## Lojas e integrações

- **Google Play:** [US$ 25, uma vez](https://support.google.com/googleplay/android-developer/answer/6112435?hl=en). Conta pessoal nova precisa de [12 testadores por 14 dias seguidos](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en) antes de publicar.
- **App Store:** [US$ 99 por ano](https://developer.apple.com/help/account/membership/program-enrollment). Fica para depois.
- **Nas duas:** política de privacidade é obrigatória, mesmo com os dados só no celular.

Ordem sugerida para as integrações:

1. **Calendário do próprio celular.** Dispensa servidor e pode incluir o Outlook, se a pessoa sincronizar. O evento vira sugestão ("você foi à academia?"), porque estar na agenda não prova que aconteceu.
2. **Saúde:** treinos, sono e passos. A [política do Health Connect](https://support.google.com/googleplay/android-developer/answer/16558241?hl=en), no Android, cita jogos entre os usos aprovados. Em Flutter, o pacote [health](https://pub.dev/packages/health) cobre Android e iPhone (não reconferido).
3. **Google Calendar e Microsoft direto:** só se o calendário do celular não bastar. Contas de trabalho podem bloquear.

## Os 50 repositórios

**Código** = a licença permite copiar trechos, mantendo os avisos. **Ideia** = só inspiração. **Ferramenta** = usar para gerar arte. **Evitar** = sem licença, sem utilidade ou inadequado.

| Estrelas | Repositório | Uso | Licença do código | O que aproveitar |
|---:|---|---|---|---|
| 20.185 | [activitywatch](https://github.com/ActivityWatch/activitywatch) | Ideia | MPL 2.0 | Várias fontes alimentando um registro único |
| 14.389 | [habitica](https://github.com/HabitRPG/habitica) | Ideia | GPL 3 | Atributos, curva de nível e recompensa que diminui ao repetir. Arte própria proíbe uso comercial |
| 10.546 | [uhabits](https://github.com/iSoron/uhabits) | Ideia | GPL 3 | Força do hábito: poucas faltas não zeram o progresso |
| 2.927 | [open-wearables](https://github.com/the-momentum/open-wearables) | Ideia | MIT | Formato único para treino, sono e passos. Exige servidor |
| 2.328 | [Gerador LPC](https://github.com/LiberatedPixelCup/Universal-LPC-Spritesheet-Character-Generator) | Ferramenta | GPL 3 | Avatar em camadas |
| 1.893 | [beaverhabits](https://github.com/daya0576/beaverhabits) | Ideia | BSD 3 | Interface mínima, sem metas |
| 1.853 | [habitica-android](https://github.com/HabitRPG/habitica-android) | Ideia | GPL 3 | Telas de avatar e tarefas |
| 1.772 | [mhabit](https://github.com/FriesI23/mhabit) | Código | Apache 2.0 | **Flutter.** SQLite, offline, backup em JSON, nas duas lojas |
| 1.594 | [Habo](https://github.com/xpavle00/Habo) | Ideia | GPL 3 | Flutter. Pular um dia sem quebrar a sequência |
| 1.439 | [streak](https://github.com/InlitX/streak) | Ideia | GPL 3 | Flutter. Registro em um toque, no widget e na notificação |
| 1.164 | [react-native-health](https://github.com/agencyenterprise/react-native-health) | Evitar | MIT | Só React Native, com desenvolvimento pausado |
| 862 | [habitica-ios](https://github.com/HabitRPG/habitica-ios) | Ideia | GPL 3 | Comparar telas |
| 723 | [react-native-healthkit](https://github.com/kingstinct/react-native-healthkit) | Código | MIT | Só serve em React Native |
| 705 | [HabitTrove](https://github.com/dohsimpson/HabitTrove) | Ideia | AGPL 3 | Ciclo simples: hábito, moeda, recompensa |
| 647 | [merchant.js](https://github.com/Flaque/merchant.js) | Ideia | MIT | Moedas como extrato de entradas e saídas |
| 428 | [react-native-health-connect](https://github.com/matinzd/react-native-health-connect) | Código | MIT | Só serve em React Native |
| 407 | [NineChronicles](https://github.com/planetarium/NineChronicles) | Evitar | AGPL 3 | Só visual de um RPG idle completo; usa blockchain |
| 360 | [RoutineTracker](https://github.com/DanielRendox/RoutineTracker) | Ideia | GPL 3 | Sequência por meta no período, não por dia. Arquivado |
| 320 | [OpenHabitTracker](https://github.com/Jinjinov/OpenHabitTracker) | Ideia | GPL 3 | Mede o atraso do hábito em vez da sequência |
| 313 | [LifeUp](https://github.com/Ayagikei/LifeUp) | Ideia | Fechado | Loja de recompensas, conquistas e atributos criados pelo usuário |
| 299 | [vue-idle-xiuxian](https://github.com/setube/vue-idle-xiuxian) | Ideia | MIT | Equipamentos, conquistas e migração de saves |
| 255 | [break_infinity.js](https://github.com/Patashu/break_infinity.js) | Evitar | MIT | Números gigantes, desnecessários aqui |
| 214 | [break_eternity.js](https://github.com/Patashu/break_eternity.js) | Evitar | MIT | Mesmo caso |
| 213 | [GodotProjectZero](https://github.com/TinyTakinTeller/GodotProjectZero) | Ideia | Mista | Clima sombrio e ritmo de descoberta. Arte não comercial |
| 202 | [IdleRPG](https://github.com/Gelbpunkt/IdleRPG) | Evitar | AGPL 3 | Bot de Discord, arquivado |
| 184 | [progress-knight](https://github.com/ihtasham42/progress-knight) | Código | Unlicense | Vida medieval incremental: fórmulas de XP e tempo decorrido |
| 139 | [Grove](https://github.com/resurrectdev1/Grove) | Ideia | GPL 3 | Flutter. O hábito vira uma árvore que cresce |
| 123 | [SoloLeveling](https://github.com/ankurrera/SoloLeveling) | Ideia | Sem licença | Fórmulas de XP, constância e fadiga |
| 121 | [yet-another-idle-rpg](https://github.com/miktaew/yet-another-idle-rpg) | Código | MIT | Habilidades ligadas ao combate |
| 120 | [character-generator-importer-tool](https://github.com/sempitern0/character-generator-importer-tool) | Evitar | MIT | Só Godot, com arte paga |
| 100 | [fitness-coach-rpg](https://github.com/k1ein-chen/fitness-coach-rpg) | Ideia | MIT | Cada tipo de treino vira um tipo de cena; premia descanso |
| 98 | [obsidian-gamified-tasks](https://github.com/dromse/obsidian-gamified-tasks) | Ideia | MIT | Dificuldade define a recompensa |
| 83 | [tdsm](https://github.com/jbunke/tdsm) | Ferramenta | Própria | Gerador de personagens para desktop |
| 77 | [IdleLands](https://github.com/IdleLands/IdleLands) | Evitar | GPL 3 | Eventos automáticos; depende de servidor |
| 75 | [bati](https://github.com/Guiforge/bati) | Código | MIT | **O mais parecido.** Boss, limites, meta semanal. Arte em CC BY-SA |
| 70 | [Idle-RPG-Slime-Adventure](https://github.com/raxelf/Idle-RPG-Slime-Adventure) | Ideia | GPL 3 | Visual do personagem lutando sozinho |
| 61 | [Idle-RPG-Bot](https://github.com/sizzlorox/Idle-RPG-Bot) | Ideia | MIT | Eventos aleatórios por tempo |
| 60 | [continuum-engine](https://github.com/carribus/continuum-engine) | Ideia | MIT | Exemplo curto de herói idle. Parado desde 2019 |
| 55 | [PepperTown](https://github.com/cxong/PepperTown) | Ideia | MIT | Lutas pequenas e lista de créditos por asset |
| 34 | [epictodolist](https://github.com/epicarchitect/epictodolist) | Evitar | Sem licença | Economia simples por dificuldade |
| 31 | [lifeos](https://github.com/lifeos-app/lifeos) | Código | MIT | Dados reais viram cenário. Arte de origem incerta |
| 31 | [trial-tower](https://github.com/WhiteMinds/trial-tower) | Ideia | MIT | Motor de luta separado da tela |
| 26 | [LifeRPG](https://github.com/toomuchtoosoont6006/LifeRPG) | Evitar | GPL 3 | Programa de Windows de 2012 |
| 26 | [habitica-google-calendar](https://github.com/davicedraz/habitica-google-calendar) | Ideia | MIT | Regras para transformar evento em atividade |
| 25 | [obsidian-rpg](https://github.com/JCSnap/obsidian-rpg) | Evitar | Sem licença | Extrato de ouro |
| 20 | [Life_RPG_OS](https://github.com/Vishaldubey2210/Life_RPG_OS) | Evitar | Fechado | Fluxo de entrada parecido |
| 17 | [life-rpg-pwa](https://github.com/zhuyong1297-dev/life-rpg-pwa) | Código | MIT | Offline, metas em níveis e revisão semanal |
| 16 | [sprawlrun](https://github.com/jbinder/sprawlrun) | Código | MIT | **Flutter.** Dificuldade pelo ritmo recente da pessoa |
| 14 | [life-rpg-obsidian](https://github.com/huyhungai/life-rpg-obsidian) | Ideia | MIT | O que evitar: questionário de 37 perguntas |
| 13 | [VitalSlayer](https://github.com/P8-QS/VitalSlayer) | Ideia | MIT | Sono, passos e exercício mudam a masmorra |

## Ainda não pesquisado

- Teste dos concorrentes nas lojas: Idle Habits RPG, Levla e Habicat
- Marca registrada e apps com o nome Lifebound
- Música e efeitos sonoros gratuitos
- Classificação etária e regras brasileiras para menores
- Desempenho da luta em um celular real
