/// As posturas do herói na luta, em ângulos do boneco. Só Dart, sem Flutter.
library;

import 'dart:math';

import 'equipamento.dart';
import 'tela.dart';

/// Ângulos do boneco, virado para a direita. 0 é para baixo e 90, para a
/// frente. Braços e pernas têm dois ossos: o de cima e o de baixo.
class Postura {
  const Postura(
    this.q,
    this.tronco,
    this.pernaF,
    this.pernaT,
    this.bracoF,
    this.bracoT,
    this.arma, {
    this.capa = 0,
    this.rastro,
    this.forca = 0,
    this.corda,
    this.virada = false,
    this.apoiado = false,
    this.giro = 0,
    this.deCostas = false,
    this.embainhada = false,
    this.umaMao = false,
  });

  /// Quadril, com as pernas de altura média.
  final Ponto q;
  final double tronco;
  final Ponto pernaF, pernaT, bracoF, bracoT;

  /// Ângulo da arma. No arco, para onde ele aponta.
  final double arma;
  final double capa;
  final Ponto? rastro;

  /// Brilho do cajado, de 0 a 2.
  final double forca;

  /// Arco: se a corda está puxada até a mão da frente, com a flecha.
  final bool? corda;

  /// O fio da arma fica para cima, nos golpes que sobem.
  final bool virada;

  /// A altura do quadril sai das pernas: o pé mais baixo encosta no chão.
  final bool apoiado;

  /// O boneco inteiro girado, no salto mortal.
  final double giro;

  /// O boneco inteiro espelhado, no giro.
  final bool deCostas;

  /// A katana está na bainha, com a mão da frente no cabo e a de trás na boca
  /// da bainha.
  final bool embainhada;

  /// Só a mão da frente segura a arma de duas mãos.
  final bool umaMao;

  Postura com({
    Ponto? q,
    double? tronco,
    Ponto? pernaF,
    Ponto? pernaT,
    Ponto? bracoF,
    Ponto? bracoT,
    double? arma,
    double? capa,
    bool semRastro = false,
    Ponto? rastro,
    double forca = 0,
    bool? corda,
    double? giro,
    bool? deCostas,
    bool? virada,
  }) => Postura(
    q ?? this.q,
    tronco ?? this.tronco,
    pernaF ?? this.pernaF,
    pernaT ?? this.pernaT,
    bracoF ?? this.bracoF,
    bracoT ?? this.bracoT,
    arma ?? this.arma,
    capa: capa ?? this.capa,
    rastro: semRastro ? null : rastro ?? this.rastro,
    forca: forca,
    corda: corda,
    virada: virada ?? this.virada,
    apoiado: apoiado,
    giro: giro ?? this.giro,
    deCostas: deCostas ?? this.deCostas,
    embainhada: embainhada,
    umaMao: umaMao,
  );

  /// A postura a [f] do caminho até [b].
  Postura ate(Postura b, double f) {
    double n(double x, double y) => x + (y - x) * f;
    Ponto p(Ponto x, Ponto y) => (n(x.$1, y.$1), n(x.$2, y.$2));
    return Postura(
      p(q, b.q),
      n(tronco, b.tronco),
      p(pernaF, b.pernaF),
      p(pernaT, b.pernaT),
      p(bracoF, b.bracoF),
      p(bracoT, b.bracoT),
      n(arma, b.arma),
      capa: n(capa, b.capa),
      forca: n(forca, b.forca),
      virada: virada,
      apoiado: apoiado || b.apoiado,
    );
  }
}

/// 0-3 parado, 4-9 correndo, 10-15 ataque, 16-17 ferido, 18-19 vitória.
/// O golpe acerta, ou o projétil sai, no quadro 12.
const quadrosDaLuta = 20;

