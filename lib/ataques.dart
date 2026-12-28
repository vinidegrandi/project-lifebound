import 'dart:math';
import 'dart:ui';

import 'arena.dart';
import 'arte_bosses.dart';
import 'arte_itens.dart' show Tintas, brilhoDaArma, rampaDaCondicao;
import 'avatar_arte.dart';
import 'efeitos.dart';
import 'equipamento.dart';
import 'luta.dart';
import 'lutador.dart';
import 'poses.dart';
import 'som.dart';

/// O que os golpes comuns e os especiais têm em comum.
abstract class Coreografia {
  Coreografia(this.arena);

  final Arena arena;

  Efeitos get fx => arena.fx;
  Lutador get heroi => arena.heroi;
  Lutador get monstro => arena.monstro;
  Arma get arma => arena.arma;
  TipoDeArma get tipo => arma.tipo;

  /// A cor da arma, da sombra à luz.
  Rampa get cor => brilhoDaArma(arma);

  double get chao => arena.chaoY;

  /// Onde os golpes acertam: o meio do corpo do monstro ou, no boss, a frente.
  double get mx => monstro.position.x - arena.frente;
  double get my =>
      monstro.position.y - min(arena.alturaDoMonstro * .48, _alcanceDoBraco);

  /// Nos bosses muito altos, os golpes não chegam ao meio do corpo.
  static const _alcanceDoBraco = 54.0;

  Future<void> espera(double segundos) => arena.espera(segundos);
  Future<void> anima(double segundos, void Function(double k) passo) =>
      arena.anima(segundos, passo);

  void som(Efeito e, [double volume = 1, double velocidade = 1]) =>
      Som.jogo.tocar(
        e,
        volume: volume,
        // Varia um pouco o tom, para golpes seguidos não soarem iguais.
        velocidade: velocidade * entre(.95, 1.05),
      );

  /// Divide o [total] em [n] golpes, com o último mais forte.
  List<int> partes(int total, int n, {double fim = .45}) {
    n = min(n, max(1, total));
    if (n == 1) return [total];
    final ultimo = max(1, (total * fim).round());
    final resto = total - ultimo;
    if (resto < n - 1) return partes(total, resto + 1, fim: fim);
    return [
      for (var i = 0; i < n - 1; i++)
        resto * (i + 1) ~/ (n - 1) - resto * i ~/ (n - 1),
      ultimo,
    ];
  }

  /// Onde a ponta da arma está, no quadro [i] do gesto.
  (double, double) ponta(Gesto gesto, [int i = 0]) {
    final (x, y) = pontaDaArma(arena.avatar, gesto, i);
    return (heroi.position.x + x, heroi.position.y + y);
  }

  (double, double) ombro(Gesto gesto, [int i = 0]) {
    final (x, y) = ombroNoGesto(arena.avatar, gesto, i);
    return (heroi.position.x + x, heroi.position.y + y);
  }

  /// O boss ocupa boa parte da tela: se piscasse inteiro, cansaria a vista.
  void _piscarMonstro(int cor, double segundos) => monstro.piscar(
    Color(0xFF000000 | cor).withValues(alpha: arena.boss == null ? 1 : .35),
    segundos,
  );

  /// Quanto [dano] tira da barra de vida.
  int tira(int dano) => dano;

  /// O monstro leva [dano]. A [forca] vai de 1, um golpe comum, a 3.
  void acertar(
    int dano, {
    double dx = 0,
    double dy = 0,
    double forca = 1,
    bool critico = false,
    Rampa? cor,
    Efeito? batida,
    bool empurra = true,
  }) {
    final c = cor ?? this.cor;
    final x = mx - 8 + dx, y = my + dy;
    monstro.vida = max(0, monstro.vida - tira(dano));
    _piscarMonstro(forca > 1.4 ? c[3] : 0xfff4d0, .07);
    if (!monstro.congelado) {
      monstro.pose(Pose.ferido, depois: Pose.parado);
    }
    fx
      ..add(Estrela(x, y, 0xffffff, raio: 13 * forca))
      ..add(Estrela(x, y, c[2], raio: 8 * forca, dura: .24))
      ..add(Onda(x, y, c[2], raio: 20 * forca, largura: 4 * forca, dura: .26))
      ..faiscas(
        x,
        y,
        (10 * forca).round(),
        c,
        de: -70,
        ate: 60,
        forca: 130 + 40 * forca,
      )
      ..faiscas(x, y, 4, c, de: 110, ate: 250, forca: 80);
    if (dano > 0) {
      arena.numero(
        critico ? '$dano!' : '$dano',
        x + entre(-5, 8),
        y - 12 - 4 * forca,
        critico ? 0xffdf83 : 0xffffff,
        tamanho: (critico ? 21 : 16) + (forca - 1) * 4,
      );
    }
    arena
      ..tremer(.1 + .06 * forca, forca)
      ..pausa = .025 + .025 * forca;
    som(batida ?? Efeito.corte, .7);
    if (forca > 1.2) som(Efeito.pancada, .5, .9);
    if (empurra && forca >= 1) empurrar(2 + 2 * forca);
  }

