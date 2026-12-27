/// Onde o herói se senta em cada refúgio. Só Dart, sem Flutter.
///
/// O herói olha para a esquerda, com o quadril em (5, -17) e os pés perto de
/// x = -12. Por isso todo assento tem o alto perto de y = -13 e vai de x = -7 a
/// x = 24, onde começa o chapéu, no chão. O encosto fica atrás, à direita.
library;

import 'arte_itens.dart';
import 'refugios.dart';
import 'tela.dart';

const _miolo = [0x6b4a26, 0x9a7038, 0xc79d55, 0xe6c684];
const _pele = [0x54381f, 0x7f5a36, 0xab8154, 0xd4b080];
const _palha = [0x5a5a30, 0x86844a, 0xb0aa66, 0xd6cf8c];

void desenharAssento(Tela t, Assento assento) {
  switch (assento) {
    case Assento.tronco:
      _tronco(t);
    case Assento.troncoComMusgo:
      _tronco(t);
      for (final (x, r) in [
        (-4.0, 2.4),
        (2.0, 2.0),
        (12.0, 2.8),
        (17.0, 2.0),
      ]) {
        t.elipse((x, -12.4), r + 1, r * .8, Tintas.verde);
      }
      t.membro((13, -12), (14, -6), 1.4, .8, Tintas.verde);
      t.membro((-4, -12), (-5, -8), 1.2, .7, Tintas.verde);
    case Assento.troncoComPele:
      _tronco(t);
      _pelego(t);
    case Assento.coluna:
      // Um pedaço de coluna tombada
      t.membro((0, -7), (17, -7), 6.8, 6.8, Tintas.pedra);
      for (final y in const [-10.0, -6.0, -2.6]) {
        for (var x = -4.0; x < 17; x++) {
          t.ponto(x, y, Tintas.pedra[0]);
        }
      }
      t.elipse((18, -7), 4, 7, Tintas.pedra);
      t.elipse((18, -7), 2, 3.6, Tintas.ferro);
      t.membro((3, -13), (4, -9), 1.2, .6, Tintas.verde);
    case Assento.rocha:
      t.poligono(
        [(-8, 0), (-7, -9), (-3, -13), (13, -14), (21, -10), (24, -2), (23, 0)],
        Tintas.pedra,
        .1,
      );
      t.poligono(
        [(-7, -9), (-3, -13), (13, -14), (17, -12), (9, -10), (0, -8)],
        Tintas.pedra,
        .6,
      );
      t.poligono([(14, -12), (21, -10), (24, -2), (18, 0)], Tintas.pedra, -.5);
      for (final (x, y) in const [(2.0, -5.0), (3.0, -4.0), (8.0, -3.0)]) {
        t.ponto(x, y, Tintas.pedra[0]);
      }
    case Assento.caixote:
      t.poligono([(-6, -13), (22, -13), (22, 0), (-6, 0)], _miolo, 0);
      for (var x = -5.0; x < 22; x++) {
        t.ponto(x, -9, _miolo[0]);
        t.ponto(x, -4, _miolo[0]);
      }
      t.membro((-3, -2), (19, -11), 1.3, 1.3, _miolo);
      for (final x in const [-5.0, 21.0]) {
        t.membro((x, -12), (x, -1), 1.3, 1.3, _miolo);
      }
      t.membro((-5, -13), (21, -13), 1.2, 1.2, _miolo);
      t.membro((-5, -1), (21, -1), 1.2, 1.2, _miolo);
    case Assento.barril:
      t.membro((1, -7), (16, -7), 7, 7, Tintas.madeira);
      t.elipse((8, -7), 9, 7.4, Tintas.madeira);
      for (final x in const [-2.0, 15.0]) {
        t.membro((x, -13), (x, -1), 1.1, 1.1, Tintas.ferro);
      }
      t.elipse((19, -7), 3.4, 6, _miolo);
      t.elipse((19, -7), 1, 1.4, Tintas.couro);
    case Assento.banco:
      _banco(t);
    case Assento.bancoComPele:
      _banco(t);
      _pelego(t);
    case Assento.banquinho:
      for (final (a, b) in const [(0.0, -5.0), (15.0, 20.0), (8.0, 8.0)]) {
        t.membro((a, -11), (b, -1), 1.5, 1.2, Tintas.madeira);
      }
      t.membro((-1, -5), (16, -5), .9, .9, Tintas.madeira);
      t.membro((-4, -12), (19, -12), 2, 2, _miolo);
    case Assento.livros:
      for (final (y, x, l, cor) in const [
        (-2.0, 8.0, 15.0, Tintas.vermelho),
        (-6.0, 6.0, 13.0, Tintas.petroleo),
        (-10.0, 9.0, 14.0, Tintas.purpura),
        (-13.0, 7.0, 12.0, Tintas.mostarda),
      ]) {
        t.poligono(
          [(x - l, y - 2), (x + l, y - 2), (x + l, y + 2), (x - l, y + 2)],
          cor,
          .4,
        );
        for (var i = x - l + 1; i < x + l - 3; i++) {
          t.ponto(i, y, Tintas.osso[i % 3 == 0 ? 1 : 2]);
        }
        t.ponto(x + l - 3, y, Tintas.ouro[3]);
      }
    case Assento.cadeira:
      _cadeira(t, Tintas.madeira, Tintas.verde, alto: 40);
      for (final y in const [-34.0, -27.0, -20.0]) {
        t.membro((18.4 - y * .06, y), (21 - y * .06, y), .8, .8, _miolo);
      }
    case Assento.cadeiraDoRei:
      _cadeira(t, Tintas.madeira, Tintas.vermelho, alto: 50);
      t.elipse((23.4, -52), 2.2, 2.2, Tintas.ouro);
      t.elipse((-5, -23.4), 1.8, 1.8, Tintas.ouro);
    case Assento.cadeiraDeBronze:
      _cadeira(t, Tintas.mostarda, Tintas.azul, alto: 46);
      t.elipse((23.2, -49), 3, 3, Tintas.ouro);
      t.elipse((23.2, -49), 1.2, 1.2, Tintas.cristal);
    case Assento.poltrona:
      for (final x in const [-4.0, 19.0]) {
        t.membro((x, -3), (x, -1), 1.6, 1.2, Tintas.ouro);
      }
      t.membro((19, -10), (21, -40), 4.4, 5, Tintas.purpura);
      t.elipse((19, -33), 1, 1, Tintas.ouro);
      t.elipse((18.4, -25), 1, 1, Tintas.ouro);
      t.poligono([(-8, -13), (22, -13), (22, -3), (-8, -3)], Tintas.purpura, 0);
      t.membro((-6, -13), (16, -13), 2.4, 2.4, Tintas.purpura);
      t.membro((-4, -22), (17, -22), 3, 3, Tintas.purpura);
      t.membro((-4, -20), (-5, -6), 2.6, 2.2, Tintas.purpura);
      t.elipse((-4.4, -22), 1.8, 1.8, Tintas.ouro);
      t.membro((-7, -3), (22, -3), .8, .8, Tintas.ouro);
    case Assento.cristal:
      t.poligono(
        [(18, 0), (15, -26), (20, -46), (25, -28), (24, 0)],
        Tintas.vazio,
        .3,
      );
      t.poligono(
        [(18, 0), (15, -26), (20, -46), (19, -24), (20, 0)],
        Tintas.vazio,
        1,
      );
      t.poligono(
        [(12, 0), (13, -20), (16, -30), (19, -18), (18, 0)],
        Tintas.cristal,
        .3,
      );
      t.poligono(
        [(-8, 0), (-6, -11), (-2, -14), (16, -14), (20, -9), (22, 0)],
        Tintas.vazio,
        0,
      );
      t.poligono(
        [(-6, -11), (-2, -14), (16, -14), (12, -10), (0, -9)],
        Tintas.vazio,
        .9,
      );
      t.poligono([(-8, 0), (-6, -11), (0, -9), (1, 0)], Tintas.vazio, .4);
      t.poligono(
        [(-11, 0), (-10, -5), (-8, -8), (-6, -4), (-6, 0)],
        Tintas.cristal,
        .4,
      );
    case Assento.vertebra:
      t.membro((15, -10), (22, -22), 3, 1.6, Tintas.osso);
      t.membro((-1, -7), (15, -7), 5.6, 5.6, Tintas.osso);
      t.elipse((-2, -7), 4.4, 6.8, Tintas.osso);
      t.elipse((17, -7), 4.6, 7, Tintas.osso);
      t.elipse((17, -7), 2, 3.2, Tintas.couro);
      t.membro((3, -12), (12, -12), 1.6, 1.6, Tintas.osso);
    case Assento.tronoDePeles:
      // Encosto de galhadas, forrado de pele
      for (final (x, y, x2, y2) in const [
        (20.0, -14.0, 23.0, -44.0),
        (22.0, -34.0, 29.0, -44.0),
        (22.6, -40.0, 18.0, -50.0),
        (23.0, -43.0, 27.0, -54.0),
        (21.0, -26.0, 28.0, -32.0),
      ]) {
        t.membro((x, y), (x2, y2), 2, 1, Tintas.osso);
      }
      t.membro((17, -12), (19, -36), 3.4, 3, Tintas.pelo);
      t.poligono([(-7, -12), (23, -12), (24, 0), (-8, 0)], Tintas.madeira, 0);
      for (final x in const [-4.0, 4.0, 12.0, 20.0]) {
        t.poligono(
          [(x - 2, -6), (x, -8), (x + 2, -6), (x, -4)],
          Tintas.ouro,
          .4,
        );
      }
      _pelego(t, Tintas.pelo);
    case Assento.toco:
      t.poligono(
        [(-4, -12), (19, -12), (20, -4), (24, 0), (-9, 0), (-5, -4)],
        Tintas.couro,
        0,
      );
      for (final x in const [0.0, 5.0, 11.0, 15.0]) {
        t.membro((x, -9), (x - .6, -2), .5, .5, Tintas.madeira);
      }
      t.elipse((7.5, -12.4), 12, 2.4, _miolo);
      t.elipse((7.5, -12.4), 6, 1, Tintas.madeira);
    case Assento.marmore:
      for (final x in const [-2.0, 17.0]) {
        t.poligono(
          [(x - 3, -10), (x + 3, -10), (x + 2, 0), (x - 2, 0)],
          Tintas.branco,
          0,
        );
        t.elipse((x, -7), 2.6, 2.6, Tintas.branco);
        t.ponto(x, -7, Tintas.ouro[2]);
      }
      t.poligono(
        [(-8, -14), (23, -14), (22, -10), (-7, -10)],
        Tintas.branco,
        .4,
      );
      for (var x = -6.0; x < 22; x++) {
        t.ponto(x, -11, Tintas.ouro[2]);
      }
    case Assento.dobravel:
      // O banco de campanha dos samurais, de pernas cruzadas
      t.membro((-3, -11), (17, -1), 1.3, 1.3, Tintas.breu);
      t.membro((17, -11), (-3, -1), 1.3, 1.3, Tintas.breu);
      t.elipse((7, -6), 1.6, 1.6, Tintas.ouro);
      for (final x in const [-3.0, 17.0]) {
        t.membro((x, -1), (x + .1, -1), 1.6, 1.6, Tintas.ouro);
      }
      t.membro((-5, -12.4), (19, -12.4), 1.9, 1.9, Tintas.laca);
    case Assento.almofada:
      _tablado(t, Tintas.marrom, _palha);
      t.membro((-3, -11.4), (18, -11.4), 2.6, 2.6, Tintas.azul);
      for (final x in const [-5.0, 20.0]) {
        t.ponto(x, -11, Tintas.branco[2]);
      }
    case Assento.almofadaDoXogum:
      _tablado(t, Tintas.breu, Tintas.ouro);
      t.membro((-3, -11.4), (18, -11.4), 2.6, 2.6, Tintas.purpura);
      for (final x in const [-5.0, 20.0]) {
        t.membro((x, -11), (x, -8), .8, .5, Tintas.ouro);
      }
  }
}

