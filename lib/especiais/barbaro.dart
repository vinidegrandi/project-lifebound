part of '../especiais.dart';

extension _DoBarbaro on Especial {
  /// Avança girando com o machado aberto.
  Future<void> _girar(double ate, int voltas, int n, {double raio = 48}) async {
    final de = heroi.position.x;
    heroi.pose(Gesto.giro);
    unawaited(
      anima(voltas * .15, (k) => heroi.position.x = de + (ate - de) * k),
    );
    for (var i = 0; i < voltas; i++) {
      final ida = i.isEven;
      fx.add(
        Corte(
          heroi.position.x,
          chao - 30,
          cor,
          raio: raio,
          largura: raio * .36,
          de: ida ? 200 : 20,
          ate: ida ? -20 : 200,
          achata: .34,
          dura: .26,
        ),
      );
      fx.poeira(heroi.position.x, 5);
      som(Efeito.vento, .6, .8);
      await espera(.15);
      if (heroi.position.x > mx - 74) {
        acertar(
          _dano(min(i, n - 2), n) ~/ (i >= n - 1 ? 2 : 1),
          forca: .9,
          dy: entre(-8, 8),
        );
      }
    }
  }

  Future<void> _giroDoNorte() async {
    const n = 4;
    await _girar(mx - 46, 4, n);
    await _gesto(Gesto.golpe3, escala: 1.15);
    _arremate(n);
    await espera(.3);
  }

  /// Uma pancada só, que joga o monstro longe.
  Future<void> _pancadaBruta() async {
    await investir(mx - 46);
    heroi.pose(Gesto.golpe2);
    await espera(.05);
    som(Efeito.rugido, .4, 1.2);
    await espera(.05);
    lamina(Gesto.golpe2, escala: 1.4);
    acertar(
      _dano(0, 2),
      forca: 1.8,
      dy: -4,
      batida: Efeito.pancada,
      empurra: false,
    );
    fx.add(Estrela(mx - 8, my, 0xffffff, raio: 30, dura: .2));
    await _lancar(72, dura: .6);
    _arremate(2, dy: 8, batida: Efeito.pancada);
    await espera(.3);
  }

  /// Engancha o monstro, puxa e abre um talho.
  Future<void> _talhoFundo() async {
    await investir(mx - 52);
    await _gesto(Gesto.golpe1, escala: 1.15);
    acertar(_dano(0, 2), empurra: false);
    fx.sangue(mx - 8, my, 16);
    await espera(.1);
    final de = monstro.position.x;
    await anima(.12, (k) => monstro.position.x = de - 12 * k);
    await _gesto(Gesto.golpe3, escala: 1.35);
    _arremate(2);
    fx.sangue(mx - 6, my, 64, forca: 210);
    som(Efeito.gosma, .6, 1.2);
    // O corte continua jorrando
    fx.add(
      Emissor(
        .7,
        .04,
        (_) => fx.sangue(mx - 8, my, 4, de: -130, ate: -50, forca: 150),
      ),
    );
    await espera(.45);
  }

  /// Cai com a marreta e abre o chão debaixo do monstro.
  Future<void> _rachaChao() async {
    await _saltar(mx - 52, 58);
    await _cair(mx - 48);
    som(Efeito.estrondo, .9, .9);
    fx
      ..add(Rachadura(mx - 18, chao, Tintas.pedra, quantas: 11, alcance: 42))
      ..add(Onda.rasteira(mx - 20, chao, 0xfff4d0, raio: 80))
      ..pedras(mx - 14, 22);
    arena
      ..tremer(.4, 3)
      ..pausa = .1;
    acertar(_dano(0, 2), batida: Efeito.pancada, empurra: false);
    await espera(.2);
    for (final (dx, h) in const [
      (-22.0, 22.0),
      (20.0, 26.0),
      (-10.0, 36.0),
      (10.0, 40.0),
      (0.0, 50.0),
    ]) {
      fx
        ..add(
          Estaca(
            mx + dx,
            chao,
            Tintas.pedra,
            altura: h,
            largura: 8,
            inclina: dx * .4,
            firme: true,
            dura: .7,
          ),
        )
        ..pedras(mx + dx, 4);
      await espera(.03);
    }
    _arremate(2, batida: Efeito.pancada);
    await espera(.55);
  }

  /// Giros, um corte que levanta e a espada do clã, gigante, que cai do céu.
  Future<void> _furiaDoCla() async {
    const n = 6;
    await _girar(mx - 48, 5, n, raio: 58);
    await _gesto(Gesto.golpe2, escala: 1.5);
    acertar(_dano(4, n), forca: 1.5, empurra: false);
    unawaited(_lancar(34, dura: .4));
    await _saltar(mx - 48, 60, dura: .3);
    heroi.pose(Gesto.salto);
    await _armaDoCeu(escala: 3.4, dura: .5);
    await _cair(mx - 46);
    _arremate(n);
    await espera(.45);
  }

