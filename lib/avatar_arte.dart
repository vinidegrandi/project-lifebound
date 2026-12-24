/// Desenha o herói a partir do [Avatar], quadro a quadro. Só Dart, sem Flutter.
///
/// Corpo, cabelo, traje, chapéu e arma são peças separadas sobre o mesmo boneco
/// articulado: um equipamento novo se move em todas as animações.
library;

import 'dart:math';

import 'avatar.dart';
import 'tela.dart';

const _aco = [0x2b3145, 0x4b566f, 0x7f8ea6, 0xc3d0dc];
const _acoEscuro = [0x1d2133, 0x343c54, 0x566179, 0x8593a8];
const _vermelho = [0x4a1026, 0x7a1a2f, 0xad2c36, 0xd6503f];
const _couro = [0x2e1a1c, 0x4e2e26, 0x764a33, 0xa06f45];
const _ouro = [0x6b3d1c, 0xa8692a, 0xdca03f, 0xffdf83];
const _lamina = [0x5b6b88, 0x9fb2c8, 0xdbe8ee, 0xffffff];
const _veneno = [0x1f6b3a, 0x3aa84a, 0x86dc55, 0xdcff9a];
const _petroleo = [0x15262f, 0x234350, 0x356671, 0x5c949a];
const _petroleoEscuro = [0x101c25, 0x1a313c, 0x284b57, 0x406c75];
const _mostarda = [0x6b3f14, 0xa56a1e, 0xd29a35, 0xf0c968];
const _cinza = [0x3b3f5c, 0x5c6483, 0x8790ab, 0xb9c1d2];
const _cinzaEscuro = [0x2c2f48, 0x464c69, 0x687089, 0x929bb0];
const _cristal = [0x1b6f8f, 0x35b6cf, 0x8ff0f0, 0xffffff];
const _madeira = [0x33201a, 0x5a3a26, 0x855a36, 0xb5854f];
const _pelo = [0x46404e, 0x6f6774, 0xa1989f, 0xd8d0cc];
const _verde = [0x1f3a24, 0x335c30, 0x528a3e, 0x82b856];
const _verdeEscuro = [0x182c20, 0x274629, 0x3d6833, 0x5e8b46];
const _calca = [0x2a1b2e, 0x46293f, 0x693c4c, 0x8f5757];
const _osso = [0x77604e, 0xb39a73, 0xe2d0a0, 0xfff4d0];
const _batata = [0x6b4a26, 0x9a7038, 0xc79d55, 0xe6c684];
const _miolo = [0xb59a4e, 0xd9c274, 0xf1e2a0, 0xfff6cf];
const _carne = [0x5a2417, 0x8f4222, 0xc06a30, 0xe39a4e];
const _pedra = [0x3b4048, 0x5a626c, 0x838d97, 0xaeb7bd];

/// Cores de cada parte do traje. O que é nulo fica à mostra.
class _Tecidos {
  const _Tecidos({
    required this.tronco,
    required this.manga,
    required this.mangaDeTras,
    required this.perna,
    required this.pernaDeTras,
    required this.bota,
    this.punho,
    this.luva,
    this.capa,
    this.ombreira,
    this.saia,
  });

  final List<int>? tronco, manga, mangaDeTras, punho, luva, capa, ombreira;
  final List<int> perna, pernaDeTras, bota;

  /// Cor e comprimento: 1 vai até os pés.
  final (List<int>, double)? saia;

