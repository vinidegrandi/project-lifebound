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

/// Quanto um inimigo cresce além da [baseDoNivel], para acompanhar o que o herói
/// compra e os pontos que distribui. Para de crescer no nível em que uma rotina
/// comum já comprou a loja toda.
double folegoDoInimigo(double nivel) => 1.25 + .09 * min(nivel - 1, 15);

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

  /// O que todo herói do [nivel] tem em cada atributo, sem nenhum ponto.
  int get _base => 2 * baseDoNivel(nivel) + Progresso.valorInicial;

  /// A base mais os pontos, tudo com o bônus da classe e o das roupas. Assim
  /// cada ponto vale sempre o mesmo, e quem tem pouco de um atributo não fica
  /// sem chance.
  double _valor(Atributo a) {
    final ganhos =
        (pontos[a] ?? Progresso.valorInicial) - Progresso.valorInicial;
    return (_base + ganhos * _peso(a) / 100) *
        (100 + (classe?.bonus[a] ?? 0)) /
        100 *
        (100 + (equipamento?.bonus(a) ?? 0)) /
        100;
  }

  /// Quanto vale cada ponto da pessoa, em porcento.
  int _peso(Atributo a) =>
      // Com um cajado, a inteligência já dá dano e crítico ao mesmo tempo.
      a == Atributo.inteligencia && usaMagia ? 75 : classe?.peso[a] ?? 100;

  /// O cajado lança magia, nas mãos de qualquer classe.
  bool get usaMagia => equipamento?.arma.tipo.magia ?? false;

  /// De onde sai a força dos golpes.
  Atributo get atributoDoDano =>
      usaMagia ? Atributo.inteligencia : Atributo.forca;

  /// De cada golpe comum.
  int get dano =>
      (_valor(atributoDoDano) *
              (100 + (equipamento?.arma.danoPara(classe) ?? 0)) /
              100)
          .round();

  int get vida => (10 * _valor(Atributo.estamina)).round();

  /// O que o raio soma à chance de golpe crítico.
  static const criticoDoRaio = 15;

  /// Chance de golpe crítico, em porcento.
  int get critico => min(
    90,
    (_valor(Atributo.inteligencia) * 15 / _base).round() +
        (equipamento?.arma.condicao == Condicao.raio ? criticoDoRaio : 0),
  );

  /// A velocidade, para mostrar à pessoa. Como o dano e a vida, só cresce: quem
  /// a compara com a dos monstros do nível é [ritmo].
  int get velocidade => _valor(Atributo.destreza).round();

  /// Ataques do herói a cada 100 de um monstro comum do mesmo nível.
  int get ritmo => (_valor(Atributo.destreza) * 100 / _base).round();
}

/// Um [monstro] no nível do herói.
class FichaDoMonstro {
  const FichaDoMonstro(this.monstro, this.nivel);

  final Monstro monstro;
  final int nivel;

  double get _porte => baseDoNivel(nivel) * folegoDoInimigo(nivel.toDouble());

  int get vida => (_porte * 17 * monstro.vida / 100).round();

  /// De cada golpe, em média.
  int get dano => (_porte * 4.7 * monstro.ataque / 100).round();

  /// Em relação a um monstro comum.
  int get velocidade => monstro.velocidade;
}
