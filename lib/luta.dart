import 'dart:math';

import 'equipamento.dart';
import 'ficha.dart';
import 'golpes.dart';

class Golpe {
  const Golpe({
    required this.doHeroi,
    required this.dano,
    required this.vidaRestante,
    this.critico = false,
    this.especial = false,
    this.extra = false,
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

  /// O herói ataca de novo antes do monstro, por ser mais rápido.
  final bool extra;

  /// Preenchida quando não é um golpe, e sim o efeito da arma logo depois dele.
  final Condicao? condicao;

  /// Vida que o herói recupera com o [Condicao.dreno].
  final int cura;
}

/// O resultado da luta sai pronto daqui; a arena só reproduz os golpes.
class Luta {
  const Luta._(
    this.vidaHeroi,
    this.vidaMonstro,
    this.golpes, {
    this.velocidade = 100,
  });

  final int vidaHeroi;
  final int vidaMonstro;
  final List<Golpe> golpes;

  /// A do herói, como em [Ficha.velocidade].
  final int velocidade;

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
  /// e perder fica reservado ao boss da semana. A [ficha] diz o dano, a chance
  /// de crítico, a velocidade e a vida. A arma traz também o efeito dela e o
  /// golpe especial, que sempre aplica o efeito.
  factory Luta.simular(Ficha ficha, {Random? sorte}) {
    final rng = sorte ?? Random();
    final arma = ficha.equipamento?.arma;
    final condicao = arma?.condicao;
    final poder = ficha.dano;
    final velocidade = ficha.velocidade;
    final vidaHeroi = ficha.vida;
    // Cresce menos que o poder: com o tempo, o mesmo monstro cai mais rápido.
    final vidaMonstro = 24 + poder;
    var heroi = vidaHeroi;
    var monstro = vidaMonstro;
    // Cada ataque do herói gasta 100 de fôlego, e cada vez do monstro devolve a
    // velocidade. O começo é sorteado para que qualquer ponto de destreza valha,
    // mesmo numa luta curta, mas o primeiro golpe é sempre do herói.
    var folego = max(100, velocidade + rng.nextInt(100));
    var deNovo = false;
    var vezesDoMonstro = 0;
    Luta fim(List<Golpe> golpes) =>
        Luta._(vidaHeroi, vidaMonstro, golpes, velocidade: velocidade);
    // Conta os ataques do herói.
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
          rng.nextInt(100) < ficha.critico ||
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
          extra: deNovo,
        ),
      );
      if (monstro == 0) return fim(golpes);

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
        if (monstro == 0) return fim(golpes);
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
      folego -= 100;
      deNovo = folego >= 100 && vezesDoMonstro < 3;
      while (folego < 100) {
        folego += velocidade;
        vezesDoMonstro++;
        if (turnosCongelado > 0) {
          turnosCongelado--;
        } else if (vezesDoMonstro <= 3) {
          final contra = min(heroi - 1, 4 + rng.nextInt(4));
          heroi -= contra;
          golpes.add(Golpe(doHeroi: false, dano: contra, vidaRestante: heroi));
        }
      }
    }
  }
}
