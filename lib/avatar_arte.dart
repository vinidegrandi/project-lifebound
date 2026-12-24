/// Desenha o herói a partir do [Avatar], quadro a quadro. Só Dart, sem Flutter.
///
/// Corpo, cabelo, traje, chapéu e arma são peças separadas sobre o mesmo boneco
/// articulado: um equipamento novo se move em todas as animações.
library;

import 'dart:math';

import 'arte_itens.dart';
import 'avatar.dart';
import 'equipamento.dart';
import 'tela.dart';

const _batata = [0x6b4a26, 0x9a7038, 0xc79d55, 0xe6c684];
const _miolo = [0xb59a4e, 0xd9c274, 0xf1e2a0, 0xfff6cf];
const _carne = [0x5a2417, 0x8f4222, 0xc06a30, 0xe39a4e];

/// A mesma cor na sombra, para o braço e a perna de trás.
Rampa _naSombra(Rampa cor) => [
  for (final c in cor)
    (c >> 16) * 7 ~/ 10 << 16 |
        (c >> 8 & 255) * 7 ~/ 10 << 8 |
        (c & 255) * 3 ~/ 4,
];

class _Corpo {
  _Corpo(this.v)
    : eq = v.equipamento,
      torso = visualDo(v.equipamento.torso).torso,
      pernas = visualDo(v.equipamento.pernas).pernas,
      pes = visualDo(v.equipamento.pes).pes,
      alto = v.altura.escala * (v.sexo == Sexo.mulher ? .97 : 1),
      largo = v.largura.escala * (v.sexo == Sexo.mulher ? .92 : 1);

  final Avatar v;
  final Equipamento eq;
  final VisualDoTorso torso;
  final VisualDasPernas pernas;
  final VisualDosPes pes;
  final double alto, largo;

  List<int> get pele => v.pele.rampa;
  bool get mulher => v.sexo == Sexo.mulher;

  /// Braços e pernas engrossam menos que o tronco.
  double get membros => 1 + (largo - 1) * .75;

  /// Manga, mão e punho. O manto abre no pulso.
  void braco(Tela t, Ponto o, Ponto c, Ponto m, double k, {bool tras = false}) {
    final manga = torso.manga;
    final cor = manga == null
        ? pele
        : tras
        ? torso.mangaDeTras ?? _naSombra(manga)
        : manga;
    final g = membros * k;
    final largaNoPulso = torso.pulsoLargo;
    t.membro(o, c, 2.6 * g, 2.3 * g, cor);
    if (largaNoPulso) t.elipse(m, 1.9 * k, 1.9 * k, pele);
    final pulso = largaNoPulso
        ? (c.$1 + (m.$1 - c.$1) * .72, c.$2 + (m.$2 - c.$2) * .72)
        : m;
    t.membro(c, pulso, 2.3 * g, largaNoPulso ? 3.2 * k : 2.0 * g, cor);
    if (torso.punho case final punho?) {
      Ponto entre(double f) =>
          (c.$1 + (m.$1 - c.$1) * f, c.$2 + (m.$2 - c.$2) * f);
      t.membro(entre(.35), entre(.7), 2.3 * g, 2.2 * g, punho);
    }
    if (!largaNoPulso) {
      t.elipse(m, 1.9 * k, 1.8 * k, torso.luva ?? pele);
    }
  }

  /// [q] é o quadril e [p], o peito. [d] é para onde ele olha: 1 é a direita.
  void tronco(Tela t, Ponto q, Ponto p, int d, double k) {
    final aMostra = torso.tronco == null;
    final cor = torso.tronco ?? pele;
    final peito = torso.peito ?? cor;
    final l = largo * k;
    Ponto entre(double f, [double x = 0]) =>
        (q.$1 + (p.$1 - q.$1) * f + d * x, q.$2 + (p.$2 - q.$2) * f);
    if (mulher) {
      final c = entre(.45);
      t.membro(q, c, 4.5 * l, 3.7 * l, cor);
      t.membro(c, p, 3.7 * l, 4.8 * l, peito);
      t.membro(
        entre(.9, 1.2 * l),
        entre(.75, 1.6 * l),
        3.6 * l,
        3.4 * l,
        peito,
      );
    } else {
      t.membro(q, p, 4.2 * l, 5.6 * l, cor);
      if (aMostra) {
        // Peitoral e abdômen
        final (x, y) = entre(.62, 1);
        for (final i in [0, 1, 2, 3]) {
          t.ponto(x + d * i, y, pele[1]);
        }
        t.ponto(x + d * 2, y + 3, pele[1]);
        t.ponto(x + d * 2, y + 5, pele[1]);
      }
    }
    if (torso.marca case final marca?) _marca(t, marca, entre, l);
    if (torso.tira case final tira?) {
      final s = torso.tiraParaTras ? -1 : 1;
      if (torso.pulsoLargo) {
        t.membro(entre(.95, 3.2 * l), entre(.1, 2.6 * l), .8, .8, tira);
      } else {
        t.membro(entre(1.15, 3 * l * s), entre(.1, -3.4 * l * s), .9, .9, tira);
      }
    }
    t.membro(
      (q.$1 - 3 * l, q.$2 - .5),
      (q.$1 + 3 * l, q.$2 - .5),
      1.5,
      1.5,
      torso.cinto,
    );
    t.ponto(q.$1 + d * 2, q.$2 - 1, Tintas.ouro[3]);
  }

