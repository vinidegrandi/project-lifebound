import 'progresso.dart';

/// O que a pessoa faz na vida real e o monstro que isso enfrenta.
///
/// O `name` de cada valor é gravado no aparelho: não renomeie.
enum Atividade {
  academia(
    'Academia',
    atributo: Atributo.forca,
    xp: 40,
    monstro: Monstro.brutamontes,
  ),
  trabalho(
    'Trabalhar',
    atributo: Atributo.estamina,
    xp: 30,
    // Dá para ter dois empregos no mesmo dia.
    porDia: 2,
    monstro: Monstro.papelada,
  ),
  leitura(
    'Ler um livro',
    atributo: Atributo.inteligencia,
    xp: 30,
    monstro: Monstro.lesma,
  ),
  corrida(
    'Correr ou caminhar',
    atributo: Atributo.estamina,
    xp: 40,
    monstro: Monstro.sofa,
  ),
  alimentacao(
    'Comer bem',
    atributo: Atributo.forca,
    xp: 20,
    monstro: Monstro.hamburguer,
  ),
  sono(
    'Dormir bem',
    atributo: Atributo.inteligencia,
    xp: 20,
    monstro: Monstro.insonia,
  );

  const Atividade(
    this.nome, {
    required this.atributo,
    required this.xp,
    required this.monstro,
    this.porDia = 1,
  });

  final String nome;

  /// Recebe 1 ponto a cada registro.
  final Atributo atributo;
  final int xp;

  /// Limite anti-trapaça de registros por dia do calendário.
  final int porDia;
  final Monstro monstro;
}

enum Monstro {
  brutamontes('Brutamontes', altura: 74),
  papelada('Golem de Papelada', altura: 76),
  lesma('Lesma Maga', altura: 78, feminino: true),
  sofa('Sofá Faminto', altura: 66),
  hamburguer('Hambúrguer Maldito', altura: 66),
  insonia('Insônia', altura: 82, feminino: true);

  const Monstro(this.nome, {required this.altura, this.feminino = false});

  final String nome;

  /// Em pixels da arte, dos pés até a barra de vida.
  final double altura;
  final bool feminino;

  String get arquivo => '$name.png';
  String get chegou => feminino ? 'Uma $nome apareceu!' : 'Um $nome apareceu!';
  String get caiu => feminino ? 'A $nome caiu!' : 'O $nome caiu!';
}
