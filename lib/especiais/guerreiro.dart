part of '../especiais.dart';

extension _DoGuerreiro on Especial {
  /// Salta diante da lua crescente e desce com um corte do mesmo formato.
  Future<void> _luaCrescente() async {
    const luar = [0x4b5f86, 0x9fc4e8, 0xfff0c0, 0xfffbe8];
    final x = mx - 44, alto = chao - 72;
    fx.add(Lua(x + 4, alto - 26, luar, raio: 34, dura: 1.35));
    arena
      ..escurecer(.55)
      ..focoX = x + 20;
    som(Efeito.sino, .3, .8);
    await _saltar(x, 72);
    arena.ritmo = arena.calma ? 1 : .25;
    fx.add(Estrela(x - 22, alto - 64, 0xffffff, raio: 16, dura: .1));
    await espera(.1);
    arena.ritmo = 1;
    await _cair(mx - 34);
    fx.add(
      Corte(
        mx - 30,
        chao - 46,
        luar,
        raio: 62,
        largura: 34,
        de: -140,
        ate: 64,
        dura: .5,
      ),
    );
    _arremate(1, cor: luar);
    await espera(.35);
  }

  Future<void> _quebraElmo() async {
    await investir(mx - 44);
    await _gesto(Gesto.golpe1);
    acertar(_dano(0, 2), batida: Efeito.pancada);
    await espera(.16);
    await _saltar(mx - 40, 42, dura: .28);
    await _cair(mx - 36);
    final x = mx - 2, y = chao - arena.alturaDoMonstro - 4;
    fx
      ..add(Estrela(x, y + 8, 0xffffff, raio: 34, dura: .2))
      ..add(Onda(x, y + 8, cor[2], raio: 44, largura: 9));
    _arremate(2, dy: -14, batida: Efeito.pancada);
    // Estrelinhas de tontura
    fx.add(
      Emissor(.7, .05, (i) {
        for (final f in const [0.0, 2.1, 4.2]) {
          final a = i * .5 + f;
          fx.particula(
            Particula(
              x + cos(a) * 17,
              y - 4 + sin(a) * 4,
              dura: .09,
              tamanho: 3,
              cores: const [0xffdf83],
            ),
          );
        }
      }),
    );
    await espera(.6);
  }

  /// Gira duas vezes, com o corte levantando areia.
  Future<void> _dancaDoDeserto() async {
    const n = 5;
    await investir(mx - 42);
    heroi.pose(Gesto.giro);
    for (var i = 0; i < n - 1; i++) {
      final ida = i.isEven;
      fx
        ..add(
          Corte(
            heroi.position.x,
            chao - 28 - i * 3,
            cor,
            raio: 46,
            largura: 15,
            de: ida ? 200 : 20,
            ate: ida ? -20 : 200,
            achata: .36,
            dura: .24,
          ),
        )
        ..poeira(heroi.position.x, 6, cor: Tintas.areia.reversed.toList());
      som(Efeito.vento, .5, 1.2);
      acertar(_dano(i, n), dy: 6 - i * 5, forca: .8);
      fx.sangue(mx - 8, my, 8);
      await espera(.13);
    }
    await _gesto(Gesto.golpe1, escala: 1.4);
    _arremate(n);
    fx.sangue(mx - 6, my, 60, forca: 190);
    som(Efeito.gosma, .5, 1.4);
    await espera(.3);
  }

  /// Bate no chão de longe. A pedra corre até o monstro e o joga para cima.
  Future<void> _abalo() async {
    await _saltar(heroi.position.x + 8, 40, dura: .3);
    await _cair(heroi.position.x + 6);
    final x = heroi.position.x + 24;
    som(Efeito.estrondo, .7);
    arena
      ..tremer(.3, 2.4)
      ..pausa = .07;
    fx
      ..add(Rachadura(x, chao, Tintas.pedra, quantas: 7))
      ..add(Onda.rasteira(x, chao, 0xfff4d0, raio: 50));
    await _fileira(x + 6, mx, Tintas.pedra, altura: 18, firme: true, dura: .45);
    acertar(_dano(0, 2), dy: 10, batida: Efeito.pancada, empurra: false);
    await _lancar(46);
    _arremate(2, dy: 6, batida: Efeito.pancada);
    await espera(.3);
  }

