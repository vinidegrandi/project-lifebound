part of '../especiais.dart';

extension _DoSamurai on Especial {
  /// Guarda a katana. O corte só aparece no clique da bainha.
  Future<void> _embainhar({double calma = .3}) async {
    heroi.pose(Gesto.conjura);
    await espera(Gesto.conjura.tempo * 2 + calma);
    final (x, y) = ponta(Gesto.conjura, 2);
    fx.add(Estrela(x, y, 0xffffff, raio: 9, dura: .14));
    som(Efeito.faca, .7, 1.5);
    som(Efeito.sino, .3, 1.8);
  }

  /// O brilho na lâmina, no instante antes do saque.
  Future<void> _fio([double pausa = .16]) async {
    final (x, y) = ponta(Gesto.carrega);
    fx.add(Estrela(x, y, cor[3], raio: 15, dura: .2));
    som(Efeito.sino, .4, 1.5);
    await espera(pausa);
  }

  /// Passa pelo monstro, que nem percebe que foi cortado.
  Future<void> _saqueVeloz() async {
    heroi.pose(Gesto.carrega);
    await _fio(.22);
    monstro.congelado = true;
    await _atravessar(dura: .06);
    await _embainhar();
    monstro.congelado = false;
    fx.add(Risco(mx, my, -20, cor, comprimento: 66, largura: 7, dura: .42));
    _arremate(1);
    await espera(.35);
  }

  /// Três golpes de madeira, contados em voz alta.
  Future<void> _licaoDoMestre() async {
    const n = 3;
    void conta(String numero, double dx) => arena.numero(
      numero,
      mx + dx,
      my - 62,
      0xffdf83,
      tamanho: 22,
      fixo: true,
    );
    await investir(mx - 46);
    await _gesto(Gesto.golpe1);
    acertar(_dano(0, n), dy: -18, batida: Efeito.madeira, empurra: false);
    som(Efeito.pancada, .5, 1.3);
    conta('Um!', -78);
    await espera(.3);
    await _gesto(Gesto.golpe2);
    acertar(_dano(1, n), dy: 2, batida: Efeito.madeira, empurra: false);
    som(Efeito.pancada, .5, 1.3);
    conta('Dois!', -42);
    await espera(.34);
    heroi.pose(Gesto.carrega);
    await _fio(.2);
    await _atravessar(dy: 8, dura: .07);
    conta('Três!', 0);
    _arremate(n, dy: 8, batida: Efeito.pancada);
    heroi.pose(Gesto.conjura);
    // Estrelinhas de tontura
    final (x, y) = (mx, chao - monstro.alturaBarra + 3);
    fx.add(
      Emissor(.7, .05, (i) {
        for (final f in const [0.0, 2.1, 4.2]) {
          final a = i * .5 + f;
          fx.particula(
            Particula(
              x + cos(a) * 17,
              y + sin(a) * 4,
              dura: .09,
              tamanho: 3,
              cores: const [0xffdf83],
            ),
          );
        }
      }),
    );
    await espera(.75);
  }

  /// A naginata vira hélice, e o vento dela levanta o monstro.
  Future<void> _moinhoDeVento() async {
    const n = 6;
    heroi.pose(Gesto.giro);
    final de = heroi.position.x;
    fx.add(
      Roda(() => (heroi.position.x + 12, chao - 34), cor, raio: 38, dura: 1.05),
    );
    fx.add(
      Emissor(1, .13, (_) {
        som(Efeito.vento, .5, 1.2);
        fx.poeira(heroi.position.x + 10, 4);
      }),
    );
    await espera(.25);
    await anima(.32, (k) => heroi.position.x = de + (mx - 48 - de) * k);
    for (var i = 0; i < 3; i++) {
      acertar(_dano(i, n), forca: .8, dy: 8.0 - i * 9, empurra: false);
      await espera(.13);
    }
    fx.add(Redemoinho(mx, chao, Tintas.prata, dura: 1.25));
    som(Efeito.vento, 1, .6);
    heroi.pose(Gesto.golpe2);
    unawaited(_lancar(56, dura: .95));
    await espera(.24);
    for (var i = 3; i < n - 1; i++) {
      acertar(_dano(i, n), forca: .8, empurra: false);
      await espera(.16);
    }
    await _saltar(mx - 44, 78, dura: .28);
    await _cair(mx - 42);
    fx.add(
      Corte(
        mx - 30,
        chao - 46,
        cor,
        raio: 66,
        largura: 28,
        de: -150,
        ate: 70,
        dura: .45,
      ),
    );
    _arremate(n);
    await espera(.35);
  }