  /// O desenho do peito. Em [entre], a altura vai de 0, no quadril, a 1.
  void _marca(
    Tela t,
    Marca marca,
    Ponto Function(double, [double]) entre,
    double l,
  ) {
    final cor = torso.corDaMarca;
    void p(double f, double x, int tom) {
      final (a, b) = entre(f, x);
      t.ponto(a, b, cor[tom]);
    }

    switch (marca) {
      case Marca.cruz:
        for (var y = .3; y < 1.05; y += .1) {
          p(y, 2 * l, 2);
          p(y, 2 * l + 1, 2);
        }
        for (var x = -.5; x < 4.5; x++) {
          p(.8, x * l, 2);
          p(.7, x * l, 2);
        }
      case Marca.sol:
        final c = entre(.72, 2 * l);
        for (var a = 0; a < 360; a += 45) {
          final (x, y) = anda(c, a.toDouble(), 3);
          t.ponto(x, y, cor[2]);
        }
        t.elipse(c, 1.5, 1.5, cor);
      case Marca.escamas:
        for (var i = 0; i < 4; i++) {
          for (var x = -2.0; x <= 4; x += 2) {
            p(.25 + i * .24, x + (i.isEven ? 0 : 1), i == 3 ? 3 : 2);
          }
        }
      case Marca.botoes:
        for (final f in const [.3, .55, .8, 1.05]) {
          p(f, 3 * l, 3);
        }
      case Marca.malha:
        for (var i = 0; i < 5; i++) {
          for (var x = -3.0; x <= 4; x += 2) {
            p(.2 + i * .2, x + (i.isEven ? 0 : 1), 1);
          }
        }
      case Marca.estrelas:
        for (final (f, x) in const [(.95, 1.0), (.65, 3.0), (.4, 0.0)]) {
          p(f, x * l, 3);
          p(f, x * l + 1, 1);
          p(f, x * l - 1, 1);
        }
      case Marca.costelas:
        for (final f in const [.4, .62, .84]) {
          for (var x = 0.0; x <= 4; x++) {
            p(f + (x > 2 ? .06 : 0), x * l, x == 4 ? 1 : 2);
          }
        }
      case Marca.laco:
        for (final f in const [.6, .8, 1.0]) {
          p(f, 2 * l, 3);
          p(f - .1, 3 * l, 2);
          p(f, 4 * l, 3);
        }
      case Marca.folhas:
        for (final (f, x) in const [
          (.35, 2.0),
          (.5, 1.0),
          (.65, 2.0),
          (.8, 3.0),
          (.95, 2.0),
        ]) {
          p(f, x * l, 2);
          p(f + .08, x * l + 1, 3);
        }
    }
  }

  void ombro(Tela t, Ponto o, int d, double k) {
    final cor = torso.ombreira ?? torso.manga;
    if (cor == null) return;
    if (torso.ombreira == null) {
      t.elipse((o.$1, o.$2 + .5), 2.9 * membros * k, 2.5 * membros * k, cor);
      return;
    }
    switch (torso.tipoDeOmbreira) {
      case Ombreira.pelo:
        for (final (x, y) in [(-3.0, 1.0), (2.6, 1.2), (0.0, -.6)]) {
          t.elipse((o.$1 + x * k, o.$2 + y * k), 3 * k, 2.8 * k, cor);
        }
      case Ombreira.placa:
        t.elipse((o.$1, o.$2 + .5), 3.7 * membros * k, 3.3 * membros * k, cor);
      case Ombreira.espinhos:
        for (final (x, y) in const [(-5.0, -4.0), (0.0, -6.0)]) {
          t.membro(
            o,
            (o.$1 + d * x * k, o.$2 + y * k),
            1.6 * k,
            .4,
            cor == Tintas.breu ? Tintas.ferro : cor,
          );
        }
        t.elipse((o.$1, o.$2 + .5), 3.7 * membros * k, 3.3 * membros * k, cor);
      case Ombreira.penas:
        for (final (x, y) in const [(-6.0, 5.0), (-3.0, 7.0), (0.6, 7.6)]) {
          t.membro(o, (o.$1 + d * x * k, o.$2 + y * k), 2.4 * k, .9 * k, cor);
        }
        t.elipse((o.$1, o.$2), 3.4 * k, 2.8 * k, cor);
    }
  }

  /// Gola ou cachecol, que cobre o pescoço.
  void gola(Tela t, Ponto o, int d, double k) {
    if (torso.gola case final cor?) {
      t.membro(
        (o.$1 - d * 3 * k, o.$2 - 1.6 * k),
        (o.$1 + d * 3 * k, o.$2 - 1 * k),
        2 * k,
        2 * k,
        cor,
      );
    }
  }

