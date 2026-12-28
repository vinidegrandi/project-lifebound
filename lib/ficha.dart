/// O que o herói e os monstros valem numa luta. Só Dart, sem Flutter.
library;

import 'dart:math';

import 'atividades.dart';
import 'avatar.dart';
import 'boss.dart' show Boss;
import 'equipamento.dart';
import 'progresso.dart';

/// O tamanho de quem está no [nivel], medido pelo XP que ele custou.
///
/// É o nível de quem tivesse esse XP se o custo nunca parasse de crescer. Até o
/// [Progresso.nivelDoTeto], os dois são iguais. Depois, os níveis vêm no mesmo
/// ritmo, mas o herói e os inimigos crescem menos em cada um.
double porteDoNivel(num nivel) {
  const teto = Progresso.nivelDoTeto;
  return nivel <= teto
      ? nivel.toDouble()
      : .5 + sqrt(.25 + teto * (teto - 1) + 2 * teto * (nivel - teto));
}

/// A medida de tudo na luta. É perto do que cada atributo teria, no [nivel], se
/// os pontos fossem repartidos por igual. Os monstros crescem com ela.
double baseDoNivel(num nivel) => pow(porteDoNivel(nivel), 2) + 4;

/// Quanto um inimigo cresce além da [baseDoNivel], para acompanhar o que o herói
/// compra e os pontos que distribui. Para de crescer no nível em que uma rotina
/// comum já comprou a loja toda.
double folegoDoInimigo(num nivel) =>
    1.25 + .1 * min(porteDoNivel(nivel) - 1, 15);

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
  int get _base => (2 * baseDoNivel(nivel)).round() + Progresso.valorInicial;

  /// A base mais os pontos, tudo com o bônus da classe e o das roupas. Assim
  /// cada ponto vale sempre o mesmo, e quem tem pouco de um atributo não fica
  /// sem chance.
  double _valor(Atributo a) {
    final ganhos =
        (pontos[a] ?? Progresso.valorInicial) - Progresso.valorInicial;
    return (_base + ganhos * _peso(a) / 100) *
        (100 + bonusDaClasse(a)) /
        100 *
        (100 + (equipamento?.bonus(a) ?? 0)) /
        100;
  }

  /// O que a classe soma ao atributo [a], em porcento.
  ///
  /// Com uma arma da própria classe, o atributo que dá o dano leva o bônus que a
  /// classe tem com as armas dela: o guerreiro bate tão bem com uma espada
  /// mágica quanto com uma comum, e só muda de onde vêm os pontos.
  int bonusDaClasse(Atributo a) {
    final arma = equipamento?.arma;
    final deQuem = arma != null && arma.classe == classe && daODano(a)
        ? (arma.tipo.magia ? Atributo.inteligencia : Atributo.forca)
        : a;
    return classe?.bonus[deQuem] ?? 0;
  }

  /// Quanto vale cada ponto da pessoa, em porcento.
  int _peso(Atributo a) => classe?.peso[a] ?? 100;

  /// O que os golpes causam. A arma inicial segue o atributo que ela usa.
  TipoDeDano get causa => atributoDoDano == Atributo.inteligencia
      ? TipoDeDano.magico
      : TipoDeDano.fisico;

  /// Se a arma aceita o atributo [a] como fonte do dano.
  ///
  /// A inicial aceita a força e a inteligência, para ninguém começar atrás por
  /// escolher um caminho. As outras, só a delas.
  bool daODano(Atributo a) => (equipamento?.arma.inicial ?? false)
      ? a == Atributo.forca || a == Atributo.inteligencia
      : a == (equipamento?.arma.atributoDoDano ?? Atributo.forca);

  /// De onde sai a força dos golpes. Com a arma inicial, do que estiver mais
  /// alto. No empate, do que a classe costuma usar.
  Atributo get atributoDoDano {
    final daArma = equipamento?.arma.atributoDoDano ?? Atributo.forca;
    final outro = daArma == Atributo.forca
        ? Atributo.inteligencia
        : Atributo.forca;
    return daODano(outro) && _valor(outro) > _valor(daArma) ? outro : daArma;
  }

  /// Quanto muda o dano contra um monstro que resiste ao que a arma causa, ou
  /// que resiste ao outro tipo e por isso é fraco a ela, em porcento.
  static const resistido = -30, vantagem = 15;

  /// O mesmo contra o boss da semana. Ali não há outra porta para escolher, e
  /// por isso só existe a vantagem, e ela é pequena.
  static const vantagemNoBoss = 5;

  /// Quanto muda o dano contra o [monstro], em porcento.
  int contra(Monstro monstro) => switch (monstro.resiste) {
    null => 0,
    final r => r == causa ? resistido : vantagem,
  };

  /// Quanto muda o dano contra o [boss], em porcento.
  int contraBoss(Boss boss) => boss.fraqueza == causa ? vantagemNoBoss : 0;

  /// De cada golpe comum.
  int get dano => danoDe(atributoDoDano);

  /// Quanto cada golpe tiraria, se o dano saísse de [a].
  int danoDe(Atributo a) =>
      (_valor(a) * (100 + (equipamento?.arma.danoPara(classe) ?? 0)) / 100)
          .round();

  int get vida => (10 * _valor(Atributo.estamina)).round();

  /// O que o raio soma à chance de golpe crítico.
  static const criticoDoRaio = 15;

  /// A chance de golpe crítico de quem não tem sorte a mais, e o máximo que a
  /// sorte soma a ela, em porcento.
  static const criticoComum = 15, criticoDaSorte = 60;

  /// Chance de golpe crítico, em porcento.
  ///
  /// Os primeiros pontos de sorte valem perto do que valeriam em força. Depois,
  /// cada um soma menos que o anterior, e a chance nunca chega ao máximo.
  int get critico {
    final aMais = _valor(Atributo.sorte) / _base - 1;
    return (criticoComum +
            criticoDaSorte * (1 - exp(-aMais * 100 / criticoDaSorte)) +
            (equipamento?.arma.condicao == Condicao.raio ? criticoDoRaio : 0))
        .round();
  }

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

  double get _porte => baseDoNivel(nivel) * folegoDoInimigo(nivel);

  int get vida => (_porte * 17 * monstro.vida / 100).round();

  /// De cada golpe, em média.
  int get dano => (_porte * 4.7 * monstro.ataque / 100).round();

  /// Em relação a um monstro comum.
  int get velocidade => monstro.velocidade;
}
