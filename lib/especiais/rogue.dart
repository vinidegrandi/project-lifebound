part of '../especiais.dart';

extension _DoRogue on Especial {
  /// Some, reaparece colado no monstro e deixa o veneno.
  Future<void> _beijoVenenoso() async {
    _sumir();
    await espera(.22);
    _aparecer(mx - 36);
    await _gesto(Gesto.golpe1, escala: 1.3);
    acertar(_dano(0, 2), forca: 1.1);
    await espera(.12);
    await _gesto(Gesto.golpe3, escala: 1.4);
    _nuvemDeVeneno();
    _arremate(2, batida: Efeito.gosma);
    await espera(.35);
  }

  void _nuvemDeVeneno() {
    fx
      ..add(
        Nuvem(
          mx,
          my + 4,
          cor,
          largura: 24 + nivel * 7,
          altura: 16 + nivel * 3,
          dura: 1.5 + nivel * .3,
          opacidade: .42,
        ),
      )
      ..add(
        Emissor(
          1 + nivel * .3,
          .06,
          (_) => fx.bolhas(
            mx,
            my + 10,
            1 + nivel ~/ 2,
            cor,
            largura: 18 + nivel * 5,
          ),
        ),
      );
    som(Efeito.gosma, .7, .9);
    monstro.tinta = Color(cor[1] | 0xFF000000).withValues(alpha: .35);
  }

  Future<void> _pelasCostas() async {
    _sumir();
    await espera(.32);
    _aparecer(mx + 36, deCostas: true);
    heroi.pose(Gesto.golpe3);
    fx.add(Estrela(mx + 26, chao - 52, 0xffffff, raio: 12, dura: .16));
    som(Efeito.sino, .4, 1.4);
    await espera(Gesto.golpe3.preparo);
    fx
      ..add(Risco(mx, my, 200, cor, comprimento: 46, largura: 6, dura: .34))
      ..add(
        Corte(
          mx + 28,
          chao - 34,
          cor,
          raio: 40,
          largura: 15,
          de: -20,
          ate: -240,
        ),
      );
    _nuvemDeVeneno();
    _arremate(1);
    await espera(.3);
  }

  /// Atravessa duas vezes. A marca em X abre só depois.
  Future<void> _marcaDoCacador() async {
    const n = 3;
    await _atravessar(dy: -8);
    acertar(_dano(0, n), dy: -6, empurra: false);
    await espera(.14);
    await _atravessar(dy: 8);
    acertar(_dano(1, n), dy: 6, empurra: false);
    heroi
      ..deCostas = true
      ..pose(Gesto.conjura);
    await espera(.34);
    for (final a in const [-38.0, 38.0]) {
      fx.add(Risco(mx, my, a, cor, comprimento: 44, largura: 6, dura: .4));
    }
    _arremate(n);
    fx.sangue(mx, my, 70, de: -180, ate: 0, forca: 200);
    som(Efeito.gosma, .5, 1.4);
    await espera(.3);
    heroi.deCostas = false;
  }

  /// Uma saraivada de estocadas e a última, perfeita.
  Future<void> _estocadaPerfeita() async {
    const n = 7;
    await investir(mx - 44);
    for (var i = 0; i < n - 1; i++) {
      heroi.pose(Gesto.golpe1);
      heroi.position.x = mx - 44 + entre(-3, 3);
      final y = my + const [0.0, -12.0, 8.0, -5.0, 12.0, -16.0][i];
      fx.add(Estocada(mx - 40, y, cor, comprimento: 46, largura: 4, dura: .18));
      som(Efeito.vento, .4, 1.6);
      await espera(.02);
      acertar(_dano(i, n), dy: y - my, forca: .6, empurra: false);
      await espera(.05);
    }
    heroi.pose(Gesto.carrega);
    final p = ponta(Gesto.carrega);
    fx.add(Estrela(p.$1, p.$2, 0xffffff, raio: 15, dura: .24));
    som(Efeito.sino, .6);
    await espera(.26);
    heroi.pose(Gesto.golpe1);
    await espera(.05);
    fx.add(Estocada(mx - 46, my, cor, comprimento: 96, largura: 13, dura: .4));
    for (var i = 0; i < 3; i++) {
      fx.add(
        Onda(
          mx - 10 + i * 16,
          my,
          cor[3 - i],
          raio: 24 - i * 4,
          achata: 1.6,
          largura: 4,
          dura: .24 + i * .06,
        ),
      );
    }
    _nuvemDeVeneno();
    _arremate(n);
    await espera(.35);
  }