  /// Da coxa ao pé. [q], [j] e [pe] são quadril, joelho e pé. Os raios seguem
  /// a [medida] de cada cena.
  void perna(
    Tela t,
    Ponto q,
    Ponto j,
    Ponto pe,
    int d, {
    required bool tras,
    required ({double coxa, double joelho, double canela, double pe}) medida,
  }) {
    final cor = tras ? pernas.tras ?? _naSombra(pernas.cor) : pernas.cor;
    final bota = tras ? pes.tras ?? _naSombra(pes.cor) : pes.cor;
    final g = membros;
    final m = medida;
    t.membro(q, j, m.coxa * g, m.joelho * g, cor);
    t.membro(j, pe, (m.joelho - .1) * g, m.canela * g, cor);
    if (pernas.joelheira case final joelheira?) {
      t.elipse(
        (j.$1 + d * .6, j.$2),
        (m.joelho - .3) * g,
        (m.joelho - .1) * g,
        tras ? _naSombra(joelheira) : joelheira,
      );
    }
    final meio = ((j.$1 + pe.$1) / 2, (j.$2 + pe.$2) / 2);
    if (!identical(pes.cor, pernas.cor)) {
      t.membro(meio, pe, (m.canela + .4) * g, (m.canela + .2) * g, bota);
    }
    if (pes.cano case final cano?) {
      t.membro(
        (meio.$1 - 1.6 * g, meio.$2),
        (meio.$1 + 1.6 * g, meio.$2),
        1.3,
        1.3,
        tras ? _naSombra(cano) : cano,
      );
    }
    t.membro(
      (pe.$1 - d * .5, pe.$2 + 1),
      (pe.$1 + d * m.pe, pe.$2 + 1.4),
      1.7,
      1.4,
      bota,
    );
    if (pes.garras) {
      final (x, y) = (pe.$1 + d * (m.pe + 1.4), pe.$2 + 2);
      t.ponto(x, y, Tintas.osso[3]);
      t.ponto(x - d * 2, y, Tintas.osso[3]);
    }
  }

  // ------------------------------------------------------------------ cabeça

  /// Cabelo que cai por trás do corpo. Vai antes do tronco.
  void cabeloDeTras(Tela t, Ponto h, int d, double k, double vento) {
    final cor = v.corDoCabelo.rampa;
    Ponto em(double x, double y) => (h.$1 + d * x * k, h.$2 + y * k);
    switch (v.cabelo) {
      case Cabelo.longo:
        t.membro(em(-3, -1), em(-6.5 - vento, 11), 4.8 * k, 4.4 * k, cor);
        t.membro(
          em(-6.5 - vento, 11),
          em(-7 - vento * 2, 20),
          4.4 * k,
          2 * k,
          cor,
        );
      case Cabelo.rabo:
        t.membro(em(-6, -4), em(-10.5 - vento, 0), 1.6 * k, 2.8 * k, cor);
        t.membro(
          em(-10.5 - vento, 0),
          em(-11 - vento * 2, 10),
          2.8 * k,
          1.1 * k,
          cor,
        );
        t.elipse(em(-6.8, -3.6), 1.4 * k, 1.6 * k, Tintas.vermelho);
      case Cabelo.tranca:
        for (var i = 0; i < 5; i++) {
          t.elipse(
            em(-6 - vento * i * .35 - (i.isOdd ? .8 : 0), 3.0 + i * 3.4),
            (2.7 - i * .15) * k,
            2.3 * k,
            cor,
          );
        }
        t.elipse(em(-6 - vento * 1.7, 18.6), 1.3 * k, 1.5 * k, Tintas.vermelho);
      case _:
        break;
    }
  }

