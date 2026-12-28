/// Armas e roupas da loja: nomes, preços e poder. Só Dart, sem Flutter.
///
/// O desenho de cada uma fica em arte_itens.dart. O `name` das armas e dos
/// conjuntos é gravado no aparelho: não renomeie.
library;

import 'avatar.dart';
import 'boss.dart';
import 'progresso.dart';

/// O nível de poder. Decide o preço e o quanto a peça fortalece.
///
/// Valores provisórios: a pessoa ganha perto de 150 moedas por semana.
enum Raridade {
  comum(
    'Comum',
    dano: 5,
    veneno: 5,
    queima: 15,
    ferida: 40,
    roupa: (golpe: 2, vida: 3, critico: 8, velocidade: 2, magia: 2),
    precoDaArma: 60,
    precoDaRoupa: 40,
  ),
  incomum(
    'Incomum',
    dano: 15,
    veneno: 5,
    queima: 15,
    ferida: 40,
    roupa: (golpe: 4, vida: 5, critico: 12, velocidade: 3, magia: 3),
    precoDaArma: 150,
    precoDaRoupa: 100,
  ),
  raro(
    'Raro',
    dano: 25,
    veneno: 7,
    queima: 18,
    ferida: 50,
    roupa: (golpe: 6, vida: 8, critico: 16, velocidade: 5, magia: 4),
    precoDaArma: 350,
    precoDaRoupa: 220,
  ),
  epico(
    'Épico',
    dano: 40,
    veneno: 8,
    queima: 25,
    ferida: 60,
    roupa: (golpe: 8, vida: 12, critico: 22, velocidade: 7, magia: 6),
    precoDaArma: 700,
    precoDaRoupa: 450,
  ),
  lendario(
    'Lendário',
    dano: 60,
    veneno: 9,
    queima: 30,
    ferida: 70,
    roupa: (golpe: 12, vida: 18, critico: 30, velocidade: 9, magia: 8),
    precoDaArma: 1400,
    precoDaRoupa: 900,
  );

  /// Quanto pede do atributo quem não é da classe do item. As iniciais pedem
  /// [requisitoInicial].
  int get requisito => const [20, 40, 90, 180, 320][index];
  static const requisitoInicial = 10;

  const Raridade(
    this.nome, {
    required this.dano,
    required this.veneno,
    required this.queima,
    required this.ferida,
    required this.roupa,
    required this.precoDaArma,
    required this.precoDaRoupa,
  });

  final String nome;
  final int dano, precoDaArma, precoDaRoupa;

  /// O que cada dose de veneno, o fogo e o sangramento tiram a mais, em
  /// porcento do golpe.
  final int veneno, queima, ferida;

  /// O que cada peça de roupa soma ao atributo dela, em porcento. A magia é a
  /// das duas peças de inteligência do feiticeiro.
  final ({int golpe, int vida, int critico, int velocidade, int magia}) roupa;
}

/// O que uma arma especial faz na luta. As regras estão em luta.dart.
enum Condicao {
  veneno('Veneno', 'o dano aumenta a cada golpe'),
  sangramento('Sangramento', 'às vezes abre uma ferida grande'),
  fogo('Fogo', 'todo golpe também queima'),
  gelo('Gelo', 'às vezes congela o monstro, que perde a vez'),
  raio('Raio', 'mais chance de golpe crítico'),
  dreno('Dreno', 'rouba vida do monstro a cada golpe'),

  /// Só nas armas do Carcereiro.
  corrente('Corrente', 'o monstro bate cada vez mais fraco');

  const Condicao(this.nome, this.descricao);
  final String nome;
  final String descricao;
}

/// O que a armadura de um boss faz por quem veste as quatro peças dela. É o
/// jeito de lutar dele, do lado do herói. As regras estão em luta.dart.
enum Dom {
  hibernacao('Hibernação', 'por um fio, recupera a vida'),
  tresCabecas('Três Cabeças', 'morde a cada três ataques'),
  cinzas('Cinzas Vivas', 'cada ataque sai mais forte'),
  badalada('Badalada Final', 'derruba quem tem pouca vida');

  const Dom(this.nome, this.descricao);
  final String nome;
  final String descricao;
}

/// O [atributo] é o que cada tipo pede para ser usado.
enum TipoDeArma {
  /// Uma mão, com o escudo na outra.
  espada('Espadas e maças', Atributo.forca, alcance: false),
  adaga('Adagas', Atributo.destreza, alcance: false, jeito: 30, semJeito: -12),
  cajado(
    'Cajados',
    Atributo.inteligencia,
    alcance: true,
    jeito: 25,
    semJeito: -15,
  ),

  /// Duas mãos.
  machado('Machados e marretas', Atributo.forca, alcance: false),
  arco('Arcos', Atributo.destreza, alcance: true),