  /// Dois cortes, o terceiro de passagem, e a ferida se abre em flor.
  Future<void> _lirioVermelho() async {
    const n = 4;
    await investir(mx - 46);
    for (final (i, g) in const [Gesto.golpe2, Gesto.golpe1].indexed) {
      await _gesto(g, escala: 1.15);
      acertar(_dano(i, n), dy: i == 0 ? -8 : 4);
      fx.sangue(mx - 8, my, 14);
      await espera(.16);
    }
    heroi.pose(Gesto.carrega);
    await _fio(.12);
    await _atravessar(dy: 4);
    acertar(_dano(2, n), dy: 2, empurra: false);
    await _embainhar(calma: .18);
    const lirio = [0x560a1c, 0xb01630, 0xf04858, 0xff9a90];
    fx.add(
      Flor(mx, my - 2, lirio, raio: 46, petalas: 9, fina: true, dura: 1.15),
    );
    _arremate(n);
    fx
      ..sangue(mx, my, 70, de: -180, ate: 0, forca: 210)
      ..petalas(mx, my - 10, 26, lirio, largura: 20, forca: 90);
    som(Efeito.gosma, .5, 1.4);
    await espera(.7);
  }

  /// Neva em silêncio. Quando o floco toca o chão, o corte já aconteceu.
  Future<void> _primeiraNeve() async {
    const azul = 0x0b1730;
    final v = arena.vista;
    arena
      ..escurecer(.66, azul)
      ..focoX = mx - 20;
    fx.add(
      Emissor(3.4, .03, (_) {
        fx.particula(
          Particula(
            entre(v.left - 10, v.right + 10),
            v.top + entre(0, 90),
            vx: entre(-8, 8),
            vy: entre(26, 48),
            freio: 0,
            dura: entre(1.6, 3),
            tamanho: algum(const [1, 1, 2, 2]),
            cores: [cor[3], cor[3], cor[2]],
            balanca: entre(8, 22),
          ),
        );
      }),
    );
    heroi.pose(Gesto.carrega);
    // O primeiro floco, maior, desce entre os dois.
    final meio = (heroi.position.x + mx) / 2;
    await anima(.95, (k) {
      final (x, y) = (meio + sin(k * 7) * 5, chao - 80 + 78 * k);
      for (final (dx, dy, l) in const [
        (-3.0, 0.0, 7), (0.0, -3.0, 1), (0.0, -2.0, 1), (0.0, -1.0, 3), //
        (0.0, 1.0, 3), (0.0, 2.0, 1), (0.0, 3.0, 1),
        (-2.0, -2.0, 1), (2.0, -2.0, 1), (-2.0, 2.0, 1), (2.0, 2.0, 1),
      ]) {
        for (var i = 0; i < l; i++) {
          fx.particula(
            Particula(
              x + dx + (l == 3 ? i - 1 : i),
              y + dy,
              dura: .02,
              cores: const [0xffffff],
            ),
          );
        }
      }
    });
    fx.add(Onda.rasteira(meio, chao, cor[3], raio: 30, largura: 3));
    await _fio(.1);
    monstro.congelado = true;
    arena.clarao(.5, cor[3]);
    som(Efeito.vento, .8, 1.6);
    heroi
      ..position.x = mx + 36
      ..pose(Gesto.golpe3);
    fx.add(Risco(mx, my + 2, -3, cor, comprimento: 130, largura: 3, dura: .9));
    await espera(.3);
    await _embainhar(calma: .12);
    _congelar(.8);
    acertar(_dano(0, 2), batida: Efeito.gelo, empurra: false);
    await espera(.6);
    // O bloco se parte na linha do corte.
    for (final (dy, a) in const [(-6.0, -24.0), (6.0, -20.0)]) {
      fx.add(
        Risco(mx, my + dy, a, cor, comprimento: 78, largura: 6, dura: .45),
      );
    }
    _estilhacar(84);
    _arremate(2, batida: Efeito.gelo);
    await espera(.5);
  }