  void cabeca(
    Tela t,
    Ponto h,
    int d,
    double k, {
    bool coberta = false,
    bool pisca = false,
    double boca = 0,
    double vento = 0,
  }) {
    final chapeu = coberta ? eq.cabeca : null;
    if (chapeu != null && elmoFechado(chapeu)) {
      return desenharChapeu(t, chapeu, h, d, k, vento: vento);
    }
    Ponto em(double x, double y) => (h.$1 + d * x * k, h.$2 + y * k);
    void p(double x, double y, int c) {
      final (a, b) = em(x, y);
      t.ponto(a, b, c);
    }

    final cor = v.corDoCabelo.rampa;
    var corte = v.cabelo;
    // Volume que não cabe debaixo do chapéu.
    if (chapeu != null && corte == Cabelo.topete) corte = Cabelo.raspado;

    final r = corte == Cabelo.raspado ? 5.8 : 6.2;
    if (corte == Cabelo.cacheado) {
      for (final (x, y) in const [
        (-6.0, 3.0),
        (-7.4, -1.4),
        (-5.6, -5.8),
        (-1.2, -8.2),
        (3.0, -7.0),
      ]) {
        t.elipse(em(x, y), 3.7 * k, 3.6 * k, cor);
      }
    }
    if (corte == Cabelo.medio) {
      t.membro(em(-3.4, -2), em(-5, 6.4), 4.2 * k, 3 * k, cor);
    }
    if (corte == Cabelo.careca || corte == Cabelo.topete) {
      t.elipse(em(0, -.6), 6.6 * k, 6.9 * k, pele);
    } else {
      t.elipse(em(-1.4, -1.4), r * k, r * k, cor);
      t.elipse(em(1.6, .4), 5 * k, 6 * k, pele);
    }
    if (v.barba && !mulher) {
      t.membro(
        em(3.6, 5 + boca),
        em(-2.4, 4 + boca * .5),
        1.7 * k,
        2.2 * k,
        cor,
      );
    }
    switch (corte) {
      case Cabelo.careca:
        p(1, -4, pele[3]);
      case Cabelo.raspado:
        t.membro(em(2.4, -5.8), em(-3, -5), 1 * k, 2 * k, cor);
      case Cabelo.curto:
        t.membro(em(3.6, -6.6), em(-3, -6), 1.5 * k, 2.2 * k, cor);
      case Cabelo.cacheado:
        for (final (x, y) in const [(4.2, -5.6), (.6, -6.0), (-3.4, -3.0)]) {
          t.elipse(em(x, y), 2.6 * k, 2.5 * k, cor);
        }
      case Cabelo.topete:
        t.membro(em(-6.6, -1.6), em(-5, -6.6), 1.4 * k, 2.6 * k, cor);
        t.membro(em(-5, -6.6), em(.4, -9.2), 2.6 * k, 3 * k, cor);
        t.membro(em(.4, -9.2), em(4.6, -7.4), 3 * k, 1.5 * k, cor);
      case Cabelo.medio || Cabelo.longo:
        t.membro(em(3.8, -5.6), em(-3, -6), 1.8 * k, 2.6 * k, cor);
        t.membro(em(-1.2, -4), em(-2.8, 4.6), 2 * k, 1.4 * k, cor);
      case Cabelo.rabo || Cabelo.tranca:
        t.membro(em(3.4, -6.2), em(-4, -4.6), 1.5 * k, 2.4 * k, cor);
        t.membro(em(-.6, -4), em(-1.4, 1), 1 * k, .8 * k, cor);
    }
    if (corte.index < Cabelo.medio.index || corte.index > Cabelo.longo.index) {
      p(-2, 1, pele[1]);
      p(-2, 2, pele[1]);
    }
    // Nariz, olho, sobrancelha e boca
    p(6.6, 1, pele[2]);
    p(6.6, 2, pele[1]);
    p(4, 0, pisca ? pele[1] : contorno);
    // Em pele escura, o olho some sem o branco.
    if (!pisca && v.pele.index >= Pele.negra.index) p(5, 0, Tintas.osso[2]);
    if (mulher) {
      if (!pisca) p(4, 1, contorno);
      p(3, 0, pisca ? pele[1] : contorno);
      p(4, -3, cor[1]);
      p(5, 4, 0xb0463f);
    } else {
      p(4, -2, corte == Cabelo.careca ? pele[0] : cor[1]);
      p(5, -2, corte == Cabelo.careca ? pele[0] : cor[1]);
      if (!v.barba) p(5, 4, pele[0]);
    }
    if (boca > 0) p(5, 3, contorno);

    if (chapeu != null) desenharChapeu(t, chapeu, h, d, k, vento: vento);
  }
}

// ----------------------------------------------------------------------- luta