  /// Crava a espada, e o gelo corre pelo chão até prender o monstro.
  Future<void> _invernoSubito() async {
    heroi.pose(Gesto.conjura);
    _neve(1.6);
    await espera(.3);
    heroi.pose(Gesto.pouso);
    final x = heroi.position.x + 26;
    som(Efeito.gelo, .7);
    fx
      ..add(Onda.rasteira(x, chao, cor[3], raio: 56))
      ..add(Rachadura(x, chao, cor, quantas: 6));
    arena.tremer(.2, 1.6);
    await _fileira(x, mx - 14, cor, firme: true, dura: .75, altura: 14);
    acertar(_dano(0, 2), dy: 8, batida: Efeito.gelo, empurra: false);
    _congelar(.95);
    arena
      ..zoom = 1.18
      ..focoX = mx - 10;
    await espera(.5);
    await investir(mx - 46);
    heroi.pose(Gesto.carrega);
    await espera(.16);
    await _atravessar();
    arena.zoom = 1;
    await espera(.14);
    _estilhacar(60);
    _arremate(2, batida: Efeito.gelo);
    await espera(.4);
  }

  /// Flocos que o vento leva pela tela.
  void _neve(double dura, {double forca = 1}) {
    final v = arena.vista;
    fx.add(
      Emissor(dura, .02, (_) {
        for (var i = 0; i < forca; i++) {
          fx.particula(
            Particula(
              entre(v.left - 30, v.right),
              entre(v.top, chao - 10),
              vx: entre(40, 90) * forca,
              vy: entre(20, 50),
              freio: .1,
              dura: entre(.5, 1.1),
              tamanho: algum(const [1, 1, 2]),
              cores: [cor[3], cor[2]],
            ),
          );
        }
      }),
    );
  }

  /// Três cortes que deixam fogo e uma cruz que explode.
  Future<void> _corteEmBrasa() async {
    const n = 4;
    await investir(mx - 44);
    for (final (i, g) in const [
      Gesto.golpe1,
      Gesto.golpe2,
      Gesto.golpe1,
    ].indexed) {
      await _gesto(g, escala: 1.2);
      acertar(_dano(i, n), dy: i == 1 ? -8 : 2, batida: Efeito.labareda);
      fx.chamas(mx, my + 8, 16, largura: 14);
      await espera(.13);
    }
    heroi.pose(Gesto.golpe3);
    for (final a in const [-45.0, 45.0]) {
      fx.add(Risco(mx, my, a, cor, comprimento: 48, largura: 6, dura: .5));
      som(Efeito.corte, .6);
      await espera(.09);
    }
    await espera(.1);
    fx.add(Coluna(mx, chao, cor, largura: 34, dura: .6));
    for (final (dx, h) in const [
      (-22.0, 26.0),
      (-11.0, 40.0),
      (0.0, 58.0),
      (11.0, 42.0),
      (22.0, 28.0),
    ]) {
      fx.add(Estaca(mx + dx, chao, cor, altura: h, largura: 9, dura: .7));
    }
    som(Efeito.labareda, 1, .8);
    _arremate(n, batida: Efeito.labareda);
    fx
      ..chamas(mx, chao - 4, 60, largura: 30, forca: 1.8)
      ..add(Emissor(.8, .04, (_) => fx.chamas(mx, chao - 2, 4, largura: 26)));
    await espera(.5);
  }