void _tronco(Tela t) {
  t.membro((-1, -7), (19, -7), 6.6, 6.6, Tintas.couro);
  t.elipse((20, -7), 4, 6.4, _miolo);
  t.elipse((20, -7), 2, 3.4, Tintas.couro);
}

void _banco(Tela t) {
  for (final (a, b) in const [(-2.0, -4.0), (17.0, 20.0)]) {
    t.membro((a, -11), (b, -1), 1.8, 1.5, Tintas.madeira);
  }
  t.membro((-2, -5), (18, -5), .9, .9, Tintas.madeira);
  t.membro((-6, -12), (22, -12), 1.9, 1.9, _miolo);
}

/// Uma pele jogada por cima, com a barra desfiada.
void _pelego(Tela t, [Rampa cor = _pele]) {
  t.poligono(
    [
      (-5, -14),
      (17, -14),
      (19, -11),
      (18, -4),
      (15, -7),
      (12, -3),
      (9, -6),
      (5, -3),
      (2, -6),
      (-2, -4),
      (-6, -8),
    ],
    cor,
    .2,
  );
  t.membro((-4, -13.4), (17, -13.4), 1.6, 1.6, cor);
}

/// Vista de lado: assento estofado, um braço e o encosto, de [alto] pixels.
void _cadeira(Tela t, Rampa pau, Rampa pano, {required double alto}) {
  t.poligono([(18, 0), (20, -alto), (25, -alto - 1), (23, 0)], pau, 0);
  t.membro((18, -14), (19.6, 3 - alto), 1.8, 1.8, pano);
  t.membro((-5, -11), (-5, -1), 1.5, 1.3, pau);
  t.membro((-5, -4), (20, -4), .9, .9, pau);
  t.membro((-6, -10), (20, -10), 1.6, 1.6, pau);
  t.membro((-5, -13), (17, -13), 1.8, 1.8, pano);
  t.membro((-5, -14), (-5, -22), 1.2, 1.2, pau);
  t.membro((-6, -23), (19, -24), 1.4, 1.4, pau);
}

/// Tablado baixo, para uma almofada.
void _tablado(Tela t, Rampa pau, Rampa tampo) {
  t.poligono([(-9, -7), (24, -7), (24, 0), (-9, 0)], pau, 0);
  t.membro((-9, -8), (24, -8), 1.2, 1.2, tampo);
  for (final x in const [-5.0, 7.0, 19.0]) {
    t.ponto(x, -3, Tintas.ouro[2]);
    t.ponto(x + 1, -3, Tintas.ouro[2]);
  }
}