  /// Duas mãos, menos no saque, quando a outra segura a bainha.
  katana('Katanas', Atributo.destreza, alcance: false);

  const TipoDeArma(
    this.plural,
    this.atributo, {
    required this.alcance,
    this.jeito = 20,
    this.semJeito = 0,
  });

  final String plural;
  final Atributo atributo;

  /// Quanto muda o dano nas mãos da classe que sabe usá-la e nas das outras, em
  /// porcento. O veneno das adagas e a magia dos cajados ajudam qualquer um, e
  /// por isso eles perdem mais fora da classe.
  final int jeito, semJeito;

  /// Ataca de longe, com um projétil.
  final bool alcance;

  /// Lança magia, em vez de bater.
  bool get magia => this == cajado;

  /// De onde sai a força dos golpes, em qualquer classe.
  Atributo get atributoDoDano => magia ? Atributo.inteligencia : Atributo.forca;

  /// Na fogueira, passa um pano na arma em vez de afiá-la.
  bool get limpa => alcance || this == katana;
}

/// Quanto a roupa pesa. A pesada protege e bate melhor, e a leve deixa o herói
/// mais solto: o que uma ganha de um lado, perde do outro.
enum Peso {
  leve('Leve', 20),
  medio('Média', 50),
  pesado('Pesada', 80);

  const Peso(this.nome, this.requisito);

  final String nome;

  /// O que pede do [atributo], em porcento do que pediria uma arma.
  final int requisito;

  /// O que aguenta o peso. No Dark Souls é o vigor; aqui o autor preferiu a
  /// força, porque a estamina já dá a vida.
  static const atributo = Atributo.forca;

  /// Quanto vale a peça da [vaga], em porcento. Com uma diferença maior, uma
  /// peça chegaria a valer o mesmo que a do nível abaixo.
  int valor(Vaga vaga) => switch ((this, vaga)) {
    (medio, _) => 100,
    (pesado, Vaga.cabeca || Vaga.torso) => 110,
    (pesado, _) => 90,
    (leve, Vaga.cabeca || Vaga.torso) => 90,
    (leve, _) => 110,
  };
}

/// O que a pessoa precisa ter para usar um item.
typedef Requisito = ({Atributo atributo, int valor});

/// Lugar do corpo que cada item ocupa.
enum Vaga {
  arma('Arma', 0),
  cabeca('Cabeça', .7),
  torso('Torso', 1),
  pernas('Calça', .6),
  pes('Botas', .5);

  const Vaga(this.nome, this.peso);
  final String nome;

  /// Quanto a peça custa em relação ao torso.
  final double peso;
}

/// Uma arma ou uma peça de roupa.
abstract interface class Item {
  /// Como fica gravado nas compras.
  String get id;
  String get nome;

  /// Nula nas armaduras dos bosses, que não são de classe nenhuma.
  Classe? get classe;
  Raridade get raridade;
  Vaga get vaga;
  int get preco;

  /// A pessoa já começa com ela.
  bool get inicial;

  /// Não se compra com moedas: só vem do boss ou da expedição.
  bool get reliquia;

  /// O que o item pede a um herói da [classe]. Os da própria classe pedem a
  /// metade, e os iniciais dela, nada.
  Requisito requisitoPara(Classe classe);
}

/// O que um item da [raridade] pede, já com o desconto de quem é [daClasse] e
/// arredondado de cinco em cinco.
int _exige(
  Raridade raridade, {
  required bool inicial,
  required bool daClasse,
  int parte = 100,
}) {
  if (inicial && daClasse) return 0;
  final cheio = inicial ? Raridade.requisitoInicial : raridade.requisito;
  final valor = cheio * parte / (daClasse ? 200 : 100);
  final redondo = (valor / 5).round() * 5;
  // O que todo mundo já tem não é um requisito.
  return redondo > Progresso.valorInicial ? redondo : 0;
}

enum Arma implements Item {
  // Guerreiro
  espada('Espada de Soldado', Classe.guerreiro, Raridade.comum, inicial: true),
  maca('Maça de Ferro', Classe.guerreiro, Raridade.comum),
  cimitarra(
    'Cimitarra do Deserto',
    Classe.guerreiro,
    Raridade.incomum,
    condicao: Condicao.sangramento,
  ),
  marteloDeGuerra('Martelo de Guerra', Classe.guerreiro, Raridade.incomum),
  espadaGlacial(
    'Espada Glacial',
    Classe.guerreiro,
    Raridade.raro,
    condicao: Condicao.gelo,
  ),
  espadaFlamejante(
    'Espada Flamejante',
    Classe.guerreiro,
    Raridade.raro,
    condicao: Condicao.fogo,
  ),
  laminaDoTrovao(
    'Lâmina do Trovão',
    Classe.guerreiro,
    Raridade.epico,
    condicao: Condicao.raio,
  ),
  devoradora(
    'Devoradora de Almas',
    Classe.guerreiro,
    Raridade.lendario,
    condicao: Condicao.dreno,
  ),