  /// O veneno vira serpente e morde antes da lâmina.
  Future<void> _boteDaVibora() async {
    heroi.pose(Gesto.golpe1);
    final de = ponta(Gesto.golpe1, 2);
    som(Efeito.gosma, .6, .7);
    // Ondula pelo ar e desce sobre a cabeça do monstro.
    final (x1, y1) = (mx - 4, my - 12);
    fx.add(
      Serpente(
        (f) => (
          de.$1 + (x1 - de.$1) * f,
          de.$2 +
              (y1 - de.$2) * f -
              sin(f * pi) * 38 +
              sin(f * 13) * 9 * (1 - f),
        ),
        cor,
        grossura: 5,
        corpo: .7,
        chegada: .5,
        dura: .95,
      ),
    );
    await espera(.48);
    acertar(_dano(0, 3), dy: -10, forca: 1.3, batida: Efeito.mastigar);
    _nuvemDeVeneno();
    await espera(.3);
    await _atravessar();
    acertar(_dano(1, 3), empurra: false);
    await espera(.16);
    heroi
      ..deCostas = true
      ..pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    fx.add(
      Corte(
        mx + 30,
        chao - 34,
        cor,
        raio: 50,
        largura: 20,
        de: -20,
        ate: -240,
        dura: .4,
      ),
    );
    _arremate(3, batida: Efeito.gosma);
    fx.bolhas(mx, my, 22, cor, largura: 30);
    await espera(.4);
    heroi.deCostas = false;
  }

  /// Presas de gelo se fecham sobre o monstro, e o herói as parte.
  Future<void> _mordidaDoInverno() async {
    heroi.pose(Gesto.golpe2);
    _neve(1.4);
    som(Efeito.gelo, .6, .8);
    final boca = Mandibula(mx, my, cor, largura: 32, dura: 1, olhos: false);
    fx.add(boca);
    await espera(boca.dura * Mandibula.fecha);
    acertar(_dano(0, 3), forca: 1.5, batida: Efeito.gelo, empurra: false);
    _congelar(.9);
    await espera(.42);
    await _atravessar(dy: -8);
    acertar(_dano(1, 3), dy: -8, empurra: false);
    await espera(.1);
    await _atravessar(dy: 8);
    heroi.pose(Gesto.conjura);
    await espera(.2);
    _estilhacar(60);
    _arremate(3, batida: Efeito.gelo);
    await espera(.35);
    heroi.deCostas = false;
  }

