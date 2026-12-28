import 'dart:math';

import 'equipamento.dart';
import 'progresso.dart';

/// O que a pessoa faz na vida real e o monstro que isso enfrenta.
///
/// O `name` de cada valor é gravado no aparelho: não renomeie.
enum Atividade {
  academia(
    'Musculação',
    pontos: {Atributo.forca: 2},
    xp: 40,
    moedas: 10,
    monstro: Monstro.ogro,
  ),
  corrida(
    'Cardio',
    pontos: {Atributo.estamina: 2},
    xp: 40,
    moedas: 10,
    monstro: Monstro.lobo,
  ),
  misto(
    'Musculação e cardio',
    pontos: {Atributo.forca: 1, Atributo.estamina: 1},
    xp: 40,
    moedas: 10,
    monstro: Monstro.ogro,
  ),
  esporte(
    'Esporte',
    pontos: {Atributo.estamina: 2},
    xp: 40,
    moedas: 10,
    monstro: Monstro.campeao,
  ),
  trabalho(
    'Trabalhar',
    pontos: {Atributo.estamina: 2},
    xp: 30,
    moedas: 8,
    monstro: Monstro.gargula,
  ),
  procura(
    'Procurar emprego',
    pontos: {Atributo.estamina: 2},
    xp: 30,
    moedas: 8,
    monstro: Monstro.mimico,
  ),
  casa(
    'Cuidar da casa',
    pontos: {Atributo.estamina: 2},
    xp: 30,
    moedas: 8,
    monstro: Monstro.bruxa,
  ),

  /// O que ocupa os dias de quem não trabalha. Rende o mesmo que o trabalho.
  afazer(
    'Afazer',
    pontos: {Atributo.estamina: 2},
    xp: 30,
    moedas: 8,
    monstro: Monstro.troll,
  ),

  /// Só nos registros feitos até 27/12/2026, que continuam rendendo o que
  /// renderam. Os novos são [estudoInteiro] ou [estudoMetade].
  estudo(
    'Estudar',
    pontos: {Atributo.inteligencia: 2},
    xp: 45,
    moedas: 12,
    monstro: Monstro.necromante,
  ),
  leitura(
    'Ler um livro',
    pontos: {Atributo.inteligencia: 2},
    xp: 30,
    moedas: 8,
    monstro: Monstro.serpente,
  ),
  alimentacao(
    'Comer bem',
    pontos: {Atributo.forca: 2},
    xp: 30,
    moedas: 8,
    monstro: Monstro.carnical,
  ),
  sono(
    'Dormir bem',
    pontos: {Atributo.sorte: 2},
    xp: 30,
    moedas: 8,
    monstro: Monstro.alma,
  ),

  /// O primeiro estudo do dia.
  estudoInteiro(
    'Estudar',
    pontos: {Atributo.inteligencia: 2},
    xp: 35,
    moedas: 9,
    monstro: Monstro.necromante,
  ),

  /// Do segundo estudo do dia em diante. Senão, marcar vários no formulário
  /// renderia mais que qualquer outra coisa.
  estudoMetade(
    'Estudar',
    pontos: {Atributo.inteligencia: 1},
    xp: 17,
    moedas: 4,
    monstro: Monstro.necromante,
  );

  const Atividade(
    this.nome, {
    required this.pontos,
    required this.xp,
    required this.moedas,
    required this.monstro,
  });

  final String nome;

  /// O que cada registro soma, sempre em pontos inteiros, contando os livres.
  final Map<Atributo, int> pontos;
  final int xp;

  /// Para gastar na loja.
  final int moedas;
  final Monstro monstro;

  /// Um monstro raro paga o dobro.
  int moedasDe({required bool raro}) => raro ? 2 * moedas : moedas;

  /// O que cada registro põe em um atributo: no máximo um ponto em cada. O resto
  /// são os [livresEm], que a pessoa distribui.
  Map<Atributo, int> pontosEm(Atributo? atributo) =>
      _todosEm(atributo).map((a, n) => MapEntry(a, min(1, n)));