  static _Tecidos de(Traje t) => switch (t) {
    Traje.armadura => const _Tecidos(
      tronco: _aco,
      manga: _aco,
      mangaDeTras: _acoEscuro,
      perna: _aco,
      pernaDeTras: _acoEscuro,
      bota: _aco,
      luva: _aco,
      capa: _vermelho,
      ombreira: _aco,
    ),
    Traje.couroLeve => const _Tecidos(
      tronco: _petroleo,
      manga: _petroleo,
      mangaDeTras: _petroleoEscuro,
      perna: _calca,
      pernaDeTras: _calca,
      bota: _couro,
      punho: _couro,
      capa: _petroleoEscuro,
      saia: (_petroleo, .3),
    ),
    Traje.manto => const _Tecidos(
      tronco: _cinza,
      manga: _cinza,
      mangaDeTras: _cinzaEscuro,
      perna: _cinza,
      pernaDeTras: _cinzaEscuro,
      bota: _couro,
      saia: (_cinza, 1),
    ),
    Traje.peles => const _Tecidos(
      tronco: null,
      manga: null,
      mangaDeTras: null,
      perna: _couro,
      pernaDeTras: _couro,
      bota: _pelo,
      punho: _couro,
      ombreira: _pelo,
      saia: (_pelo, .36),
    ),
    Traje.tunica => const _Tecidos(
      tronco: _verde,
      manga: _verde,
      mangaDeTras: _verdeEscuro,
      perna: _couro,
      pernaDeTras: _couro,
      bota: _madeira,
      punho: _couro,
      saia: (_verde, .34),
    ),
  };
}

class _Corpo {
  _Corpo(this.v)
    : roupa = _Tecidos.de(v.equipamento.traje),
      alto = v.altura.escala * (v.sexo == Sexo.mulher ? .97 : 1),
      largo = v.largura.escala * (v.sexo == Sexo.mulher ? .92 : 1);

  final Avatar v;
  final _Tecidos roupa;
  final double alto, largo;

  List<int> get pele => v.pele.rampa;
  bool get mulher => v.sexo == Sexo.mulher;

  /// Braços e pernas engrossam menos que o tronco.
  double get membros => 1 + (largo - 1) * .75;

  /// Manga, mão e punho. O manto abre no pulso.
  void braco(Tela t, Ponto o, Ponto c, Ponto m, double k, {bool tras = false}) {
    final cor = (tras ? roupa.mangaDeTras : roupa.manga) ?? pele;
    final g = membros * k;
    final largaNoPulso = v.equipamento.traje == Traje.manto;
    t.membro(o, c, 2.6 * g, 2.3 * g, cor);
    if (largaNoPulso) t.elipse(m, 1.9 * k, 1.9 * k, pele);
    final pulso = largaNoPulso
        ? (c.$1 + (m.$1 - c.$1) * .72, c.$2 + (m.$2 - c.$2) * .72)
        : m;
    t.membro(c, pulso, 2.3 * g, largaNoPulso ? 3.2 * k : 2.0 * g, cor);
    if (roupa.punho case final punho?) {
      Ponto entre(double f) =>
          (c.$1 + (m.$1 - c.$1) * f, c.$2 + (m.$2 - c.$2) * f);
      t.membro(entre(.35), entre(.7), 2.3 * g, 2.2 * g, punho);
    }
    if (!largaNoPulso) {
      t.elipse(m, 1.9 * k, 1.8 * k, roupa.luva ?? pele);
    }
  }

