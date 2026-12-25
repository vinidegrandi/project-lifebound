part of '../especiais.dart';

extension _DoFeiticeiro on Especial {
  /// Três cristais se formam em volta do cajado e partem um a um.
  Future<void> _estilhacoArcano() async {
    const n = 3;
    heroi.pose(Gesto.conjura);
    final x = heroi.position.x + 14;
    final lugares = [
      (x - 16, chao - 82),
      (x + 6, chao - 92),
      (x + 28, chao - 82),
    ];
    for (final (i, (a, b)) in lugares.indexed) {
      fx
        ..add(Estrela(a, b, cor[3], raio: 9))
        // Parado no ar até a hora de partir
        ..add(
          Tiro(
            (a, b),
            (a + 1.5, b),
            cor,
            forma: FormaDoTiro.estilhaco,
            dura: .3 + i * .15 - i * .08,
          ),
        );
      som(Efeito.sino, .25, 1.2 + i * .2);
      await espera(.08);
    }
    await espera(.14);
    for (final (i, p) in lugares.indexed) {
      fx.add(
        Tiro(
          p,
          (mx - 8, my + (i - 1) * 8),
          cor,
          forma: FormaDoTiro.estilhaco,
          tamanho: 1.2,
          dura: .13,
        ),
      );
      som(Efeito.magia, .5, 1.2);
      await espera(.13);
      if (i < n - 1) {
        acertar(_dano(i, n), dy: (i - 1) * 8.0, batida: Efeito.gelo);
        await espera(.02);
      }
    }
    _arremate(n, batida: Efeito.gelo);
    fx.faiscas(mx, my, 30, cor, forca: 220, dura: .7);
    await espera(.35);
  }

  /// Uma faísca que quica pelo cenário antes de acertar.
  Future<void> _faiscaTravessa() async {
    heroi.pose(Gesto.golpe2);
    await espera(Gesto.golpe2.preparo);
    var de = ponta(Gesto.golpe2, 2);
    final v = arena.vista;
    final volta = [
      (mx - 42, chao - 4.0),
      (mx - 4, max(v.top + 12, chao - 112)),
      (mx + 36, chao - 6.0),
      (mx - 50, chao - 74.0),
      (mx - 6, my),
    ];
    for (final (i, p) in volta.indexed) {
      fx.add(
        Tiro(
          de,
          p,
          cor,
          forma: FormaDoTiro.orbe,
          tamanho: 1.1 + i * .2,
          dura: .13,
        ),
      );
      som(Efeito.magia, .35, 1.2 + i * .15);
      await espera(.13);
      de = p;
      if (i < volta.length - 1) {
        fx
          ..add(Estrela(p.$1, p.$2, cor[3], raio: 14))
          ..add(Onda(p.$1, p.$2, cor[2], raio: 16, largura: 3))
          ..faiscas(p.$1, p.$2, 14, cor, forca: 130);
      }
    }
    _arremate(1, batida: Efeito.magia);
    fx.faiscas(mx, my, 34, cor, forca: 230, dura: .8);
    await espera(.35);
  }

  Future<void> _bolaDeFogo() async {
    heroi.pose(Gesto.golpe3);
    final p = ponta(Gesto.golpe3, 2);
    som(Efeito.labareda, .6, .8);
    // Cresce acima do cajado e voa em curva.
    fx.add(
      Sol(
        (k) {
          final u = max(0.0, (k - .55) / .45);
          return (
            p.$1 + (mx - p.$1) * u,
            p.$2 - 12 + (my - p.$2 + 12) * u * u - sin(u * pi) * 16,
          );
        },
        cor,
        raio: 11,
        dura: .75,
      ),
    );
    await espera(.75 * .55);
    som(Efeito.vento, .6, .8);
    await espera(.75 * .45);
    _explodir(1);
    _arremate(1, batida: Efeito.labareda);
    await espera(.4);
  }

  /// Bola de fogo que se abre no monstro.
  void _explodir(double t) {
    som(Efeito.labareda, .9, .8);
    fx
      ..add(Onda(mx, my, cor[3], raio: 34 * t, largura: 14 * t, dura: .3))
      ..add(Onda(mx, my, cor[1], raio: 52 * t, largura: 12 * t, dura: .45))
      ..chamas(mx, my + 6, (46 * t).round(), largura: 24 * t, forca: 1.4)
      ..faiscas(mx, my, (40 * t).round(), cor, forca: 230 * t, dura: .8);
    for (var i = 0; i < 6 * t; i++) {
      fx.add(
        Estaca(
          mx + entre(-26, 26) * t,
          chao,
          cor,
          altura: entre(18, 42) * t,
          largura: 7,
          dura: entre(.4, .8),
        ),
      );
    }
  }