Postura posturaDaLuta(int i, Arma arma) {
  final Postura base;
  if (i < 4) {
    final s = sin(i / 4 * 2 * pi);
    base = Postura(
      (30, 43 + .5 * s),
      2,
      (12, 2 - 4 * s),
      (-14, -16 - 4 * s),
      (18 + 3 * s, 75),
      (25, 70),
      140 + 3 * s,
      capa: 1 + s,
    );
  } else if (i < 10) {
    final f = (i - 4) / 6 * 2 * pi;
    final a = sin(f), b = sin(f + pi), c = cos(f);
    base = Postura(
      (30, 42.5 - c.abs() * 1.5),
      14,
      (38 * a + 6, 38 * a - 18 - 26 * max(0.0, c)),
      (38 * b + 6, 38 * b - 18 - 26 * max(0.0, -c)),
      (-25 * a, 55 - 20 * a),
      (25 * a + 10, 80),
      118 - 12 * a,
      capa: 7 + 2 * sin(2 * f),
    );
  } else {
    base = const [
      Postura((28, 43.5), -8, (16, 4), (-14, -22), (-60, -110), (40, 80), -160),
      Postura(
        (28, 44),
        -12,
        (20, 4),
        (-12, -26),
        (-140, -170),
        (45, 80),
        -130,
        capa: -1,
      ),
      Postura(
        (34, 45),
        16,
        (48, 0),
        (-30, -38),
        (95, 90),
        (-10, 30),
        98,
        capa: 8,
        rastro: (200, 98),
      ),
      Postura(
        (35, 45.5),
        22,
        (52, 0),
        (-34, -40),
        (60, 50),
        (-20, 20),
        50,
        capa: 9,
        rastro: (120, 50),
      ),
      Postura(
        (34, 45),
        18,
        (46, 0),
        (-30, -36),
        (50, 50),
        (-10, 40),
        56,
        capa: 5,
      ),
      Postura(
        (31, 43.5),
        8,
        (24, 0),
        (-18, -24),
        (25, 70),
        (15, 60),
        110,
        capa: 2,
      ),
      Postura(
        (27, 44),
        -18,
        (30, 10),
        (-4, -26),
        (-20, 40),
        (60, 110),
        110,
        capa: -3,
      ),
      Postura(
        (28, 43.5),
        -9,
        (22, 6),
        (-8, -20),
        (0, 60),
        (50, 100),
        125,
        capa: -1,
      ),
      Postura(
        (30, 43),
        -3,
        (12, 0),
        (-14, -14),
        (165, 178),
        (20, 60),
        180,
        capa: 2,
      ),
      Postura(
        (30, 42.4),
        -3,
        (12, 0),
        (-14, -14),
        (165, 178),
        (20, 60),
        180,
        capa: 4,
      ),
    ][i - 10];
  }
  final ataque = i - 10;
  final s = i < 4 ? sin(i / 4 * 2 * pi) : 0.0;
  switch (arma.tipo) {
    case TipoDeArma.espada || TipoDeArma.machado:
      return base;
    case TipoDeArma.adaga when arma.curva:
      return switch (ataque) {
        0 => base.com(tronco: -4, bracoF: (-20, 160), arma: 200),
        1 => base.com(bracoF: (-150, -175), arma: 225),
        2 => base.com(bracoF: (100, 96), arma: 128, rastro: (222, 128)),
        3 => base.com(bracoF: (66, 62), arma: 78, rastro: (128, 78)),
        4 => base.com(bracoF: (48, 60), arma: 84),
        8 || 9 => base,
        _ => base.com(
          tronco: i < 4 ? 8 : null,
          arma: 152 + s * 3,
          bracoT: (30, 100),
        ),
      };
    case TipoDeArma.adaga:
      return switch (ataque) {
        0 => base.com(tronco: 6, bracoF: (-50, 50), arma: 95),
        1 => base.com(tronco: 2, bracoF: (-75, 40), arma: 95),
        2 => base.com(bracoF: (85, 90), arma: 92, rastro: (150, 92)),
        3 => base.com(bracoF: (70, 80), arma: 84, semRastro: true),
        4 => base.com(bracoF: (50, 70), arma: 90),
        8 || 9 => base,
        _ => base.com(
          tronco: i < 4 ? 8 : null,
          arma: 105 + s * 3,
          bracoT: (30, 100),
        ),
      };
    case TipoDeArma.cajado:
      return switch (ataque) {
        0 => base.com(bracoF: (50, 120), arma: 182, forca: .5),
        1 => base.com(bracoF: (90, 150), arma: 188, forca: 1),
        2 => base.com(
          tronco: 10,
          bracoF: (85, 95),
          arma: 135,
          semRastro: true,
          forca: 2,
        ),
        3 => base.com(
          tronco: 12,
          bracoF: (80, 90),
          arma: 130,
          semRastro: true,
          forca: 2,
        ),
        4 => base.com(tronco: 8, bracoF: (60, 80), arma: 150, forca: 1),
        6 || 7 => base.com(arma: 165),
        8 || 9 => base.com(bracoF: (120, 160), arma: 180, forca: 1),
        _ => base.com(
          bracoF: (28 + 2 * s, 62),
          bracoT: (-6, 24),
          arma: i < 4 ? 178 : 165,
        ),
      };
    case TipoDeArma.arco:
      return switch (ataque) {
        0 => base.com(
          tronco: -2,
          bracoT: (70, 86),
          bracoF: (30, 105),
          arma: 88,
          corda: true,
        ),
        1 => base.com(
          tronco: -6,
          bracoT: (86, 90),
          bracoF: (-92, 104),
          arma: 90,
          corda: true,
        ),
        2 => base.com(
          tronco: -4,
          bracoT: (86, 90),
          bracoF: (-88, 150),
          arma: 90,
          semRastro: true,
        ),
        3 => base.com(
          tronco: -4,
          bracoT: (84, 90),
          bracoF: (-84, 160),
          arma: 89,
          semRastro: true,
        ),
        4 => base.com(tronco: 0, bracoT: (70, 80), bracoF: (-30, 60), arma: 86),
        5 => base.com(bracoT: (45, 75), bracoF: (-6, 40), arma: 80),
        8 || 9 => base.com(bracoT: (150, 172), bracoF: (-8, 20), arma: 90),
        _ => base.com(
          bracoT: (30 + 2 * s, 66),
          bracoF: i < 4 ? (-8, 26) : null,
          arma: 76,
        ),
      };
    case TipoDeArma.katana:
      // As duas mãos na frente do corpo, e a ponta na altura dos olhos.
      if (i < 4) return base.com(bracoF: (30 + 2 * s, 78), arma: 128 + 2 * s);
      // Corre com a lâmina para trás.
      if (i < 10) return base.com(bracoF: (-14, 40), arma: -106);
      return switch (ataque) {
        // Vence de espada guardada.
        8 || 9 when arma.saca => _guardada.com(capa: ataque == 8 ? 2 : 4),
        _ => base,
      };
  }
}