  /// A arma do herói, enorme e feita de luz, cai de ponta sobre o monstro.
  Future<void> _armaDoCeu({
    required double escala,
    required double dura,
  }) async {
    final imagem = await imagemDaArma(arma);
    final x = mx, alto = chao - 40;
    final ate = 1 - .12 / dura;
    fx.add(
      ArmaEspectral(
        imagem,
        (k) {
          final u = max(0.0, (k - ate + .22) / .22).clamp(0, 1).toDouble();
          return ((x, alto - 130 * (1 - u * u)), 180);
        },
        cor,
        escala: escala,
        dura: dura + .15,
      ),
    );
    som(Efeito.sino, .5, .7);
    await espera(dura - .1);
    som(Efeito.vento, 1, .6);
  }

  /// O grito derruba a montanha: blocos de gelo caem do céu.
  Future<void> _avalanche() async {
    const n = 7;
    heroi.pose(Gesto.conjura);
    som(Efeito.rugido, .6, .9);
    fx.add(Onda(heroi.position.x, chao - 34, cor[2], raio: 70, largura: 5));
    _neve(2.2, forca: 2);
    arena.tremer(.8, 1.4);
    await espera(.45);
    for (var i = 0; i < n - 1; i++) {
      final x = mx + const [-20.0, 14.0, -4.0, 22.0, -12.0, 6.0][i];
      _blocoQueCai(x, 8 + i * 1.4);
      await espera(.12);
      if (i > 0) {
        acertar(
          _dano(i - 1, n),
          dx: entre(-8, 14),
          forca: .9,
          batida: Efeito.pancada,
          empurra: false,
        );
      }
    }
    await espera(.14);
    _congelar(1);
    await _saltar(mx - 48, 70);
    await _cair(mx - 44);
    fx.add(
      Corte(
        mx - 26,
        chao - 44,
        cor,
        raio: 58,
        largura: 30,
        de: -150,
        ate: 66,
        dura: .45,
      ),
    );
    _estilhacar(70);
    _arremate(n, batida: Efeito.gelo);
    await _fileira(
      mx + 10,
      mx + 46,
      cor,
      firme: true,
      altura: 20,
      cresce: -2,
      dura: .5,
    );
    await espera(.2);
  }

  void _blocoQueCai(double x, double raio) {
    final alto = chao - 190;
    fx.add(
      Sol(
        (k) => (x - 18 * (1 - k), alto + (chao - 8 - alto) * k * k),
        cor,
        raio: raio,
        dura: .26,
        gelado: true,
      ),
    );
    Future<void> cair() async {
      await espera(.26);
      fx
        ..faiscas(x, chao - 6, 12, cor, de: -170, ate: -10, forca: 170)
        ..add(Onda.rasteira(x, chao, cor[2], raio: 26, largura: 4))
        ..poeira(x, 6, cor: cor.reversed.toList());
      som(Efeito.gelo, .3, entre(.8, 1.2));
      arena.tremer(.12, 2);
    }

    unawaited(cair());
  }

  /// A marreta abre um vulcão debaixo do monstro.
  Future<void> _erupcao() async {
    const n = 6;
    const magma = [0x7a1a0c, 0xe0601e, 0xffae3c, 0xfff2a8];
    await _saltar(mx - 54, 64);
    await _cair(mx - 50);
    som(Efeito.estrondo, 1, .8);
    final x = mx;
    fx
      ..add(Rachadura(x - 20, chao, magma, quantas: 13, alcance: 50))
      ..add(Rachadura(x + 14, chao, magma, quantas: 9, alcance: 38))
      ..add(Onda.rasteira(x - 20, chao, magma[2], raio: 90));
    arena
      ..tremer(1.4, 2)
      ..escurecer(.68, 0x2a0804)
      ..pausa = .1;
    acertar(_dano(0, n), batida: Efeito.pancada, empurra: false);
    // O chão ferve antes de estourar
    fx.add(
      Emissor(
        .55,
        .03,
        (_) => fx.chamas(x + entre(-34, 34), chao, 2, largura: 4),
      ),
    );
    som(Efeito.carga, .5, .8);
    await espera(.6);
    som(Efeito.labareda, 1, .6);
    monstro
      ..pose(Pose.ferido)
      ..treme = 2;
    final alto = arena.boss == null ? 30 : 10;
    unawaited(anima(1, (k) => monstro.position.y = chao - sin(k * pi) * alto));
    fx
      ..add(Coluna(x, chao, magma, largura: 46, dura: 1.2))
      ..add(
        Emissor(1, .025, (_) {
          fx
            ..chamas(x, chao - 6, 5, largura: 16, forca: 3.4)
            ..particula(
              Particula(
                x + entre(-8, 8),
                chao - 20,
                vx: entre(-120, 120),
                vy: -entre(180, 330),
                peso: 460,
                freio: .3,
                dura: 1.6,
                tamanho: entre(3, 6).floorToDouble(),
                cores: [magma[3], magma[2], magma[1], magma[0]],
                quica: true,
              ),
            );
        }),
      );
    for (var i = 1; i < n - 1; i++) {
      acertar(
        _dano(i, n),
        dx: entre(-6, 14),
        dy: entre(-12, 8),
        forca: 1,
        cor: magma,
        batida: Efeito.labareda,
        empurra: false,
      );
      arena.tremer(.25, 2.4);
      await espera(.22);
    }
    await espera(.14);
    monstro
      ..treme = 0
      ..position.y = chao;
    for (final dx in const [-34.0, -18.0, 0.0, 18.0, 34.0]) {
      fx.add(
        Estaca(
          x + dx,
          chao,
          magma,
          altura: 52 - dx.abs() * .8,
          largura: 10,
          dura: .8,
        ),
      );
    }
    _arremate(n, cor: magma, batida: Efeito.pancada);
    fx.add(
      Emissor(
        1,
        .04,
        (_) => fx.chamas(x + entre(-40, 40), chao, 3, largura: 4),
      ),
    );
    await espera(.7);
  }

