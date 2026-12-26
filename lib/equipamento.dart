/// Armas e roupas da loja: nomes, preços e poder. Só Dart, sem Flutter.
///
/// O desenho de cada uma fica em arte_itens.dart. O `name` das armas e dos
/// conjuntos é gravado no aparelho: não renomeie.
library;

import 'avatar.dart';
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
  dreno('Dreno', 'rouba vida do monstro a cada golpe');

  const Condicao(this.nome, this.descricao);
  final String nome;
  final String descricao;
}

enum TipoDeArma {
  /// Uma mão, com o escudo na outra.
  espada(alcance: false),
  adaga(alcance: false),
  cajado(alcance: true),

  /// Duas mãos.
  machado(alcance: false),
  arco(alcance: true),

  /// Duas mãos, menos no saque, quando a outra segura a bainha.
  katana(alcance: false);

  const TipoDeArma({required this.alcance});

  /// Ataca de longe, com um projétil.
  final bool alcance;

  /// Na fogueira, passa um pano na arma em vez de afiá-la.
  bool get limpa => alcance || this == katana;
}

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
  Classe get classe;
  Raridade get raridade;
  Vaga get vaga;
  int get preco;

  /// A pessoa já começa com ela.
  bool get inicial;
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

  @override
  String get id => 'arma.$name';
  @override
  Vaga get vaga => Vaga.arma;

  /// Lâmina curva, com o fio do lado de dentro. Golpeia de cima para baixo: de
  /// estocada, acertaria com as costas.
  bool get curva => this == kukri || this == foiceRubra;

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

  /// A condição encarece a arma em um quinto.
  @override
  int get preco => inicial
      ? 0
      : _condicaoAMais
      ? raridade.precoDaArma * 6 ~/ 5
      : raridade.precoDaArma;
}

/// Quatro peças com o mesmo tema. Cada uma é comprada separada, e a pessoa
/// mistura as de todos os conjuntos da sua classe.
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
  ),
  recruta(
    'Recruta',
    Classe.guerreiro,
    Raridade.comum,
    'Chapéu de Ferro',
    'Cota de Malha',
    'Calça Acolchoada',
    'Botas de Marcha',
  ),
  templario(
    'Templário',
    Classe.guerreiro,
    Raridade.incomum,
    'Elmo de Balde',
    'Tabardo do Templário',
    'Calça de Malha',
    'Botas do Peregrino',
  ),
  leao(
    'Leão',
    Classe.guerreiro,
    Raridade.raro,
    'Elmo do Leão',
    'Couraça do Leão',
    'Grevas do Leão',
    'Botas do Leão',
  ),
  obsidiana(
    'Obsidiana',
    Classe.guerreiro,
    Raridade.epico,
    'Elmo de Obsidiana',
    'Couraça de Obsidiana',
    'Grevas de Obsidiana',
    'Botas de Obsidiana',
  ),
  dragao(
    'Dragão',
    Classe.guerreiro,
    Raridade.lendario,
    'Elmo do Dragão',
    'Escamas do Dragão',
    'Grevas do Dragão',
    'Garras do Dragão',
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
  ),
  urso(
    'Urso',
    Classe.barbaro,
    Raridade.raro,
    'Cabeça de Urso',
    'Couraça do Urso',
    'Calça do Urso',
    'Patas do Urso',
  ),
  xama(
    'Xamã',
    Classe.barbaro,
    Raridade.epico,
    'Caveira de Cervo',
    'Ossos do Xamã',
    'Calça do Xamã',
    'Botas do Xamã',
  ),
  rei(
    'Rei do Norte',
    Classe.barbaro,
    Raridade.lendario,
    'Coroa do Norte',
    'Couraça do Norte',
    'Grevas do Norte',
    'Botas do Norte',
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
  ),
  oni(
    'Oni',
    Classe.samurai,
    Raridade.epico,
    'Máscara de Oni',
    'Couraça do Oni',
    'Hakama do Oni',
    'Garras do Oni',
  ),
  xogum(
    'Xogum',
    Classe.samurai,
    Raridade.lendario,
    'Kabuto do Xogum',
    'Armadura do Xogum',
    'Hakama do Xogum',
    'Botas do Xogum',
  );

  const Conjunto(
    this.nome,
    this.classe,
    this.raridade,
    this._cabeca,
    this._torso,
    this._pernas,
    this._pes, {
    this.inicial = false,
  });

  final String nome;
  final Classe classe;
  final Raridade raridade;
  final bool inicial;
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
  Classe get classe => conjunto.classe;
  @override
  Raridade get raridade => conjunto.raridade;
  @override
  bool get inicial => conjunto.inicial;

  /// Cada lugar do corpo fortalece sempre o mesmo atributo. No feiticeiro, que
  /// não usa a força, o chapéu dá inteligência, que é a magia dele.
  Atributo get atributo => switch (vaga) {
    Vaga.cabeca => classe.atributoDoDano,
    Vaga.pernas => Atributo.inteligencia,
    Vaga.pes => Atributo.destreza,
    _ => Atributo.estamina,
  };

  /// Quanto aumenta o [atributo], em porcento.
  int get valor => inicial
      ? 0
      : switch (vaga) {
          // No feiticeiro a inteligência é dano e crítico ao mesmo tempo: cada
          // porcento vale mais, e a peça dá menos.
          Vaga.cabeca ||
          Vaga.pernas when classe.usaMagia => raridade.roupa.magia,
          Vaga.cabeca => raridade.roupa.golpe,
          Vaga.pernas => raridade.roupa.critico,
          Vaga.pes => raridade.roupa.velocidade,
          _ => raridade.roupa.vida,
        };

  @override
  int get preco =>
      inicial ? 0 : (conjunto.raridade.precoDaRoupa * vaga.peso).round();

  @override
  bool operator ==(Object other) => other is Peca && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

/// Tudo o que a loja tem para [classe] na [vaga], do mais fraco ao mais forte.
List<Item> itensDaLoja(Classe classe, Vaga vaga) => vaga == Vaga.arma
    ? [
        for (final a in Arma.values)
          if (a.classe == classe) a,
      ]
    : [
        for (final c in Conjunto.values)
          if (c.classe == classe) Peca(c, vaga),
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
      if (em(vaga) case final Peca p when p.atributo == a) p.valor,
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

  /// O que faltar, não existir mais ou for de outra classe volta ao inicial.
  static Equipamento deJson(Map<String, dynamic> json, Classe classe) {
    final padrao = Equipamento.inicial(classe);
    final arma = Arma.values.asNameMap()[json['arma']];
    Conjunto peca(Vaga vaga, Conjunto inicial) {
      final c = Conjunto.values.asNameMap()[json[vaga.name]];
      return c?.classe == classe ? c! : inicial;
    }

    return Equipamento(
      arma: arma?.classe == classe ? arma! : padrao.arma,
      cabeca: peca(Vaga.cabeca, padrao.cabeca),
      torso: peca(Vaga.torso, padrao.torso),
      pernas: peca(Vaga.pernas, padrao.pernas),
      pes: peca(Vaga.pes, padrao.pes),
    );
  }
}
