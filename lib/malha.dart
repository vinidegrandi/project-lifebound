import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'tela.dart';

/// Formas em pixels inteiros, guardadas como retângulos e desenhadas de uma
/// vez só. É o que mantém os efeitos da luta em pixel art e leves no celular.
class Malha {
  /// Com índices de 16 bits, não cabem mais retângulos do que isso.
  static const _limite = 16383;

  var _pontos = Float32List(8 * 512);
  var _cores = Int32List(4 * 512);
  int _n = 0;

  static final _indices = () {
    final i = Uint16List(_limite * 6);
    for (var r = 0; r < _limite; r++) {
      const cantos = [0, 1, 2, 2, 1, 3];
      for (var c = 0; c < 6; c++) {
        i[r * 6 + c] = r * 4 + cantos[c];
      }
    }
    return i;
  }();

  /// Vale para o que for desenhado a seguir, de 0 a 1.
  double opacidade = 1;

  bool get vazia => _n == 0;

  void retangulo(num x, num y, num largura, num altura, int cor) {
    if (_n == _limite || largura <= 0 || altura <= 0) return;
    if (_n * 8 == _pontos.length) {
      _pontos = Float32List(_n * 16)..setAll(0, _pontos);
      _cores = Int32List(_n * 8)..setAll(0, _cores);
    }
    final p = _n * 8, c = _n * 4;
    final x0 = x.roundToDouble(), y0 = y.roundToDouble();
    final x1 = x0 + largura, y1 = y0 + altura;
    _pontos[p] = _pontos[p + 4] = x0;
    _pontos[p + 1] = _pontos[p + 3] = y0;
    _pontos[p + 2] = _pontos[p + 6] = x1;
    _pontos[p + 5] = _pontos[p + 7] = y1;
    final argb = (opacidade.clamp(0, 1) * 255).round() << 24 | cor & 0xFFFFFF;
    for (var i = 0; i < 4; i++) {
      _cores[c + i] = argb;
    }
    _n++;
  }

  /// Cada linha vira retângulos de um pixel de altura, sem suavização.
  void poligono(List<Ponto> pontos, int cor) {
    var y0 = double.infinity, y1 = double.negativeInfinity;
    for (final (_, y) in pontos) {
      y0 = min(y0, y);
      y1 = max(y1, y);
    }
    final cortes = <double>[];
    for (var y = y0.floor(); y <= y1.ceil(); y++) {
      final meio = y + .5;
      cortes.clear();
      for (var i = 0, j = pontos.length - 1; i < pontos.length; j = i++) {
        final (ax, ay) = pontos[i];
        final (bx, by) = pontos[j];
        if ((ay > meio) != (by > meio)) {
          cortes.add(ax + (meio - ay) * (bx - ax) / (by - ay));
        }
      }
      cortes.sort();
      for (var i = 0; i + 1 < cortes.length; i += 2) {
        final e = cortes[i].round(), d = cortes[i + 1].round();
        retangulo(e, y, d - e, 1, cor);
      }
    }
  }

  void linha(Ponto a, Ponto b, int cor, [int grossura = 1]) {
    final (ax, ay) = a;
    final (bx, by) = b;
    final n = max(1, max((bx - ax).abs(), (by - ay).abs()).ceil());
    final meio = grossura ~/ 2;
    for (var i = 0; i <= n; i++) {
      retangulo(
        (ax + (bx - ax) * i / n).round() - meio,
        (ay + (by - ay) * i / n).round() - meio,
        grossura,
        grossura,
        cor,
      );
    }
  }

  /// Elipse, vazada quando a [borda] é menor que o raio.
  void anel(Ponto c, double rx, double ry, int cor, [double? borda]) {
    if (rx < .5 || ry < .5) return;
    final (cx, cy) = c;
    final e = borda ?? rx;
    final ix = max(0.0, rx - e), iy = max(0.0, ry - e * ry / rx);
    for (var y = -ry.ceil(); y <= ry; y++) {
      final fora = rx * sqrt(max(0, 1 - y * y / (ry * ry)));
      final dentro = iy > y.abs() ? ix * sqrt(1 - y * y / (iy * iy)) : 0.0;
      final a = (cx - fora).round(), d = (cx + fora).round();
      if (dentro == 0) {
        retangulo(a, cy + y, d - a, 1, cor);
      } else {
        final b = (cx - dentro).round(), c = (cx + dentro).round();
        retangulo(a, cy + y, max(1, b - a), 1, cor);
        retangulo(c, cy + y, max(1, d - c), 1, cor);
      }
    }
  }

  /// Desenha tudo e esvazia.
  void despejar(Canvas canvas, Paint pintura) {
    if (_n == 0) return;
    final formas = Vertices.raw(
      VertexMode.triangles,
      Float32List.sublistView(_pontos, 0, _n * 8),
      colors: Int32List.sublistView(_cores, 0, _n * 4),
      indices: Uint16List.sublistView(_indices, 0, _n * 6),
    );
    // Com BlendMode.dst, vale a cor dos vértices.
    canvas.drawVertices(formas, BlendMode.dst, pintura);
    formas.dispose();
    _n = 0;
    opacidade = 1;
  }
}
