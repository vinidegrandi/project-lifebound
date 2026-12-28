import 'dart:math';
import 'dart:ui';

import 'arte_itens.dart' show rampaDaCondicao;
import 'equipamento.dart';

/// Os ícones, em pixels: cada número é uma cor da rampa da condição, e o
/// contorno é acrescentado em volta. As duas gotas também têm formas
/// diferentes, para ninguém depender só da cor.
const _desenhos = {
  // Uma gota com uma bolha.
  Condicao.veneno: [
    '...2.....',
    '...2...2.',
    '..122.232',
    '..122..2.',
    '.12222...',
    '1132222..',
    '1322222..',
    '1322221..',
    '.12211...',
    '..111....',
  ],
  // Uma gota que deixa outra cair.
  Condicao.sangramento: [
    '...2.....',
    '...2.....',
    '..122....',
    '..122....',
    '.12222...',
    '1132222..',
    '1322222..',
    '1322221..',
    '.12211.2.',
    '..111..2.',
    '......121',
    '.......1.',
  ],
  Condicao.fogo: [
    '....1....',
    '....11...',
    '...121.1.',
    '.1.1221..',
    '.1122211.',
    '11223221.',
    '12233221.',
    '12333321.',
    '.123321..',
    '..1111...',
  ],
  // Um floco de neve.
  Condicao.gelo: [
    '....3.3....',
    '.....3.....',
    '.3...3...3.',
    '..3..2..3..',
    '3..2.2.2..3',
    '.332232233.',
    '3..2.2.2..3',
    '..3..2..3..',
    '.3...3...3.',
    '.....3.....',
    '....3.3....',
  ],
};

/// O que a arma do herói deixou no monstro: veneno, sangramento, fogo ou gelo.
/// Aparece como um ícone pequeno perto da barra de vida.
class Estado {
  Condicao? _qual;
  double _idade = 0;
  double _fim = 0;
  double _pulso = 0;

  /// O que o ícone mostra agora.
  Condicao? get qual => _qual;

  /// Mesmo que passe logo, o ícone fica o bastante para ser visto.
  static const _minimo = 1.2;
  static const _saida = .12;

  /// Mostra o ícone da condição [c], ou o faz saltar de novo. Sem [dura], ele
  /// fica até a luta acabar ou o gelo soltar o monstro.
  void mostrar(Condicao c, {double dura = double.infinity}) {
    if (!_desenhos.containsKey(c)) return;
    if (_qual != c) {
      _qual = c;
      _idade = _fim = 0;
    }
    _pulso = 1;
    _fim = max(_fim, _idade + dura);
  }

  /// O monstro já perdeu a vez.
  void descongelar() {
    if (_qual == Condicao.gelo) _fim = max(_idade + _saida, _minimo);
  }

  void limpar() => _qual = null;

  void update(double dt) {
    if (_qual == null) return;
    _idade += dt;
    _pulso = max(0, _pulso - dt * 5);
    if (_idade >= _fim) _qual = null;
  }

  /// Desenha o ícone com o canto de baixo, à esquerda, em [canto]. Cada pixel
  /// dele mede [pixel].
  void render(Canvas canvas, Offset canto, double pixel) {
    final qual = _qual;
    if (qual == null) return;
    final (:desenho, :largura, :altura) = _prontos[qual] ??= _desenhar(qual);
    // Salta a cada golpe que o renova e encolhe ao sair.
    final escala = pixel * (1 + .5 * _pulso) * min(1, (_fim - _idade) / _saida);
    canvas
      ..save()
      ..translate(canto.dx + largura * pixel / 2, canto.dy - altura * pixel / 2)
      ..scale(escala)
      ..translate(-largura / 2, -altura / 2)
      ..drawPicture(desenho)
      ..restore();
  }

  static final _prontos =
      <Condicao, ({Picture desenho, int largura, int altura})>{};

  static ({Picture desenho, int largura, int altura}) _desenhar(Condicao c) {
    final linhas = _desenhos[c]!;
    final cores = rampaDaCondicao(c);
    // Um pixel a mais de cada lado, para o contorno.
    final largura = linhas.first.length + 2, altura = linhas.length + 2;
    int? cor(int x, int y) {
      if (y < 1 || y > linhas.length || x < 1 || x > linhas.first.length) {
        return null;
      }
      final n = int.tryParse(linhas[y - 1][x - 1]);
      return n == null ? null : cores[n];
    }

    final gravador = PictureRecorder();
    final canvas = Canvas(gravador);
    final tinta = Paint()..isAntiAlias = false;
    for (var y = 0; y < altura; y++) {
      for (var x = 0; x < largura; x++) {
        final contorno = [
          for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)])
            cor(x + dx, y + dy),
        ].any((v) => v != null);
        final v = cor(x, y) ?? (contorno ? 0x0f0b18 : null);
        if (v == null) continue;
        canvas.drawRect(
          Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1),
          tinta..color = Color(v | 0xFF000000),
        );
      }
    }
    return (desenho: gravador.endRecording(), largura: largura, altura: altura);
  }
}