  /// Um aviso acima da barra de vida do monstro.
  void avisar(String texto, int cor) => arena.numero(
    texto,
    mx,
    monstro.position.y - arena.alturaDoMonstro - 12,
    cor,
    fixo: true,
  );

  /// Correntes que saem do chão e seguram o monstro.
  void acorrentar({double dura = .8, int quantas = 4}) {
    som(Efeito.faca, .5, .6);
    final cor = Tintas.elo;
    for (var i = 0; i < quantas; i++) {
      final lado = i.isEven ? -1 : 1;
      fx.add(
        Grilhao(
          (mx + lado * (26 + i * 7), chao),
          (mx - lado * 4, my + 10 - i * 8),
          cor,
          dura: dura,
        ),
      );
    }
    fx.faiscas(mx, my, 8, cor, forca: 90);
  }

  /// O monstro escorrega para trás e volta depois.
  void empurrar(double quanto) {
    final x = monstro.position.x, volta = arena.casaDoMonstro;
    // O boss quase não sai do lugar.
    if (arena.boss != null) quanto *= .4;
    anima(.12, (k) => monstro.position.x = x + quanto * k * (2 - k)).then((_) {
      final de = monstro.position.x;
      if (de > volta) {
        anima(.5, (k) {
          // Outro golpe pode ter empurrado de novo.
          if (monstro.position.x <= de) {
            monstro.position.x = de + (volta - de) * k;
          }
        });
      }
    });
  }

  /// Corre até [x], agachado, deixando rastro.
  Future<void> investir(double x, {double dura = .13, int? rastro}) async {
    final de = heroi.position.x;
    heroi
      ..pose(
        tipo.gestos.contains(Gesto.investida) ? Gesto.investida : Pose.correndo,
      )
      ..rastro = rastro ?? cor[1];
    fx.poeira(de - 4, 7, lado: -1);
    som(Efeito.vento, .55, 1.3);
    await anima(dura, (k) => heroi.position.x = de + (x - de) * k);
    heroi.rastro = null;
  }

  /// Volta para casa: num salto mortal para trás, se [mortal].
  Future<void> recuar({bool mortal = false}) async {
    final de = heroi.position.x, casa = arena.casaDoHeroi;
    if ((de - casa).abs() < 2) return heroi.pose(Pose.parado);
    heroi.pose(mortal ? Gesto.mortal : Pose.parado);
    if (mortal) som(Efeito.vento, .3, 1.5);
    final alto = mortal ? 26 : 7;
    await anima(mortal ? .34 : .2, (k) {
      heroi.position
        ..x = de + (casa - de) * k
        ..y = chao - sin(k * pi) * alto;
    });
    heroi
      ..position.y = chao
      ..pose(Pose.parado);
    fx.poeira(casa, 4);
  }