  int livresEm(Atributo? atributo) =>
      _todosEm(atributo).values.fold(0, (soma, n) => soma + max(0, n - 1));

  bool get deEstudo =>
      this == estudo || this == estudoInteiro || this == estudoMetade;

  /// Os [pontos], todos em [atributo] quando ele depende da pessoa, como no
  /// trabalho, no afazer e no esporte.
  Map<Atributo, int> _todosEm(Atributo? atributo) => switch ((this, atributo)) {
    (_, null) => pontos,
    // O trabalho manual também usa a cabeça. Só com destreza, todo dia, ele
    // renderia mais na luta que qualquer emprego.
    (afazer, Atributo.destreza) => const {
      Atributo.destreza: 1,
      Atributo.inteligencia: 1,
    },
    (_, final a?) => {a: pontos.values.fold(0, (soma, n) => soma + n)},
  };
}

enum Monstro {
  ogro('Ogro da Montanha', altura: 80, vida: 110, ataque: 125, velocidade: 80),
  gargula(
    'Gárgula',
    altura: 84,
    vida: 120,
    ataque: 90,
    velocidade: 90,
    feminino: true,
    resiste: TipoDeDano.magico,
  ),
  golem(
    'Golem da Muralha',
    altura: 77,
    vida: 135,
    ataque: 110,
    velocidade: 70,
    resiste: TipoDeDano.magico,
  ),
  andarilho(
    'Morto Errante',
    altura: 80,
    vida: 100,
    ataque: 125,
    velocidade: 80,
  ),
  mimico('Mímico', altura: 80, vida: 150, ataque: 70, velocidade: 90),
  bruxa(
    'Bruxa do Pântano',
    altura: 84,
    vida: 85,
    ataque: 100,
    velocidade: 115,
    feminino: true,
  ),
  campeao('Campeão Caído', altura: 79, vida: 90, ataque: 95, velocidade: 130),
  necromante('Necromante', altura: 86, vida: 110, ataque: 115, velocidade: 100),
  serpente(
    'Serpente Anciã',
    altura: 80,
    vida: 105,
    ataque: 120,
    velocidade: 75,
    feminino: true,
  ),
  lobo('Lobo Atroz', altura: 70, vida: 140, ataque: 95, velocidade: 80),
  carnical('Carniçal', altura: 73, vida: 95, ataque: 80, velocidade: 90),
  alma(
    'Alma Penada',
    altura: 83,
    vida: 75,
    ataque: 85,
    velocidade: 115,
    feminino: true,
    resiste: TipoDeDano.fisico,
  ),

  /// Não vem de nenhuma atividade: guarda a última sala da masmorra.
  carcereiro(
    'Carcereiro',
    altura: 104,
    vida: 170,
    ataque: 100,
    velocidade: 75,
    pesado: (nome: 'Trancada', cada: 3, forca: 1.8),
  ),

  // Os que se revezam com os primeiros. Veja [par].
  minotauro('Minotauro', altura: 87, vida: 125, ataque: 115, velocidade: 75),
  arauto('Arauto dos Ossos', altura: 82, vida: 80, ataque: 95, velocidade: 135),
  cavaleiro(
    'Cavaleiro Negro',
    altura: 86,
    vida: 125,
    ataque: 100,
    velocidade: 85,
    resiste: TipoDeDano.magico,
  ),
  ferreiro(
    'Ferreiro Maldito',
    altura: 82,
    vida: 115,
    ataque: 120,
    velocidade: 75,
  ),
  barqueiro(
    'Barqueiro dos Mortos',
    altura: 81,
    vida: 110,
    ataque: 100,
    velocidade: 90,
    resiste: TipoDeDano.fisico,
  ),
  olho(
    'Olho Vigilante',
    altura: 83,
    vida: 95,
    ataque: 100,
    velocidade: 105,
    resiste: TipoDeDano.magico,
  ),
  espantalho(
    'Espantalho',
    altura: 83,
    vida: 105,
    ataque: 90,
    velocidade: 100,
    resiste: TipoDeDano.fisico,
  ),
  lodo(
    'Lodo Voraz',
    altura: 78,
    vida: 150,
    ataque: 85,
    velocidade: 75,
    resiste: TipoDeDano.fisico,
  ),
  coruja(
    'Coruja Sombria',
    altura: 80,
    vida: 95,
    ataque: 105,
    velocidade: 115,
    feminino: true,
  ),
  grimorio(
    'Grimório Faminto',
    altura: 84,
    vida: 110,
    ataque: 95,
    velocidade: 95,
    resiste: TipoDeDano.magico,
  ),
  javali('Javali Infernal', altura: 62, vida: 110, ataque: 85, velocidade: 80),
  mariposa(
    'Mariposa Lunar',
    altura: 80,
    vida: 80,
    ataque: 75,
    velocidade: 120,
    feminino: true,
  ),

