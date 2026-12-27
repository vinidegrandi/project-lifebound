import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'arte_itens.dart';
import 'avatar.dart';
import 'avatar_arte.dart';
import 'equipamento.dart';
import 'poses.dart';
import 'refugios.dart';
import 'tela.dart';

/// Imagem com as [telas] do mesmo tamanho, em linhas de [colunas].
Future<Image> imagemDe(List<Tela> telas, {int? colunas}) {
  final porLinha = colunas ?? telas.length;
  final l = telas.first.largura, a = telas.first.altura;
  final largura = l * porLinha;
  final altura = a * (telas.length / porLinha).ceil();
  final px = Uint8List(largura * altura * 4);
  for (final (i, t) in telas.indexed) {
    final x = i % porLinha * l, y = i ~/ porLinha * a;
    for (var linha = 0; linha < a; linha++) {
      final de = linha * l * 4;
      px.setRange(
        ((y + linha) * largura + x) * 4,
        ((y + linha) * largura + x + l) * 4,
        t.px,
        de,
      );
    }
  }
  final pronta = Completer<Image>();
  decodeImageFromPixels(
    px,
    largura,
    altura,
    PixelFormat.rgba8888,
    pronta.complete,
  );
  return pronta.future;
}

Future<Image> folhaDaLuta(Avatar v) =>
    imagemDe([for (var i = 0; i < quadrosDaLuta; i++) desenharLuta(v, i)]);

/// Os [Gesto]s que [v] usa para lutar, um por linha. Abre mão da vez de tempos
/// em tempos, para a tela não travar enquanto desenha.
Future<Image> folhaDosGestos(Avatar v, List<Gesto> gestos) async {
  final telas = <Tela>[];
  final vazia = Tela(larguraDaLuta, alturaDaLuta, 0, 0);
  for (final g in gestos) {
    for (var i = 0; i < quadrosPorLinha; i++) {
      telas.add(i < g.quadros ? desenharGesto(v, g, i) : vazia);
    }
    await Future<void>.delayed(Duration.zero);
  }
  return imagemDe(telas, colunas: quadrosPorLinha);
}

/// Colunas da folha dos gestos.
const quadrosPorLinha = 8;

/// A arma sozinha, apontada para cima, para os golpes em que ela fica gigante.
Future<Image> imagemDaArma(Arma arma) {
  final t = Tela(48, 48, 24, 34);
  desenharArma(t, arma, (0, 0), 180, forca: 2);
  t.contornar();
  return imagemDe([t]);
}

/// Uma linha para cada ocupação da classe, na ordem de [descansosDe].
Future<Image> folhaDoDescanso(Avatar v, Refugio onde) => imagemDe([
  for (final d in descansosDe(v.classe))
    for (var i = 0; i < quadrosDoDescanso; i++) desenharDescanso(v, onde, d, i),
], colunas: quadrosDoDescanso);

/// Pixels do chão até o ponto mais alto do herói parado, com o chapéu.
double alturaNaLuta(Avatar v) {
  final t = desenharLuta(v, 0);
  for (var i = 3; i < t.px.length; i += 4) {
    if (t.px[i] > 0) return peNaLuta.$2 - i ~/ 4 ~/ t.largura;
  }
  return 0;
}

/// O mesmo, para a faixa do golpe especial. Um enfeite alto demais, como os
/// chifres de um elmo, não pode empurrar o rosto para fora dela.
double alturaDoRosto(Avatar v) => min(
  alturaNaLuta(v),
  alturaNaLuta(v.com(cobreCabeca: false, cabelo: Cabelo.careca)) + 4,
);
