import 'dart:math';

import 'atividades.dart';
import 'boss.dart';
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
    this.virada = false,
    this.condicao,
    this.dom,
    this.cura = 0,
  });

  final bool doHeroi;

  /// No golpe especial, pode passar da vida que o monstro tinha.
  final int dano;

  /// Vida de quem levou o golpe, já descontado o dano.
  final int vidaRestante;
  final bool critico;

  /// O golpe especial da arma ou, se não é do herói, o golpe pesado do boss.
  final bool especial;

  /// O herói ataca de novo antes do monstro, por ser mais rápido.
  final bool extra;

  /// O golpe que encerra a luta quando o herói está por um fio.
  final bool virada;

  /// Preenchida quando não é um golpe, e sim o efeito da arma logo depois dele.
  final Condicao? condicao;

  /// Preenchido quando é a armadura do boss que age, e não um golpe.
  final Dom? dom;

  /// Vida que o herói recupera com o [Condicao.dreno] ou a [Dom.hibernacao].
  final int cura;
}

/// O que o herói tem a mais numa luta da expedição. Tudo em porcento.
class Vantagens {
  const Vantagens({
    this.dano = 0,
    this.velocidade = 0,
    this.critico = 0,
    this.escudo = 0,
    this.furia = 0,
    this.especial = 0,
    this.emboscada = false,
    this.casca = false,
    this.ultimaForca = false,
  });

  final int dano;
  final int velocidade;
  final int critico;

  /// O que falta em cada golpe do monstro.
  final int escudo;

  /// Dano a mais com menos da metade da vida.
  final int furia;
  final int especial;

  /// O primeiro golpe é sempre crítico.
  final bool emboscada;

  /// O primeiro golpe do monstro não tira nada.
  final bool casca;

  /// Se o herói fosse cair, ele encerra a luta, como nas do registro.
  final bool ultimaForca;
}

/// O resultado da luta sai pronto daqui; a arena só reproduz os golpes.
class Luta {
  const Luta._(
    this.vidaHeroi,
    this.vidaMonstro,
    this.golpes, {
    this.velocidade = 100,
    int? vidaNoComeco,
  }) : vidaNoComeco = vidaNoComeco ?? vidaHeroi;

  /// A vida cheia.
  final int vidaHeroi;

  /// Na expedição, o herói já pode entrar ferido.
  final int vidaNoComeco;
  final int vidaMonstro;
  final List<Golpe> golpes;

  /// Ataques do herói a cada 100 do monstro.
  final int velocidade;

  /// Só o boss e os monstros da expedição podem derrotar o herói.
  bool get venceu => golpes.last.doHeroi;

  /// A vida do herói quando a luta acaba.
  int get vidaNoFim {
    var vida = vidaNoComeco;
    for (final g in golpes) {
      vida = g.doHeroi ? vida + g.cura : g.vidaRestante;
    }
    return vida;
  }

  /// O herói só venceu pela última força.
  bool get virou => golpes.any((g) => g.virada);

  /// O que sobrou da vida do inimigo, em porcento.
  int get sobra {
    final vida = golpes.lastWhere((g) => g.doHeroi).vidaRestante;
    return vida == 0 ? 0 : max(1, vida * 100 ~/ vidaMonstro);
  }

  /// Ataque em que o especial sai, se o monstro não estiver para cair antes.
  static const rodadaDoEspecial = 3;

  /// Contra o boss, o especial sai de novo quando ele chega a esta vida, em
  /// porcento.
  static const segundoEspecial = 35;

  /// O máximo de doses de veneno no boss. A luta é longa, e sem um limite o
  /// veneno a ganharia sozinho.
  static const dosesNoBoss = 8;

  /// Quanto cada golpe com [Condicao.corrente] enfraquece os do monstro, e até
  /// onde, em porcento. O especial prende de uma vez.
  static const elo = 10, elosNoMaximo = 50;

