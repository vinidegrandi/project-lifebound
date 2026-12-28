part of '../especiais.dart';

extension _DoArqueiro on Especial {
  /// Mira com calma: o alvo se fecha, e a flecha não erra.
  Future<void> _tiroCerteiro() async {
    heroi.pose(Gesto.carrega);
    for (var i = 0; i < 3; i++) {
      fx.add(Mira(mx - 4, my, cor, raio: 30 - i * 8, dura: .26));
      som(Efeito.sino, .2, 1.1 + i * .2);
      await espera(.17);
    }
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    await atirar(Gesto.golpe3, tamanho: 1.8, dura: .1);
    _arremate(1);
    fx.add(Risco(mx, my, 0, cor, comprimento: 60, largura: 5, dura: .3));
    await espera(.35);
  }

  /// Atravessa o monstro e segue até sumir.
  Future<void> _flechaPerfurante() async {
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    final (x, y) = ponta(Gesto.golpe3, 3);
    final fim = arena.bordaDireita + 40;
    fx
      ..add(Tiro((x, y), (fim, y), cor, tamanho: 2, dura: .22))
      ..add(Estocada(x, y, cor, comprimento: fim - x, largura: 6, dura: .5));
    som(Efeito.corda, .8, .8);
    await espera(.09);
    for (var i = 0; i < 4; i++) {
      fx.add(
        Onda(
          mx - 30 + i * 22,
          y,
          cor[3 - i % 3],
          raio: 18 - i * 2,
          achata: 1.7,
          largura: 3,
          dura: .24 + i * .05,
        ),
      );
    }
    _arremate(1, dy: y - my);
    fx.faiscas(mx + 12, y, 26, cor, de: -40, ate: 40, forca: 260);
    await espera(.35);
  }

  /// Atira para o alto e espera a chuva.
  Future<void> _atirarParaCima({double tamanho = 1.2}) async {
    heroi.pose(Gesto.conjura);
    await espera(Gesto.conjura.tempo * 2);
    final (x, y) = ponta(Gesto.conjura, 2);
    fx.add(Tiro((x, y), (x + 170, y - 190), cor, tamanho: tamanho, dura: .3));
    som(Efeito.corda, .7);
    await espera(.34);
  }

  Future<void> _chuvaDeEspinhos() async {
    const n = 8;
    await _atirarParaCima();
    for (var i = 0; i < n - 1; i++) {
      final x = mx + const [-18.0, 8.0, -6.0, 18.0, -12.0, 14.0, 2.0][i];
      fx.add(
        Tiro(
          (x - 46, chao - 180),
          (x, chao - 12),
          cor,
          forma: FormaDoTiro.espinho,
          tamanho: 1.8,
          dura: .15,
        ),
      );
      som(Efeito.vento, .3, 1.6);
      await espera(.09);
      acertar(
        _dano(i, n),
        dx: x - mx + 8,
        dy: entre(-10, 8),
        forca: .7,
        empurra: false,
      );
      fx.sangue(x, my, 7, forca: 110);
    }
    await espera(.16);
    // Os espinhos brotam de dentro para fora
    for (final (dx, h, l) in const [
      (-14.0, 30.0, -14.0),
      (12.0, 32.0, 14.0),
      (-4.0, 44.0, -5.0),
      (5.0, 40.0, 6.0),
    ]) {
      fx.add(
        Estaca(
          mx + dx,
          chao,
          Tintas.vinho,
          altura: h + 6,
          largura: 8,
          inclina: l,
          firme: true,
          dura: .55,
        ),
      );
    }
    _arremate(n);
    fx.sangue(mx, my, 56, de: -180, ate: 0, forca: 200);
    await espera(.45);
  }

  Future<void> _rajada() async {
    const n = 7;
    for (var i = 0; i < n - 1; i++) {
      final g = i.isEven ? Gesto.golpe1 : Gesto.golpe2;
      heroi.pose(g);
      // Já com a flecha no arco, para sair mais rápido
      await espera(.05);
      final (x, y) = ponta(g, 2);
      final dy = const [0.0, 6.0, -10.0, 10.0, -4.0, 4.0][i];
      fx.add(Tiro((x, y), (mx - 8, my + dy), cor, dura: .1));
      som(Efeito.corda, .5, 1.1 + i * .05);
      unawaited(
        espera(.1).then(
          (_) => acertar(_dano(i, n), dy: dy, forca: .7, empurra: i.isEven),
        ),
      );
      await espera(.07);
    }
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    await atirar(Gesto.golpe3, tamanho: 2, dura: .1);
    _arremate(n);
    await espera(.35);
  }