  /// O rastro que a lâmina deixa no gesto [gesto].
  void lamina(Gesto gesto, {double escala = 1, Rampa? cor}) {
    final c = cor ?? this.cor;
    final (x, y) = ombro(gesto, gesto.impacto);
    final adaga = tipo == TipoDeArma.adaga;
    // A katana corta comprido e fino.
    final (r, l) = switch (tipo) {
      TipoDeArma.adaga => (28.0, 10.0),
      TipoDeArma.machado => (42.0, 20.0),
      TipoDeArma.katana => arma.saca ? (44.0, 11.0) : (48.0, 15.0),
      _ => (38.0, 16.0),
    };
    final raio = r * escala, largura = l * escala;
    switch (gesto) {
      case Gesto.golpe1 when adaga && !arma.curva:
        fx.add(
          Estocada(
            x + 10,
            y + 2,
            c,
            comprimento: 38 * escala,
            largura: 6 * escala,
          ),
        );
      case Gesto.golpe1:
        fx.add(Corte(x, y, c, raio: raio, largura: largura, de: -150, ate: 66));
      case Gesto.golpe2:
        fx.add(Corte(x, y, c, raio: raio, largura: largura, de: 80, ate: -128));
      case Gesto.golpe3 when tipo == TipoDeArma.espada:
        fx
          ..add(
            Estocada(
              x + 12,
              y + 2,
              c,
              comprimento: 58 * escala,
              largura: 9 * escala,
            ),
          )
          ..add(
            Onda(
              x + 40,
              y + 2,
              c[2],
              raio: 13,
              achata: 1.6,
              largura: 3,
              dura: .22,
            ),
          );
      case Gesto.golpe3 when arma.saca:
        // O saque, na horizontal, na altura da cintura.
        fx
          ..add(
            Corte(
              x + 4,
              y + 6,
              c,
              raio: 58 * escala,
              largura: 18 * escala,
              de: 176,
              ate: -24,
              achata: .22,
              dura: .34,
            ),
          )
          ..add(
            Risco(
              x + 38,
              y + 7,
              -4,
              c,
              comprimento: 58 * escala,
              largura: 3.4 * escala,
              dura: .3,
            ),
          );
      case Gesto.golpe3:
        fx.add(
          Corte(
            x + 2,
            y,
            c,
            raio: raio * 1.12,
            largura: largura * 1.2,
            de: -165,
            ate: 72,
            dura: .34,
          ),
        );
      case _:
        fx.add(
          Corte(
            x,
            y + 4,
            c,
            raio: raio * 1.15,
            largura: largura,
            de: 200,
            ate: -20,
            achata: .35,
          ),
        );
    }
  }

  /// Uma flecha ou uma magia, da ponta da arma até o monstro.
  Future<void> atirar(
    Gesto gesto, {
    double tamanho = 1,
    double dy = 0,
    double dura = .16,
    FormaDoTiro? forma,
  }) {
    final de = ponta(gesto, gesto.impacto);
    final arco = tipo == TipoDeArma.arco;
    fx
      ..add(Estrela(de.$1, de.$2, cor[3], raio: 7 * tamanho, dura: .12))
      ..add(
        Onda(
          de.$1,
          de.$2,
          cor[2],
          raio: 10 * tamanho,
          achata: 1.5,
          largura: 3,
          dura: .2,
        ),
      )
      ..add(
        Tiro(
          de,
          (mx - 10, my + dy),
          cor,
          forma: forma ?? (arco ? FormaDoTiro.flecha : FormaDoTiro.orbe),
          tamanho: tamanho,
          dura: dura,
        ),
      );
    som(arco ? Efeito.corda : Efeito.magia, .6, arco ? 1 : 1.1);
    return espera(dura);
  }

  /// O herói leva [dano], fica com [resta] de vida e escorrega para trás. Vai
  /// voltando para [casa] depois que isto termina. A [forca] vai de 1, um golpe
  /// comum, a 3.
  Future<void> ferirHeroi(
    int dano,
    int resta,
    double casa, {
    double forca = 1,
  }) async {
    final x = casa + 8, y = chao - 30, recuo = 7 * forca;
    heroi
      ..vida = resta
      ..piscar(const Color(0xFFFF8A6B))
      ..pose(Pose.ferido, depois: Pose.parado);
    const brasa = [0x7a1a2f, 0xd6503f, 0xf2ab5c, 0xfff4d0];
    fx
      ..add(Estrela(x, y, 0xfff4d0, raio: 13 * forca))
      ..add(Onda(x, y, brasa[2], raio: 22 * forca, largura: 5, dura: .28))
      ..faiscas(
        x,
        y,
        (12 * forca).round(),
        brasa,
        de: 120,
        ate: 250,
        forca: 150,
      )
      ..poeira(casa - 6, 7, lado: -1);
    arena
      ..numero('$dano', casa, y - 14, 0xff8a6b, tamanho: 16 + (forca - 1) * 6)
      ..tremer(.18, 1.3 * forca)
      ..pausa = .05;
    som(Efeito.pancada, .8);
    await anima(.1, (k) => heroi.position.x = casa - recuo * k);
    await espera(.14);
    // Quem caiu fica onde está.
    if (resta > 0) {
      anima(.2, (k) => heroi.position.x = casa - recuo * (1 - k));
    }
  }
}

