/// Desenho em pixel art por formas simples. Só Dart, sem Flutter.
library;

import 'dart:math';
import 'dart:typed_data';

typedef Ponto = (double, double);

const contorno = 0x0f0b18;

/// Ponto a [distancia] de [p]. Em graus: 0 é para baixo, 90 para a frente.
Ponto anda(Ponto p, double angulo, double distancia) {
  final r = angulo * pi / 180;
  return (p.$1 + sin(r) * distancia, p.$2 + cos(r) * distancia);
}

/// Um quadro. As coordenadas partem de ([ox], [oy]).
class Tela {
  Tela(this.largura, this.altura, this.ox, this.oy)
    : px = Uint8List(largura * altura * 4),
      _nivel = Uint8List(largura * altura);

  final int largura, altura, ox, oy;

  /// RGBA, uma linha após a outra.
  final Uint8List px;

  /// Peça sendo pintada: 0 fora dela, ou o tom da rampa mais 1.
  final Uint8List _nivel;

  /// [luz] devolve o quanto o ponto recebe de luz, ou nulo fora da peça.
  void _pinta(
    double x0,
    double y0,
    double x1,
    double y1,
    List<int> rampa,
    double? Function(double x, double y) luz,
  ) {
    final xa = max(0, x0.floor() + ox), xb = min(largura - 1, x1.ceil() + ox);
    final ya = max(0, y0.floor() + oy), yb = min(altura - 1, y1.ceil() + oy);
    for (var y = ya; y <= yb; y++) {
      for (var x = xa; x <= xb; x++) {
        final l = luz((x - ox).toDouble(), (y - oy).toDouble());
        _nivel[y * largura + x] = l == null
            ? 0
            : l < -.35
            ? 1
            : l < .25
            ? 2
            : l < .78
            ? 3
            : 4;
      }
    }
    bool dentro(int x, int y) =>
        x >= xa && x <= xb && y >= ya && y <= yb && _nivel[y * largura + x] > 0;
    // Escurece em volta de onde a peça cobre outra: separa braço de tronco.
    for (var y = max(0, ya - 1); y <= min(altura - 1, yb + 1); y++) {
      for (var x = max(0, xa - 1); x <= min(largura - 1, xb + 1); x++) {
        final i = (y * largura + x) * 4;
        if (px[i + 3] == 0 || dentro(x, y)) continue;
        if (dentro(x - 1, y) ||
            dentro(x + 1, y) ||
            dentro(x, y - 1) ||
            dentro(x, y + 1)) {
          for (var c = 0; c < 3; c++) {
            px[i + c] = (px[i + c] * .45).floor();
          }
        }
      }
    }
    for (var y = ya; y <= yb; y++) {
      for (var x = xa; x <= xb; x++) {
        final n = _nivel[y * largura + x];
        if (n > 0) _cor(x, y, rampa[n - 1]);
      }
    }
  }

  void _cor(int x, int y, int cor) {
    final i = (y * largura + x) * 4;
    px[i] = cor >> 16;
    px[i + 1] = cor >> 8 & 255;
    px[i + 2] = cor & 255;
    px[i + 3] = 255;
  }