/// De pé, em calma, com a katana na bainha.
const _guardada = Postura(
  (30, 43),
  -2,
  (12, 2),
  (-14, -16),
  (18, 46),
  (-22, 24),
  -64,
  capa: 2,
  apoiado: true,
  embainhada: true,
);

/// Os movimentos dos golpes, além dos quadros comuns da luta.
enum Gesto {
  /// Os três golpes da sequência. O dano entra no quadro [impacto].
  golpe1(6, .055, impacto: 2),
  golpe2(6, .055, impacto: 2),
  golpe3(8, .06, impacto: 3),

  /// Corrida baixa até o monstro.
  investida(2, .07, repete: true),

  /// Juntando força para o especial.
  carrega(4, .1, repete: true),
  salto(2, .1),
  mortal(8, .04, repete: true),
  queda(2, .06),
  pouso(5, .1),

  /// Arma erguida ou apontada, enquanto a magia acontece.
  conjura(3, .1),
  giro(4, .05, repete: true),

  /// Cai de joelhos, apoiado na arma. Só acontece contra o boss.
  derrota(5, .16);

  const Gesto(
    this.quadros,
    this.tempo, {
    this.repete = false,
    this.impacto = 0,
  });

  final int quadros;

  /// Segundos por quadro.
  final double tempo;
  final bool repete;
  final int impacto;

  /// Segundos até o golpe acertar.
  double get preparo => impacto * tempo;
}

extension GestosDaArma on TipoDeArma {
  /// Os que a coreografia deste tipo de arma usa.
  List<Gesto> get gestos => switch (this) {
    TipoDeArma.espada ||
    TipoDeArma.machado ||
    TipoDeArma.adaga ||
    TipoDeArma.katana => Gesto.values,
    TipoDeArma.cajado => const [
      Gesto.golpe1,
      Gesto.golpe2,
      Gesto.golpe3,
      Gesto.carrega,
      Gesto.pouso,
      Gesto.conjura,
      Gesto.derrota,
    ],
    TipoDeArma.arco => const [
      Gesto.golpe1,
      Gesto.golpe2,
      Gesto.golpe3,
      Gesto.carrega,
      Gesto.mortal,
      Gesto.pouso,
      Gesto.conjura,
      Gesto.derrota,
    ],
  };
}