  /// Sob a lua vermelha, foices vêm de todos os lados.
  Future<void> _colheitaRubra() async {
    const n = 6;
    final v = arena.vista;
    arena.escurecer(.72, 0x1c0410);
    fx.add(
      Lua(
        mx - 26,
        max(v.top + 34, chao - 118),
        const [0x2a0610, 0x7a1024, 0xc02438, 0xe85050],
        raio: 32,
        fase: 1,
        dura: 3.2,
      ),
    );
    som(Efeito.fantasma, .5, .6);
    await espera(.35);
    _sumir();
    arena.focoX = mx;
    await espera(.2);
    for (var i = 0; i < n - 1; i++) {
      final esquerda = i.isEven;
      _aparecer(mx + (esquerda ? -40 : 40), deCostas: !esquerda);
      heroi.pose(Gesto.golpe2);
      fx
        ..add(
          Corte(
            mx + (esquerda ? -14 : 14),
            my + const [4.0, -6.0, 10.0, -10.0, 0.0][i],
            cor,
            raio: 48,
            largura: 22,
            de: esquerda ? -140 : -40,
            ate: esquerda ? 60 : -240,
            dura: .32,
          ),
        )
        ..sangue(
          mx,
          my,
          16,
          de: esquerda ? -70 : -180,
          ate: esquerda ? 10 : -110,
          forca: 170,
        );
      som(Efeito.corte, .7, 1.1 + i * .06);
      acertar(_dano(i, n), forca: 1.1, empurra: false, dy: entre(-10, 10));
      await espera(.15);
      heroi.visivel = false;
    }
    await espera(.22);
    _aparecer(mx - 46);
    heroi.pose(Gesto.golpe3);
    som(Efeito.sino, .5, .7);
    await espera(Gesto.golpe3.preparo + .1);
    fx.add(
      Corte(
        mx - 20,
        my - 4,
        cor,
        raio: 86,
        largura: 50,
        de: -160,
        ate: 74,
        dura: .62,
      ),
    );
    _arremate(n);
    fx.sangue(mx, my, 130, de: -180, ate: 0, forca: 260);
    som(Efeito.gosma, .7, 1.2);
    // Chuva vermelha
    fx.add(
      Emissor(1, .02, (_) {
        fx.particula(
          Particula(
            entre(v.left, v.right),
            v.top,
            vy: entre(200, 300),
            freio: 0,
            dura: 1.6,
            cores: [cor[2]],
            risca: true,
            mancha: true,
          ),
        );
      }),
    );
    await espera(.7);
  }

  /// Tudo escurece. Só se veem os cortes, que estouram juntos no fim.
  Future<void> _milSussurros() async {
    const n = 15;
    arena.escurecer(.93, 0x05030c);
    fx.add(
      Lua(
        mx - 50,
        chao - 112,
        const [0x1c1038, 0x6a33b8, 0xcfb0f4, 0xf4e8ff],
        raio: 20,
        fase: .16,
        dura: 3.4,
      ),
    );
    await espera(.25);
    await _atravessar();
    heroi.visivel = false;
    monstro
      ..pose(Pose.ferido)
      ..treme = 1.4;
    arena
      ..focoX = mx
      ..zoom = 1.24;
    for (var i = 0; i < n - 1; i++) {
      final a = i * 137.0 + entre(-18, 18);
      final x = mx + entre(-16, 14), y = my + entre(-18, 18);
      final c = i % 3 == 2
          ? const [0x43206a, 0xd6507c, 0xff9ac0, 0xffffff]
          : cor;
      fx
        ..add(
          Risco(
            x,
            y,
            a,
            c,
            comprimento: entre(44, 74),
            largura: entre(3, 5.5),
            dura: .24,
          ),
        )
        ..faiscas(x, y, 5, c, forca: 170, dura: .35);
      final d = _dano(i, n);
      monstro
        ..vida = max(1, monstro.vida - tira(d))
        ..piscar(Color(c[2] | 0xFF000000), .03);
      if (d > 0) arena.numero('$d', x, y - 8, c[2], tamanho: 13);
      som(i.isEven ? Efeito.corte : Efeito.faca, .45, entre(1.1, 1.7));
      arena.tremer(.06, 1.4);
      // A silhueta do rogue pisca entre um corte e outro
      if (i % 3 == 0) {
        _aparecerSombra(mx + (i.isEven ? 34 : -34), i.isOdd);
      }
      await espera(.058);
    }
    monstro.treme = 0;
    heroi.visivel = false;
    await espera(.12);
    heroi
      ..position.x = mx + 44
      ..deCostas = false
      ..visivel = true
      ..pose(Gesto.conjura);
    arena.zoom = 1.3;
    await espera(.42);
    som(Efeito.sino, .7);
    fx.add(Estrela(mx + 62, chao - 32, 0xffffff, raio: 12, dura: .2));
    await espera(.2);
    for (var i = 0; i < 9; i++) {
      fx.add(
        Risco(
          mx,
          my,
          i * 20.0 + entre(-5, 5),
          cor,
          comprimento: entre(70, 112),
          largura: entre(5, 9),
          dura: entre(.4, .65),
        ),
      );
    }
    fx
      ..add(Onda(mx, my, cor[2], raio: 110, largura: 11, dura: .55))
      ..faiscas(mx, my, 90, cor, forca: 330, dura: .9);
    arena.zoom = 1;
    _arremate(n);
    await _roubarAlmas(6);
  }

