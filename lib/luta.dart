import 'dart:math';

import 'equipamento.dart';

class Golpe {
  const Golpe({
    required this.doHeroi,
    required this.dano,
    required this.vidaRestante,
    this.critico = false,
    this.condicao,
  });

  final bool doHeroi;

  /// No [Condicao.dreno], é quanto o herói se cura.
  final int dano;

  /// Vida de quem levou o golpe, já descontado o dano.
  final int vidaRestante;
  final bool critico;

  /// Preenchida quando não é um golpe, e sim o efeito da arma logo depois dele.
  final Condicao? condicao;
}

/// O resultado da luta sai pronto daqui; a arena só reproduz os golpes.
class Luta {
  const Luta._(this.vidaHeroi, this.vidaMonstro, this.golpes);

  final int vidaHeroi;
  final int vidaMonstro;
  final List<Golpe> golpes;

  /// O que o raio soma à chance de golpe crítico.
  static const criticoDoRaio = 15;

  /// Luta de um treino. O herói sempre vence: ela é a recompensa por treinar,
  /// e perder fica reservado ao boss da semana. Força é o dano, inteligência é
  /// a chance de golpe crítico e estamina é a vida. O [equipamento] soma dano,
  /// vida e o efeito da arma.
  factory Luta.simular({
    required int forca,
    required int inteligencia,
    required int estamina,
    required int nivel,
    Equipamento? equipamento,
    Random? sorte,
  }) {
    final rng = sorte ?? Random();
    final condicao = equipamento?.arma.condicao;
    final poder = forca + (equipamento?.arma.dano ?? 0);
    final vidaHeroi = 20 + 5 * nivel + 2 * estamina + (equipamento?.vida ?? 0);
    // Cresce menos que o poder: com o tempo, o mesmo monstro cai mais rápido.
    final vidaMonstro = 24 + poder;
    final chanceDeCritico =
        min(60, 10 + 2 * inteligencia) +
        (condicao == Condicao.raio ? criticoDoRaio : 0);
    var heroi = vidaHeroi;
    var monstro = vidaMonstro;
    var rodada = 0;
    final golpes = <Golpe>[];
    while (true) {
      rodada++;
      final critico = rng.nextInt(100) < chanceDeCritico;
      final base = poder + rng.nextInt(3);
      final dano = min(monstro, critico ? base * 2 : base);
      monstro -= dano;
      golpes.add(
        Golpe(
          doHeroi: true,
          dano: dano,
          vidaRestante: monstro,
          critico: critico,
        ),
      );
      if (monstro == 0) return Luta._(vidaHeroi, vidaMonstro, golpes);

      var congelado = false;
      final extra = switch (condicao) {
        Condicao.veneno => rodada * max(1, poder ~/ 8),
        Condicao.fogo => max(1, poder ~/ 4),
        Condicao.sangramento => rng.nextInt(100) < 35 ? max(2, poder ~/ 2) : 0,
        _ => 0,
      };
      if (extra > 0) {
        final tirado = min(monstro, extra);
        monstro -= tirado;
        golpes.add(
          Golpe(
            doHeroi: true,
            dano: tirado,
            vidaRestante: monstro,
            condicao: condicao,
          ),
        );
        if (monstro == 0) return Luta._(vidaHeroi, vidaMonstro, golpes);
      } else if (condicao == Condicao.gelo && rng.nextInt(100) < 40) {
        congelado = true;
        golpes.add(
          Golpe(
            doHeroi: true,
            dano: 0,
            vidaRestante: monstro,
            condicao: condicao,
          ),
        );
      } else if (condicao == Condicao.dreno && heroi < vidaHeroi) {
        final cura = min(vidaHeroi - heroi, max(1, dano ~/ 3));
        heroi += cura;
        golpes.add(
          Golpe(
            doHeroi: true,
            dano: cura,
            vidaRestante: heroi,
            condicao: condicao,
          ),
        );
      }
      if (rodada <= 3 && !congelado) {
        final contra = min(heroi - 1, 4 + rng.nextInt(4));
        heroi -= contra;
        golpes.add(Golpe(doHeroi: false, dano: contra, vidaRestante: heroi));
      }
    }
  }
}