/// Postura com os pés no chão. [x] é o quadril.
Postura _p(
  double x,
  double tronco,
  Ponto pernaF,
  Ponto pernaT,
  Ponto bracoF,
  Ponto bracoT,
  double arma, {
  double capa = 2,
  double forca = 0,
  bool? corda,
  bool virada = false,
  bool embainhada = false,
  bool umaMao = false,
}) => Postura(
  (x, 43),
  tronco,
  pernaF,
  pernaT,
  bracoF,
  bracoT,
  arma,
  capa: capa,
  forca: forca,
  corda: corda,
  virada: virada,
  apoiado: true,
  embainhada: embainhada,
  umaMao: umaMao,
);

Postura posturaDoGesto(Gesto gesto, int i, Arma arma) {
  final parado = posturaDaLuta(0, arma);
  // Volta da última postura para a guarda.
  Postura volta(Postura p, double f) => p.ate(parado, f).com();
  final tremula = i.isEven ? 0.0 : 3.0;

  // Encolhido, girando no ar. Serve a todas as armas.
  if (gesto == Gesto.mortal) {
    return Postura(
      const (30, 40),
      44,
      const (104, -22),
      const (82, -34),
      const (60, 20),
      const (70, 30),
      -30,
      capa: 5,
      giro: 45.0 * i,
    );
  }
  if (gesto == Gesto.derrota) return _derrota(i, arma);
  switch (arma.tipo) {
    case TipoDeArma.espada || TipoDeArma.machado || TipoDeArma.adaga:
      return _corpoACorpo(gesto, i, arma, volta, tremula);
    case TipoDeArma.cajado:
      return _comCajado(gesto, i, volta, tremula);
    case TipoDeArma.arco:
      return _comArco(gesto, i, volta, tremula);
    case TipoDeArma.katana:
      return _comKatana(gesto, i, arma, volta, tremula) ??
          _corpoACorpo(gesto, i, arma, volta, tremula);
  }
}

/// O que a katana faz do seu jeito. O resto, nulo, é igual ao do machado.
Postura? _comKatana(
  Gesto gesto,
  int i,
  Arma arma,
  Postura Function(Postura, double) volta,
  double tremula,
) {
  if (!arma.saca) {
    // A naginata, de cabo comprido
    return switch (gesto) {
      Gesto.carrega => _p(
        29,
        8,
        (58, 8),
        (-50, -34),
        (4, 70),
        (0, 0),
        -58,
        capa: 3 + tremula,
      ),
      Gesto.conjura => _p(
        30,
        -2,
        (16, 2),
        (-18, -16),
        (46, 92),
        (0, 0),
        180,
        capa: 3 + tremula,
      ),
      _ => null,
    };
  }
  // Agachado, com a mão no cabo, pronto para sacar.
  final pronto = _p(
    27,
    24,
    (70, -8),
    (-46, -68),
    (-14, 64),
    (-30, 0),
    -68,
    capa: 3,
    embainhada: true,
  );
  switch (gesto) {
    case Gesto.golpe2:
      // O saque: a lâmina sai da bainha já cortando para cima.
      final bate = _p(
        39,
        14,
        (58, 6),
        (-56, -50),
        (92, 104),
        (-40, 10),
        108,
        capa: 8,
        virada: true,
        umaMao: true,
      );
      final solta = _p(
        38,
        2,
        (50, 6),
        (-52, -46),
        (140, 160),
        (-40, 4),
        176,
        capa: 2,
        virada: true,
        umaMao: true,
      );
      return switch (i) {
        0 || 1 => pronto,
        2 => bate,
        3 => solta,
        4 => solta.com(capa: 0),
        _ => volta(solta, .5),
      };
    case Gesto.golpe3:
      // O corte único, na horizontal, com o corpo todo.
      final bate = _p(
        38,
        33,
        (84, 8),
        (-62, -68),
        (92, 92),
        (-62, -70),
        94,
        capa: 12,
        umaMao: true,
      );
      return switch (i) {
        0 => pronto,
        1 => pronto.com(q: const (26, 43), tronco: 30, capa: 5),
        2 => pronto.com(q: const (25, 43), tronco: 34, capa: 7),
        3 => bate,
        4 => bate.com(capa: 9),
        5 => bate.com(tronco: 30, capa: 6),
        6 => volta(bate, .4),
        _ => volta(bate, .75),
      };
    case Gesto.investida:
      return pronto.com(
        q: const (32, 43),
        tronco: 46,
        pernaF: const (84, 0),
        pernaT: const (-60, -78),
        capa: 12 + tremula,
      );
    case Gesto.carrega:
      return pronto.com(capa: 3 + tremula);
    case Gesto.conjura:
      // Guarda a espada, devagar.
      return switch (i) {
        0 => _p(
          30,
          2,
          (14, 2),
          (-16, -18),
          (60, 74),
          (-22, 24),
          -84,
          umaMao: true,
        ),
        1 => _p(
          30,
          0,
          (14, 2),
          (-16, -18),
          (40, 60),
          (-22, 24),
          -72,
          umaMao: true,
        ),
        _ => _guardada,
      };
    case _:
      return null;
  }
}