  /// [Dom.hibernacao]: abaixo de que vida o herói se recupera, e quanto.
  static const fio = 30, hibernacao = 35;

  /// [Dom.tresCabecas]: a força da mordida.
  static const mordida = 100;

  /// [Dom.cinzas]: o que cada ataque soma ao seguinte, e até onde.
  static const brasa = 4, brasaNoMaximo = 32;

  /// [Dom.badalada]: a vida com que o monstro cai na hora.
  static const badalada = 25;

  /// Uma luta só com o golpe especial da arma, para mostrar como ele é.
  factory Luta.amostra(Equipamento equipamento) {
    final arma = equipamento.arma;
    final condicao = arma.condicao;
    final poder = 40 * (100 + arma.dano) ~/ 100;
    final dano = (poder * forcaDoEspecial(arma)).round();
    return Luta._(400, dano * 3 ~/ 2, [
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
        condicao: const {Condicao.raio, Condicao.corrente}.contains(condicao)
            ? null
            : condicao,
      ),
    ]);
  }

  /// Luta de um treino contra um [monstro] do mesmo nível.
  ///
  /// O herói sempre vence: quem fez a atividade já ganhou essa batalha na vida
  /// real. A força do monstro decide só o quanto a luta é apertada. Perder fica
  /// reservado ao boss da semana.
  factory Luta.simular(
    Ficha ficha,
    Monstro monstro, {
    bool raro = false,
    Random? sorte,
  }) {
    final rival = FichaDoMonstro(monstro, ficha.nivel);
    return Luta._sorteada(ficha, (
      vida: raro ? rival.vida * 5 ~/ 4 : rival.vida,
      dano: raro ? rival.dano * 6 ~/ 5 : rival.dano,
      velocidade: rival.velocidade,
    ), sorte ?? Random());
  }

  /// A luta da semana, contra o [boss]. Aqui o herói pode perder.
  ///
  /// O boss começa sempre com a vida cheia, a luta é mais longa, o especial sai
  /// duas vezes e, de tantos em tantos golpes, o boss dá o pesado.
  factory Luta.contraBoss(Ficha ficha, FichaDoBoss boss, {Random? sorte}) =>
      Luta._sorteada(
        ficha,
        (vida: boss.vida, dano: boss.dano, velocidade: boss.boss.velocidade),
        sorte ?? Random(),
        boss: boss.boss,
      );

  /// Uma luta da expedição, contra um [monstro] com [forca] porcento da força
  /// comum. O herói entra com a [vida] que tem, e aqui também pode perder.
  factory Luta.daExpedicao(
    Ficha ficha,
    Monstro monstro, {
    required int forca,
    required int vida,
    required int vidaMaxima,
    Vantagens vantagens = const Vantagens(),
    Random? sorte,
  }) {
    final rival = FichaDoMonstro(monstro, ficha.nivel);
    return Luta._sorteada(
      ficha,
      (
        vida: rival.vida * forca ~/ 100,
        dano: rival.dano * forca ~/ 100,
        velocidade: rival.velocidade,
      ),
      sorte ?? Random(),
      vida: vida,
      vidaMaxima: vidaMaxima,
      vantagens: vantagens,
      temVirada: vantagens.ultimaForca,
      pesado: monstro.pesado,
    );
  }

  factory Luta._sorteada(
    Ficha ficha,
    ({int vida, int dano, int velocidade}) rival,
    Random rng, {
    Boss? boss,
    int? vida,
    int? vidaMaxima,
    Vantagens vantagens = const Vantagens(),
    bool? temVirada,
    ({int cada, double forca})? pesado,
  }) {
    final noBoss = boss != null;
    final podeVirar = temVirada ?? !noBoss;
    final cheia = vidaMaxima ?? ficha.vida;
    final arma = ficha.equipamento?.arma;
    final condicao = arma?.condicao;
    final dom = ficha.equipamento?.dom;
    final comum = ficha.dano * (100 + vantagens.dano) ~/ 100;
    // Os golpes de uma luta não saem todos iguais.
    int varia(int dano) =>
        max(1, (dano * (.85 + .3 * rng.nextDouble())).round());
    var heroi = vida ?? cheia;
    var inimigo = rival.vida;
    final velocidade =
        ficha.ritmo * (100 + vantagens.velocidade) ~/ rival.velocidade;
    // Cada ataque do herói gasta 100 de fôlego, e cada vez do monstro devolve a
    // velocidade. O começo é sorteado para que qualquer ponto de destreza valha,
    // mesmo numa luta curta, mas o primeiro golpe é sempre do herói.
    var folego = max(100, velocidade + rng.nextInt(100));
    var deNovo = false;
    // Conta os ataques do herói.
    var rodada = 0;
    // Depois do especial, o efeito da arma fica mais forte.
    var marcado = false;
    var especiais = 0;
    // Conta os golpes do inimigo.
    var golpesDele = 0;
    var virada = false;
    var turnosCongelado = 0;
    var hibernou = false;
    final golpes = <Golpe>[];
    final luta = Luta._(
      cheia,
      rival.vida,
      golpes,
      velocidade: velocidade,
      vidaNoComeco: heroi,
    );
    // A cada ataque. Quem ataca mais vezes não congela mais vezes, e o boss é
    // grande demais para o gelo comum.
    final frio = (noBoss ? 5 : 15) * 100 ~/ max(100, velocidade);
    // Sobra sempre um terço da vida do monstro para o especial.
    int guarda() => arma == null || marcado || noBoss
        ? 0
        : min(inimigo - 1, rival.vida ~/ 3);
    int doses() {
      final n = rodada + (marcado ? 2 + arma!.raridade.index : 0);
      return noBoss ? min(n, dosesNoBoss) : n;
    }

    while (true) {
      rodada++;
      final aquecido = dom == Dom.cinzas
          ? comum * (100 + min(brasa * (rodada - 1), brasaNoMaximo)) ~/ 100
          : comum;
      final poder = heroi * 2 < cheia
          ? aquecido * (100 + vantagens.furia) ~/ 100
          : aquecido;
      final especial =
          arma != null &&
          switch (especiais) {
            0 =>
              virada ||
                  rodada == rodadaDoEspecial ||
                  (!noBoss && inimigo <= poder),
            1 => noBoss && inimigo <= rival.vida * segundoEspecial ~/ 100,
            _ => false,
          };
      final critico =
          virada ||
          (rodada == 1 && vantagens.emboscada) ||
          rng.nextInt(100) < ficha.critico + vantagens.critico ||
          (especial && condicao == Condicao.raio);
      final base = varia(poder) * (critico ? 2 : 1);
      var dano = especial
          ? (base * forcaDoEspecial(arma) * (100 + vantagens.especial) / 100)
                .round()
          : min(base, inimigo - guarda());
      if (virada) dano = max(dano, inimigo);
      if (especial) {
        marcado = true;
        especiais++;
        // Mostra a força toda, mesmo que passe da vida do monstro. No veneno, o
        // fim fica para ele.
        inimigo = max(condicao == Condicao.veneno ? 1 : 0, inimigo - dano);
      } else {
        inimigo -= dano;
      }
      golpes.add(
        Golpe(
          doHeroi: true,
          dano: dano,
          vidaRestante: inimigo,
          critico: critico,
          especial: especial,
          extra: deNovo,
          virada: virada,
        ),
      );
      if (inimigo == 0) return luta;

      final int extra = switch (condicao) {
        Condicao.veneno => poder * doses() * arma!.raridade.veneno ~/ 100,
        Condicao.fogo =>
          poder * arma!.raridade.queima * (marcado ? 2 : 1) ~/ 100,
        Condicao.dreno => poder ~/ (especial ? 2 : 6),
        Condicao.sangramento =>
          marcado || rng.nextInt(100) < 35
              ? poder * arma!.raridade.ferida ~/ 100
              : 0,
        _ => 0,
      };
      if (extra > 0 || (virada && condicao == Condicao.veneno)) {
        final tirado = virada ? inimigo : min(extra, inimigo - guarda());
        inimigo -= tirado;
        final cura = condicao == Condicao.dreno
            ? min(cheia - heroi, tirado)
            : 0;
        heroi += cura;
        golpes.add(
          Golpe(
            doHeroi: true,
            dano: tirado,
            vidaRestante: inimigo,
            condicao: condicao,
            cura: cura,
          ),
        );
        if (inimigo == 0) return luta;
      } else if (condicao == Condicao.gelo) {
        if (especial) {
          turnosCongelado = 1;
        } else if (turnosCongelado == 0 && rng.nextInt(100) < frio) {
          turnosCongelado = 1;
        }
        if (turnosCongelado > 0) {
          golpes.add(
            Golpe(
              doHeroi: true,
              dano: 0,
              vidaRestante: inimigo,
              condicao: condicao,
            ),
          );
        }
      }
      // A primeira vez e a do especial aparecem; as outras só pesam na conta.
      if (condicao == Condicao.corrente && (rodada == 1 || especial)) {
        golpes.add(
          Golpe(
            doHeroi: true,
            dano: 0,
            vidaRestante: inimigo,
            condicao: condicao,
          ),
        );
      }
      final int tirou = switch (dom) {
        Dom.tresCabecas when rodada % 3 == 0 => min(
          varia(poder * mordida ~/ 100),
          inimigo - guarda(),
        ),
        // Espera o especial, que é a melhor parte da luta.
        Dom.badalada
            when guarda() == 0 && inimigo * 100 <= rival.vida * badalada =>
          inimigo,
        _ => 0,
      };
      if (tirou > 0) {
        inimigo -= tirou;
        golpes.add(
          Golpe(doHeroi: true, dano: tirou, vidaRestante: inimigo, dom: dom),
        );
        if (inimigo == 0) return luta;
      }
      folego -= 100;
      deNovo = folego >= 100;
      while (folego < 100 && !virada) {
        folego += velocidade;
        if (turnosCongelado > 0) {
          turnosCongelado--;
          continue;
        }
        golpesDele++;
        final cada = boss?.golpesAtePesado ?? pesado?.cada;
        final forte = cada != null && golpesDele % cada == 0;
        final forca = !forte
            ? 1.0
            : boss?.forcaDoPesado(golpesDele ~/ cada) ?? pesado!.forca;
        final preso = condicao != Condicao.corrente
            ? 0
            : marcado
            ? elosNoMaximo
            : min(elo * rodada, elosNoMaximo);
        final contra = golpesDele == 1 && vantagens.casca
            ? 0
            : varia(
                (rival.dano *
                        forca *
                        (100 - vantagens.escudo) /
                        100 *
                        (100 - preso) /
                        100)
                    .round(),
              );
        // Por um fio, o herói junta as últimas forças e encerra a luta. Contra
        // o boss e na expedição, não: ali ele cai.
        virada = podeVirar && contra >= heroi;
        heroi = max(podeVirar ? 1 : 0, heroi - contra);
        golpes.add(
          Golpe(
            doHeroi: false,
            dano: contra,
            vidaRestante: heroi,
            especial: forte,
          ),
        );
        if (heroi == 0) return luta;
        if (dom == Dom.hibernacao &&
            !hibernou &&
            !virada &&
            heroi * 100 < cheia * fio) {
          hibernou = true;
          final cura = cheia * hibernacao ~/ 100;
          heroi += cura;
          golpes.add(
            Golpe(
              doHeroi: true,
              dano: 0,
              vidaRestante: inimigo,
              dom: dom,
              cura: cura,
            ),
          );
        }
      }
    }
  }
}