/// Os golpes comuns, do herói e do monstro.
class Ataques extends Coreografia {
  Ataques(super.arena);

  /// Um ataque é uma sequência de golpes que, somados, tiram o dano da rodada.
  /// O crítico termina com o golpe mais forte.
  Future<void> doHeroi(Golpe g) async {
    final gestos = switch ((tipo, g.critico)) {
      (TipoDeArma.espada, false) => const [Gesto.golpe1, Gesto.golpe2],
      (TipoDeArma.espada, true) => const [
        Gesto.golpe1,
        Gesto.golpe2,
        Gesto.golpe3,
      ],
      (TipoDeArma.adaga, false) => const [
        Gesto.golpe1,
        Gesto.golpe2,
        Gesto.golpe1,
      ],
      (TipoDeArma.adaga, true) => const [
        Gesto.golpe1,
        Gesto.golpe2,
        Gesto.golpe1,
        Gesto.golpe3,
      ],
      (TipoDeArma.machado, false) => const [Gesto.golpe1, Gesto.golpe2],
      (TipoDeArma.machado, true) => const [Gesto.golpe2, Gesto.golpe3],
      (TipoDeArma.katana, false) => const [Gesto.golpe2, Gesto.golpe1],
      // O crítico do samurai é um corte só.
      (TipoDeArma.katana, true) => const [Gesto.golpe3],
      (TipoDeArma.cajado || TipoDeArma.arco, false) => const [
        Gesto.golpe1,
        Gesto.golpe2,
      ],
      (TipoDeArma.cajado || TipoDeArma.arco, true) => const [Gesto.golpe3],
    };
    final danos = partes(g.dano, gestos.length, fim: g.critico ? .55 : .4);
    final usados = gestos.sublist(gestos.length - danos.length);
    arena
      ..zoom = 1.1
      ..focoX = (heroi.position.x + mx) / 2;
    if (!tipo.alcance) {
      await investir(mx - _distancia);
    }
    for (final (i, gesto) in usados.indexed) {
      final ultimo = i == usados.length - 1;
      heroi.pose(gesto);
      await espera(gesto.preparo);
      final forte = ultimo && g.critico;
      if (tipo.alcance) {
        await atirar(gesto, tamanho: forte ? 1.7 : 1, dy: entre(-5, 5));
      } else {
        lamina(gesto, escala: forte ? 1.15 : 1);
        som(tipo == TipoDeArma.machado ? Efeito.golpe : Efeito.vento, .5);
        await espera(.03);
      }
      acertar(
        danos[i],
        forca: forte ? 1.7 : 1,
        critico: forte,
        dy: gesto == Gesto.golpe2 ? -6 : 2,
      );
      if (forte) som(Efeito.corteForte, .5);
      await espera(
        forte
            ? .34
            : tipo == TipoDeArma.adaga
            ? .1
            : .16,
      );
    }
    monstro.vida = g.vidaRestante;
    arena.zoom = 1;
    if (tipo.alcance) {
      heroi.pose(Pose.parado);
    } else {
      await recuar(mortal: tipo == TipoDeArma.adaga);
    }
  }

  /// Do herói ao monstro, na hora de bater.
  double get _distancia => switch (tipo) {
    TipoDeArma.adaga => 38,
    TipoDeArma.machado => 47,
    TipoDeArma.katana => 48,
    _ => 45,
  };

