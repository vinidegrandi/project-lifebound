part of '../especiais.dart';

/// Os das armas do Carcereiro: todos prendem o monstro antes de arrematar.
extension _DoCarcereiro on Especial {
  /// Grades que descem em volta do monstro.
  Future<void> _cela({double dura = 1.6}) async {
    final alto = arena.alturaDoMonstro + 26;
    for (var i = 0; i < 5; i++) {
      final x = mx - 32 + i * 16.0;
      fx
        ..add(Grilhao((x, chao - alto - 90), (x, chao), cor, dura: dura))
        ..poeira(x, 4);
      som(Efeito.golpe, .4, .7 + i * .08);
      arena.tremer(.08, 1.4);
      await espera(.06);
    }
  }

  /// As correntes puxam, e a chave gira no peito do monstro.
  Future<void> _trancafiar() async {
    const n = 4;
    arena
      ..focoX = mx - 14
      ..zoom = 1.12;
    heroi.pose(Gesto.conjura);
    acorrentar(dura: 1.9, quantas: 6);
    monstro.treme = 1.2;
    await espera(.4);
    await investir(mx - 44);
    await _gesto(Gesto.golpe2, escala: 1.2);
    acertar(_dano(0, n), forca: 1, empurra: false);
    // Duas voltas na fechadura
    for (var i = 1; i < n - 1; i++) {
      await espera(.2);
      som(Efeito.faca, .8, .5 + i * .1);
      fx
        ..add(Mira(mx, my, cor, raio: 30 - i * 7, dura: .3))
        ..add(Onda(mx, my, cor[2], raio: 34, largura: 4));
      acertar(_dano(i, n), forca: .9, empurra: false, batida: Efeito.golpe);
    }
    await espera(.25);
    monstro.treme = 0;
    arena.zoom = 1;
    await _saltar(mx - 40, 70, dura: .3);
    await _cair(mx - 38);
    fx.add(Coluna(mx, chao, cor, largura: 44, dura: .6));
    _arremate(n, batida: Efeito.pancada);
    await espera(.45);
  }

  /// Some, e cada estocada abre uma fechadura de luz.
  Future<void> _arrombamento() async {
    const n = 6;
    acorrentar(dura: 1.6);
    await espera(.2);
    _sumir();
    await espera(.22);
    for (var i = 0; i < n - 1; i++) {
      final atras = i.isOdd;
      _aparecer(mx + (atras ? 36 : -36), deCostas: atras);
      heroi.pose(i.isEven ? Gesto.golpe1 : Gesto.golpe2);
      final dy = const [-14.0, 8.0, -4.0, 14.0, 0.0][i];
      fx
        ..add(Mira(mx, my + dy, cor, raio: 13, dura: .3))
        ..add(Estrela(mx, my + dy, cor[3], raio: 11));
      acertar(
        _dano(i, n),
        dy: dy,
        forca: .8,
        empurra: false,
        batida: Efeito.faca,
      );
      await espera(.13);
      heroi.visivel = false;
    }
    await espera(.15);
    _aparecer(mx - 38);
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    lamina(Gesto.golpe3, escala: 1.6);
    fx.add(Risco(mx, my, 0, cor, comprimento: 80, largura: 6, dura: .35));
    _arremate(n);
    await espera(.4);
  }

  /// A cela desce, e a lanterna solta o fogo azul que mora nela.
  Future<void> _luzDaMasmorra() async {
    const n = 5;
    heroi.pose(Gesto.conjura);
    arena
      ..escurecer(.88, 0x050a14)
      ..focoX = mx - 10;
    await _cela(dura: 2.2);
    monstro.treme = 1.2;
    final de = ponta(Gesto.conjura);
    for (var i = 0; i < n - 1; i++) {
      final y = my + const [-12.0, 10.0, -4.0, 4.0][i];
      fx.add(
        Tiro(
          de,
          (mx, y),
          cor,
          forma: FormaDoTiro.orbe,
          tamanho: 1.3,
          arco: const [40.0, -14.0, 58.0, 10.0][i],
          dura: .26,
        ),
      );
      som(Efeito.magia, .5, .8 + i * .1);
      await espera(.26);
      acertar(
        _dano(i, n),
        dy: y - my,
        forca: .9,
        empurra: false,
        batida: Efeito.labareda,
      );
    }
    await espera(.15);
    monstro.treme = 0;
    for (final dx in const [-26.0, 24.0, -12.0, 12.0, 0.0]) {
      fx.add(Estaca(mx + dx, chao, cor, altura: 62 - dx.abs(), largura: 9));
    }
    fx
      ..add(Coluna(mx, chao, cor, largura: 56, dura: .7))
      ..faiscas(mx, my, 60, cor, forca: 260, dura: .9);
    _arremate(n, batida: Efeito.labareda);
    await espera(.55);
  }

