import 'dart:math';

class Golpe {
  const Golpe({
    required this.doHeroi,
    required this.dano,
    required this.vidaRestante,
    this.critico = false,
  });

  final bool doHeroi;
  final int dano;

  /// Vida de quem levou o golpe, já descontado o dano.
  final int vidaRestante;
  final bool critico;
}

/// O resultado da luta sai pronto daqui; a arena só reproduz os golpes.
class Luta {
  const Luta._(this.vidaHeroi, this.vidaMonstro, this.golpes);

  final int vidaHeroi;
  final int vidaMonstro;
  final List<Golpe> golpes;

  /// Luta de um treino. O herói sempre vence: ela é a recompensa por treinar,
  /// e perder fica reservado ao boss da semana. Força é o dano, inteligência é
  /// a chance de golpe crítico e estamina é a vida.
  factory Luta.simular({
    required int forca,
    required int inteligencia,
    required int estamina,
    required int nivel,
    Random? sorte,
  }) {
    final rng = sorte ?? Random();
    final vidaHeroi = 20 + 5 * nivel + 2 * estamina;
    // Cresce menos que a força: com o tempo, o mesmo monstro cai mais rápido.
    final vidaMonstro = 24 + forca;
    final chanceDeCritico = min(60, 10 + 2 * inteligencia);
    var heroi = vidaHeroi;
    var monstro = vidaMonstro;
    final golpes = <Golpe>[];
    while (true) {
      final critico = rng.nextInt(100) < chanceDeCritico;
      final base = forca + rng.nextInt(3);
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
      if (golpes.length.isOdd && golpes.length < 7) {
        final contra = min(heroi - 1, 4 + rng.nextInt(4));
        heroi -= contra;
        golpes.add(Golpe(doHeroi: false, dano: contra, vidaRestante: heroi));
      }
    }
  }
}