  /// O golpe no ar, na criação do herói e na loja.
  Future<void> treinar() async {
    final quem = heroi;
    // A katana sai da bainha no golpe que sobe.
    final gestos = tipo == TipoDeArma.katana
        ? const [Gesto.golpe2, Gesto.golpe1]
        : const [Gesto.golpe1, Gesto.golpe2];
    for (final gesto in gestos) {
      if (quem != arena.heroi) return;
      heroi.pose(gesto);
      await espera(gesto.preparo);
      if (quem != arena.heroi) return;
      if (tipo.alcance) {
        final de = ponta(gesto, gesto.impacto);
        fx.add(
          Tiro(
            de,
            (arena.bordaDireita + 30, de.$2),
            cor,
            forma: tipo == TipoDeArma.arco
                ? FormaDoTiro.flecha
                : FormaDoTiro.orbe,
            dura: .35,
          ),
        );
        som(tipo == TipoDeArma.arco ? Efeito.corda : Efeito.magia, .4);
      } else {
        lamina(gesto);
        som(Efeito.vento, .35);
      }
      await espera(.3);
    }
    if (quem == arena.heroi) heroi.pose(Pose.parado);
  }

  /// O monstro avança, bate no herói e volta.
  Future<void> doMonstro(Golpe g) async {
    if (monstro.congelado) monstro.congelado = false;
    if (g.especial) return _trancada(g);
    final braco = arena.tipo.grande ? 66.0 : 48.0;
    final casa = heroi.position.x;
    monstro.irPara(casa + braco, (mx - casa - braco) / 200, Pose.correndo);
    while (monstro.andando) {
      await espera(.02);
    }
    monstro.pose(Pose.atacando);
    som(Efeito.golpe, .6, .7);
    await espera(.22);
    if (g.dano > 0) {
      await ferirHeroi(g.dano, g.vidaRestante, casa);
    } else {
      // A bênção que apara o primeiro golpe.
      arena.numero('Não feriu', casa, chao - 48, 0xa4b8ec);
      fx
        ..add(Onda(casa + 8, chao - 30, 0xa4b8ec, raio: 24, largura: 4))
        ..faiscas(casa + 8, chao - 30, 10, const [
          0x24407c,
          0x5c7fd6,
          0xa4b8ec,
          0xffffff,
        ]);
      som(Efeito.pancada, .5, 1.5);
      await espera(.24);
    }
    monstro.irPara(arena.casaDoMonstro, .26, Pose.parado);
    await espera(.3);
    heroi.position.x = casa;
  }

  /// O golpe pesado do Carcereiro: a chave desce com todo o peso dele.
  Future<void> _trancada(Golpe g) async {
    final casa = heroi.position.x, de = monstro.position.x, ate = casa + 66;
    monstro
      // Passa na frente do herói.
      ..priority = 7
      ..pose(PoseDoBoss.prepara)
      ..treme = 1;
    som(arena.voz.$1, .7, arena.voz.$2);
    arena
      ..escurecer(.45)
      ..numero(
        'Trancada!',
        arena.vista.center.dx,
        chao - 140,
        0xf2ab5c,
        tamanho: 24,
        fixo: true,
      );
    await espera(.55);
    monstro.treme = 0;
    som(Efeito.vento, .9, .6);
    await anima(.14, (k) => monstro.position.x = de + (ate - de) * k);
    monstro.pose(PoseDoBoss.lanca);
    await espera(.08);
    som(Efeito.estrondo, .8);
    fx
      ..add(Rachadura(casa + 4, chao, Tintas.pedra, quantas: 7, alcance: 28))
      ..pedras(casa + 6, 9);
    arena.clarao(.15);
    await ferirHeroi(g.dano, g.vidaRestante, casa, forca: 1.7);
    arena.escurecer(0);
    await espera(.2);
    monstro.irPara(arena.casaDoMonstro, .35, Pose.parado);
    await espera(.38);
    monstro.priority = 5;
    // Quem caiu fica onde está.
    if (g.vidaRestante > 0) heroi.position.x = casa;
  }

