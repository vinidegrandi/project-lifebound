import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'avatar.dart';
import 'avatar_arte.dart';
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

/// Uma linha para cada [Descanso], na ordem do enum.
Future<Image> folhaDoDescanso(Avatar v) => imagemDe([
  for (final d in Descanso.values)
    for (var i = 0; i < quadrosDoDescanso; i++) desenharDescanso(v, d, i),
], colunas: quadrosDoDescanso);

/// Só para quem ataca de longe.
Future<Image> folhaDoProjetil(Avatar v) =>
    imagemDe([for (var i = 0; i < 2; i++) desenharProjetil(v, i)!]);

/// Pixels do chão até o ponto mais alto do herói parado, com o chapéu.
double alturaNaLuta(Avatar v) {
  final t = desenharLuta(v, 0);
  for (var i = 3; i < t.px.length; i += 4) {
    if (t.px[i] > 0) return peNaLuta.$2 - i ~/ 4 ~/ t.largura;
  }
  return 0;
}