  /// [q] é o quadril e [p], o peito. [d] é para onde ele olha: 1 é a direita.
  void tronco(Tela t, Ponto q, Ponto p, int d, double k) {
    final couroNoPeito = v.equipamento.traje == Traje.peles;
    final cor = roupa.tronco ?? pele;
    final l = largo * k;
    Ponto entre(double f, [double x = 0]) =>
        (q.$1 + (p.$1 - q.$1) * f + d * x, q.$2 + (p.$2 - q.$2) * f);
    if (mulher) {
      final c = entre(.45);
      t.membro(q, c, 4.5 * l, 3.7 * l, cor);
      t.membro(c, p, 3.7 * l, 4.8 * l, couroNoPeito ? _couro : cor);
      t.membro(
        entre(.9, 1.2 * l),
        entre(.75, 1.6 * l),
        3.6 * l,
        3.4 * l,
        couroNoPeito ? _couro : cor,
      );
    } else {
      t.membro(q, p, 4.2 * l, 5.6 * l, cor);
      if (couroNoPeito) {
        // Peitoral e abdômen
        final (x, y) = entre(.62, 1);
        for (final i in [0, 1, 2, 3]) {
          t.ponto(x + d * i, y, pele[1]);
        }
        t.ponto(x + d * 2, y + 3, pele[1]);
        t.ponto(x + d * 2, y + 5, pele[1]);
      }
    }
    switch (v.equipamento.traje) {
      case Traje.couroLeve || Traje.peles:
        t.membro(entre(1.15, -3 * l), entre(.1, 3.4 * l), .9, .9, _couro);
      case Traje.tunica:
        t.membro(entre(1.15, 3 * l), entre(.1, -3.4 * l), .9, .9, _couro);
      case Traje.manto:
        t.membro(entre(.95, 3.2 * l), entre(.1, 2.6 * l), .8, .8, _cinzaEscuro);
      case Traje.armadura:
        break;
    }
    t.membro(
      (q.$1 - 3 * l, q.$2 - .5),
      (q.$1 + 3 * l, q.$2 - .5),
      1.5,
      1.5,
      v.equipamento.traje == Traje.manto ? _mostarda : _couro,
    );
    t.ponto(q.$1 + d * 2, q.$2 - 1, _ouro[3]);
  }

  void ombro(Tela t, Ponto o, double k) {
    final cor = roupa.ombreira ?? roupa.manga;
    if (cor == null) return;
    if (cor == _pelo) {
      for (final (x, y) in [(-3.0, 1.0), (2.6, 1.2), (0.0, -.6)]) {
        t.elipse((o.$1 + x * k, o.$2 + y * k), 3 * k, 2.8 * k, _pelo);
      }
    } else {
      final r = roupa.ombreira == null ? 2.9 : 3.7;
      t.elipse((o.$1, o.$2 + .5), r * membros * k, (r - .4) * membros * k, cor);
    }
  }

  /// Gola ou cachecol, que cobre o pescoço.
  void gola(Tela t, Ponto o, int d, double k) {
    if (v.equipamento.traje != Traje.couroLeve) return;
    t.membro(
      (o.$1 - d * 3 * k, o.$2 - 1.6 * k),
      (o.$1 + d * 3 * k, o.$2 - 1 * k),
      2 * k,
      2 * k,
      _mostarda,
    );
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
        t.elipse(em(-6.8, -3.6), 1.4 * k, 1.6 * k, _vermelho);
      case Cabelo.tranca:
        for (var i = 0; i < 5; i++) {
          t.elipse(
            em(-6 - vento * i * .35 - (i.isOdd ? .8 : 0), 3.0 + i * 3.4),
            (2.7 - i * .15) * k,
            2.3 * k,
            cor,
          );
        }
        t.elipse(em(-6 - vento * 1.7, 18.6), 1.3 * k, 1.5 * k, _vermelho);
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
    final chapeu = coberta ? v.equipamento.chapeu : null;
    if (chapeu == Chapeu.elmo) return _elmo(t, h, d, k, vento);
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
    if (!pisca && v.pele.index >= Pele.negra.index) p(5, 0, _osso[2]);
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

    switch (chapeu) {
      case Chapeu.capuz:
        t.membro(em(-3.6, -2.4), em(-5, 6), 4.8 * k, 3.2 * k, _petroleo);
        t.membro(em(-3, -5.6), em(3.6, -6), 3 * k, 2 * k, _petroleo);
        t.membro(em(-7, -4), em(-9.4, -1.6), 2.4 * k, 1 * k, _petroleo);
        // Lenço no rosto
        t.membro(em(5, 4.4), em(-1, 4.4), 1.7 * k, 2.6 * k, _mostarda);
      case Chapeu.chapeu:
        t.membro(em(-9.5, -4), em(8.5, -5.4), 1.3 * k, 1 * k, _cinza);
        t.membro(em(-.8, -7), em(-3, -14), 5 * k, 2.8 * k, _cinza);
        t.membro(em(-3, -14), em(-8 - vento, -18), 2.8 * k, .8 * k, _cinza);
        t.membro(em(-5, -6.6), em(3.6, -7.4), 1 * k, 1 * k, _mostarda);
      case Chapeu.elmoDeChifres:
        t.membro(em(-4, -5), em(2.6, -5.4), 3.4 * k, 3 * k, _aco);
        t.membro(em(-6, -3), em(5, -3.6), 1 * k, 1 * k, _ouro);
        t.membro(em(-2.4, -6), em(-6.4, -9), 2 * k, 1.5 * k, _osso);
        t.membro(em(-6.4, -9), em(-6, -14), 1.5 * k, .5 * k, _osso);
        t.membro(em(3, -7), em(6.4, -9.6), 1.6 * k, 1.2 * k, _osso);
        t.membro(em(6.4, -9.6), em(6, -13.6), 1.2 * k, .5 * k, _osso);
      case Chapeu.gorro:
        t.membro(em(-5, -5.4), em(3, -6), 3.2 * k, 2 * k, _verde);
        t.membro(em(-6, -3.6), em(8, -4.6), 1.1 * k, .7 * k, _verdeEscuro);
        t.membro(em(-3, -6), em(-10 - vento, -11), 1.1 * k, .6 * k, _vermelho);
      case Chapeu.elmo || null:
        break;
    }
  }

