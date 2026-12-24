import 'dart:math';

import 'equipamento.dart';
import 'golpes.dart';

class Golpe {
  const Golpe({
    required this.doHeroi,
    required this.dano,
    required this.vidaRestante,
    this.critico = false,
    this.especial = false,
    this.condicao,
    this.cura = 0,
  });

  final bool doHeroi;

  /// No golpe especial, pode passar da vida que o monstro tinha.
  final int dano;

  /// Vida de quem levou o golpe, já descontado o dano.
  final int vidaRestante;
  final bool critico;

  /// O golpe especial da arma, que sai uma vez por luta.
  final bool especial;

  /// Preenchida quando não é um golpe, e sim o efeito da arma logo depois dele.
  final Condicao? condicao;

  /// Vida que o herói recupera com o [Condicao.dreno].
  final int cura;
}

/// O resultado da luta sai pronto daqui; a arena só reproduz os golpes.
class Luta {
  const Luta._(this.vidaHeroi, this.vidaMonstro, this.golpes);

  final int vidaHeroi;
  final int vidaMonstro;
  final List<Golpe> golpes;

  /// O que o raio soma à chance de golpe crítico.
  static const criticoDoRaio = 15;

  /// Ataque em que o especial sai, se o monstro não estiver para cair antes.
  static const rodadaDoEspecial = 3;

  /// Uma luta só com o golpe especial da arma, para mostrar como ele é.
  factory Luta.amostra(Equipamento equipamento) {
    final arma = equipamento.arma;
    final condicao = arma.condicao;
    final poder = 10 + arma.dano;
    final dano = (poder * forcaDoEspecial(arma)).round();
    return Luta._(60, dano * 3 ~/ 2, [
      Golpe(
        doHeroi: true,
        dano: dano,
        vidaRestante: dano ~/ 2,
        critico: condicao == Condicao.raio,
        especial: true,
      ),
      Golpe(
        doHeroi: true,
        dano: condicao == Condicao.gelo ? 0 : dano ~/ 2,
        vidaRestante: 0,
        condicao: condicao == Condicao.raio ? null : condicao,
      ),
    ]);
  }

  /// Luta de um treino. O herói sempre vence: ela é a recompensa por treinar,
  /// e perder fica reservado ao boss da semana. Força é o dano, inteligência é
  /// a chance de golpe crítico e estamina é a vida. O [equipamento] soma dano,
  /// vida, o efeito da arma e o golpe especial dela, que sempre aplica o efeito.
  factory Luta.simular({
    required int forca,
    required int inteligencia,
    required int estamina,
    required int nivel,
    Equipamento? equipamento,
    Random? sorte,
  }) {
    final rng = sorte ?? Random();
    final arma = equipamento?.arma;
    final condicao = arma?.condicao;
    final poder = forca + (arma?.dano ?? 0);
    final vidaHeroi = 20 + 5 * nivel + 2 * estamina + (equipamento?.vida ?? 0);
    // Cresce menos que o poder: com o tempo, o mesmo monstro cai mais rápido.
    final vidaMonstro = 24 + poder;
    final chanceDeCritico =
        min(60, 10 + 2 * inteligencia) +
        (condicao == Condicao.raio ? criticoDoRaio : 0);
    var heroi = vidaHeroi;
    var monstro = vidaMonstro;
    var rodada = 0;
    // Depois do especial, o efeito da arma fica mais forte.
    var marcado = false;
    var turnosCongelado = 0;
    // Sobra sempre um terço da vida do monstro para o especial.
    int guarda() =>
        arma == null || marcado ? 0 : min(monstro - 1, vidaMonstro ~/ 3);
    final golpes = <Golpe>[];
    while (true) {
      rodada++;
      final especial =
          arma != null &&
          !marcado &&
          (rodada == rodadaDoEspecial || monstro <= poder + 2);
      final critico =
          rng.nextInt(100) < chanceDeCritico ||
          (especial && condicao == Condicao.raio);
      final base = (poder + rng.nextInt(3)) * (critico ? 2 : 1);
      final int dano;
      if (especial) {
        marcado = true;
        // Mostra a força toda, mesmo que passe da vida do monstro.
        dano = (base * forcaDoEspecial(arma)).round();
        // O fim fica para o veneno.
        monstro = max(condicao == Condicao.veneno ? 1 : 0, monstro - dano);
      } else {
        dano = min(base, monstro - guarda());
        monstro -= dano;
      }
      golpes.add(
        Golpe(
          doHeroi: true,
          dano: dano,
          vidaRestante: monstro,
          critico: critico,
          especial: especial,
        ),
      );
      if (monstro == 0) return Luta._(vidaHeroi, vidaMonstro, golpes);

      final int extra = switch (condicao) {
        Condicao.veneno =>
          (rodada + (marcado ? 2 + arma!.raridade.index : 0)) *
              max(1, poder ~/ 8),
        Condicao.fogo => max(1, poder ~/ (marcado ? 2 : 4)),
        Condicao.dreno => max(1, poder ~/ (especial ? 2 : 6)),
        Condicao.sangramento =>
          marcado || rng.nextInt(100) < 35 ? max(2, poder ~/ 2) : 0,
        _ => 0,
      };
      if (extra > 0) {
        final tirado = min(extra, monstro - guarda());
        monstro -= tirado;
        final cura = condicao == Condicao.dreno
            ? min(vidaHeroi - heroi, tirado)
            : 0;
        heroi += cura;
        golpes.add(
          Golpe(
            doHeroi: true,
            dano: tirado,
            vidaRestante: monstro,
            condicao: condicao,
            cura: cura,
          ),
        );
        if (monstro == 0) return Luta._(vidaHeroi, vidaMonstro, golpes);
      } else if (condicao == Condicao.gelo) {
        if (especial) {
          turnosCongelado = 2;
        } else if (turnosCongelado == 0 && rng.nextInt(100) < 40) {
          turnosCongelado = 1;
        }
        if (turnosCongelado > 0) {
          golpes.add(
            Golpe(
              doHeroi: true,
              dano: 0,
              vidaRestante: monstro,
              condicao: condicao,
            ),
          );
        }
      }
      if (turnosCongelado > 0) {
        turnosCongelado--;
      } else if (rodada <= 3) {
        final contra = min(heroi - 1, 4 + rng.nextInt(4));
        heroi -= contra;
        golpes.add(Golpe(doHeroi: false, dano: contra, vidaRestante: heroi));
      }
    }
  }
}