  // Rogue
  adagaEnvenenada(
    'Adaga Envenenada',
    Classe.rogue,
    Raridade.comum,
    condicao: Condicao.veneno,
    inicial: true,
  ),
  punhal(
    'Punhal de Ferro',
    Classe.rogue,
    Raridade.comum,
    condicao: Condicao.veneno,
  ),
  kukri(
    'Kukri do Caçador',
    Classe.rogue,
    Raridade.incomum,
    condicao: Condicao.sangramento,
  ),
  florete(
    'Florete do Duelista',
    Classe.rogue,
    Raridade.incomum,
    condicao: Condicao.veneno,
  ),
  krisDaVibora(
    'Kris da Víbora',
    Classe.rogue,
    Raridade.raro,
    condicao: Condicao.veneno,
  ),
  presaDeGelo(
    'Presa de Gelo',
    Classe.rogue,
    Raridade.raro,
    condicao: Condicao.gelo,
  ),
  foiceRubra(
    'Foice Rubra',
    Classe.rogue,
    Raridade.epico,
    condicao: Condicao.sangramento,
  ),
  sussurro(
    'Sussurro da Meia-Noite',
    Classe.rogue,
    Raridade.lendario,
    condicao: Condicao.dreno,
  ),

  // Feiticeiro
  cajado('Cajado de Cristal', Classe.feiticeiro, Raridade.comum, inicial: true),
  varinha('Varinha de Salgueiro', Classe.feiticeiro, Raridade.comum),
  cajadoDeFogo(
    'Cajado de Fogo',
    Classe.feiticeiro,
    Raridade.incomum,
    condicao: Condicao.fogo,
  ),
  cajadoDeGelo(
    'Cajado de Gelo',
    Classe.feiticeiro,
    Raridade.incomum,
    condicao: Condicao.gelo,
  ),
  cajadoDaSerpente(
    'Cajado da Serpente',
    Classe.feiticeiro,
    Raridade.raro,
    condicao: Condicao.veneno,
  ),
  cajadoDaTempestade(
    'Cajado da Tempestade',
    Classe.feiticeiro,
    Raridade.raro,
    condicao: Condicao.raio,
  ),
  cetroSolar(
    'Cetro Solar',
    Classe.feiticeiro,
    Raridade.epico,
    condicao: Condicao.fogo,
  ),
  cajadoDoVazio(
    'Cajado do Vazio',
    Classe.feiticeiro,
    Raridade.lendario,
    condicao: Condicao.dreno,
  ),

  // Bárbaro
  machado('Machado Duplo', Classe.barbaro, Raridade.comum, inicial: true),
  clava('Clava com Cravos', Classe.barbaro, Raridade.comum),
  machadoBarbado(
    'Machado Barbado',
    Classe.barbaro,
    Raridade.incomum,
    condicao: Condicao.sangramento,
  ),
  marreta('Marreta de Pedra', Classe.barbaro, Raridade.incomum),
  montante('Montante do Clã', Classe.barbaro, Raridade.raro),
  machadoDoInverno(
    'Machado do Inverno',
    Classe.barbaro,
    Raridade.raro,
    condicao: Condicao.gelo,
  ),
  marretaVulcanica(
    'Marreta Vulcânica',
    Classe.barbaro,
    Raridade.epico,
    condicao: Condicao.fogo,
  ),
  furiaDoTrovao(
    'Fúria do Trovão',
    Classe.barbaro,
    Raridade.lendario,
    condicao: Condicao.raio,
  ),

  // Arqueiro
  arco('Arco de Caça', Classe.arqueiro, Raridade.comum, inicial: true),
  arcoLongo('Arco Longo', Classe.arqueiro, Raridade.comum),
  arcoDeEspinhos(
    'Arco de Espinhos',
    Classe.arqueiro,
    Raridade.incomum,
    condicao: Condicao.sangramento,
  ),
  arcoRecurvo('Arco Recurvo', Classe.arqueiro, Raridade.incomum),
  arcoDaVibora(
    'Arco da Víbora',
    Classe.arqueiro,
    Raridade.raro,
    condicao: Condicao.veneno,
  ),
  arcoDoInverno(
    'Arco do Inverno',
    Classe.arqueiro,
    Raridade.raro,
    condicao: Condicao.gelo,
  ),
  arcoDaFenix(
    'Arco da Fênix',
    Classe.arqueiro,
    Raridade.epico,
    condicao: Condicao.fogo,
  ),
  arcoDaTempestade(
    'Arco da Tempestade',
    Classe.arqueiro,
    Raridade.lendario,
    condicao: Condicao.raio,
  ),