  /// Cápsula de [a] até [b], com raio que varia de [ra] a [rb].
  void membro(Ponto a, Ponto b, double ra, double rb, List<int> rampa) {
    final (ax, ay) = a;
    final dx = b.$1 - ax, dy = b.$2 - ay;
    final r = max(ra, rb);
    _pinta(
      min(ax, b.$1) - r,
      min(ay, b.$2) - r,
      max(ax, b.$1) + r,
      max(ay, b.$2) + r,
      rampa,
      (x, y) {
        final t = (((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy + 1e-6))
            .clamp(0.0, 1.0);
        final nx = x - ax - t * dx, ny = y - ay - t * dy;
        final raio = ra + (rb - ra) * t;
        if (nx * nx + ny * ny > raio * raio) return null;
        return (nx * -.55 + ny * -.83) / max(raio, .1);
      },
    );
  }

  /// Cápsulas em sequência, pintadas como uma peça só. Com um [membro] atrás do
  /// outro, cada emenda ficaria escura.
  void tira(List<(Ponto, double)> eixo, List<int> rampa) {
    final folga = eixo.map((e) => e.$2).reduce(max);
    final xs = eixo.map((e) => e.$1.$1), ys = eixo.map((e) => e.$1.$2);
    _pinta(
      xs.reduce(min) - folga,
      ys.reduce(min) - folga,
      xs.reduce(max) + folga,
      ys.reduce(max) + folga,
      rampa,
      (x, y) {
        var perto = 1.0;
        double? luz;
        for (var i = 1; i < eixo.length; i++) {
          final ((ax, ay), ra) = eixo[i - 1];
          final ((bx, by), rb) = eixo[i];
          final dx = bx - ax, dy = by - ay;
          final t =
              (((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy + 1e-6))
                  .clamp(0.0, 1.0);
          final nx = x - ax - t * dx, ny = y - ay - t * dy;
          final raio = max(ra + (rb - ra) * t, .1);
          final longe = (nx * nx + ny * ny) / (raio * raio);
          if (longe > perto) continue;
          perto = longe;
          luz = (nx * -.55 + ny * -.83) / raio;
        }
        return luz;
      },
    );
  }

  void elipse(Ponto c, double rx, double ry, List<int> rampa) =>
      _pinta(c.$1 - rx, c.$2 - ry, c.$1 + rx, c.$2 + ry, rampa, (x, y) {
        final u = (x - c.$1) / rx, v = (y - c.$2) / ry;
        return u * u + v * v > 1 ? null : u * -.55 + v * -.83;
      });

  void poligono(List<Ponto> pontos, List<int> rampa, double luz) {
    final xs = pontos.map((p) => p.$1), ys = pontos.map((p) => p.$2);
    _pinta(
      xs.reduce(min),
      ys.reduce(min),
      xs.reduce(max),
      ys.reduce(max),
      rampa,
      (x, y) {
        var dentro = false;
        for (var i = 0; i < pontos.length; i++) {
          final (x1, y1) = pontos[i];
          final (x2, y2) = pontos[(i + 1) % pontos.length];
          if ((y1 > y) != (y2 > y) &&
              x < (x2 - x1) * (y - y1) / (y2 - y1) + x1) {
            dentro = !dentro;
          }
        }
        return dentro ? luz : null;
      },
    );
  }

  void ponto(double x, double y, int cor) {
    final a = x.round() + ox, b = y.round() + oy;
    if (a >= 0 && a < largura && b >= 0 && b < altura) _cor(a, b, cor);
  }

  /// Uma cópia girada em volta de [centro], pixel a pixel.
  Tela girada(double graus, Ponto centro) {
    final r = graus * pi / 180, s = sin(r), c = cos(r);
    final (cx, cy) = centro;
    return _copia((x, y) {
      final dx = x - ox - cx, dy = y - oy - cy;
      return (
        (cx + dx * c + dy * s).round() + ox,
        (cy - dx * s + dy * c).round() + oy,
      );
    });
  }

  /// Uma cópia virada para o outro lado, com o eixo em [x].
  Tela espelhada(double x) => _copia((a, b) => ((2 * (x + ox)).round() - a, b));

  /// Cada ponto da cópia vem do ponto que [de] indica.
  Tela _copia((int, int) Function(int x, int y) de) {
    final nova = Tela(largura, altura, ox, oy);
    for (var y = 0; y < altura; y++) {
      for (var x = 0; x < largura; x++) {
        final (a, b) = de(x, y);
        if (a < 0 || a >= largura || b < 0 || b >= altura) continue;
        final i = (y * largura + x) * 4, j = (b * largura + a) * 4;
        for (var c = 0; c < 4; c++) {
          nova.px[i + c] = px[j + c];
        }
      }
    }
    return nova;
  }

  /// Contorno escuro em volta de tudo o que foi desenhado.
  void contornar() {
    final cheio = [for (var i = 3; i < px.length; i += 4) px[i] > 0];
    bool em(int x, int y) =>
        x >= 0 && x < largura && y >= 0 && y < altura && cheio[y * largura + x];
    for (var y = 0; y < altura; y++) {
      for (var x = 0; x < largura; x++) {
        if (em(x, y)) continue;
        if (em(x - 1, y) || em(x + 1, y) || em(x, y - 1) || em(x, y + 1)) {
          _cor(x, y, contorno);
        }
      }
    }
  }
}