  /// O corte que sobe solta o dragão, que se enrola no monstro e mergulha.
  Future<void> _dragaoAscendente() async {
    const n = 6;
    const dura = 1.75, chegada = .82;
    await investir(mx - 52);
    await _gesto(Gesto.golpe2, escala: 1.25);
    acertar(_dano(0, n), dy: 4, batida: Efeito.labareda, empurra: false);
    final x = mx, x0 = heroi.position.x + 26;
    // Três voltas para cima e, do alto, a queda sobre o monstro.
    (double, double) voo(double f) {
      if (f < .12) {
        final u = f / .12;
        return (x0 + (x + 34 - x0) * u, chao - 6 - 6 * u);
      }
      if (f < .8) {
        final u = (f - .12) / .68, a = u * 5 * pi;
        final r = 34 - 8 * u;
        return (x + cos(a) * r, chao - 12 - u * 96 + sin(a) * 7);
      }
      final u = (f - .8) / .2;
      return (x - 26 + 26 * u, chao - 108 - sin(u * pi) * 26 + 84 * u * u);
    }

    som(Efeito.rugido, .8, .75);
    som(Efeito.labareda, .8, .7);
    arena
      ..focoX = x - 8
      ..tremer(1.2, 1);
    fx.add(Dragao(voo, cor, grossura: 6, dura: dura, chegada: chegada));
    monstro.treme = 1.2;
    for (var i = 1; i < n - 1; i++) {
      await espera(.24);
      acertar(
        _dano(i, n),
        dx: i.isEven ? 10 : -6,
        dy: 16.0 - i * 9,
        forca: .9,
        batida: Efeito.labareda,
        empurra: false,
      );
    }
    heroi.pose(Gesto.conjura);
    await espera(dura * chegada - .24 * (n - 2));
    monstro.treme = 0;
    fx.add(Coluna(x, chao, cor, largura: 42, dura: .6));
    for (final (dx, h) in const [
      (-26.0, 26.0),
      (-13.0, 42.0),
      (0.0, 60.0),
      (13.0, 44.0),
      (26.0, 28.0),
    ]) {
      fx.add(Estaca(x + dx, chao, cor, altura: h, largura: 9, dura: .7));
    }
    som(Efeito.labareda, 1, .8);
    _arremate(n, batida: Efeito.labareda);
    fx
      ..chamas(x, chao - 4, 60, largura: 32, forca: 1.8)
      ..add(Emissor(.7, .04, (_) => fx.chamas(x, chao - 2, 4, largura: 28)));
    await espera(.55);
  }

  /// A procissão de demônios sai da lâmina e atravessa o monstro.
  Future<void> _cemDemonios() async {
    const n = 9;
    const rubro = [0x4a0a1a, 0x9c1a30, 0xe05050, 0xffb0a0];
    final v = arena.vista;
    arena
      ..escurecer(.88, 0x0a0416)
      ..focoX = mx - 24;
    som(Efeito.fantasma, .6, .55);
    // Fogo-fátuo pelo chão
    fx.add(
      Emissor(3.6, .05, (i) {
        final x = v.left + (i * 37 % 100) / 100 * v.width;
        fx.chamas(x, chao - 2, 2, largura: 2, forca: .5, cor: cor);
      }),
    );
    await espera(.35);
    await _gesto(Gesto.golpe3, escala: 1.2);
    for (var i = 0; i < n - 1; i++) {
      final y0 =
          chao - const [70.0, 28.0, 52.0, 88.0, 34.0, 64.0, 44.0, 78.0][i];
      final x0 = v.left - 24, x1 = v.right + 26, fase = i * 1.7;
      fx.add(
        Oni(
          (k) => (
            x0 + (x1 - x0) * k,
            y0 +
                (my - y0) * sin(min(1, k * 1.45) * pi / 2) +
                sin(k * 9 + fase) * 5,
          ),
          i.isEven ? cor : rubro,
          escala: i % 3 == 2 ? 2 : 1.5,
          dura: .72,
        ),
      );
      unawaited(
        espera(.44).then((_) {
          acertar(
            _dano(i, n),
            dy: (y0 - my) * .3,
            cor: i.isEven ? cor : rubro,
            batida: i.isEven ? Efeito.corte : Efeito.mastigar,
            empurra: false,
          );
        }),
      );
      if (i % 2 == 0) som(Efeito.fantasma, .35, entre(.7, 1.1));
      await espera(.17);
    }
    heroi.pose(Gesto.conjura);
    await espera(.5);
    // O maior deles se ergue atrás do monstro.
    final x = mx;
    fx.add(
      Oni(
        (k) => (x, chao - 62 - 10 * min(1, k * 3) + 18 * max(0, k * 4 - 3)),
        rubro,
        escala: 8,
        paraTras: true,
        dura: 1.5,
        atras: true,
      ),
    );
    som(Efeito.rugido, .9, .5);
    arena
      ..tremer(.9, 1.6)
      ..zoom = 1.12;
    monstro.treme = 1.6;
    heroi.pose(Gesto.carrega);
    await espera(.75);
    await _fio(.18);
    monstro.treme = 0;
    await _atravessar(dura: .06);
    await _embainhar(calma: .06);
    for (final a in const [-34.0, 34.0, -4.0]) {
      fx.add(Risco(mx, my, a, cor, comprimento: 92, largura: 8, dura: .5));
    }
    fx.add(Onda(mx, my, rubro[2], raio: 100, largura: 10, dura: .5));
    arena.zoom = 1;
    _arremate(n);
    await _roubarAlmas(8);
  }