  /// Três flechas que viram víboras no caminho.
  Future<void> _ninhoDeViboras() async {
    const n = 4;
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    final (x, y) = ponta(Gesto.golpe3, 3);
    som(Efeito.corda, .8);
    som(Efeito.gosma, .7, .7);
    for (var i = 0; i < 3; i++) {
      final alto = const [-52.0, 0.0, 34.0][i],
          dy = const [-14.0, 0.0, 12.0][i];
      final (ax, ay) = (mx - 6, my + dy);
      fx.add(
        Serpente(
          (f) => (
            x + (ax - x) * f,
            min(
              chao - 3,
              y +
                  (ay - y) * f +
                  sin(f * pi) * alto +
                  sin(f * 15 + i) * 6 * (1 - f),
            ),
          ),
          cor,
          grossura: 4,
          corpo: .55,
          chegada: .42 + i * .1,
          dura: 1.1,
        ),
      );
    }
    for (var i = 0; i < 3; i++) {
      await espera(i == 0 ? .46 : .11);
      acertar(
        _dano(i, n),
        dy: const [-14.0, 0.0, 12.0][i],
        batida: Efeito.mastigar,
        empurra: false,
      );
    }
    _nuvemDeVeneno();
    await espera(.35);
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    await atirar(Gesto.golpe3, tamanho: 1.8, dura: .1);
    _arremate(n, batida: Efeito.gosma);
    fx.bolhas(mx, my, 24, cor, largura: 32);
    await espera(.4);
  }

  Future<void> _nevasca() async {
    const n = 5;
    _neve(2.4, forca: 3);
    som(Efeito.vento, .8, .5);
    await espera(.25);
    for (var i = 0; i < 3; i++) {
      final g = i.isEven ? Gesto.golpe1 : Gesto.golpe2;
      heroi.pose(g);
      await espera(g.preparo);
      await atirar(
        g,
        forma: FormaDoTiro.estilhaco,
        tamanho: 1.2,
        dura: .1,
        dy: const [0.0, 8.0, -8.0][i],
      );
      acertar(
        _dano(i, n),
        dy: const [0.0, 8.0, -8.0][i],
        batida: Efeito.gelo,
        empurra: false,
      );
      fx.add(
        Estaca(
          mx + const [-16.0, 14.0, 0.0][i],
          chao,
          cor,
          altura: 26,
          largura: 7,
          inclina: const [-6.0, 7.0, 0.0][i],
          firme: true,
          dura: 1.2 - i * .2,
        ),
      );
    }
    _congelar(.95);
    arena
      ..zoom = 1.16
      ..focoX = (heroi.position.x + mx) / 2;
    heroi.pose(Gesto.carrega);
    await espera(.55);
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    await atirar(
      Gesto.golpe3,
      forma: FormaDoTiro.estilhaco,
      tamanho: 2.4,
      dura: .12,
    );
    arena.zoom = 1;
    _estilhacar(70);
    _arremate(n, batida: Efeito.gelo);
    await espera(.4);
  }

  /// A flecha vira uma ave de fogo, que atravessa o monstro, sobe e mergulha.
  Future<void> _vooDaFenix() async {
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    final p = ponta(Gesto.golpe3, 3);
    final borda = arena.bordaDireita + 30;
    som(Efeito.corda, .8, .8);
    som(Efeito.labareda, .9, .8);
    fx
      ..add(Fenix(p, (borda, my - 6), cor, tamanho: 1.1, dura: .55))
      ..add(Onda(p.$1, p.$2, cor[2], raio: 40, largura: 7, dura: .3));
    await espera(.38);
    acertar(_dano(0, 2), forca: 1.4, batida: Efeito.labareda);
    fx.chamas(mx, my + 8, 30, largura: 18);
    await espera(.4);
    // Volta por cima, da direita para a esquerda, e mergulha
    final v = arena.vista;
    final alto = max(v.top + 28, chao - 140);
    arena
      ..escurecer(.7, 0x2a0804)
      ..focoX = mx - 10;
    som(Efeito.fantasma, .5, 1.5);
    fx.add(
      Fenix(
        (v.left - 20, alto + 40),
        (mx - 40, alto),
        cor,
        tamanho: 1.5,
        dura: .6,
      ),
    );
    await espera(.6);
    fx.add(
      Fenix((mx - 40, alto), (mx + 2, chao - 14), cor, tamanho: 1.8, dura: .24),
    );
    som(Efeito.vento, 1, .7);
    await espera(.24);
    _explodir(1.5);
    fx.add(Coluna(mx, chao, cor, largura: 44, dura: .7));
    _arremate(2, batida: Efeito.labareda);
    // Penas em brasa
    fx.add(
      Emissor(1, .03, (_) {
        fx.particula(
          Particula(
            mx + entre(-60, 60),
            chao - entre(60, 130),
            vx: entre(-16, 16),
            vy: entre(16, 40),
            freio: .2,
            dura: entre(.8, 1.4),
            tamanho: algum(const [1, 2, 3]),
            cores: [cor[3], cor[2], cor[1], cor[0]],
          ),
        );
      }),
    );
    await espera(.7);
  }