  // Os de quem não trabalha. Ficam depois do carcereiro porque a posição de cada
  // um entra no sorteio das lutas da expedição.
  mandragora(
    'Mandrágora',
    altura: 87,
    vida: 125,
    ataque: 95,
    velocidade: 80,
    feminino: true,
  ),
  aranha(
    'Aranha da Cripta',
    altura: 78,
    vida: 90,
    ataque: 85,
    velocidade: 125,
    feminino: true,
  ),
  troll(
    'Troll da Ponte',
    altura: 84,
    vida: 140,
    ataque: 105,
    velocidade: 70,
    resiste: TipoDeDano.fisico,
  ),
  rei('Rei Esquecido', altura: 90, vida: 100, ataque: 115, velocidade: 90),

  /// Também não vem de nenhuma atividade: guarda o meio da masmorra.
  condenado(
    'Condenado',
    altura: 104,
    vida: 150,
    ataque: 85,
    velocidade: 95,
    pesado: (nome: 'Peso da Culpa', cada: 4, forca: 2),
  );

  const Monstro(
    this.nome, {
    required this.altura,
    required this.vida,
    required this.ataque,
    required this.velocidade,
    this.feminino = false,
    this.resiste,
    this.pesado,
  });

  /// Os que lutam com quem registra uma atividade.
  static final comuns = [
    for (final m in values)
      if (!m.grande) m,
  ];

  final String nome;
  String get nomeRaro => '$nome ${feminino ? 'rara' : 'raro'}';

  /// O outro monstro da mesma atividade. Nulo se ela só tem um.
  Monstro? get par => switch (this) {
    ogro => minotauro,
    lobo => arauto,
    campeao => cavaleiro,
    golem => ferreiro,
    andarilho => barqueiro,
    gargula => olho,
    mimico => espantalho,
    bruxa => lodo,
    necromante => coruja,
    serpente => grimorio,
    carnical => javali,
    alma => mariposa,
    _ => null,
  };

  /// Em pixels da arte, dos pés até a barra de vida.
  final double altura;

  /// Em relação a um monstro comum do mesmo nível, em porcento.
  final int vida, ataque, velocidade;
  final bool feminino;

  /// O dano que pouco o fere. Ao outro tipo, ele é fraco. Só vale na expedição:
  /// ver [Luta.daExpedicao]. A maioria não resiste a nada.
  final TipoDeDano? resiste;

  /// Os dois chefes da masmorra, que têm uma folha de quadros maior.
  bool get grande => this == carcereiro || this == condenado;

  /// De quantos em quantos golpes sai um mais forte, e quanto, em golpes comuns.
  final ({String nome, int cada, double forca})? pesado;

  String get arquivo => '$name.png';
  String chegou(int nivel, {bool raro = false}) =>
      '${feminino ? 'Uma' : 'Um'} ${raro ? nomeRaro : nome} de nível $nivel '
      'apareceu!';
  String get caiu => feminino ? 'A $nome caiu!' : 'O $nome caiu!';
}