  /// O martelo sobe girando, a tempestade se fecha, e ele volta gigante.
  Future<void> _marteloDosCeus() async {
    const n = 7;
    final v = arena.vista;
    heroi.pose(Gesto.golpe2);
    await espera(Gesto.golpe2.preparo);
    final imagem = await imagemDaArma(arma);
    final (px, py) = ponta(Gesto.golpe2, 2);
    fx.add(
      ArmaEspectral(
        imagem,
        (k) => ((px + (mx - px) * k, py - 190 * k), k * 1080),
        cor,
        escala: 1,
        dura: .5,
      ),
    );
    som(Efeito.vento, .9, .8);
    heroi.pose(Gesto.conjura);
    await espera(.4);
    fx
      ..add(
        Nuvem(
          v.center.dx,
          v.top + 12,
          Tintas.marinho,
          largura: 104,
          altura: 27,
          dura: 3.6,
          opacidade: .95,
          bolas: 15,
          atras: true,
        ),
      )
      ..add(
        Nuvem(
          mx,
          v.top + 8,
          const [0x1a1c34, 0x2f3558, 0x4d5582, 0x7a84b4],
          largura: 60,
          altura: 20,
          dura: 3.4,
          opacidade: .9,
        ),
      );
    som(Efeito.trovao, .6, .6);
    arena.focoX = mx - 20;
    await espera(.45);
    for (var i = 0; i < n - 1; i++) {
      final x = mx + const [-30.0, 24.0, -10.0, 34.0, -22.0, 8.0][i];
      _raio(x, largura: 3);
      acertar(
        _dano(i, n),
        dx: (x - mx) * .4 + 8,
        forca: 1,
        batida: Efeito.golpe,
        empurra: false,
      );
      arena
        ..tremer(.14, 2)
        ..clarao(.12, cor[3]);
      await espera(.13);
    }
    await espera(.2);
    arena
      ..escurecer(.9)
      ..zoom = 1.08;
    // Os raios seguram o martelo no alto antes da queda.
    fx.add(
      Emissor(.5, .06, (_) {
        final y = chao - 150;
        fx.add(
          Relampago(
            (mx + entre(-70, 70), v.top),
            (mx + entre(-16, 16), y),
            cor,
            largura: 1.5,
            dura: .14,
          ),
        );
      }),
    );
    await _armaDoCeu(escala: 4, dura: .75);
    arena.zoom = 1;
    fx
      ..add(Coluna(mx, chao, cor, largura: 72, dura: .8))
      ..add(Onda(mx, chao - 30, cor[2], raio: 140, largura: 16, dura: .6));
    for (var i = 0; i < 9; i++) {
      final a = -pi * (i + .5) / 9;
      fx.add(
        Relampago(
          (mx, chao - 14),
          (mx + cos(a) * entre(60, 110), chao + sin(a) * entre(50, 120)),
          cor,
          largura: 3,
          dura: entre(.3, .6),
        ),
      );
    }
    _raio(mx, largura: 9);
    _arremate(n, batida: Efeito.trovao);
    fx.faiscas(mx, chao - 20, 90, cor, de: -180, ate: 0, forca: 340, dura: 1);
    await espera(.75);
  }