  // Samurai
  katana('Katana do Ronin', Classe.samurai, Raridade.comum, inicial: true),
  bokken('Bokken de Carvalho', Classe.samurai, Raridade.comum),
  naginata('Naginata do Templo', Classe.samurai, Raridade.incomum),
  uchigatana(
    'Uchigatana Escarlate',
    Classe.samurai,
    Raridade.incomum,
    condicao: Condicao.sangramento,
  ),
  katanaDaGeada(
    'Katana da Geada',
    Classe.samurai,
    Raridade.raro,
    condicao: Condicao.gelo,
  ),
  nodachiDoDragao(
    'Nodachi do Dragão',
    Classe.samurai,
    Raridade.raro,
    condicao: Condicao.fogo,
  ),
  muramasa(
    'Muramasa Maldita',
    Classe.samurai,
    Raridade.epico,
    condicao: Condicao.dreno,
  ),
  cerejeira(
    'Cerejeira Eterna',
    Classe.samurai,
    Raridade.lendario,
    condicao: Condicao.sangramento,
  ),

  // Do Carcereiro, da expedição
  chaveMestra(
    'Chave-Mestra',
    Classe.guerreiro,
    Raridade.lendario,
    condicao: Condicao.corrente,
  ),
  gazua('Gazua', Classe.rogue, Raridade.lendario, condicao: Condicao.corrente),
  lanternaDaCela(
    'Lanterna da Cela',
    Classe.feiticeiro,
    Raridade.lendario,
    condicao: Condicao.corrente,
  ),
  bolaDeFerro(
    'Bola de Ferro',
    Classe.barbaro,
    Raridade.lendario,
    condicao: Condicao.corrente,
  ),
  arcoDosGrilhoes(
    'Arco dos Grilhões',
    Classe.arqueiro,
    Raridade.lendario,
    condicao: Condicao.corrente,
  ),
  rompeGrades(
    'Rompe-Grades',
    Classe.samurai,
    Raridade.lendario,
    condicao: Condicao.corrente,
  );

  const Arma(
    this.nome,
    this.classe,
    this.raridade, {
    this.condicao,
    this.inicial = false,
  });

  @override
  final String nome;
  @override
  final Classe classe;
  @override
  final Raridade raridade;
  @override
  final bool inicial;
  final Condicao? condicao;

  /// As do Carcereiro, que se trocam pelas chaves da expedição.
  @override
  bool get reliquia => condicao == Condicao.corrente;

  /// Quantas chaves custa uma delas.
  static const chaves = 80;

  @override
  Requisito requisitoPara(Classe classe) => (
    atributo: tipo.atributo,
    valor: _exige(raridade, inicial: inicial, daClasse: classe == this.classe),
  );

  @override
  String get id => 'arma.$name';
  @override
  Vaga get vaga => Vaga.arma;

  /// Lâmina curva, com o fio do lado de dentro. Golpeia de cima para baixo: de
  /// estocada, acertaria com as costas.
  bool get curva => this == kukri || this == foiceRubra || this == gazua;

  /// Fica presa na cintura, e o samurai começa o golpe sacando.
  bool get saca => tipo == TipoDeArma.katana && this != naginata;

  TipoDeArma get tipo => switch (classe) {
    Classe.guerreiro => TipoDeArma.espada,
    Classe.rogue => TipoDeArma.adaga,
    Classe.feiticeiro => TipoDeArma.cajado,
    Classe.barbaro => TipoDeArma.machado,
    Classe.arqueiro => TipoDeArma.arco,
    Classe.samurai => TipoDeArma.katana,
  };

  /// Se a condição é uma vantagem sobre a arma inicial da classe. No rogue, o
  /// veneno não é: a adaga inicial já é envenenada.
  bool get _condicaoAMais =>
      condicao != null &&
      !(classe == Classe.rogue && condicao == Condicao.veneno);

  /// Aumenta o dano, em porcento. A arma com condição bate um pouco menos. No
  /// rogue, ela bate mais: precisa compensar o veneno da adaga inicial.
  int get dano => inicial
      ? 0
      : !_condicaoAMais
      ? raridade.dano
      : classe == Classe.rogue
      ? (raridade.dano * 4 / 3).round()
      : raridade.dano - 5;

  /// O [dano] e o jeito que um herói da [classe] tem com ela, em porcento.
  int danoPara(Classe? classe) {
    final jeito = classe == null
        ? 0
        : classe == this.classe
        ? tipo.jeito
        : tipo.semJeito;
    return ((100 + dano) * (100 + jeito) / 100).round() - 100;
  }

  /// A condição encarece a arma em um quinto.
  @override
  int get preco => inicial || reliquia
      ? 0
      : _condicaoAMais
      ? raridade.precoDaArma * 6 ~/ 5
      : raridade.precoDaArma;
}

