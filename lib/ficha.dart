/// O que o herói e os monstros valem numa luta. Só Dart, sem Flutter.
library;

import 'dart:math';

import 'atividades.dart';
import 'avatar.dart';
import 'equipamento.dart';
import 'progresso.dart';

/// A medida de tudo na luta. É perto do que cada atributo teria, no [nivel], se
/// os pontos fossem repartidos por igual. Os monstros crescem com ela.
int baseDoNivel(int nivel) => nivel * nivel + 4;

/// Junta a base do nível, os pontos da pessoa, a classe e o equipamento.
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

  /// Os pontos da pessoa. O que faltar vale o inicial.
  final Map<Atributo, int> pontos;
  final int nivel;
  final Classe? classe;
  final Equipamento? equipamento;

  /// O dobro da base mais os pontos, tudo com o bônus da classe e o das roupas.
  /// Assim cada ponto vale sempre o mesmo, e quem tem pouco de um atributo não
  /// fica sem chance.
  double _valor(Atributo a) {
    final ganhos =
        (pontos[a] ?? Progresso.valorInicial) - Progresso.valorInicial;
    return (2 * baseDoNivel(nivel) +
            Progresso.valorInicial +
            ganhos * (classe?.peso[a] ?? 100) / 100) *
        (100 + (classe?.bonus[a] ?? 0)) /
        100 *
        (100 + (equipamento?.bonus(a) ?? 0)) /
        100;
  }

  /// De cada golpe comum.
  int get dano =>
      (_valor(classe?.atributoDoDano ?? Atributo.forca) *
              (100 + (equipamento?.arma.dano ?? 0)) /
              100)
          .round();

  int get vida => (10 * _valor(Atributo.estamina)).round();

  /// O que o raio soma à chance de golpe crítico.
  static const criticoDoRaio = 15;

  /// Chance de golpe crítico, em porcento.
  int get critico => min(
    90,
    (_valor(Atributo.inteligencia) * 20 / (3 * baseDoNivel(nivel))).round() +
        (equipamento?.arma.condicao == Condicao.raio ? criticoDoRaio : 0),
  );

  /// Ataques do herói a cada 100 de um monstro comum do mesmo nível.
  int get velocidade =>
      (_valor(Atributo.destreza) * 100 / (2.3 * baseDoNivel(nivel))).round();
}

/// Um [monstro] no nível do herói.
class FichaDoMonstro {
  const FichaDoMonstro(this.monstro, this.nivel);

  final Monstro monstro;
  final int nivel;

  /// Os monstros contam com um equipamento melhor a cada nível.
  double get _porte => baseDoNivel(nivel) * (1 + .02 * (nivel - 1));

  int get vida => (_porte * 18 * monstro.vida / 100).round();

  /// De cada golpe, em média.
  int get dano => (_porte * 5 * monstro.ataque / 100).round();

  /// Em relação a um monstro comum.
  int get velocidade => monstro.velocidade;
}