  /// O raio desce na espada, o herói vira raio, e a tempestade termina.
  Future<void> _juizoDoTrovao() async {
    const n = 5;
    heroi.pose(Gesto.conjura);
    final v = arena.vista;
    fx.add(
      Nuvem(
        v.center.dx,
        v.top + 12,
        Tintas.marinho,
        largura: 96,
        altura: 24,
        dura: 3.4,
        opacidade: .9,
        bolas: 13,
        atras: true,
      ),
    );
    await espera(.35);
    final p = ponta(Gesto.conjura);
    for (var i = 0; i < 3; i++) {
      _raio(p.$1, y: p.$2, largura: 2.0 + i);
      heroi.piscar(Color(cor[2] | 0xFF000000), .1);
      arena.tremer(.12, 1.4);
      await espera(.13);
    }
    arena
      ..clarao(.35, cor[3])
      ..focoX = mx
      ..zoom = 1.12;
    for (var i = 0; i < 4; i++) {
      await _atravessar(dy: const [0.0, -10.0, 8.0, -4.0][i], dura: .06);
      acertar(_dano(i, n), forca: .9, empurra: false, batida: Efeito.corte);
      fx.add(
        Relampago(
          (mx - 46, my + entre(-12, 12)),
          (mx + 46, my + entre(-12, 12)),
          cor,
        ),
      );
      await espera(.09);
    }
    heroi
      ..deCostas = false
      ..pose(Gesto.pouso);
    arena.zoom = 1;
    await espera(.25);
    for (final dx in const [-34.0, 28.0, -16.0, 14.0]) {
      _raio(mx + dx);
      arena.tremer(.1, 2);
      await espera(.07);
    }
    _raio(mx, largura: 7);
    fx.add(Coluna(mx, chao, cor, largura: 38, dura: .55));
    _arremate(n, batida: Efeito.trovao);
    await espera(.5);
  }

  /// Dois cortes de sombra, uma boca que se fecha e as almas que saem dela.
  Future<void> _banqueteDeAlmas() async {
    const n = 4;
    await investir(mx - 46);
    for (final (i, g) in const [Gesto.golpe1, Gesto.golpe2].indexed) {
      await _gesto(g, escala: 1.5);
      acertar(_dano(i, n), forca: 1.2, dy: i * -8.0);
      await espera(.16);
    }
    await recuar(mortal: true);
    heroi.pose(Gesto.conjura);
    arena
      ..escurecer(.88, 0x0a0414)
      ..focoX = mx - 14
      ..zoom = 1.14;
    som(Efeito.rugido, .7, .55);
    monstro.treme = 1.5;
    final boca = Mandibula(mx - 2, my + 2, cor, largura: 44, dura: 1.5);
    fx
      ..add(boca)
      ..add(Emissor(.6, .03, (_) => _puxar(3)));
    await espera(boca.dura * Mandibula.fecha);
    monstro.treme = 0;
    acertar(_dano(2, n), forca: 2, batida: Efeito.mastigar);
    arena
      ..tremer(.4, 3.4)
      ..clarao(.3, cor[2]);
    som(Efeito.estrondo, .8);
    await _roubarAlmas(9);
    arena.zoom = 1;
    await _saltar(mx - 40, 66, dura: .3);
    await _cair(mx - 36);
    fx
      ..add(
        Corte(
          mx - 28,
          chao - 46,
          cor,
          raio: 78,
          largura: 44,
          de: -150,
          ate: 70,
          dura: .55,
        ),
      )
      ..add(Coluna(mx, chao, cor, largura: 40, dura: .6));
    _arremate(n);
    await espera(.5);
  }

  /// Fiapos de sombra puxados para o monstro.
  void _puxar(int quantos) {
    for (var i = 0; i < quantos; i++) {
      final a = entre(0, 2 * pi), d = entre(50, 90);
      fx.particula(
        Particula(
          mx + cos(a) * d,
          my + sin(a) * d * .8,
          dura: entre(.3, .5),
          tamanho: algum(const [1, 2, 3]),
          cores: [cor[0], cor[1], cor[2]],
          alvo: () => (mx, my),
          curva: entre(-20, 20),
        ),
      );
    }
  }
}