  /// A flecha racha o céu, e pela fenda cai a tempestade.
  Future<void> _ceuPartido() async {
    const n = 11;
    await _atirarParaCima(tamanho: 1.8);
    final v = arena.vista;
    final y = max(v.top + 20, chao - 150);
    arena
      ..clarao(.45, cor[3])
      ..tremer(.5, 2.4)
      ..focoX = mx - 14;
    som(Efeito.trovao, 1, .7);
    // A fenda no céu
    fx
      ..add(
        Relampago(
          (v.left - 10, y + 12),
          (v.right + 10, y - 8),
          cor,
          largura: 5,
          torcao: 10,
          ramos: 5,
          dura: .5,
        ),
      )
      ..add(
        Nuvem(
          mx - 20,
          y - 14,
          Tintas.marinho,
          largura: 100,
          altura: 24,
          dura: 3.4,
          opacidade: .95,
          bolas: 15,
          atras: true,
        ),
      )
      ..add(
        Emissor(2.4, .09, (_) {
          fx.add(
            Relampago(
              (mx - 90, y + entre(-4, 8)),
              (mx + 60, y + entre(-8, 6)),
              cor,
              largura: 1.6,
              torcao: 8,
              dura: .14,
              atras: true,
            ),
          );
        }),
      );
    await espera(.5);
    for (var i = 0; i < n - 1; i++) {
      final x =
          mx +
          const [
            -26.0,
            12.0,
            -8.0,
            24.0,
            -18.0,
            4.0,
            18.0,
            -14.0,
            28.0,
            -2.0,
          ][i];
      fx
        ..add(Tiro((x - 34, y), (x, chao - 8), cor, tamanho: 1.4, dura: .11))
        ..add(Relampago((x - 34, y), (x, chao), cor, largura: 1.5, dura: .2));
      await espera(.075);
      acertar(
        _dano(i, n),
        dx: (x - mx) * .5 + 8,
        dy: entre(-12, 10),
        forca: .8,
        batida: Efeito.golpe,
        empurra: false,
      );
      fx.faiscas(x, chao - 4, 6, cor, de: -160, ate: -20, forca: 150);
      if (i.isEven) som(Efeito.trovao, .3, entre(1.1, 1.5));
      arena.tremer(.1, 1.8);
    }
    arena.escurecer(.92);
    heroi.pose(Gesto.golpe3);
    await espera(.42);
    for (final dx in const [-14.0, 14.0, 0.0]) {
      fx.add(
        Relampago(
          (mx + dx * 2, y - 10),
          (mx + dx * .4, chao),
          cor,
          largura: dx == 0 ? 11 : 6,
          torcao: 7,
          ramos: 4,
          dura: .5,
        ),
      );
    }
    fx
      ..add(Coluna(mx, chao, cor, largura: 66, dura: .75))
      ..add(Onda(mx, chao - 30, cor[2], raio: 130, largura: 15, dura: .6))
      ..faiscas(mx, chao - 20, 90, cor, de: -180, ate: 0, forca: 330, dura: 1);
    som(Efeito.trovao, 1, .6);
    _arremate(n, batida: Efeito.trovao);
    await espera(.75);
  }