  /// A bola gira, prende e volta do céu do tamanho da pena.
  Future<void> _penaPerpetua() async {
    const n = 5;
    heroi.pose(Gesto.giro);
    fx.add(Roda(() => (heroi.position.x, chao - 34), cor, raio: 42, dura: .75));
    som(Efeito.vento, .8, .7);
    await espera(.35);
    final de = heroi.position.x;
    await anima(.3, (k) => heroi.position.x = de + (mx - 48 - de) * k);
    for (var i = 0; i < n - 2; i++) {
      acertar(_dano(i, n), forca: 1, dy: 8.0 - i * 8, empurra: false);
      await espera(.14);
    }
    heroi.pose(Gesto.conjura);
    acorrentar(dura: 1.5, quantas: 6);
    monstro.treme = 1.4;
    await espera(.35);
    acertar(_dano(n - 2, n), forca: 1.1, empurra: false, batida: Efeito.golpe);
    arena.escurecer(.8);
    await _armaDoCeu(escala: 3.6, dura: .7);
    monstro.treme = 0;
    fx
      ..add(Coluna(mx, chao, cor, largura: 60, dura: .7))
      ..pedras(mx, 16);
    _arremate(n, batida: Efeito.pancada);
    await espera(.6);
  }

  /// Cada flecha leva uma corrente. A última puxa todas.
  Future<void> _milElos() async {
    const n = 7;
    for (var i = 0; i < n - 1; i++) {
      final g = i.isEven ? Gesto.golpe1 : Gesto.golpe2;
      heroi.pose(g);
      await espera(.06);
      final de = ponta(g, 2);
      final para = (mx - 4, my + const [0.0, -14.0, 12.0, -6.0, 6.0, -20.0][i]);
      fx
        ..add(Tiro(de, para, cor, tamanho: 1.2, dura: .1))
        ..add(Grilhao(de, para, cor, dura: 1.7 - i * .16));
      som(Efeito.corda, .5, 1 + i * .05);
      await espera(.1);
      acertar(_dano(i, n), dy: para.$2 - my, forca: .7, empurra: false);
      await espera(.05);
    }
    heroi.pose(Gesto.carrega);
    monstro.treme = 1.6;
    som(Efeito.carga, .5, .8);
    await espera(.4);
    monstro.treme = 0;
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    await atirar(Gesto.golpe3, tamanho: 2.2, dura: .1);
    fx.add(Risco(mx, my, 0, cor, comprimento: 90, largura: 7, dura: .4));
    _arremate(n);
    await espera(.4);
  }

  /// A cela se fecha nos dois, e um corte só leva o monstro e as grades.
  Future<void> _grandeFuga() async {
    const n = 3;
    arena
      ..escurecer(.9, 0x04070e)
      ..focoX = mx - 20
      ..zoom = 1.12;
    await _cela(dura: 1.5);
    heroi.pose(Gesto.carrega);
    await _fio(.3);
    await _atravessar(dy: -6);
    acertar(_dano(0, n), dy: -6, empurra: false);
    await espera(.1);
    await _atravessar(dy: 8);
    acertar(_dano(1, n), dy: 8, empurra: false);
    heroi.deCostas = false;
    await _embainhar(calma: .3);
    arena.zoom = 1;
    for (var i = 0; i < 5; i++) {
      final x = mx - 32 + i * 16.0;
      fx.faiscas(x, my - 10, 10, cor, forca: 220, dura: .8, peso: 320);
    }
    fx.add(Risco(mx, my, -20, cor, comprimento: 120, largura: 9, dura: .5));
    som(Efeito.gelo, .6, .7);
    _arremate(n);
    await espera(.55);
  }
}