  /// O uivo chama a alcateia, que morde antes do machado.
  Future<void> _fomeDeLobo() async {
    const n = 7;
    heroi.pose(Gesto.conjura);
    arena
      ..escurecer(.78, 0x180509)
      ..focoX = mx - 16;
    som(Efeito.rugido, .8, 1.25);
    fx
      ..add(Onda(heroi.position.x, chao - 40, cor[2], raio: 80, largura: 6))
      ..add(Onda(heroi.position.x, chao - 40, cor[1], raio: 54, largura: 5));
    arena.tremer(.5, 1.4);
    await espera(.45);
    monstro.treme = 1.2;
    for (var i = 0; i < 3; i++) {
      final dx = const [-14.0, 12.0, 0.0][i];
      final boca = Mandibula(
        mx + dx,
        my + const [8.0, -8.0, 0.0][i],
        cor,
        largura: 28 + i * 9,
        dura: .55 + i * .08,
      );
      fx.add(boca);
      await espera(boca.dura * Mandibula.fecha);
      acertar(
        _dano(i, n),
        dx: dx,
        forca: 1.1 + i * .2,
        batida: Efeito.mastigar,
        empurra: false,
      );
      fx.sangue(mx + dx, my, 22 + i * 10, de: -180, ate: 0, forca: 190);
      await espera(.05);
    }
    monstro.treme = 0;
    await _girar(mx - 48, 3, n, raio: 56);
    await _saltar(mx - 46, 72, dura: .3);
    await _cair(mx - 44);
    fx.add(
      Corte(
        mx - 26,
        chao - 44,
        cor,
        raio: 72,
        largura: 38,
        de: -150,
        ate: 70,
        dura: .5,
      ),
    );
    _arremate(n);
    fx.sangue(mx, my, 100, de: -180, ate: 0, forca: 250);
    som(Efeito.gosma, .7, 1.1);
    await espera(.6);
  }

  /// Três golpes no chão. No terceiro, o chão se abre e devolve o do rei.
  Future<void> _terraPartida() async {
    const n = 7;
    const terra = Tintas.pedra;
    for (var i = 0; i < 2; i++) {
      final x = heroi.position.x;
      await _saltar(x + 12, 46 + i * 16, dura: .26);
      await _cair(x + 16);
      final de = heroi.position.x + 20;
      som(Efeito.estrondo, .9, .9 - i * .1);
      arena
        ..tremer(.35, 2.6 + i)
        ..pausa = .06;
      fx
        ..add(Rachadura(de, chao, cor, quantas: 9 + i * 3, alcance: 40))
        ..add(Onda.rasteira(de, chao, cor[3], raio: 70 + i * 20))
        ..pedras(de, 14);
      await _fileira(
        de + 8,
        mx,
        terra,
        altura: 20 + i * 8,
        firme: true,
        dura: .5,
      );
      acertar(
        _dano(i, n),
        dy: 8,
        forca: 1.2,
        batida: Efeito.pancada,
        empurra: false,
      );
      await espera(.12);
    }
    arena
      ..escurecer(.9, 0x140a04)
      ..focoX = mx - 12;
    heroi.pose(Gesto.conjura);
    som(Efeito.rugido, .8, .7);
    // O ouro sobe pelas fendas
    fx.add(
      Emissor(1.1, .025, (_) {
        fx.particula(
          Particula(
            mx + entre(-56, 56),
            chao,
            vy: -entre(60, 190),
            freio: .4,
            dura: entre(.4, .9),
            tamanho: algum(const [1, 2, 2, 3]),
            cores: [cor[3], cor[2], cor[1], cor[0]],
          ),
        );
      }),
    );
    arena.tremer(1.1, 1.8);
    monstro.treme = 2;
    for (var i = 2; i < n - 1; i++) {
      final dx = const [-22.0, 20.0, -8.0, 8.0][i - 2];
      fx
        ..add(
          Estaca(
            mx + dx,
            chao,
            i.isEven ? terra : cor,
            altura: 34 + i * 5,
            largura: 11,
            inclina: dx * .4,
            firme: true,
            dura: .9,
          ),
        )
        ..pedras(mx + dx, 6);
      acertar(
        _dano(i, n),
        dx: dx * .5,
        forca: 1,
        batida: Efeito.golpe,
        empurra: false,
      );
      await espera(.17);
    }
    arena.zoom = 1.08;
    await _armaDoCeu(escala: 4, dura: .7);
    arena.zoom = 1;
    monstro.treme = 0;
    fx
      ..add(Rachadura(mx, chao, cor, quantas: 18, alcance: 76))
      ..add(Coluna(mx, chao, cor, largura: 70, dura: .8))
      ..add(Onda(mx, chao - 24, cor[3], raio: 140, largura: 15, dura: .6))
      ..pedras(mx, 34, forca: 1.5);
    _arremate(n, batida: Efeito.pancada);
    fx.faiscas(mx, chao - 20, 70, cor, de: -180, ate: 0, forca: 320, dura: 1);
    await espera(.75);
  }
}
