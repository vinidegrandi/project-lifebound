import 'dart:math';

import 'arte_bosses.dart';
import 'arte_itens.dart' show Tintas;
import 'ataques.dart';
import 'boss.dart';
import 'efeitos.dart';
import 'luta.dart';
import 'lutador.dart';
import 'som.dart';

/// O golpe comum dos bosses e o golpe pesado de cada um. Vale por uma luta.
class GolpesDoBoss extends Coreografia {
  GolpesDoBoss(super.arena);

  Boss get _boss => arena.boss!;
  ArteDoBoss get _arte => arena.arteDoBoss!;

  /// Quantos golpes pesados ele já deu.
  int _pesados = 0;

  Future<void> executar(Golpe g) async {
    monstro
      ..congelado = false
      // Passa na frente do herói.
      ..priority = 7;
    if (g.especial) {
      _pesados++;
      await switch (_boss) {
        Boss.preguica => _queda(g),
        Boss.hidra => _presas(g),
        Boss.dragao => _sopro(g),
        Boss.relogio => _badalada(g),
      };
    } else {
      await _comum(g);
    }
    monstro.priority = 5;
  }

  /// Recua, dá o bote e volta.
  Future<void> _comum(Golpe g) async {
    final casa = heroi.position.x, de = monstro.position.x;
    monstro.pose(Pose.atacando, depois: Pose.parado);
    som(_arte.voz, .3, _arte.tom * 2);
    await anima(.22, (k) => monstro.position.x = de + 7 * k);
    som(Efeito.vento, .8, .7);
    final ate = casa + _arte.alcance;
    await anima(.07, (k) => monstro.position.x = de + 7 + (ate - de - 7) * k);
    await ferirHeroi(g.dano, g.vidaRestante, casa, forca: 1.3);
    await _voltar(.3);
  }

  Future<void> _voltar(double segundos) {
    final de = monstro.position.x, casa = arena.casaDoMonstro;
    return anima(segundos, (k) => monstro.position.x = de + (casa - de) * k);
  }

  /// Escurece a cena e mostra o nome do golpe pesado.
  void _anunciar(int cor, {double sombra = .5}) => arena
    ..escurecer(sombra)
    ..numero(
      _boss.golpe,
      arena.vista.center.dx,
      _acima,
      cor,
      tamanho: 24,
      fixo: true,
    );

  /// Acima da cabeça dele, sem subir até a barra de vida.
  double get _acima =>
      max(chao - max(172, _arte.altura + 32), arena.vista.top + 74);

  /// Divide o golpe em até [n], um a cada chamada de [antes].
  Future<void> _emPartes(
    Golpe g,
    double casa,
    int n,
    Future<void> Function(int i) antes, {
    double forca = 1.2,
  }) async {
    final danos = partes(g.dano, n, fim: .4);
    for (final (i, dano) in danos.indexed) {
      await antes(i);
      final ultimo = i == danos.length - 1;
      await ferirHeroi(
        dano,
        // Se for para cair, é só no último.
        ultimo ? g.vidaRestante : max(1, heroi.vida - dano),
        casa,
        forca: ultimo ? 1.8 : forca,
      );
    }
  }

  /// Ergue-se com um urro, salta e cai de barriga em cima do herói.
  Future<void> _queda(Golpe g) async {
    final casa = heroi.position.x, de = monstro.position.x;
    final ate = casa + 96;
    monstro.pose(PoseDoBoss.prepara);
    som(Efeito.rugido, .5, .5);
    _anunciar(0x93bd58);
    await espera(.3);
    som(Efeito.rugido, .9, .6);
    arena.tremer(.4, 1.8);
    // As folhas e a terra que cresceram nele se soltam.
    fx.add(
      Emissor(
        .45,
        .02,
        (_) => fx.particula(
          Particula(
            de + entre(-20, 70),
            chao - entre(70, 140),
            vx: entre(-30, 30),
            vy: entre(-40, 0),
            peso: 160,
            dura: entre(.4, .8),
            tamanho: 2,
            cores: const [0x93bd58, 0x5a8c3c, 0x356033],
          ),
        ),
      ),
    );
    await espera(.5);
    monstro.pose(PoseDoBoss.agacha);
    await espera(.16);
    monstro.pose(PoseDoBoss.salta);
    som(Efeito.vento, .9, .6);
    fx.poeira(de, 18);
    await anima(.46, (k) {
      monstro.position
        ..x = de + (ate - de) * k
        ..y = chao - sin(k * pi) * 64;
    });
    monstro
      ..position.y = chao
      ..pose(PoseDoBoss.cai);
    som(Efeito.estrondo, 1, .8);
    som(Efeito.queda, .9, .8);
    for (var i = 0; i < 3; i++) {
      fx.add(
        Onda.rasteira(
          ate - 24,
          chao,
          const [0xfff4d0, 0xe2d0a0, 0xb39a73][i],
          raio: 80 + i * 34,
          largura: 10 - i * 2,
          dura: .4 + i * .12,
        ),
      );
    }
    fx
      ..add(Rachadura(ate - 30, chao, Tintas.pedra, quantas: 12, alcance: 46))
      ..pedras(ate - 40, 18)
      ..poeira(ate - 70, 16, lado: -1)
      ..poeira(ate + 50, 16);
    arena.clarao(.25);
    await ferirHeroi(g.dano, g.vidaRestante, casa, forca: 2);
    arena.tremer(.35, 3);
    await espera(.3);
    monstro.pose(PoseDoBoss.levanta);
    arena.escurecer(0);
    await espera(.3);
    monstro.irPara(arena.casaDoMonstro, .55, Pose.correndo);
    await espera(.6);
  }