  /// Lanças de gelo caem do alto, em diagonal, e prendem o monstro.
  Future<void> _lancasDeGelo() async {
    const n = 5;
    heroi.pose(Gesto.golpe2);
    _neve(1.1);
    await espera(Gesto.golpe2.preparo);
    for (var i = 0; i < n - 1; i++) {
      final x = mx + const [-16.0, 10.0, -4.0, 16.0][i];
      fx.add(
        Tiro(
          (x - 74, chao - 158),
          (x - 4, chao - 16),
          cor,
          forma: FormaDoTiro.estilhaco,
          tamanho: 1.6,
          dura: .15,
        ),
      );
      await espera(.12);
      acertar(
        _dano(i, n),
        dx: x - mx + 8,
        dy: 6,
        forca: .9,
        batida: Efeito.gelo,
        empurra: false,
      );
      fx.add(
        Estaca(
          x,
          chao,
          cor,
          altura: 24,
          largura: 6,
          inclina: -9,
          firme: true,
          dura: .9 - i * .12,
        ),
      );
    }
    _congelar(.62);
    heroi.pose(Gesto.golpe3);
    await espera(.6);
    _estilhacar(44);
    _arremate(n, batida: Efeito.gelo);
    await espera(.35);
  }

  /// Uma serpente enorme sai do chão, se enrola no monstro e dá o bote.
  Future<void> _abracoDaSerpente() async {
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    // No boss, a serpente é maior e dá a volta no corpo todo.
    final noBoss = arena.boss != null;
    final x = monstro.position.x, alto = arena.alturaDoMonstro;
    final raio = noBoss ? 54 : 26, voltas = noBoss ? 2.5 : 4.5;
    fx
      ..add(Rachadura(x, chao, cor, quantas: 8))
      ..pedras(x, 14)
      ..poeira(x, 18);
    som(Efeito.estrondo, .5, 1.2);
    som(Efeito.gosma, .8, .6);
    arena.tremer(.4, 1.8);
    // Sobe em espiral. A volta de trás passa atrás do monstro.
    (double, double) espiral(double f) {
      if (f > .8) {
        // Do alto, desce sobre a cabeça.
        final u = (f - .8) / .2;
        return (x - 26 + 22 * u, chao - alto - 34 + 30 * u * u);
      }
      final u = f / .8;
      return (
        x - cos(u * voltas * pi) * (raio - 2 * u) * min(1, u * 6 + .2),
        chao + 2 - u * (alto + 36),
      );
    }

    fx.add(
      Serpente(
        espiral,
        cor,
        grossura: noBoss ? 12 : 7,
        corpo: .95,
        chegada: .62,
        dura: 1.9,
      ),
    );
    monstro.treme = 1;
    for (var i = 0; i < 3; i++) {
      await espera(.26);
      acertar(
        _dano(i, 4),
        dy: 14 - i * 12.0,
        forca: .9,
        batida: Efeito.gosma,
        empurra: false,
      );
    }
    await espera(.4);
    monstro.treme = 0;
    _nuvemDeVeneno();
    _arremate(4, dy: -12, batida: Efeito.mastigar);
    fx.bolhas(mx, my, 24, cor, largura: 32);
    await espera(.5);
  }

  /// Uma nuvem negra se fecha sobre o monstro, e os raios caem nela.
  Future<void> _chamadoDaTempestade() async {
    const n = 6;
    heroi.pose(Gesto.golpe2);
    await espera(Gesto.golpe2.preparo);
    final y = chao - 116;
    _tempestade(mx, y, 46, 2.4);
    await espera(.4);
    heroi.pose(Gesto.conjura);
    for (var i = 0; i < n - 1; i++) {
      final x = mx + const [-18.0, 14.0, -6.0, 20.0, -12.0][i];
      fx
        ..add(Relampago((x + entre(-12, 12), y + 8), (x, chao), cor, ramos: 1))
        ..faiscas(x, chao, 10, cor, de: -170, ate: -10, forca: 160);
      som(Efeito.trovao, .4, entre(1, 1.4));
      acertar(
        _dano(i, n),
        dx: x - mx + 8,
        dy: entre(-8, 8),
        forca: .9,
        batida: Efeito.golpe,
        empurra: false,
      );
      await espera(.13);
    }
    await espera(.22);
    fx
      ..add(Relampago((mx, y), (mx, chao), cor, largura: 7, ramos: 4, dura: .4))
      ..add(Coluna(mx, chao, cor, largura: 26, dura: .4));
    _arremate(n, batida: Efeito.trovao);
    await espera(.45);
  }