  void _elmo(Tela t, Ponto h, int d, double k, double vento) {
    final (hx, hy) = h;
    double x(double a) => hx + d * a;
    t.membro((x(-1), hy - 6), (x(-8 - vento), hy - 4), 1.9, 1, _vermelho);
    t.elipse(h, 5.2, 6, _aco);
    t.poligono(
      [(x(1), hy - 1), (x(6), hy - 1), (x(5.5), hy + 5), (x(1), hy + 6)],
      _aco,
      .5,
    );
    for (var i = 1; i < 6; i++) {
      t.ponto(x(i.toDouble()), hy - 1, contorno);
    }
    t.ponto(x(4), hy - 1, _ouro[3]);
    for (var i = 0; i < 3; i++) {
      t.ponto(x(3), hy + 1 + i, _aco[0]);
    }
  }

  /// O que cobre a cabeça na luta, no chão, ao lado do tronco de árvore.
  void chapeuNoChao(Tela t) {
    switch (v.equipamento.chapeu) {
      case Chapeu.elmo:
        t.membro((32, -10), (37, -8), 1.6, 1, _vermelho);
        t.elipse((30, -5), 4.8, 5.4, _aco);
        t.poligono([(25, -5), (30, -5), (30, 0), (26, 0)], _aco, 0);
        for (var x = 26.0; x < 30; x++) {
          t.ponto(x, -6, contorno);
        }
      case Chapeu.capuz:
        t.membro((27, -2), (35, -2), 2.6, 1.8, _petroleo);
        t.elipse((30, -4.4), 3.6, 2.6, _petroleo);
        t.membro((27, -1), (32, -1.4), 1, 1, _mostarda);
      case Chapeu.chapeu:
        t.membro((30, -3), (32, -11), 4.6, 2.4, _cinza);
        t.membro((32, -11), (36.4, -13), 2.4, .7, _cinza);
        t.membro((26.4, -4), (34, -4), 1, 1, _mostarda);
        t.membro((23, -1), (38, -1), 1.3, 1.3, _cinza);
      case Chapeu.elmoDeChifres:
        t.membro((26, -4), (22.6, -9), 1.5, .5, _osso);
        t.membro((34, -4), (37.4, -9), 1.5, .5, _osso);
        t.elipse((30, -4), 4.8, 4.6, _aco);
        t.membro((26, -1), (34, -1), 1, 1, _ouro);
      case Chapeu.gorro:
        t.membro((32, -4), (38, -10), 1.1, .6, _vermelho);
        t.membro((28, -3.4), (33, -3), 2.8, 2, _verde);
        t.membro((25, -1), (36, -1), 1, .8, _verdeEscuro);
    }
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
  switch (arma) {
    case Arma.espada || Arma.machado:
      return base;
    case Arma.adagaEnvenenada:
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
    case Arma.cajado:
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
    case Arma.arco:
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
  return v.equipamento.arma == Arma.cajado
      ? (38, -44 - alto)
      : (30, -41 - alto);
}

Tela desenharLuta(Avatar v, int quadro) {
  final eq = v.equipamento;
  final corpo = _Corpo(v);
  final roupa = corpo.roupa;
  final p = _pose(quadro, eq.arma);
  final t = Tela(larguraDaLuta, alturaDaLuta, 20, 30);
  final alto = corpo.alto, g = corpo.membros;
  final osso = 8.5 * alto;
  // O quadril sobe ou desce com as pernas, para os pés ficarem no chão.
  final q = (p.q.$1, p.q.$2 - (osso - 8.5) * 2);
  final peito = anda(q, 180 - p.tronco, 10 * alto);
  final ombro = anda(q, 180 - p.tronco, 14 * alto);
  final cabeca = anda(q, 180 - p.tronco * 1.1, 14 * alto + 7);
  final vento = p.capa * .5;
  const k = .9;

  if (v.cabelo.index < Cabelo.medio.index ||
      eq.chapeu != Chapeu.elmo ||
      !v.cobreCabeca ||
      v.cabelo == Cabelo.longo) {
    corpo.cabeloDeTras(t, cabeca, 1, k, vento);
  }
  final (cx, cy) = ombro;
  if (roupa.capa case final capa?) {
    final c = p.capa, a = alto * (eq.traje == Traje.couroLeve ? .6 : 1);
    t.poligono(
      [
        (cx - 1, cy - 1),
        (cx - 5, cy + 1),
        (cx - 10 - c, cy + 22 * a),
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
  if (eq.arma == Arma.arco) {
    // Aljava
    final topo = (cx - 6.5, cy - 3);
    for (final x in const [-1.6, 0.4, 2.0]) {
      t.membro(
        (topo.$1 + x, topo.$2),
        (topo.$1 + x - 1.6, topo.$2 - 5),
        .6,
        .9,
        _osso,
      );
    }
    t.membro(topo, (cx - 3, cy + 9), 2.7, 2.3, _couro);
  }

  (Ponto, Ponto) perna(Ponto a) {
    final j = anda(q, a.$1, osso);
    return (j, anda(j, a.$2, osso));
  }

  void desenhaPerna((Ponto, Ponto) p, List<int> cor) {
    final (j, pe) = p;
    t.membro(q, j, 3.4 * g, 2.8 * g, cor);
    t.membro(j, pe, 2.7 * g, 2.2 * g, cor);
    if (roupa.bota != cor && eq.traje != Traje.armadura) {
      t.membro(
        ((j.$1 + pe.$1) / 2, (j.$2 + pe.$2) / 2),
        pe,
        2.6 * g,
        2.4 * g,
        roupa.bota,
      );
    }
    t.membro(
      (pe.$1 - .5, pe.$2 + 1),
      (pe.$1 + 3, pe.$2 + 1.4),
      1.7,
      1.4,
      eq.traje == Traje.armadura ? cor : roupa.bota,
    );
  }

  final cotoveloF = anda(ombro, p.bracoF.$1, 6.5 * alto);
  final maoF = anda(cotoveloF, p.bracoF.$2, 6 * alto);
  var cotoveloT = anda(ombro, p.bracoT.$1, 6.5 * alto);
  var maoT = anda(cotoveloT, p.bracoT.$2, 6 * alto);
  if (eq.arma == Arma.machado) {
    maoT = anda(maoF, p.arma + 180, 7);
    cotoveloT = _cotovelo(ombro, maoT, 6.4 * alto);
  }
  corpo.braco(t, ombro, cotoveloT, maoT, 1, tras: true);
  final pf = perna(p.pernaF), pt = perna(p.pernaT);
  desenhaPerna(pt, roupa.pernaDeTras);
  if (eq.escudo) {
    final (x, y) = maoT;
    t.poligono(
      [
        (x - 2, y - 7),
        (x + 6, y - 7),
        (x + 6.4, y + 2),
        (x + 2, y + 8),
        (x - 2.4, y + 2),
      ],
      _ouro,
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
      _vermelho,
      .5,
    );
  }
  desenhaPerna(pf, roupa.perna);
  if (roupa.saia case (final cor, final comprimento)?) {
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
  corpo.tronco(t, q, peito, 1, 1);
  t.membro(ombro, cabeca, 2.2, 2.2, corpo.pele);
  corpo.gola(t, ombro, 1, 1);
  corpo.cabeca(t, cabeca, 1, k, coberta: v.cobreCabeca, vento: vento);

  if (p.rastro case (final de, final ate)?) {
    final (fora, dentro, cor) = eq.arma == Arma.adagaEnvenenada
        ? (14.0, 8.0, _veneno)
        : (23.0, 12.0, _lamina);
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
      cor,
      .5,
    );
  }
  if (eq.arma == Arma.arco) {
    _arco(t, maoT, p.arma, p.corda == true ? maoF : null);
  } else {
    _arma(t, eq.arma, maoF, p.arma, forca: p.forca);
    if (eq.arma == Arma.machado) {
      t.elipse(maoT, 1.9, 1.8, roupa.luva ?? corpo.pele);
    }
  }
  corpo.braco(t, ombro, cotoveloF, maoF, 1);
  corpo.ombro(t, ombro, 1);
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

void _arma(Tela t, Arma arma, Ponto m, double a, {double forca = 0}) {
  Ponto em(double d, [double lado = 0]) => anda(anda(m, a, d), a + 90, lado);
  switch (arma) {
    case Arma.espada:
      t.membro(em(3), em(18), 1.6, 1.4, _lamina);
      t.membro(em(18), em(21), 1.2, .5, _lamina);
      t.membro(em(2.5, 3.4), em(2.5, -3.4), 1, 1, _ouro);
      t.membro(m, em(-3), 1, 1.2, _couro);
    case Arma.adagaEnvenenada:
      t.membro(em(3), em(9), 1.7, 1.5, _veneno);
      t.membro(em(9), em(12.5), 1.4, .4, _veneno);
      t.membro(em(2.4, 2.6), em(2.4, -2.6), .9, .9, _ouro);
      t.membro(m, em(-2.6), 1, 1.1, _couro);
      final (x, y) = em(10);
      t.ponto(x, y + 3, _veneno[2]);
    case Arma.cajado:
      t.membro(em(-18), em(15), 1.1, 1.3, _madeira);
      t.membro(em(15), em(20, 3.4), 1.2, .8, _madeira);
      t.membro(em(15), em(20, -3.4), 1.2, .8, _madeira);
      final r = 2.7 + forca * .9;
      t.elipse(em(20), r, r, _cristal);
      if (forca >= 1) {
        final (x, y) = em(20);
        for (var i = 0; i < 8; i++) {
          final (rx, ry) = anda(
            (x, y),
            i * 45.0,
            5 + forca * (i.isEven ? 2 : 1),
          );
          t.ponto(rx, ry, _cristal[i.isEven ? 3 : 1]);
        }
      }
    case Arma.machado:
      t.membro(em(-10), em(19), 1.1, 1.1, _madeira);
      for (final l in const [1.0, -1.0]) {
        t.poligono(
          [
            em(11.5, l),
            em(9, 6 * l),
            em(10, 8.4 * l),
            em(14, 9.4 * l),
            em(18, 8.4 * l),
            em(19, 6 * l),
            em(16.5, l),
          ],
          _lamina,
          l > 0 ? .1 : -.5,
        );
        t.membro(em(10, 7.8 * l), em(18, 7.8 * l), .8, .8, _lamina);
      }
      t.elipse(em(14), 1.8, 1.8, _ouro);
    case Arma.arco:
      break;
  }
}

/// Arco na mão [m], apontado para [a]. A corda vai até [puxada], se houver.
void _arco(Tela t, Ponto m, double a, Ponto? puxada) {
  Ponto em(double d) =>
      anda(anda(m, a + 90, d), a, 1 - 5 * (d / 14) * (d / 14));
  final (x0, y0) = em(-14);
  final (x1, y1) = em(14);
  final meio = puxada ?? ((x0 + x1) / 2, (y0 + y1) / 2);
  for (final (x, y) in [(x0, y0), (x1, y1)]) {
    for (var i = 0; i <= 16; i++) {
      t.ponto(x + (meio.$1 - x) * i / 16, y + (meio.$2 - y) * i / 16, _osso[2]);
    }
  }
  for (var d = -14.0; d < 14; d += 4) {
    double r(double d) => 1.5 - d.abs() / 14 * .6;
    t.membro(em(d), em(d + 4), r(d), r(d + 4), _madeira);
  }
  t.membro(em(-1.6), em(1.6), 1.7, 1.7, _couro);
  if (puxada != null) flecha(t, puxada, anda(m, a, 6));
}

void flecha(Tela t, Ponto de, Ponto ate) {
  t.membro(de, ate, .7, .7, _osso);
  final (x, y) = ate;
  t.membro((x, y), (x + 2.4, y), 1.5, .5, _lamina);
  t.membro(de, (de.$1 + 2.6, de.$2), 1.3, 1, _vermelho);
}

const larguraDoProjetil = 28, alturaDoProjetil = 17;

/// Flecha ou bola de energia, voando para a direita. Nulo no corpo a corpo.
Tela? desenharProjetil(Avatar v, int quadro) {
  final t = Tela(larguraDoProjetil, alturaDoProjetil, 14, 8);
  switch (v.equipamento.arma) {
    case Arma.arco:
      flecha(t, (-10, 0), (6, 0));
    case Arma.cajado:
      t.membro((0, 0), (-10, quadro.isEven ? 2 : -2), 4, .6, _cristal);
      t.elipse((3, 0), 4.6, 4.6, _cristal);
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
          t.elipse((-24, -3), 6, 3.4, _couro);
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
          t.membro(faca, (faca.$1 - 6, faca.$2 - 2), 1, .6, _lamina);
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
            _couro,
          );
          t.ponto(-45 + 3 * s, -7 + 2 * c, _ouro[3]);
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
          switch (arma) {
            case Arma.espada:
              t.membro((0, -23), (-34, -26.4), 1.7, 1.2, _lamina);
              t.membro((0, -26), (.4, -20), 1, 1, _ouro);
              t.membro((1, -23), (6, -22.4), 1, 1.2, _couro);
            case Arma.adagaEnvenenada:
              _arma(t, arma, (-8, -23), -84);
            case Arma.cajado:
              t.membro((8, -21.6), (-28, -25), 1.3, 1.3, _madeira);
              t.membro((-28, -25), (-33, -29), 1.2, .8, _madeira);
              t.membro((-28, -25), (-33, -22), 1.2, .8, _madeira);
              t.elipse((-33, -25.5), 2.9, 2.9, _cristal);
            case Arma.machado:
              _arma(t, arma, (-10, -23), -86);
            case Arma.arco:
              for (var d = 0; d < 6; d++) {
                double y(int d) => -24.5 + (d - 3) * (d - 3) * .55;
                t.membro(
                  (4.0 - d * 6, y(d)),
                  (-2.0 - d * 6, y(d + 1)),
                  1.4,
                  1.4,
                  _madeira,
                );
              }
          }
          if (arma == Arma.arco || arma == Arma.cajado) {
            t.elipse((pedra.$1, pedra.$2 - .4), 2.8, 1.6, _vermelho);
            return;
          }
          t.elipse((pedra.$1, pedra.$2 - .6), 2.8, 1.5, _pedra);
          if (i > 0 && i < 5) {
            for (final (dx, dy) in [
              (-4.0, -2.0),
              (-6.0, -4.0 - i % 2),
              (-5.0, 1.0),
            ]) {
              t.ponto(pedra.$1 + dx, pedra.$2 + dy, _ouro[3]);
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
  final roupa = corpo.roupa, traje = v.equipamento.traje;
  final t = Tela(larguraDoDescanso, alturaDoDescanso, 54, 70);
  const q = (5.0, -17.0);
  final alto = corpo.alto, g = corpo.membros;
  final ombro = anda(q, 180 + tronco, 18 * alto);
  final peito = anda(q, 180 + tronco, 12 * alto);
  final cab = anda(ombro, 180 + tronco + cabeca, 10);
  final (ox, oy) = ombro;
  t.membro((-1, -7), (19, -7), 6.6, 6.6, _couro);
  t.elipse((20, -7), 4, 6.4, _batata);
  t.elipse((20, -7), 2, 3.4, _couro);
  corpo.chapeuNoChao(t);
  corpo.cabeloDeTras(t, cab, -1, 1, vento * .5);
  if (roupa.capa case final capa?) {
    final f = traje == Traje.couroLeve ? -16.0 : -5.0;
    t.poligono(
      [
        (ox, oy - 2),
        (ox + 5, oy),
        (12 + vento, min(-18, f - 6)),
        (14 + vento * 1.6, f),
        (7 + vento, f + 1),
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
        (12 + vento * 1.6, f - 1),
        (9 + vento, f - 1),
      ],
      capa,
      .5,
    );
  }
  if (v.equipamento.arma == Arma.arco) {
    t.membro((24, -2), (25, -15), 2.8, 3, _couro);
    for (final x in const [23.0, 25.0, 27.0]) {
      t.membro((x, -17), (x, -21), .6, .9, _osso);
    }
  }

  final manto = traje == Traje.manto;
  void perna(Ponto j, Ponto pe, List<int> cor) {
    final e = manto ? 1.25 : 1.0;
    t.membro(
      (pe.$1, pe.$2 + 1),
      (pe.$1 - 4, pe.$2 + 1.4),
      1.9,
      1.6,
      traje == Traje.armadura ? cor : roupa.bota,
    );
    t.membro(q, j, 4 * g * e, 3.4 * g * e, cor);
    t.membro(
      j,
      (pe.$1, pe.$2 - (manto ? 1.5 : 0)),
      3.2 * g * e,
      2.5 * g * (manto ? 1.7 : 1),
      cor,
    );
    t.elipse(j, 3.3 * g * e, 3.1 * g * e, cor);
    if (traje != Traje.armadura && !manto) {
      t.membro(
        ((j.$1 + pe.$1) / 2, (j.$2 + pe.$2) / 2),
        pe,
        3 * g,
        2.7 * g,
        roupa.bota,
      );
    }
  }

  final joelho = -3 * (alto - 1) * 10;
  perna((-11 + joelho * .6, -18 + joelho * .3), (-16, -3), roupa.pernaDeTras);
  tras?.call(t);
  final oT = (ox - 1, oy + 1), oF = (ox + 1, oy + 1);
  const k = 1.12;
  corpo.braco(t, oT, _cotovelo(oT, maoT, 7.6 * alto), maoT, k, tras: true);
  corpo.tronco(t, q, peito, -1, k);
  final j = (-8 + joelho * .6, -19 + joelho * .3);
  perna(j, (-9, -3), roupa.perna);
  if (roupa.saia case (final cor, _)? when !manto) {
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
  corpo.ombro(t, (ox + 1, oy + .3), k);
  t.contornar();
  return t;
}