  void _aparecerSombra(double x, bool deCostas) {
    heroi
      ..position.x = x
      ..deCostas = deCostas
      ..visivel = true
      ..pose(Gesto.golpe2)
      ..piscar(Color(cor[1] | 0xFF000000), .2);
  }

  /// Estica a teia de ponta a ponta, prende o monstro nela e desce no meio.
  Future<void> _teiaDaViuva() async {
    const n = 8;
    const seda = [0x56506e, 0x9a8fb8, 0xe2e4ec, 0xffffff];
    arena
      ..escurecer(.88, 0x07120a)
      ..focoX = mx
      ..zoom = 1.1;
    await espera(.15);
    // Cada passagem deixa um fio
    for (var i = 0; i < 4; i++) {
      await _atravessar(dy: const [-14.0, 10.0, -4.0, 16.0][i], dura: .06);
      fx.add(
        Risco(
          mx,
          my,
          i * 45.0,
          seda,
          comprimento: 74,
          largura: 1.6,
          dura: 2.6 - i * .15,
        ),
      );
      acertar(_dano(i, n), forca: .7, empurra: false, batida: Efeito.faca);
      await espera(.07);
    }
    heroi.visivel = false;
    monstro
      ..pose(Pose.ferido)
      ..treme = 1.2;
    for (final r in const [20.0, 38.0, 56.0]) {
      fx.add(Mira(mx, my, seda, raio: r, dura: 1.3));
      som(Efeito.corda, .5, 1.6 - r * .01);
      await espera(.08);
    }
    // A viúva escolhe onde morder
    for (var i = 4; i < n - 1; i++) {
      final atras = i.isOdd;
      _aparecer(mx + (atras ? 36 : -36), deCostas: atras);
      heroi.pose(Gesto.golpe1);
      final dy = const [-16.0, 12.0, 0.0][i - 4];
      fx.add(Estrela(mx, my + dy, cor[3], raio: 12));
      acertar(
        _dano(i, n),
        dy: dy,
        forca: .9,
        empurra: false,
        batida: Efeito.mastigar,
      );
      fx.bolhas(mx, my + dy, 8, cor);
      await espera(.15);
      heroi.visivel = false;
    }
    await espera(.2);
    // Desce do teto pelo próprio fio
    final v = arena.vista;
    heroi
      ..deCostas = false
      ..position.x = mx - 10
      ..position.y = max(v.top + 40, chao - 150)
      ..visivel = true
      ..pose(Gesto.queda);
    fx.add(Grilhao((mx - 10, v.top), (mx - 10, chao - 60), seda, dura: .6));
    som(Efeito.vento, .8, .8);
    await espera(.22);
    arena.zoom = 1;
    monstro.treme = 0;
    await _cair(mx - 34, dura: .13);
    _nuvemDeVeneno();
    for (var i = 0; i < 8; i++) {
      fx.add(
        Risco(
          mx,
          my,
          i * 22.5,
          i.isEven ? cor : seda,
          comprimento: entre(80, 110),
          largura: entre(3, 6),
          dura: entre(.4, .6),
        ),
      );
    }
    fx.add(Coluna(mx, chao, cor, largura: 46, dura: .6));
    _arremate(n, batida: Efeito.gosma);
    fx.bolhas(mx, my, 40, cor, largura: 40);
    await espera(.6);
  }
}