  /// Marca a presa em cinco lugares, e cada flecha sabe o seu.
  Future<void> _cacadaFinal() async {
    const n = 7;
    const onde = [
      (-8.0, -16.0),
      (8.0, 10.0),
      (-12.0, 6.0),
      (10.0, -10.0),
      (0.0, 18.0),
      (0.0, -2.0),
    ];
    arena
      ..escurecer(.8, 0x180509)
      ..focoX = mx - 10
      ..zoom = 1.12;
    heroi.pose(Gesto.carrega);
    for (final (dx, dy) in onde) {
      fx.add(Mira(mx + dx, my + dy, cor, raio: 11, dura: 1.3));
      som(Efeito.sino, .2, 1.5);
      await espera(.07);
    }
    await espera(.2);
    arena.zoom = 1;
    for (final (i, (dx, dy)) in onde.indexed) {
      final g = i.isEven ? Gesto.golpe1 : Gesto.golpe2;
      heroi.pose(g);
      await espera(.05);
      fx.add(
        Tiro(ponta(g, 2), (mx + dx, my + dy), cor, tamanho: 1.3, dura: .1),
      );
      som(Efeito.corda, .5, 1.1 + i * .05);
      await espera(.1);
      acertar(_dano(i, n), dx: dx, dy: dy, forca: .9, empurra: false);
      fx.sangue(mx + dx, my + dy, 14, de: -60, ate: 60, forca: 150);
    }
    // A presa tenta fugir
    monstro.treme = 1.6;
    fx.add(Emissor(.5, .04, (_) => fx.sangue(mx, my, 3, forca: 90)));
    heroi.pose(Gesto.carrega);
    fx.add(Mira(mx, my, cor, raio: 40, dura: .55));
    som(Efeito.carga, .5, .8);
    await espera(.5);
    monstro.treme = 0;
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    await atirar(Gesto.golpe3, tamanho: 2.6, dura: .09);
    fx.add(Risco(mx, my, 0, cor, comprimento: 100, largura: 8, dura: .45));
    _arremate(n);
    fx.sangue(mx + 6, my, 90, de: -70, ate: 50, forca: 260);
    som(Efeito.gosma, .6, 1.2);
    await espera(.55);
  }

  /// A flecha some no céu e volta com asas, três vezes, cada uma maior.
  Future<void> _mergulhoDaAguia() async {
    const n = 7;
    const penas = [0x6b3d1c, 0xdca03f, 0xfff4d0, 0xffffff];
    await _atirarParaCima(tamanho: 1.8);
    final v = arena.vista;
    final alto = max(v.top + 24, chao - 150);
    arena
      ..escurecer(.7, 0x101a30)
      ..focoX = mx - 16;
    som(Efeito.fantasma, .6, 1.8);
    await espera(.25);
    for (var i = 0; i < 2; i++) {
      final esquerda = i.isEven;
      final de = (esquerda ? v.left - 20 : v.right + 20, alto + 10);
      final para = (esquerda ? v.right + 30 : v.left - 30, my - 10 + i * 14);
      fx.add(Fenix(de, para, penas, tamanho: 1.1 + i * .3, dura: .5));
      som(Efeito.vento, .9, 1.2 - i * .2);
      await espera(.28);
      for (var j = 0; j < 2; j++) {
        final dy = (j * 2 - 1) * 9.0;
        fx.add(
          Risco(
            mx,
            my + dy,
            esquerda ? 24 : 156,
            penas,
            comprimento: 60,
            largura: 5,
          ),
        );
        acertar(_dano(i * 2 + j, n), dy: dy, forca: 1, empurra: false);
        fx.petalas(mx, my, 8, penas, forca: 120);
        await espera(.08);
      }
      await espera(.12);
    }
    // As flechas seguram a presa no lugar
    for (var i = 4; i < n - 1; i++) {
      final g = i.isEven ? Gesto.golpe1 : Gesto.golpe2;
      heroi.pose(g);
      await espera(g.preparo);
      await atirar(g, tamanho: 1.6, dura: .1, dy: i.isEven ? -8 : 8);
      acertar(_dano(i, n), dy: i.isEven ? -8 : 8, empurra: false);
    }
    monstro.treme = 1.4;
    heroi.pose(Gesto.conjura);
    arena
      ..escurecer(.92, 0x101a30)
      ..zoom = 1.08;
    fx.add(Mira(mx, chao - 20, penas, raio: 44, dura: .7));
    som(Efeito.fantasma, .8, 1.5);
    await espera(.5);
    fx.add(
      Fenix(
        (mx - 60, alto - 40),
        (mx, chao - 14),
        penas, //
        tamanho: 2.4,
        dura: .3,
      ),
    );
    som(Efeito.vento, 1, .6);
    await espera(.28);
    arena.zoom = 1;
    monstro.treme = 0;
    fx
      ..add(Coluna(mx, chao, cor, largura: 60, dura: .7))
      ..add(Onda(mx, chao - 24, penas[3], raio: 130, largura: 13, dura: .6));
    _arremate(n);
    fx.petalas(mx, my - 20, 60, penas, largura: 40, forca: 220);
    await espera(.75);
  }
}