  /// Debaixo da cerejeira, tudo para até a última pétala cair.
  Future<void> _ultimaPrimavera() async {
    const n = 14;
    final v = arena.vista;
    arena
      ..escurecer(.72, 0x1a0a20)
      ..focoX = mx - 24;
    final arvore = ArvoreEmFlor(
      (heroi.position.x + mx) / 2 + 4,
      chao + 1,
      cor,
      altura: min(118, chao - v.top - 10),
      dura: 6.4,
    );
    fx.add(arvore);
    som(Efeito.vento, .5, .5);
    som(Efeito.sino, .4, .6);
    heroi.pose(Gesto.carrega);
    await espera(1);
    // Uma pétala desce, e o tempo anda mais devagar com ela.
    final meio = (heroi.position.x + mx) / 2;
    arena.zoom = 1.12;
    await anima(.8, (k) {
      final x = meio + sin(k * 8) * 7, y = chao - 72 + 72 * k;
      for (final (dx, c) in [(0.0, cor[3]), (2.0, cor[2])]) {
        fx.particula(
          Particula(x + dx, y + dx * .5, dura: .06, tamanho: 3, cores: [c]),
        );
      }
    });
    fx.add(Onda.rasteira(meio, chao, cor[3], raio: 34, largura: 3));
    await _fio(.14);
    arena
      ..clarao(.45, cor[3])
      ..zoom = 1.2
      ..focoX = mx;
    await _atravessar(dura: .05);
    heroi.visivel = false;
    monstro
      ..pose(Pose.ferido)
      ..treme = 1.2;
    for (var i = 0; i < n - 1; i++) {
      final x = mx + entre(-14, 14), y = my + entre(-18, 16);
      fx
        ..add(
          Risco(
            x,
            y,
            i * 137.0 + entre(-16, 16),
            cor,
            comprimento: entre(40, 70),
            largura: entre(3, 5.5),
            dura: .26,
          ),
        )
        ..petalas(x, y, 6, cor, largura: 6, forca: 110);
      final d = _dano(i, n);
      monstro
        ..vida = max(1, monstro.vida - tira(d))
        ..piscar(Color(cor[2] | 0xFF000000), .03);
      if (d > 0) arena.numero('$d', x, y - 8, cor[2], tamanho: 13);
      som(i.isEven ? Efeito.corte : Efeito.faca, .42, entre(1.2, 1.8));
      arena.tremer(.06, 1.2);
      await espera(.062);
    }
    monstro
      ..treme = 0
      ..congelado = true;
    heroi
      ..position.x = mx + 36
      ..deCostas = false
      ..visivel = true;
    arena
      ..zoom = 1.1
      ..focoX = mx + 4;
    await _embainhar(calma: .5);
    monstro.congelado = false;
    // As flores caem todas de uma vez, e as pétalas ficam vermelhas.
    arvore.despida = true;
    fx
      ..add(Flor(mx, my, cor, raio: 58, dura: 1.2))
      ..add(Onda(mx, my, cor[2], raio: 120, largura: 11, dura: .6));
    arena.zoom = 1;
    _arremate(n);
    fx
      ..petalas(mx, my, 70, cor, largura: 20, forca: 240)
      ..petalas(mx, my, 40, Tintas.sangue, largura: 20, forca: 200)
      ..sangue(mx, my, 90, de: -180, ate: 0, forca: 240)
      ..add(
        Emissor(1, .03, (_) {
          fx.petalas(
            v.center.dx,
            v.top + 10,
            1,
            Tintas.sangue,
            largura: v.width / 2,
          );
        }),
      );
    som(Efeito.gosma, .5, 1.3);
    await espera(1);
  }