/// Ângulos do boneco, virado para a direita.
class _Pose {
  const _Pose(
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

  _Pose com({
    double? tronco,
    Ponto? bracoF,
    Ponto? bracoT,
    double? arma,
    bool semRastro = false,
    Ponto? rastro,
    double forca = 0,
    bool? corda,
  }) => _Pose(
    q,
    tronco ?? this.tronco,
    pernaF,
    pernaT,
    bracoF ?? this.bracoF,
    bracoT ?? this.bracoT,
    arma ?? this.arma,
    capa: capa,
    rastro: semRastro ? null : rastro ?? this.rastro,
    forca: forca,
    corda: corda,
  );
}

/// 0-3 parado, 4-9 correndo, 10-15 ataque, 16-17 ferido, 18-19 vitória.
/// O golpe acerta, ou o projétil sai, no quadro 12.
const quadrosDaLuta = 20;

_Pose _pose(int i, Arma arma) {
  final _Pose base;
  if (i < 4) {
    final s = sin(i / 4 * 2 * pi);
    base = _Pose(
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
    base = _Pose(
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
      _Pose((28, 43.5), -8, (16, 4), (-14, -22), (-60, -110), (40, 80), -160),
      _Pose(
        (28, 44),
        -12,
        (20, 4),
        (-12, -26),
        (-140, -170),
        (45, 80),
        -130,
        capa: -1,
      ),
      _Pose(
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
      _Pose(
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
      _Pose(
        (34, 45),
        18,
        (46, 0),
        (-30, -36),
        (50, 50),
        (-10, 40),
        56,
        capa: 5,
      ),
      _Pose(
        (31, 43.5),
        8,
        (24, 0),
        (-18, -24),
        (25, 70),
        (15, 60),
        110,
        capa: 2,
      ),
      _Pose(
        (27, 44),
        -18,
        (30, 10),
        (-4, -26),
        (-20, 40),
        (60, 110),
        110,
        capa: -3,
      ),
      _Pose(
        (28, 43.5),
        -9,
        (22, 6),
        (-8, -20),
        (0, 60),
        (50, 100),
        125,
        capa: -1,
      ),
      _Pose(
        (30, 43),
        -3,
        (12, 0),
        (-14, -14),
        (165, 178),
        (20, 60),
        180,
        capa: 2,
      ),
      _Pose(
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
  }
}

const larguraDaLuta = 112, alturaDaLuta = 94;

/// Onde o herói pisa, no quadro da luta.
const peNaLuta = (50.0, 92.0);

/// De onde sai a flecha ou a magia, a partir do pé, no quadro 12 do ataque.
Ponto saidaDoProjetil(Avatar v) {
  final alto = (v.altura.escala - 1) * 38;
  return v.equipamento.arma.tipo == TipoDeArma.cajado
      ? (38, -44 - alto)
      : (30, -41 - alto);
}

/// Com [soRoupa], sem arma, escudo e aljava, para mostrar uma peça na loja.
Tela desenharLuta(Avatar v, int quadro, {bool soRoupa = false}) {
  final eq = v.equipamento;
  final corpo = _Corpo(v);
  final torso = corpo.torso;
  final tipo = eq.arma.tipo;
  final p = _pose(quadro, eq.arma);
  final t = Tela(larguraDaLuta, alturaDaLuta, 20, 30);
  final alto = corpo.alto;
  final osso = 8.5 * alto;
  // O quadril sobe ou desce com as pernas, para os pés ficarem no chão.
  final q = (p.q.$1, p.q.$2 - (osso - 8.5) * 2);
  final peito = anda(q, 180 - p.tronco, 10 * alto);
  final ombro = anda(q, 180 - p.tronco, 14 * alto);
  final cabeca = anda(q, 180 - p.tronco * 1.1, 14 * alto + 7);
  final vento = p.capa * .5;
  const k = .9;

  if (v.cabelo.index < Cabelo.medio.index ||
      !elmoFechado(eq.cabeca) ||
      !v.cobreCabeca ||
      v.cabelo == Cabelo.longo) {
    corpo.cabeloDeTras(t, cabeca, 1, k, vento);
  }
  final (cx, cy) = ombro;
  if (torso.capa case final capa?) {
    final c = p.capa, a = alto * (torso.capaCurta ? .6 : 1);
    t.poligono(
      [
        (cx - 1, cy - 1),
        (cx - 5, cy + 1),
        (cx - 10 - c, cy + 22 * a),
        if (torso.capaRasgada) ...[
          (cx - 9 - c, cy + 26 * a),
          (cx - 7.6 - c * .8, cy + 20 * a),
          (cx - 6 - c * .6, cy + 27 * a),
          (cx - 4.4 - c * .5, cy + 20 * a),
          (cx - 3, cy + 24 * a),
        ] else
          (cx - 5 - c * .6, cy + 25 * a),
        (cx - 2, cy + 21 * a),
        (cx + 2, cy + 8),
      ],
      capa,
      0,
    );
    t.poligono(
      [
        (cx - 1, cy),
        (cx - 5, cy + 2),
        (cx - 8 - c, cy + 20 * a),
        (cx - 6 - c * .8, cy + 20 * a),
      ],
      capa,
      .5,
    );
  }
  if (tipo == TipoDeArma.arco && !soRoupa) {
    // Aljava
    final topo = (cx - 6.5, cy - 3);
    for (final x in const [-1.6, 0.4, 2.0]) {
      t.membro(
        (topo.$1 + x, topo.$2),
        (topo.$1 + x - 1.6, topo.$2 - 5),
        .6,
        .9,
        Tintas.osso,
      );
    }
    t.membro(topo, (cx - 3, cy + 9), 2.7, 2.3, Tintas.couro);
  }

  (Ponto, Ponto) perna(Ponto a) {
    final j = anda(q, a.$1, osso);
    return (j, anda(j, a.$2, osso));
  }

  void desenhaPerna((Ponto, Ponto) p, {required bool tras}) => corpo.perna(
    t,
    q,
    p.$1,
    p.$2,
    1,
    tras: tras,
    medida: (coxa: 3.4, joelho: 2.8, canela: 2.2, pe: 3),
  );

  final cotoveloF = anda(ombro, p.bracoF.$1, 6.5 * alto);
  final maoF = anda(cotoveloF, p.bracoF.$2, 6 * alto);
  var cotoveloT = anda(ombro, p.bracoT.$1, 6.5 * alto);
  var maoT = anda(cotoveloT, p.bracoT.$2, 6 * alto);
  if (tipo == TipoDeArma.machado) {
    maoT = anda(maoF, p.arma + 180, 7);
    cotoveloT = _cotovelo(ombro, maoT, 6.4 * alto);
  }
  corpo.braco(t, ombro, cotoveloT, maoT, 1, tras: true);
  final pf = perna(p.pernaF), pt = perna(p.pernaT);
  desenhaPerna(pt, tras: true);
  if (eq.escudo && !soRoupa) {
    final (x, y) = maoT;
    t.poligono(
      [
        (x - 2, y - 7),
        (x + 6, y - 7),
        (x + 6.4, y + 2),
        (x + 2, y + 8),
        (x - 2.4, y + 2),
      ],
      identical(torso.brasao, Tintas.branco) ? Tintas.vermelho : Tintas.ouro,
      0,
    );
    t.poligono(
      [
        (x - 1, y - 6),
        (x + 5, y - 6),
        (x + 5.2, y + 1.6),
        (x + 2, y + 6),
        (x - 1.2, y + 1.6),
      ],
      torso.brasao,
      .5,
    );
  }
  desenhaPerna(pf, tras: false);
  void saia(Rampa cor, double comprimento) {
    final l = corpo.largo;
    Ponto barra((Ponto, Ponto) p) {
      final f = comprimento * 2;
      final (j, pe) = p;
      return f <= 1
          ? (q.$1 + (j.$1 - q.$1) * f, q.$2 + (j.$2 - q.$2) * f)
          : (j.$1 + (pe.$1 - j.$1) * (f - 1), j.$2 + (pe.$2 - j.$2) * (f - 1));
    }

    final a = barra(pt), b = barra(pf);
    final (tras, frente) = a.$1 < b.$1 ? (a, b) : (b, a);
    final folga = 3.6 * l + comprimento;
    final baixo = max(a.$2, b.$2) + (comprimento < 1 ? 1.5 : 0);
    t.poligono(
      [
        (q.$1 - 4 * l, q.$2 - 2),
        (q.$1 + 4 * l, q.$2 - 2),
        (frente.$1 + folga, max(frente.$2, baixo - 3)),
        ((tras.$1 + frente.$1) / 2, baixo + .6),
        (tras.$1 - folga, max(tras.$2, baixo - 3)),
      ],
      cor,
      .1,
    );
    // Lado iluminado e dobra
    t.poligono(
      [
        (q.$1, q.$2 - 1),
        (q.$1 + 3 * l, q.$2 - 1),
        (frente.$1 + folga - 1.4, max(frente.$2, baixo - 3) - 1),
        (frente.$1 + folga - 4.4, baixo - 1.4),
      ],
      cor,
      .5,
    );
  }

  if (corpo.pernas.longa case final longa?) saia(longa, 1);
  if (torso.saia case final barra?) saia(barra, .34);
  corpo.tronco(t, q, peito, 1, 1);
  t.membro(ombro, cabeca, 2.2, 2.2, corpo.pele);
  corpo.gola(t, ombro, 1, 1);
  corpo.cabeca(t, cabeca, 1, k, coberta: v.cobreCabeca, vento: vento);

  if (p.rastro case (final de, final ate)?) {
    final (fora, dentro) = tipo == TipoDeArma.adaga
        ? (
            eq.arma == Arma.florete || eq.arma.curva ? 20.0 : 14.0,
            eq.arma.curva ? 11.0 : 8.0,
          )
        : (23.0, 12.0);
    t.poligono(
      [
        for (var i = 0; i <= 10; i++)
          anda(maoF, de + (ate - de) * i / 10, fora),
        for (var i = 10; i >= 0; i--)
          anda(
            maoF,
            de + (ate - de) * i / 10,
            dentro + (fora - dentro - 2) * (1 - i / 10),
          ),
      ],
      brilhoDaArma(eq.arma),
      .5,
    );
  }
  if (soRoupa) {
    // Mãos vazias
  } else if (tipo == TipoDeArma.arco) {
    desenharArco(t, eq.arma, maoT, p.arma, p.corda == true ? maoF : null);
  } else {
    desenharArma(t, eq.arma, maoF, p.arma, forca: p.forca);
    if (tipo == TipoDeArma.machado) {
      t.elipse(maoT, 1.9, 1.8, torso.luva ?? corpo.pele);
    }
  }
  corpo.braco(t, ombro, cotoveloF, maoF, 1);
  corpo.ombro(t, ombro, 1, 1);
  t.contornar();
  return t;
}

/// Onde dobra um braço de dois ossos iguais que vai do ombro à mão.
Ponto _cotovelo(Ponto o, Ponto m, double osso) {
  final dx = m.$1 - o.$1, dy = m.$2 - o.$2;
  final d = max(.1, sqrt(dx * dx + dy * dy));
  final meio = min(d, 2 * osso) / 2;
  final alto = sqrt(max(0.0, osso * osso - meio * meio));
  return (
    o.$1 + dx / 2 + dy / d * alto * _dobra(dx),
    o.$2 + dy / 2 - dx / d * alto * _dobra(dx),
  );
}

/// O cotovelo dobra sempre para baixo e para trás.
double _dobra(double dx) => dx > 0 ? -1 : 1;

const larguraDoProjetil = 28, alturaDoProjetil = 17;

/// Flecha ou bola de energia, voando para a direita. Nulo no corpo a corpo.
Tela? desenharProjetil(Avatar v, int quadro) {
  final t = Tela(larguraDoProjetil, alturaDoProjetil, 14, 8);
  final arma = v.equipamento.arma;
  final magia = brilhoDaArma(arma);
  switch (arma.tipo) {
    case TipoDeArma.arco:
      desenharFlecha(t, arma, (-10, 0), (6, 0));
    case TipoDeArma.cajado:
      t.membro((0, 0), (-10, quadro.isEven ? 2 : -2), 4, .6, magia);
      t.elipse((3, 0), 4.6, 4.6, magia);
    case _:
      return null;
  }
  t.contornar();
  return t;
}

// -------------------------------------------------------------------- refúgio

/// As ocupações na fogueira, com 8 quadros cada.
enum Descanso { descansar, descascarBatata, comer, aticarFogo, cuidarDaArma }

const quadrosDoDescanso = 8;
const larguraDoDescanso = 96, alturaDoDescanso = 76;

/// Chão sob o quadril, no quadro do refúgio.
const origemDoDescanso = (54.0, 70.0);

Tela desenharDescanso(Avatar v, Descanso fazendo, int i) {
  final fase = i / 8 * 2 * pi;
  final s = sin(fase), c = cos(fase);
  switch (fazendo) {
    case Descanso.descansar:
      return _sentado(
        v,
        (-8, -22),
        (-11, -21),
        tronco: 9 + s,
        vento: s,
        pisca: i == 5,
      );
    case Descanso.descascarBatata:
      final n = i % 4;
      final faca = (-15.0 + n * 2, -27 + const [0.0, .5, 1.0, 1.4][n]);
      return _sentado(
        v,
        (faca.$1 + 2, faca.$2 + 1),
        (-10, -25),
        tronco: 13,
        cabeca: 10,
        pisca: i == 6,
        frente: (t) {
          t.elipse((-24, -3), 6, 3.4, Tintas.couro);
          t.elipse((-26, -6), 2.4, 2, _miolo);
          t.elipse((-22, -6), 2.4, 2, _miolo);
          t.elipse((-12, -28), 4.2, 3.4, _batata);
          t.elipse((-13.4, -28.6), 2.6, 2.4, _miolo);
          for (var y = 0; y < 2 + n * 2; y++) {
            t.ponto(
              -15 + sin(y * .9 + i).roundToDouble(),
              -25.0 + y,
              _batata[2],
            );
          }
          t.membro(faca, (faca.$1 - 6, faca.$2 - 2), 1, .6, Tintas.lamina);
        },
      );
    case Descanso.comer:
      final m = const [
        (-12.0, -26.0),
        (-8.0, -32.0),
        (-4.0, -35.0),
        (-4.0, -35.0),
        (-8.0, -31.0),
        (-12.0, -26.0),
        (-12.0, -26.0),
        (-12.0, -26.0),
      ][i];
      // A comida chega à boca, que muda de lugar com a altura.
      final sobe = (v.altura.escala - 1) * 18 * ((-26 - m.$2) / 9);
      final mao = (m.$1, m.$2 - sobe);
      return _sentado(
        v,
        (mao.$1 + 1, mao.$2),
        (-9, -21),
        tronco: 6,
        boca: const [0.0, 1.0, 1.0, 0.0, 1.0, 0.0, 1.0, 0.0][i],
        frente: (t) {
          t.membro(
            (mao.$1, mao.$2 + 1),
            (mao.$1 - 1, mao.$2 - 5),
            .9,
            .9,
            _miolo,
          );
          t.elipse((mao.$1 - 1, mao.$2 - 5), 3, 3.6, _carne);
        },
      );
    case Descanso.aticarFogo:
      final m = (-17 + s, -24 + c * .6);
      return _sentado(
        v,
        m,
        (-14, -22),
        tronco: 24,
        cabeca: -6,
        pisca: i == 3,
        tras: (t) {
          t.membro(
            (m.$1 + 5, m.$2 - 3),
            (-45 + 3 * s, -7 + 2 * c),
            1.1,
            .8,
            Tintas.couro,
          );
          t.ponto(-45 + 3 * s, -7 + 2 * c, Tintas.ouro[3]);
        },
      );
    case Descanso.cuidarDaArma:
      final n = const [0, 1, 2, 3, 4, 3, 2, 1][i];
      final x = -6.0 - n * 3.4;
      final pedra = (x, -25.5 - n * .5);
      final arma = v.equipamento.arma;
      return _sentado(
        v,
        (x + 1, pedra.$2 - 1.6),
        (3, -22),
        tronco: 10.0 + n * 3,
        cabeca: 8,
        frente: (t) {
          switch (arma.tipo) {
            case TipoDeArma.espada:
              desenharArma(t, arma, (-2, -23), -84);
            case TipoDeArma.adaga:
              desenharArma(t, arma, (-8, -23), -84);
            case TipoDeArma.cajado || TipoDeArma.machado:
              desenharArma(t, arma, (-10, -23), -86);
            case TipoDeArma.arco:
              desenharArco(t, arma, (-11, -24), 180, null);
          }
          if (arma.tipo.alcance) {
            t.elipse((pedra.$1, pedra.$2 - .4), 2.8, 1.6, Tintas.vermelho);
            return;
          }
          t.elipse((pedra.$1, pedra.$2 - .6), 2.8, 1.5, Tintas.pedra);
          if (i > 0 && i < 5) {
            for (final (dx, dy) in [
              (-4.0, -2.0),
              (-6.0, -4.0 - i % 2),
              (-5.0, 1.0),
            ]) {
              t.ponto(pedra.$1 + dx, pedra.$2 + dy, Tintas.ouro[3]);
            }
          }
        },
      );
  }
}

/// Virado para a esquerda, sentado num tronco. As mãos têm posição própria.
Tela _sentado(
  Avatar v,
  Ponto maoF,
  Ponto maoT, {
  double tronco = 8,
  double cabeca = 0,
  double boca = 0,
  bool pisca = false,
  double vento = 0,
  void Function(Tela)? tras,
  void Function(Tela)? frente,
}) {
  final corpo = _Corpo(v);
  final torso = corpo.torso;
  final t = Tela(larguraDoDescanso, alturaDoDescanso, 54, 70);
  const q = (5.0, -17.0);
  final alto = corpo.alto, g = corpo.membros;
  final ombro = anda(q, 180 + tronco, 18 * alto);
  final peito = anda(q, 180 + tronco, 12 * alto);
  final cab = anda(ombro, 180 + tronco + cabeca, 10);
  final (ox, oy) = ombro;
  t.membro((-1, -7), (19, -7), 6.6, 6.6, Tintas.couro);
  t.elipse((20, -7), 4, 6.4, _batata);
  t.elipse((20, -7), 2, 3.4, Tintas.couro);
  chapeuNoChao(t, v.equipamento.cabeca);
  corpo.cabeloDeTras(t, cab, -1, 1, vento * .5);
  if (torso.capa case final capa?) {
    final f = torso.capaCurta ? -16.0 : -5.0;
    final rasgos = torso.capaRasgada ? 4 : 0;
    t.poligono(
      [
        (ox, oy - 2),
        (ox + 5, oy),
        (12 + vento, min(-18, f - 6)),
        (14 + vento * 1.6, f),
        if (rasgos > 0) (12 + vento, f - rasgos),
        if (rasgos > 0) (10.6 + vento, f + 1),
        (7 + vento, f + 1 - rasgos),
        (5, -16),
      ],
      capa,
      0,
    );
    t.poligono(
      [
        (ox + 2, oy),
        (ox + 5, oy + 1),
        (11 + vento, min(-18, f - 6)),
        (12 + vento * 1.6, f - 1 - rasgos),
        (9 + vento, f - 1 - rasgos),
      ],
      capa,
      .5,
    );
  }
  if (v.equipamento.arma.tipo == TipoDeArma.arco) {
    t.membro((24, -2), (25, -15), 2.8, 3, Tintas.couro);
    for (final x in const [23.0, 25.0, 27.0]) {
      t.membro((x, -17), (x, -21), .6, .9, Tintas.osso);
    }
  }

  // A saia longa cobre a perna até o pé.
  final longa = corpo.pernas.longa;
  void perna(Ponto j, Ponto pe, {required bool tras}) {
    corpo.perna(
      t,
      q,
      j,
      pe,
      -1,
      tras: tras,
      medida: (coxa: 4, joelho: 3.3, canela: 2.5, pe: 4),
    );
    if (longa == null) return;
    final cor = tras ? _naSombra(longa) : longa;
    t.membro(q, j, 5 * g, 4.2 * g, cor);
    t.membro(j, (pe.$1, pe.$2 - 1.5), 4 * g, 4.2 * g, cor);
    t.elipse(j, 4.1 * g, 3.9 * g, cor);
  }

  final joelho = -3 * (alto - 1) * 10;
  perna((-11 + joelho * .6, -18 + joelho * .3), (-16, -3), tras: true);
  tras?.call(t);
  final oT = (ox - 1, oy + 1), oF = (ox + 1, oy + 1);
  const k = 1.12;
  corpo.braco(t, oT, _cotovelo(oT, maoT, 7.6 * alto), maoT, k, tras: true);
  corpo.tronco(t, q, peito, -1, k);
  final j = (-8 + joelho * .6, -19 + joelho * .3);
  perna(j, (-9, -3), tras: false);
  if (torso.saia case final cor?) {
    t.membro(
      q,
      (q.$1 + (j.$1 - q.$1) * .6, q.$2 + (j.$2 - q.$2) * .6),
      4.6 * g,
      4.2 * g,
      cor,
    );
  }
  t.membro(ombro, cab, 2.6, 2.6, corpo.pele);
  corpo.gola(t, ombro, -1, k);
  corpo.cabeca(t, cab, -1, 1, pisca: pisca, boca: boca);
  frente?.call(t);
  corpo.braco(t, oF, _cotovelo(oF, maoF, 7.6 * alto), maoF, k);
  corpo.ombro(t, (ox + 1, oy + .3), -1, k);
  t.contornar();
  return t;
}

// ----------------------------------------------------------------------- loja

/// Lado do desenho de uma arma na loja.
const ladoDoIcone = 39;

/// A arma sozinha, na diagonal e no centro do quadro.
Tela desenharIcone(Arma arma) {
  Tela em(int x, int y, int lado) {
    final t = Tela(lado, lado, x, y);
    desenharArma(t, arma, (0, 0), 135);
    t.contornar();
    return t;
  }

  final solta = em(40, 40, 80);
  var (x0, y0, x1, y1) = (80, 80, 0, 0);
  for (var i = 0; i < 80 * 80; i++) {
    if (solta.px[i * 4 + 3] == 0) continue;
    final x = i % 80, y = i ~/ 80;
    (x0, y0, x1, y1) = (min(x0, x), min(y0, y), max(x1, x), max(y1, y));
  }
  return em(
    ladoDoIcone ~/ 2 + 40 - (x0 + x1) ~/ 2,
    ladoDoIcone ~/ 2 + 40 - (y0 + y1) ~/ 2,
    ladoDoIcone,
  );
}