/// Quatro peças com o mesmo tema. Cada uma é comprada separada, e a pessoa
/// mistura as de todos os conjuntos, também os das outras classes.
enum Conjunto {
  // Guerreiro
  aco(
    'Aço',
    Classe.guerreiro,
    Raridade.comum,
    'Elmo de Aço',
    'Armadura de Aço',
    'Grevas de Aço',
    'Botas de Aço',
    inicial: true,
    peso: Peso.pesado,
  ),
  recruta(
    'Recruta',
    Classe.guerreiro,
    Raridade.comum,
    'Chapéu de Ferro',
    'Cota de Malha',
    'Calça Acolchoada',
    'Botas de Marcha',
    peso: Peso.medio,
  ),
  templario(
    'Templário',
    Classe.guerreiro,
    Raridade.incomum,
    'Elmo de Balde',
    'Tabardo do Templário',
    'Calça de Malha',
    'Botas do Peregrino',
    peso: Peso.pesado,
  ),
  leao(
    'Leão',
    Classe.guerreiro,
    Raridade.raro,
    'Elmo do Leão',
    'Couraça do Leão',
    'Grevas do Leão',
    'Botas do Leão',
    peso: Peso.pesado,
  ),
  obsidiana(
    'Obsidiana',
    Classe.guerreiro,
    Raridade.epico,
    'Elmo de Obsidiana',
    'Couraça de Obsidiana',
    'Grevas de Obsidiana',
    'Botas de Obsidiana',
    peso: Peso.pesado,
  ),
  dragao(
    'Dragão',
    Classe.guerreiro,
    Raridade.lendario,
    'Elmo do Dragão',
    'Escamas do Dragão',
    'Grevas do Dragão',
    'Garras do Dragão',
    peso: Peso.pesado,
  ),

  // Rogue
  sombra(
    'Sombra',
    Classe.rogue,
    Raridade.comum,
    'Capuz da Sombra',
    'Gibão da Sombra',
    'Calça da Sombra',
    'Botas da Sombra',
    inicial: true,
  ),
  andarilho(
    'Andarilho',
    Classe.rogue,
    Raridade.comum,
    'Bandana Vermelha',
    'Colete do Andarilho',
    'Calça Remendada',
    'Botas Gastas',
  ),
  corsario(
    'Corsário',
    Classe.rogue,
    Raridade.incomum,
    'Tricórnio',
    'Casaca do Corsário',
    'Calção do Corsário',
    'Botas de Convés',
  ),
  peste(
    'Médico da Peste',
    Classe.rogue,
    Raridade.raro,
    'Máscara de Corvo',
    'Sobretudo da Peste',
    'Calça Encerada',
    'Botas Enceradas',
    peso: Peso.medio,
  ),
  assassino(
    'Assassino',
    Classe.rogue,
    Raridade.epico,
    'Capuz do Assassino',
    'Manto do Assassino',
    'Calça do Assassino',
    'Botas Silenciosas',
  ),
  fantasma(
    'Fantasma',
    Classe.rogue,
    Raridade.lendario,
    'Capuz do Fantasma',
    'Véu do Fantasma',
    'Calça do Fantasma',
    'Passos do Fantasma',
  ),

  // Feiticeiro
  cinzento(
    'Cinzento',
    Classe.feiticeiro,
    Raridade.comum,
    'Chapéu Cinzento',
    'Manto Cinzento',
    'Saia Cinzenta',
    'Sapatos de Viagem',
    inicial: true,
  ),
  aprendiz(
    'Aprendiz',
    Classe.feiticeiro,
    Raridade.comum,
    'Barrete do Aprendiz',
    'Túnica do Aprendiz',
    'Saia do Aprendiz',
    'Sandálias',
  ),
  piromante(
    'Piromante',
    Classe.feiticeiro,
    Raridade.incomum,
    'Capuz em Chamas',
    'Manto do Piromante',
    'Saia de Brasas',
    'Botas Chamuscadas',
  ),
  astrologo(
    'Astrólogo',
    Classe.feiticeiro,
    Raridade.raro,
    'Chapéu das Estrelas',
    'Manto das Estrelas',
    'Saia da Noite',
    'Sapatos da Lua',
  ),
  necromante(
    'Necromante',
    Classe.feiticeiro,
    Raridade.epico,
    'Coroa de Ossos',
    'Manto do Necromante',
    'Saia Sepulcral',
    'Botas Sepulcrais',
  ),
  arquimago(
    'Arquimago',
    Classe.feiticeiro,
    Raridade.lendario,
    'Mitra do Arquimago',
    'Manto do Arquimago',
    'Saia do Arquimago',
    'Botas do Arquimago',
  ),