/// Cambaleia, crava a arma no chão, dobra os joelhos e baixa a cabeça.
Postura _derrota(int i, Arma arma) {
  final arco = arma.tipo == TipoDeArma.arco;
  // O cajado se apoia no pé, e não na ponta que brilha.
  final cajado = arma.tipo == TipoDeArma.cajado ? 180.0 : 0.0;
  final ferido = posturaDaLuta(16, arma);
  final deJoelhos = _p(
    30,
    22,
    (86, -4),
    (6, -86),
    arco ? (24, 40) : (58, 96),
    (40, 60),
    arco ? 84 : cajado + 4,
    capa: 1,
  );
  final caido = _p(
    30,
    40,
    (86, -4),
    (6, -86),
    arco ? (14, 26) : (44, 92),
    (26, 40),
    arco ? 80 : cajado + 8,
    capa: 0,
  );
  return switch (i) {
    0 => ferido,
    1 => ferido.ate(deJoelhos, .5),
    2 => deJoelhos,
    3 => deJoelhos.ate(caido, .6),
    _ => caido,
  };
}

Postura _corpoACorpo(
  Gesto gesto,
  int i,
  Arma arma,
  Postura Function(Postura, double) volta,
  double tremula,
) {
  final tipo = arma.tipo;
  final machado = tipo == TipoDeArma.machado || tipo == TipoDeArma.katana;
  final adaga = tipo == TipoDeArma.adaga;
  // A lâmina curva nunca estoca: acertaria com as costas.
  final estoca = adaga && !arma.curva;
  // Fica mais em pé, para quem corta ser a parte de dentro.
  final curva = arma.curva ? 34.0 : 0.0;
  switch (gesto) {
    case Gesto.golpe1:
      // De cima para baixo. A adaga reta estoca.
      final armado = estoca
          ? _p(27, 8, (36, -4), (-34, -46), (-52, 58), (44, 104), 90)
          : machado
          ? _p(25, -16, (24, 6), (-12, -28), (-150, -172), (0, 0), -138)
          : _p(26, -14, (22, 4), (-12, -26), (-140, -170), (45, 80), -130);
      final bate = estoca
          ? _p(39, 30, (74, 6), (-56, -62), (88, 90), (-50, -72), 90, capa: 9)
          : machado
          ? _p(38, 30, (66, 4), (-50, -54), (66, 74), (0, 0), 66, capa: 9)
          : _p(
              38,
              22,
              (62, 4),
              (-50, -52),
              (76, 82),
              (-24, 6),
              74 + curva,
              capa: 9,
            );
      final solta = estoca
          ? _p(38, 24, (70, 6), (-54, -58), (70, 88), (-40, -60), 90, capa: 6)
          : machado
          ? _p(39, 38, (68, 4), (-54, -56), (40, 48), (0, 0), 28, capa: 7)
          : _p(
              39,
              28,
              (66, 4),
              (-54, -54),
              (42, 50),
              (-32, 0),
              22 + curva,
              capa: 7,
            );
      return switch (i) {
        0 => armado.com(q: const (28, 43), tronco: armado.tronco * .6),
        1 => armado,
        2 => bate,
        3 => solta,
        4 => solta.com(capa: 4),
        _ => volta(solta, .55),
      };
    case Gesto.golpe2 when arma.curva:
      // Outro corte de cima para baixo, com o gancho sempre para o monstro: ela
      // estica o braço e puxa.
      final armado = _p(28, -4, (30, 4), (-22, -32), (140, 166), (20, 70), 172);
      final bate = _p(
        39,
        26,
        (68, 4),
        (-54, -54),
        (92, 98),
        (-36, -6),
        116,
        capa: 8,
      );
      final solta = _p(
        37,
        20,
        (60, 6),
        (-52, -50),
        (56, 76),
        (-30, 0),
        92,
        capa: 6,
      );
      return switch (i) {
        0 => armado.com(tronco: 0),
        1 => armado,
        2 => bate,
        3 => solta,
        4 => solta.com(capa: 4),
        _ => volta(solta, .5),
      };
    case Gesto.golpe2:
      // De baixo para cima, com o fio virado.
      final armado = machado
          ? _p(
              34,
              30,
              (60, 6),
              (-46, -52),
              (-24, -50),
              (0, 0),
              -70,
              virada: true,
            )
          : _p(
              35,
              30,
              (60, 6),
              (-48, -52),
              (-8, -36),
              (40, 92),
              -36,
              virada: true,
            );
      final bate = machado
          ? _p(
              39,
              12,
              (58, 6),
              (-56, -50),
              (84, 100),
              (0, 0),
              106,
              capa: 7,
              virada: true,
            )
          : _p(
              39,
              12,
              (56, 6),
              (-58, -50),
              (104, 124),
              (-46, -40),
              116,
              capa: 7,
              virada: true,
            );
      final solta = machado
          ? _p(
              38,
              0,
              (50, 6),
              (-50, -46),
              (132, 154),
              (0, 0),
              172,
              capa: 0,
              virada: true,
            )
          : _p(
              38,
              0,
              (50, 6),
              (-52, -46),
              (150, 176),
              (-46, -30),
              200,
              capa: 0,
              virada: true,
            );
      return switch (i) {
        0 => armado.com(tronco: 24),
        1 => armado,
        2 => bate,
        3 => solta,
        4 => solta.com(capa: 2),
        _ => volta(solta, .5),
      };
    case Gesto.golpe3:
      // O mais forte: estocada da espada e pancada de cima das outras.
      final armado = tipo == TipoDeArma.espada
          ? _p(25, 6, (42, -4), (-40, -52), (-72, 58), (72, 86), 90)
          : _p(24, -22, (34, 8), (-8, -32), (-162, 176), (50, 100), -112);
      final bate = tipo == TipoDeArma.espada
          ? _p(41, 36, (80, 10), (-64, -66), (90, 90), (-72, -86), 90, capa: 12)
          : _p(
              41,
              42,
              (82, 8),
              (-62, -66),
              (54, 54),
              (-60, -80),
              44 + curva,
              capa: 12,
            );
      return switch (i) {
        0 => armado.com(tronco: armado.tronco * .5),
        1 => armado,
        2 => armado.com(q: const (24, 43), capa: 4),
        3 => bate,
        4 => bate.com(capa: 9),
        5 => bate.com(tronco: bate.tronco - 3, capa: 6),
        6 => volta(bate, .4),
        _ => volta(bate, .75),
      };
    case Gesto.investida when arma.curva:
      // Na frente do corpo: para trás, o gancho apontaria para o herói.
      return _p(
        33,
        44,
        (84, 0),
        const (-60, -78),
        const (64, 104),
        const (40, 112),
        128,
        capa: 12 + tremula,
      );
    case Gesto.investida:
      return _p(
        33,
        44,
        (84, 0),
        const (-60, -78),
        estoca ? const (92, 78) : const (-58, -84),
        const (40, 112),
        estoca ? 86 : -88,
        capa: 12 + tremula,
      );
    case Gesto.carrega:
      return adaga
          ? _p(
              28,
              24,
              (72, -8),
              (-44, -70),
              (62, 146),
              (-44, 16),
              112,
              capa: 3 + tremula,
            )
          : machado
          ? _p(
              30,
              -6,
              (40, 8),
              (-38, -28),
              (168, 176),
              (0, 0),
              186,
              capa: 3 + tremula,
            )
          : _p(
              29,
              4,
              (54, 10),
              (-50, -32),
              (42, 138),
              (66, 146),
              180,
              capa: 3 + tremula,
            );
    case Gesto.salto:
      return Postura(
        const (30, 41),
        14,
        const (64, -36),
        const (-60, -112),
        const (-160, -142),
        const (-140, -150),
        machado ? 214 : 226,
        capa: -3 - tremula,
      );
    case Gesto.queda:
      return Postura(
        const (31, 41),
        34,
        const (86, -16),
        const (-80, -116),
        const (72, 50),
        const (54, 42),
        36,
        capa: 7 + tremula,
      );
    case Gesto.pouso:
      final baixo = adaga
          ? _p(
              30,
              40,
              (94, -6),
              (-64, -78),
              arma.curva ? const (58, 96) : const (-64, -84),
              (42, 22),
              arma.curva ? 124 : -92,
              capa: 6,
            )
          : _p(30, 42, (94, -6), (-74, -56), (52, 46), (52, 40), 50, capa: 6);
      return i < 3
          ? baixo.com(capa: 6.0 - 2 * i)
          : volta(baixo, i == 3 ? .4 : .8);
    case Gesto.conjura:
      return adaga
          ? _p(
              30,
              0,
              (14, 2),
              (-16, -18),
              (34, 26),
              (-14, 10),
              62,
              capa: 3 + tremula,
            )
          : _p(
              30,
              -4,
              (22, 2),
              (-20, -18),
              (160, 178),
              (30, 64),
              180,
              capa: 4 + tremula,
            );
    case Gesto.giro || Gesto.mortal || Gesto.derrota:
      final aberto = _p(
        31,
        10,
        (44, 0),
        (-34, -38),
        (86, 90),
        (-80, -92),
        90,
        capa: 8,
      );
      return switch (i) {
        0 => aberto,
        1 => aberto.com(tronco: 4, bracoF: const (30, 40), arma: 60),
        2 => aberto.com(deCostas: true),
        _ => aberto.com(
          tronco: 4,
          bracoF: const (30, 40),
          arma: 60,
          deCostas: true,
        ),
      };
  }
}