  static const _gema = 0xff4438;

  /// As gemas acendem, os sinos tocam, e as três cabeças mordem, uma atrás da
  /// outra.
  Future<void> _presas(Golpe g) async {
    final casa = heroi.position.x, de = monstro.position.x;
    monstro.pose(PoseDoBoss.prepara);
    _anunciar(0xff8a7c);
    const gemas = [(-54, -106), (52, -186), (-6, -160)];
    for (var i = 0; i < 6; i++) {
      final (x, y) = gemas[i % 3];
      som(Efeito.sino, .3, 1.6 + i * .14);
      fx.add(Onda(de + x, chao + y, _gema, raio: 16, largura: 3, dura: .3));
      await espera(.13);
    }
    monstro.pose(PoseDoBoss.ruge);
    som(Efeito.rugido, .7, .8);
    som(Efeito.rugido, .4, 1.3);
    arena.tremer(.4, 1.8);
    await espera(.42);
    const mordidas = [PoseDoBoss.morde1, PoseDoBoss.morde2, PoseDoBoss.morde3];
    _chegar(casa, .1);
    await _emPartes(g, casa, 3, (i) {
      monstro.pose(mordidas[i]);
      som(Efeito.vento, .7, .9 + i * .15);
      som(Efeito.mastigar, .5, 1.2);
      return espera(.11);
    });
    arena.escurecer(0);
    monstro.pose(PoseDoBoss.levanta, depois: Pose.parado);
    await _voltar(.32);
  }

  /// Cada baforada é mais forte que a anterior.
  Future<void> _sopro(Golpe g) async {
    final casa = heroi.position.x;
    monstro.pose(PoseDoBoss.prepara);
    _anunciar(0xffae3c);
    if (_pesados > 1) {
      final aumento = _boss.forcaDoPesado(_pesados) / _boss.pesado - 1;
      arena.numero(
        'Mais forte: +${(aumento * 100).round()}%',
        arena.vista.center.dx,
        _acima + 20,
        0xfff2a8,
        tamanho: 18,
        fixo: true,
      );
    }
    som(Efeito.carga, .7, .7);
    // O ar em volta vai todo para a boca.
    (double, double) boca() => (monstro.position.x - 56, chao - 140);
    fx.add(
      Emissor(.7, .02, (_) {
        final (x, y) = boca();
        fx.particula(
          Particula(
            x + entre(-70, 20),
            y + entre(-40, 60),
            dura: entre(.3, .5),
            tamanho: 2,
            cores: const [0x9c2a14, 0xe0601e, 0xffae3c, 0xfff2a8],
            alvo: boca,
          ),
        );
      }),
    );
    await espera(.95);
    _chegar(casa, .12);
    monstro.pose(PoseDoBoss.lanca, depois: PoseDoBoss.sopra);
    som(Efeito.rugido, .6, .5);
    som(Efeito.labareda, 1, .6);
    arena
      ..clarao(.2, 0xffae3c)
      ..tremer(1, 1.4);
    await espera(.14);
    fx.add(
      Emissor(
        1.05,
        .03,
        (_) => fx.chamas(casa + entre(-26, 20), chao, 3, largura: 10),
      ),
    );
    await _emPartes(g, casa, 3, (_) {
      som(Efeito.labareda, .6, 1.1);
      return espera(.08);
    });
    monstro.pose(PoseDoBoss.levanta, depois: Pose.parado);
    arena.escurecer(0);
    await _voltar(.4);
  }

  /// O sino toca, o céu gira, e a foice, que deu a volta como um ponteiro, desce
  /// de uma vez.
  Future<void> _badalada(Golpe g) async {
    final casa = heroi.position.x, de = monstro.position.x;
    const badaladas = 6;
    monstro.pose(PoseDoBoss.prepara);
    _anunciar(0xffdf83, sombra: .3);
    arena.voarHoras(badaladas * .24 + .3);
    for (var i = 0; i < badaladas; i++) {
      som(Efeito.sino, .6, .75);
      fx.add(
        Onda(de + 4, chao - 158, 0xffdf83, raio: 52, largura: 3, dura: .4),
      );
      await espera(.24);
    }
    monstro.pose(PoseDoBoss.recua);
    som(Efeito.rugido, .5, .7);
    await espera(.3);
    final ate = casa + 130;
    monstro.pose(PoseDoBoss.lanca);
    som(Efeito.vento, 1, .6);
    som(Efeito.corteForte, .8, .7);
    await anima(.09, (k) => monstro.position.x = de + (ate - de) * k);
    som(Efeito.estrondo, .8, 1.1);
    som(Efeito.sino, .8, .5);
    fx
      ..add(Rachadura(casa + 4, chao, Tintas.pedra, quantas: 9, alcance: 34))
      ..pedras(casa + 6, 12);
    arena.clarao(.2);
    await ferirHeroi(g.dano, g.vidaRestante, casa, forca: 2);
    monstro.pose(PoseDoBoss.levanta, depois: Pose.parado);
    arena.escurecer(0);
    await _voltar(.42);
  }

  /// Avança até onde o golpe alcança quem está em [casa].
  void _chegar(double casa, double segundos) {
    final de = monstro.position.x, ate = casa + 130;
    anima(segundos, (k) => monstro.position.x = de + (ate - de) * k);
  }
}
