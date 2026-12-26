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
    monstro: Monstro.brutamontes,
  ),
  corrida(
    'Cardio',
    pontos: {Atributo.estamina: 2},
    xp: 40,
    moedas: 10,
    monstro: Monstro.sofa,
  ),
  misto(
    'Musculação e cardio',
    pontos: {Atributo.forca: 1, Atributo.estamina: 1},
    xp: 40,
    moedas: 10,
    monstro: Monstro.brutamontes,
  ),
  esporte(
    'Esporte',
    pontos: {Atributo.estamina: 2},
    xp: 40,
    moedas: 10,
    monstro: Monstro.bola,
  ),
  trabalho(
    'Trabalhar',
    pontos: {Atributo.estamina: 2},
    xp: 30,
    moedas: 8,
    monstro: Monstro.papelada,
  ),
  procura(
    'Procurar emprego',
    pontos: {Atributo.estamina: 2},
    xp: 30,
    moedas: 8,
    monstro: Monstro.porta,
  ),
  casa(
    'Cuidar da casa',
    pontos: {Atributo.estamina: 2},
    xp: 30,
    moedas: 8,
    monstro: Monstro.louca,
  ),
  estudo(
    'Estudar',
    pontos: {Atributo.inteligencia: 2},
    // Metade a mais que o trabalho e a leitura.
    xp: 45,
    moedas: 12,
    monstro: Monstro.grimorio,
  ),
  leitura(
    'Ler um livro',
    pontos: {Atributo.inteligencia: 2},
    xp: 30,
    moedas: 8,
    monstro: Monstro.lesma,
  ),
  alimentacao(
    'Comer bem',
    pontos: {Atributo.forca: 1},
    xp: 20,
    moedas: 5,
    monstro: Monstro.hamburguer,
  ),
  sono(
    'Dormir bem',
    pontos: {Atributo.inteligencia: 1},
    xp: 20,
    moedas: 5,
    monstro: Monstro.insonia,
  );

  const Atividade(
    this.nome, {
    required this.pontos,
    required this.xp,
    required this.moedas,
    required this.monstro,
  });

  final String nome;

  /// O que cada registro soma, sempre em pontos inteiros.
  final Map<Atributo, int> pontos;
  final int xp;

  /// Para gastar na loja.
  final int moedas;
  final Monstro monstro;

  /// Os mesmos pontos, todos em [atributo] quando ele depende da pessoa, como
  /// no trabalho e no esporte.
  Map<Atributo, int> pontosEm(Atributo? atributo) => atributo == null
      ? pontos
      : {atributo: pontos.values.fold(0, (soma, n) => soma + n)};
}

enum Monstro {
  brutamontes(
    'Brutamontes',
    altura: 74,
    vida: 110,
    ataque: 125,
    velocidade: 80,
  ),
  papelada(
    'Golem de Papelada',
    altura: 76,
    vida: 120,
    ataque: 90,
    velocidade: 90,
  ),
  tijolos(
    'Golem de Tijolos',
    altura: 70,
    vida: 135,
    ataque: 110,
    velocidade: 70,
  ),
  bota(
    'Bota de Chumbo',
    altura: 68,
    vida: 100,
    ataque: 125,
    velocidade: 80,
    feminino: true,
  ),
  porta(
    'Porta Trancada',
    altura: 78,
    vida: 150,
    ataque: 70,
    velocidade: 90,
    feminino: true,
  ),
  louca(
    'Torre de Louça',
    altura: 86,
    vida: 85,
    ataque: 100,
    velocidade: 115,
    feminino: true,
  ),
  bola(
    'Bola Endiabrada',
    altura: 73,
    vida: 90,
    ataque: 95,
    velocidade: 130,
    feminino: true,
  ),
  grimorio(
    'Grimório Faminto',
    altura: 66,
    vida: 110,
    ataque: 115,
    velocidade: 100,
  ),
  lesma(
    'Lesma Maga',
    altura: 78,
    vida: 105,
    ataque: 120,
    velocidade: 75,
    feminino: true,
  ),
  sofa('Sofá Faminto', altura: 66, vida: 140, ataque: 95, velocidade: 80),
  hamburguer(
    'Hambúrguer Maldito',
    altura: 66,
    vida: 95,
    ataque: 80,
    velocidade: 90,
  ),
  insonia(
    'Insônia',
    altura: 82,
    vida: 75,
    ataque: 85,
    velocidade: 115,
    feminino: true,
  ),

  /// Não vem de nenhuma atividade: guarda o meio da masmorra.
  carcereiro(
    'Carcereiro',
    altura: 104,
    vida: 170,
    ataque: 100,
    velocidade: 75,
    pesado: (cada: 3, forca: 1.8),
  );

  const Monstro(
    this.nome, {
    required this.altura,
    required this.vida,
    required this.ataque,
    required this.velocidade,
    this.feminino = false,
    this.pesado,
  });

  /// Os que lutam com quem registra uma atividade.
  static final comuns = [...values]..remove(carcereiro);

  final String nome;

  /// Em pixels da arte, dos pés até a barra de vida.
  final double altura;

  /// Em relação a um monstro comum do mesmo nível, em porcento.
  final int vida, ataque, velocidade;
  final bool feminino;

  /// Tem uma folha de quadros maior.
  bool get grande => this == carcereiro;

  /// De quantos em quantos golpes sai um mais forte, e quanto, em golpes comuns.
  final ({int cada, double forca})? pesado;

  String get arquivo => '$name.png';
  String chegou(int nivel) =>
      '${feminino ? 'Uma' : 'Um'} $nome de nível $nivel apareceu!';
  String get caiu => feminino ? 'A $nome caiu!' : 'O $nome caiu!';
}