  /// A armadura do boss, com as quatro peças vestidas.
  Future<void> dom(Golpe g) async {
    final dom = g.dom!;
    final (x, alto) = (heroi.position.x, chao - heroi.alturaBarra - 12);
    void nome(int cor) => arena.numero(
      dom.nome,
      max(x, arena.vista.left + 66),
      alto,
      cor,
      tamanho: 16,
      fixo: true,
    );
    switch (dom) {
      case Dom.hibernacao:
        final cor = Tintas.verde;
        nome(cor[3]);
        som(Efeito.rugido, .4, .7);
        fx
          ..add(Onda.rasteira(x, chao, cor[3], raio: 40))
          ..petalas(x, chao - 30, 18, cor, largura: 22, forca: 60);
        heroi
          ..vida += g.cura
          ..piscar(Color(cor[3] | 0xFF000000), .25);
        arena.numero('+${g.cura}', x, chao - 48, cor[3]);
        await espera(.55);
      case Dom.tresCabecas:
        final cor = Tintas.sangue;
        nome(cor[3]);
        final boca = Mandibula(mx, my, Tintas.sangue, largura: 26, dura: .4);
        fx.add(boca);
        await espera(boca.dura * Mandibula.fecha);
        som(Efeito.mastigar, .7);
        monstro.vida = g.vidaRestante;
        _piscarMonstro(cor[2], .12);
        fx.sangue(mx, my, 14);
        arena.numero('${g.dano}', mx + 4, my - 10, cor[3]);
        await espera(.3);
      case Dom.badalada:
        final cor = Tintas.ouro;
        nome(cor[3]);
        som(Efeito.sino, .9, .6);
        arena.escurecer(.6);
        fx.add(Onda(mx, my, cor[3], raio: 50, dura: .5));
        await espera(.4);
        som(Efeito.corteForte, .8);
        fx
          ..add(Risco(mx, my, -35, cor, comprimento: 90, largura: 7, dura: .4))
          ..faiscas(mx, my, 24, cor, forca: 200);
        monstro.vida = g.vidaRestante;
        _piscarMonstro(cor[3], .15);
        arena
          ..numero('${g.dano}', mx + 4, my - 10, cor[3], tamanho: 20)
          ..tremer(.2, 2)
          ..escurecer(0);
        await espera(.35);
      case Dom.cinzas:
        // Não é um golpe à parte: ver [brasas].
        break;
    }
  }

  /// O calor da [Dom.cinzas], que cresce a cada ataque [n].
  void brasas(int n) => fx.chamas(
    heroi.position.x,
    chao - 6,
    2 * min(n, Luta.brasaNoMaximo ~/ Luta.brasa),
    largura: 12,
  );

  /// Veneno, fogo, gelo e os outros, logo depois do golpe.
  Future<void> condicao(Golpe g) async {
    final condicao = g.condicao!;
    final cor = rampaDaCondicao(condicao);
    monstro.vida = g.vidaRestante;
    switch (condicao) {
      case Condicao.veneno:
        som(Efeito.gosma, .4, 1.4);
        fx.bolhas(mx, my + 6, 7, cor);
      case Condicao.sangramento:
        som(Efeito.corte, .4, 1.4);
        fx.sangue(mx - 6, my, 22);
      case Condicao.fogo:
        som(Efeito.labareda, .35, 1.3);
        fx.chamas(mx, chao - 4, 22, largura: 14);
      case Condicao.gelo:
        som(Efeito.gelo, .4, 1.2);
        fx.add(
          BlocoDeGelo(
            monstro.position.x,
            chao,
            cor,
            largura: arena.larguraDoGelo,
            altura: arena.alturaDoMonstro + 6,
            dura: .62,
          ),
        );
      case Condicao.raio:
        break;
      case Condicao.dreno:
        som(Efeito.fantasma, .4, 1.4);
        for (var i = 0; i < 2; i++) {
          fx.add(
            Alma(
              (mx + entre(-8, 8), my + entre(-8, 8)),
              () => (heroi.position.x, chao - 32),
              cor,
              dura: .5 + i * .12,
              curva: i == 0 ? -26 : 18,
            ),
          );
        }
      case Condicao.corrente:
        acorrentar(dura: .55);
    }
    if (condicao == Condicao.gelo) {
      avisar('Congelado!', cor[2]);
    } else if (condicao == Condicao.corrente) {
      avisar('Preso!', cor[2]);
    } else {
      arena.numero('${g.dano}', mx + 4, my - 10, cor[2]);
    }
    if (g.cura > 0) {
      await espera(.4);
      heroi
        ..vida += g.cura
        ..piscar(Color(cor[2] | 0xFF000000));
      arena.numero('+${g.cura}', heroi.position.x, chao - 48, cor[2]);
    }
    _piscarMonstro(cor[2], .12);
    await espera(g.vidaRestante == 0 ? .3 : .4);
    if (condicao == Condicao.gelo) {
      monstro.congelado = false;
      fx.faiscas(mx, my, 14, cor, forca: 120);
    }
  }
}
