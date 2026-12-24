/// O que o herói vale numa luta. Só Dart, sem Flutter.
library;

import 'dart:math';

import 'avatar.dart';
import 'equipamento.dart';
import 'progresso.dart';

/// Junta os pontos da pessoa, o bônus da classe e o equipamento.
///
/// Nada daqui é salvo: sai sempre do progresso e do avatar. Por isso os números
/// podem mudar sem mexer no que a pessoa já ganhou.
class Ficha {
  const Ficha(
    this.pontos, {
    required this.nivel,
    this.classe,
    this.equipamento,
  });

  /// Com [mais], como o herói ficaria depois de aplicar esses pontos.
  Ficha.de(Progresso p, Avatar v, {Map<Atributo, int> mais = const {}})
    : this(
        {for (final a in Atributo.values) a: p.valor(a) + (mais[a] ?? 0)},
        nivel: p.nivel,
        classe: v.classe,
        equipamento: v.equipamento,
      );

  /// Os pontos da pessoa, antes da classe. O que faltar vale o inicial.
  final Map<Atributo, int> pontos;
  final int nivel;
  final Classe? classe;
  final Equipamento? equipamento;

  int _pontosEm(Atributo a) => pontos[a] ?? Progresso.valorInicial;

  /// O que a classe soma ou tira, em pontos inteiros.
  int bonus(Atributo a) =>
      (_pontosEm(a) * (classe?.bonus[a] ?? 0) / 100).round();

  int valor(Atributo a) => _pontosEm(a) + bonus(a);

  /// De cada golpe comum.
  int get dano => valor(Atributo.forca) + (equipamento?.arma.dano ?? 0);

  /// O que o raio soma à chance de golpe crítico.
  static const criticoDoRaio = 15;

  /// Chance de golpe crítico, em porcento.
  int get critico =>
      min(60, 10 + 2 * valor(Atributo.inteligencia)) +
      (equipamento?.arma.condicao == Condicao.raio ? criticoDoRaio : 0);

  /// Ataques do herói a cada 100 do monstro. Com 5 de destreza, empatam.
  int get velocidade => min(200, 75 + 5 * valor(Atributo.destreza));

  int get vida =>
      20 + 5 * nivel + 2 * valor(Atributo.estamina) + (equipamento?.vida ?? 0);
}