Postura _comCajado(
  Gesto gesto,
  int i,
  Postura Function(Postura, double) volta,
  double tremula,
) {
  switch (gesto) {
    case Gesto.golpe1:
      final armado = _p(
        28,
        -6,
        (18, 4),
        (-14, -22),
        (84, 148),
        (30, 60),
        186,
        forca: 1,
      );
      final lanca = _p(
        34,
        14,
        (48, 2),
        (-34, -40),
        (86, 94),
        (-20, 20),
        126,
        capa: 7,
        forca: 2,
      );
      return switch (i) {
        0 => armado.com(bracoF: const (50, 118), arma: 182, forca: .5),
        1 => armado,
        2 => lanca,
        3 => lanca.com(tronco: 16, capa: 5, forca: 2),
        4 => lanca.com(tronco: 10, bracoF: const (64, 84), arma: 146, forca: 1),
        _ => volta(lanca, .6),
      };
    case Gesto.golpe2:
      // De baixo para cima, com o cajado inclinado para trás.
      final armado = _p(
        31,
        12,
        (40, 0),
        (-30, -36),
        (6, 44),
        (24, 70),
        150,
        forca: 1,
      );
      final lanca = _p(
        32,
        -6,
        (40, 2),
        (-28, -34),
        (112, 140),
        (-40, -10),
        158,
        capa: 3,
        forca: 2,
      );
      return switch (i) {
        0 => armado.com(tronco: 8, forca: .5),
        1 => armado,
        2 => lanca,
        3 => lanca.com(tronco: -8, forca: 2),
        4 => lanca.com(tronco: -4, forca: 1),
        _ => volta(lanca, .6),
      };
    case Gesto.golpe3:
      // Ergue o cajado e bate com ele no chão.
      final armado = _p(
        28,
        -10,
        (20, 4),
        (-16, -24),
        (134, 168),
        (112, 150),
        180,
        forca: 1.5,
      );
      final bate = _p(
        33,
        14,
        (52, 2),
        (-36, -44),
        (58, 78),
        (96, 108),
        176,
        capa: 8,
        forca: 2,
      );
      return switch (i) {
        0 => armado.com(bracoF: const (90, 140), forca: 1),
        1 => armado,
        2 => armado.com(tronco: -12, forca: 2),
        3 => bate,
        4 => bate.com(capa: 6, forca: 2),
        5 => bate.com(capa: 4, forca: 1),
        6 => volta(bate, .4),
        _ => volta(bate, .75),
      };
    case Gesto.carrega:
      // Flutuando, de braços abertos.
      return Postura(
        const (30, 42),
        -5,
        (22, -14 - tremula),
        (-12, -34 + tremula),
        (118, 160 + tremula),
        (-108, -138 - tremula),
        180,
        capa: 4 + tremula,
        forca: 1 + tremula / 3,
      );
    case Gesto.pouso:
      final baixo = _p(
        30,
        24,
        (80, -4),
        (-50, -62),
        (62, 84),
        (30, 40),
        172,
        forca: 1,
      );
      return i < 3 ? baixo.com(forca: 1) : volta(baixo, i == 3 ? .4 : .8);
    case _:
      return _p(
        33,
        14,
        (50, 2),
        (-34, -42),
        (88, 92),
        (78, 96),
        122,
        capa: 6 + tremula,
        forca: 2,
      );
  }
}