  // Bárbaro
  peles(
    'Peles',
    Classe.barbaro,
    Raridade.comum,
    'Elmo de Chifres',
    'Peles do Norte',
    'Calça de Couro',
    'Botas de Pele',
    inicial: true,
    peso: Peso.medio,
  ),
  guerra(
    'Pintura de Guerra',
    Classe.barbaro,
    Raridade.comum,
    'Faixa de Guerra',
    'Correias de Guerra',
    'Calça de Guerra',
    'Botas Trançadas',
  ),
  lobo(
    'Lobo',
    Classe.barbaro,
    Raridade.incomum,
    'Cabeça de Lobo',
    'Manto do Lobo',
    'Calça do Lobo',
    'Patas do Lobo',
    peso: Peso.medio,
  ),
  urso(
    'Urso',
    Classe.barbaro,
    Raridade.raro,
    'Cabeça de Urso',
    'Couraça do Urso',
    'Calça do Urso',
    'Patas do Urso',
    peso: Peso.pesado,
  ),
  xama(
    'Xamã',
    Classe.barbaro,
    Raridade.epico,
    'Caveira de Cervo',
    'Ossos do Xamã',
    'Calça do Xamã',
    'Botas do Xamã',
    peso: Peso.medio,
  ),
  rei(
    'Rei do Norte',
    Classe.barbaro,
    Raridade.lendario,
    'Coroa do Norte',
    'Couraça do Norte',
    'Grevas do Norte',
    'Botas do Norte',
    peso: Peso.pesado,
  ),

  // Arqueiro
  bosque(
    'Bosque',
    Classe.arqueiro,
    Raridade.comum,
    'Gorro do Bosque',
    'Túnica do Bosque',
    'Calça do Bosque',
    'Botas do Bosque',
    inicial: true,
  ),
  cacador(
    'Caçador',
    Classe.arqueiro,
    Raridade.comum,
    'Chapéu de Pena',
    'Colete do Caçador',
    'Calça do Caçador',
    'Botas do Caçador',
  ),
  patrulheiro(
    'Patrulheiro',
    Classe.arqueiro,
    Raridade.incomum,
    'Capuz do Patrulheiro',
    'Capa do Patrulheiro',
    'Calça do Patrulheiro',
    'Botas do Patrulheiro',
    peso: Peso.medio,
  ),
  deserto(
    'Deserto',
    Classe.arqueiro,
    Raridade.raro,
    'Turbante do Deserto',
    'Traje do Deserto',
    'Calça do Deserto',
    'Botas do Deserto',
  ),
  elfico(
    'Élfico',
    Classe.arqueiro,
    Raridade.epico,
    'Tiara Élfica',
    'Túnica Élfica',
    'Calça Élfica',
    'Botas Élficas',
  ),
  falcao(
    'Falcão',
    Classe.arqueiro,
    Raridade.lendario,
    'Elmo do Falcão',
    'Asas do Falcão',
    'Grevas do Falcão',
    'Garras do Falcão',
    peso: Peso.medio,
  ),

  // Samurai
  laca(
    'Laca',
    Classe.samurai,
    Raridade.comum,
    'Kabuto de Laca',
    'Armadura de Laca',
    'Hakama de Guerra',
    'Sandálias de Palha',
    inicial: true,
    peso: Peso.medio,
  ),
  ronin(
    'Ronin',
    Classe.samurai,
    Raridade.comum,
    'Chapéu de Palha',
    'Quimono do Ronin',
    'Hakama do Ronin',
    'Sandálias do Ronin',
  ),
  monge(
    'Monge',
    Classe.samurai,
    Raridade.incomum,
    'Cesto do Monge',
    'Hábito do Monge',
    'Hakama do Monge',
    'Tamancos do Monge',
  ),
  raposa(
    'Raposa',
    Classe.samurai,
    Raridade.raro,
    'Máscara de Raposa',
    'Quimono da Raposa',
    'Hakama da Raposa',
    'Patas da Raposa',
    peso: Peso.medio,
  ),
  oni(
    'Oni',
    Classe.samurai,
    Raridade.epico,
    'Máscara de Oni',
    'Couraça do Oni',
    'Hakama do Oni',
    'Garras do Oni',
    peso: Peso.pesado,
  ),
  xogum(
    'Xogum',
    Classe.samurai,
    Raridade.lendario,
    'Kabuto do Xogum',
    'Armadura do Xogum',
    'Hakama do Xogum',
    'Botas do Xogum',
    peso: Peso.pesado,
  ),