  /// Corta de longe. O vento leva o fio até o monstro.
  Future<void> _corteDoVento() async {
    const n = 5;
    const vento = Tintas.prata;
    for (var i = 0; i < 3; i++) {
      final g = i.isEven ? Gesto.golpe2 : Gesto.golpe1;
      await _gesto(g, escala: 1.1);
      final de = heroi.position.x + 30, y = my + const [4.0, -10.0, 8.0][i];
      // A lâmina de ar, que cresce no caminho
      unawaited(
        anima(.2, (k) {
          fx.add(
            Corte(
              de + (mx - 12 - de) * k,
              y,
              vento,
              raio: 16 + 14 * k,
              largura: 7,
              de: -70,
              ate: 70,
              dura: .1,
            ),
          );
        }),
      );
      som(Efeito.vento, .7, 1.5 - i * .1);
      await espera(.2);
      acertar(_dano(i, n), dy: y - my, forca: .9, empurra: false);
      fx.poeira(mx, 6);
      await espera(.06);
    }
    fx.add(Redemoinho(mx, chao, vento, dura: 1.1));
    som(Efeito.vento, 1, .6);
    monstro.treme = 1.2;
    heroi.pose(Gesto.carrega);
    await _fio(.4);
    monstro.treme = 0;
    await _atravessar(dy: -4, dura: .06);
    acertar(_dano(3, n), dy: -4, empurra: false);
    await _embainhar(calma: .22);
    for (final a in const [-24.0, 12.0]) {
      fx.add(Risco(mx, my, a, vento, comprimento: 92, largura: 6, dura: .45));
    }
    fx.add(Onda(mx, my, vento[3], raio: 70, largura: 7));
    _arremate(n);
    await espera(.45);
  }

  /// Some numa nuvem de penas pretas. Os corvos cortam antes dele.
  Future<void> _revoada() async {
    const n = 8;
    const penas = [0x100e18, 0x1f1b2c, 0x353047, 0x6a6290];
    final v = arena.vista;
    arena
      ..escurecer(.74, 0x200812)
      ..focoX = mx - 10;
    heroi.pose(Gesto.carrega);
    fx.petalas(heroi.position.x, chao - 30, 50, penas, forca: 160);
    som(Efeito.fantasma, .7, 1.3);
    await espera(.3);
    heroi.visivel = false;
    fx.add(
      Emissor(1.5, .03, (_) {
        fx.petalas(
          v.center.dx,
          v.top + 20,
          2,
          penas,
          largura: v.width / 2,
          forca: 30,
        );
      }),
    );
    for (var i = 0; i < n - 2; i++) {
      final esquerda = i.isEven;
      final dy = const [-14.0, 6.0, -4.0, 12.0, -10.0, 2.0][i];
      fx.add(
        Fenix(
          (mx + (esquerda ? -90 : 90), my + dy - 50),
          (mx + (esquerda ? 70 : -70), my + dy + 24),
          const [0x100e18, 0x1f1b2c, 0x57506e, 0xe04048],
          tamanho: .55,
          dura: .26,
        ),
      );
      await espera(.12);
      fx
        ..add(
          Risco(
            mx,
            my + dy,
            esquerda ? 26 : 154,
            cor,
            comprimento: 54,
            largura: 4.5,
          ),
        )
        ..sangue(mx, my + dy, 12, de: -170, ate: -10, forca: 160);
      acertar(_dano(i, n), dy: dy, forca: .9, empurra: false);
      som(Efeito.vento, .4, 1.5);
      await espera(.06);
    }
    _aparecer(mx - 46);
    heroi.pose(Gesto.carrega);
    await _fio(.26);
    await _atravessar(dy: 2, dura: .06);
    acertar(_dano(n - 2, n), dy: 2, empurra: false);
    await _embainhar(calma: .26);
    fx.add(Risco(mx, my, -18, cor, comprimento: 120, largura: 9, dura: .5));
    _arremate(n);
    fx
      ..petalas(mx, my, 60, penas, largura: 20, forca: 220)
      ..sangue(mx, my, 90, de: -180, ate: 0, forca: 240);
    som(Efeito.gosma, .5, 1.3);
    await espera(.65);
  }
}