Postura _comArco(
  Gesto gesto,
  int i,
  Postura Function(Postura, double) volta,
  double tremula,
) {
  /// O tiro reto, em pé ou de joelho, com a corda [puxada] ou solta.
  Postura tiro({
    required bool? puxada,
    bool joelho = false,
    double tronco = -6,
    double capa = 1,
  }) => _p(
    29,
    tronco,
    joelho ? (88, 0) : (26, 6),
    joelho ? (-14, -88) : (-24, -28),
    puxada == true ? (-92, 104) : (-88, 154),
    (86, 90),
    90,
    capa: capa,
    corda: puxada,
  );
  switch (gesto) {
    case Gesto.golpe1 || Gesto.golpe2:
      final joelho = gesto == Gesto.golpe2;
      final comeco = tiro(puxada: true, joelho: joelho, tronco: -2);
      return switch (i) {
        0 => comeco.com(
          bracoF: const (30, 105),
          bracoT: const (70, 86),
          corda: true,
        ),
        1 => tiro(puxada: true, joelho: joelho),
        2 => tiro(puxada: null, joelho: joelho, capa: 3),
        3 => tiro(puxada: null, joelho: joelho, tronco: -4, capa: 4),
        4 => tiro(puxada: null, joelho: joelho, tronco: -2, capa: 2),
        _ => volta(tiro(puxada: null, joelho: joelho), .6),
      };
    case Gesto.golpe3:
      final cheio = tiro(puxada: true, tronco: -10);
      return switch (i) {
        0 => cheio.com(
          tronco: -4,
          bracoF: const (20, 105),
          bracoT: const (74, 88),
          corda: true,
        ),
        1 => cheio,
        2 => cheio.com(tronco: -12, corda: true),
        3 => tiro(puxada: null, tronco: -14, capa: 6),
        4 => tiro(puxada: null, tronco: -10, capa: 5),
        5 => tiro(puxada: null, tronco: -6, capa: 3),
        6 => volta(tiro(puxada: null), .4),
        _ => volta(tiro(puxada: null), .75),
      };
    case Gesto.carrega:
      return tiro(puxada: true, joelho: true, tronco: -8, capa: 2 + tremula);
    case Gesto.conjura:
      // Mira no céu e solta no último quadro.
      return _p(
        28,
        -18,
        (30, 6),
        (-30, -28),
        i < 2 ? (-46, 150) : (-40, 190),
        (134, 138),
        136,
        capa: 2 + tremula,
        corda: i < 2 ? true : null,
      );
    case Gesto.pouso:
      final baixo = _p(30, 34, (92, -6), (-64, -74), (30, 40), (70, 40), 60);
      return i < 3 ? baixo : volta(baixo, i == 3 ? .4 : .8);
    case _:
      return _p(
        33,
        36,
        (70, 0),
        (-52, -72),
        (-20, 40),
        (50, 80),
        70,
        capa: 10 + tremula,
      );
  }
}