  // Dos bosses, para qualquer classe
  ursoAncestral(
    'Urso Ancestral',
    null,
    Raridade.lendario,
    'Cabeça do Ancestral',
    'Couraça do Ancestral',
    'Grevas do Ancestral',
    'Garras do Ancestral',
    peso: Peso.pesado,
    boss: Boss.preguica,
    dom: Dom.hibernacao,
  ),
  hidraNegra(
    'Hidra Negra',
    null,
    Raridade.lendario,
    'Capuz da Hidra',
    'Escamas da Hidra',
    'Calça da Hidra',
    'Botas da Hidra',
    peso: Peso.medio,
    boss: Boss.hidra,
    dom: Dom.tresCabecas,
  ),
  dragaoDasCinzas(
    'Dragão das Cinzas',
    null,
    Raridade.lendario,
    'Elmo das Cinzas',
    'Couraça das Cinzas',
    'Grevas das Cinzas',
    'Garras das Cinzas',
    peso: Peso.pesado,
    boss: Boss.dragao,
    dom: Dom.cinzas,
  ),
  ceifador(
    'Ceifador',
    null,
    Raridade.lendario,
    'Capuz do Ceifador',
    'Manto do Ceifador',
    'Calça do Ceifador',
    'Passos do Ceifador',
    boss: Boss.relogio,
    dom: Dom.badalada,
  );

  const Conjunto(
    this.nome,
    this.classe,
    this.raridade,
    this._cabeca,
    this._torso,
    this._pernas,
    this._pes, {
    this.peso = Peso.leve,
    this.inicial = false,
    this.boss,
    this.dom,
  });

  final String nome;
  final Classe? classe;
  final Raridade raridade;
  final Peso peso;
  final bool inicial;

  /// De quem é a armadura. Às vezes, uma vitória contra ele dá uma peça.
  final Boss? boss;

  /// O que ela faz com as quatro peças vestidas.
  final Dom? dom;
  final String _cabeca, _torso, _pernas, _pes;
}

/// Uma das quatro peças de um [Conjunto].
class Peca implements Item {
  const Peca(this.conjunto, this.vaga) : assert(vaga != Vaga.arma);

  final Conjunto conjunto;
  @override
  final Vaga vaga;

  @override
  String get id => '${vaga.name}.${conjunto.name}';
  @override
  String get nome => switch (vaga) {
    Vaga.cabeca => conjunto._cabeca,
    Vaga.torso => conjunto._torso,
    Vaga.pernas => conjunto._pernas,
    Vaga.pes => conjunto._pes,
    Vaga.arma => throw StateError('Arma não é peça de roupa'),
  };
  @override
  Classe? get classe => conjunto.classe;
  @override
  Raridade get raridade => conjunto.raridade;
  @override
  bool get inicial => conjunto.inicial;
  @override
  bool get reliquia => conjunto.boss != null;

  /// As de um boss. Elas caem dele, raramente: ver [Progresso.pecaQueCai].
  static List<Peca> doBoss(Boss boss) {
    final conjunto = Conjunto.values.firstWhere((c) => c.boss == boss);
    return [
      for (final vaga in const [Vaga.pes, Vaga.pernas, Vaga.cabeca, Vaga.torso])
        Peca(conjunto, vaga),
    ];
  }

  @override
  Requisito requisitoPara(Classe classe) => (
    atributo: Peso.atributo,
    valor: _exige(
      raridade,
      inicial: inicial,
      // Quem venceu o boss usa a armadura dele como se fosse da sua classe.
      daClasse: reliquia || classe == this.classe,
      parte: conjunto.peso.requisito,
    ),
  );

  /// Cada lugar do corpo fortalece sempre o mesmo atributo. Os chapéus do
  /// feiticeiro são os únicos que dão inteligência, que é a magia dele.
  Atributo get atributo => switch (vaga) {
    Vaga.cabeca when classe == Classe.feiticeiro => Atributo.inteligencia,
    Vaga.cabeca => Atributo.forca,
    Vaga.pernas => Atributo.inteligencia,
    Vaga.pes => Atributo.destreza,
    _ => Atributo.estamina,
  };

  /// Quanto aumenta o [atributo], em porcento, nas mãos de quem usa [arma].
  int valorCom(TipoDeArma arma) {
    if (inicial) return 0;
    final roupa = raridade.roupa;
    final cheio = switch (atributo) {
      // Com um cajado, a inteligência é dano e crítico ao mesmo tempo: cada
      // porcento vale mais, e a peça dá menos.
      Atributo.inteligencia => arma.magia ? roupa.magia : roupa.critico,
      Atributo.forca => roupa.golpe,
      Atributo.destreza => roupa.velocidade,
      Atributo.estamina => roupa.vida,
    };
    return (cheio * conjunto.peso.valor(vaga) / 100).round();
  }

  @override
  int get preco => inicial || reliquia
      ? 0
      : (conjunto.raridade.precoDaRoupa * vaga.peso).round();