  void _tempestade(double x, double y, double largura, double dura) {
    som(Efeito.trovao, .4, .6);
    fx
      ..add(
        Nuvem(
          x,
          y,
          const [0x1a1c34, 0x2f3558, 0x4d5582, 0x7a84b4],
          largura: largura,
          altura: 19,
          dura: dura,
          opacidade: .95,
          bolas: 11,
        ),
      )
      ..add(
        Emissor(dura - .5, .02, (_) {
          fx.particula(
            Particula(
              x + entre(-largura, largura),
              y + 10,
              vx: -30,
              vy: entre(230, 300),
              freio: 0,
              dura: (chao - y - 12) / 260,
              cores: const [0x8fb8e8, 0x566f9a],
              risca: true,
            ),
          );
        }),
      );
  }

  /// Um sol nasce sobre o monstro, clareia tudo e despenca.
  Future<void> _solDoMeioDia() async {
    heroi.pose(Gesto.golpe2);
    await espera(Gesto.golpe2.preparo);
    heroi.pose(Gesto.conjura);
    final v = arena.vista;
    final alto = max(v.top + 36, chao - 126);
    const dura = 1.7;
    arena
      ..escurecer(.55, 0x5a1c08)
      ..focoX = mx - 20;
    som(Efeito.labareda, .8, .55);
    fx.add(
      Sol(
        (k) {
          final u = max(0.0, (k - .78) / .22);
          return (mx - 2, alto + (chao - 20 - alto) * u * u);
        },
        cor,
        raio: 27,
        dura: dura,
      ),
    );
    // O calor sobe do chão antes da queda.
    fx.add(
      Emissor(
        dura * .8,
        .05,
        (_) => fx.chamas(mx + entre(-40, 40), chao, 2, largura: 6, forca: 1.3),
      ),
    );
    monstro.treme = 1;
    await espera(dura * .4);
    acertar(_dano(0, 3), forca: .9, batida: Efeito.labareda, empurra: false);
    await espera(dura * .3);
    acertar(_dano(1, 3), forca: .9, batida: Efeito.labareda, empurra: false);
    await espera(dura * .3);
    monstro.treme = 0;
    _explodir(1.7);
    fx
      ..add(Coluna(mx, chao, cor, largura: 64, dura: .8))
      ..add(Onda(mx, my, cor[2], raio: 120, largura: 14, dura: .6))
      ..add(
        Emissor(
          1,
          .03,
          (_) => fx.chamas(mx + entre(-44, 44), chao, 3, largura: 6),
        ),
      );
    _arremate(3, batida: Efeito.labareda);
    await espera(.75);
  }

  /// Um buraco negro engole a luz, o monstro e, por fim, ele mesmo.
  Future<void> _fimDaLuz() async {
    const n = 5;
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    final (p, y) = (ponta(Gesto.golpe3, 3), my - 6);
    fx.add(
      Tiro(p, (mx, y), cor, forma: FormaDoTiro.orbe, tamanho: 1.2, dura: .4),
    );
    som(Efeito.magia, .6, .5);
    await espera(.4);
    arena
      ..escurecer(.95, 0x020106)
      ..focoX = mx
      ..zoom = 1.16;
    som(Efeito.carga, .7, .55);
    heroi.pose(Gesto.carrega);
    final x = mx;
    fx.add(BuracoNegro(x, y, cor, raio: 25, dura: 2.2));
    monstro
      ..treme = 2
      ..tinta = const Color(0x8836186A);
    for (var i = 0; i < n - 1; i++) {
      await espera(.34);
      acertar(_dano(i, n), forca: .9, batida: Efeito.fantasma, empurra: false);
      fx.add(Onda(x, y, cor[1], raio: 60, largura: 3, dura: .4));
    }
    // Encolhe com o buraco
    await anima(.5, (k) => monstro.scale = Vector2.all(1 - .8 * k * k));
    monstro
      ..treme = 0
      ..visivel = false;
    await espera(.34);
    monstro
      ..visivel = true
      ..tinta = null
      ..scale = Vector2.all(1);
    arena.zoom = 1;
    fx
      ..add(Onda(x, y, cor[3], raio: 140, largura: 16, dura: .6))
      ..add(Onda(x, y, cor[1], raio: 100, largura: 12, dura: .5))
      ..add(Coluna(x, chao, cor, largura: 50, dura: .7))
      ..faiscas(x, y, 110, cor, forca: 340, dura: 1);
    _arremate(n);
    await _roubarAlmas(8);
  }
}