  @override
  bool operator ==(Object other) => other is Peca && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

/// O que a loja tem de típico da [classe] na [vaga], do mais fraco ao mais
/// forte. Quem é de outra classe também pode usar: ver [secoesDaLoja].
List<Item> itensDaLoja(Classe classe, Vaga vaga) => vaga == Vaga.arma
    ? [
        for (final a in Arma.values)
          if (a.classe == classe && !a.reliquia) a,
      ]
    : [
        for (final c in Conjunto.values)
          if (c.classe == classe) Peca(c, vaga),
      ];

/// A loja inteira de uma [vaga], a mesma para todos: as armas por tipo e as
/// roupas pela classe de onde vêm. Começa pelo que é da [classe] do herói, e
/// depois vêm as [reliquias], que não são de classe nenhuma.
List<({String titulo, Classe? classe, List<Item> itens})> secoesDaLoja(
  Classe classe,
  Vaga vaga,
) => [
  _secao(classe, vaga),
  (titulo: 'Relíquias', classe: null, itens: reliquias(classe, vaga)),
  for (final outra in Classe.values)
    if (outra != classe) _secao(outra, vaga),
];

({String titulo, Classe? classe, List<Item> itens}) _secao(
  Classe classe,
  Vaga vaga,
) {
  final itens = itensDaLoja(classe, vaga);
  return (
    titulo: switch (itens.first) {
      Arma(:final tipo) => tipo.plural,
      _ => classe.nome,
    },
    classe: classe,
    itens: itens,
  );
}

/// O que não se compra com moedas: as armas do Carcereiro, com a do tipo da
/// [classe] primeiro, e as armaduras dos bosses.
List<Item> reliquias(Classe classe, Vaga vaga) => vaga == Vaga.arma
    ? [
        for (final daClasse in const [true, false])
          for (final a in Arma.values)
            if (a.reliquia && (a.classe == classe) == daClasse) a,
      ]
    : [
        for (final c in Conjunto.values)
          if (c.boss != null) Peca(c, vaga),
      ];

/// O que o herói está usando.
class Equipamento {
  const Equipamento({
    required this.arma,
    required this.cabeca,
    required this.torso,
    required this.pernas,
    required this.pes,
  });

  factory Equipamento.inicial(Classe classe) {
    final roupa = Conjunto.values.firstWhere(
      (c) => c.classe == classe && c.inicial,
    );
    return Equipamento(
      arma: Arma.values.firstWhere((a) => a.classe == classe && a.inicial),
      cabeca: roupa,
      torso: roupa,
      pernas: roupa,
      pes: roupa,
    );
  }

  final Arma arma;
  final Conjunto cabeca, torso, pernas, pes;

  bool get escudo => arma.tipo == TipoDeArma.espada;

  Item em(Vaga vaga) => switch (vaga) {
    Vaga.arma => arma,
    Vaga.cabeca => Peca(cabeca, vaga),
    Vaga.torso => Peca(torso, vaga),
    Vaga.pernas => Peca(pernas, vaga),
    Vaga.pes => Peca(pes, vaga),
  };

  /// O da armadura do boss, só com as quatro peças dela.
  Dom? get dom =>
      cabeca == torso && torso == pernas && pernas == pes ? torso.dom : null;

  /// Troca o que estava no lugar do [item].
  Equipamento com(Item item) => Equipamento(
    arma: item is Arma ? item : arma,
    cabeca: item is Peca && item.vaga == Vaga.cabeca ? item.conjunto : cabeca,
    torso: item is Peca && item.vaga == Vaga.torso ? item.conjunto : torso,
    pernas: item is Peca && item.vaga == Vaga.pernas ? item.conjunto : pernas,
    pes: item is Peca && item.vaga == Vaga.pes ? item.conjunto : pes,
  );

  /// Quanto as roupas aumentam o atributo [a], em porcento.
  int bonus(Atributo a) => [
    for (final vaga in Vaga.values)
      if (em(vaga) case final Peca p when p.atributo == a)
        p.valorCom(arma.tipo),
  ].fold(0, (soma, n) => soma + n);

  @override
  bool operator ==(Object other) =>
      other is Equipamento && other._campos == _campos;
  @override
  int get hashCode => _campos.hashCode;
  Object get _campos => (arma, cabeca, torso, pernas, pes);

  Map<String, Object> paraJson() => {
    'arma': arma.name,
    'cabeca': cabeca.name,
    'torso': torso.name,
    'pernas': pernas.name,
    'pes': pes.name,
  };

  /// O que faltar ou não existir mais volta ao inicial da [classe].
  static Equipamento deJson(Map<String, dynamic> json, Classe classe) {
    final padrao = Equipamento.inicial(classe);
    final conjuntos = Conjunto.values.asNameMap();
    return Equipamento(
      arma: Arma.values.asNameMap()[json['arma']] ?? padrao.arma,
      cabeca: conjuntos[json['cabeca']] ?? padrao.cabeca,
      torso: conjuntos[json['torso']] ?? padrao.torso,
      pernas: conjuntos[json['pernas']] ?? padrao.pernas,
      pes: conjuntos[json['pes']] ?? padrao.pes,
    );
  }
}
