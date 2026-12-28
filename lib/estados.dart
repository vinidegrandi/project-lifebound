import 'dart:math';
import 'dart:ui';

import 'arte_itens.dart' show rampaDaCondicao;
import 'equipamento.dart';
import 'luta.dart';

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
  // Dois elos.
  Condicao.corrente: [
    '.2222.....',
    '2333321...',
    '231.232...',
    '23123232..',
    '232322321.',
    '.232232321',
    '..23232132',
    '...232.132',
    '...1233332',
    '.....2222.',
  ],
};

/// O escudo de quem resiste à arma do herói e o alvo de quem é fraco a ela, com
/// as cores de cada um. São os mesmos das portas da expedição.
const _resiste = (
  [
    '1111.1111',
    '122231222',
    '1222.1222',
    '122...122',
    '1222.1222',
    '1222.1222',
    '.122.122.',
    '..12122..',
    '....1....',
  ],
  [0, 0xB8453C, 0xF0705C, 0xF0705C],
);
const _fraco = (
  [
    '....2....',
    '..22222..',
    '.2..2..2.',
    '.2.....2.',
    '222.3.222',
    '.2.....2.',
    '.2..2..2.',
    '..22222..',
    '....2....',
  ],
  [0, 0x4E9A50, 0x8FDB84, 0xE6FFD9],
);

typedef _Icone = ({Picture desenho, int largura, int altura});

/// O que a arma do herói deixou no monstro: veneno, sangramento, fogo, gelo ou
/// corrente. Aparece como um ícone pequeno perto da barra de vida.
class Estado {
  /// Quanto o monstro muda o dano do herói: ver [Luta.contra]. Se não é zero, um
  /// escudo ou um alvo fica à esquerda do ícone.
  int contra = 0;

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

  void limpar() {
    _qual = null;
    contra = 0;
  }

  void update(double dt) {
    if (_qual == null) return;
    _idade += dt;
    _pulso = max(0, _pulso - dt * 5);
    if (_idade >= _fim) _qual = null;
  }

  /// Desenha o ícone com o canto de baixo, à esquerda, em [canto]. Cada pixel
  /// dele mede [pixel].
  void render(Canvas canvas, Offset canto, double pixel) {
    if (contra != 0) {
      final selo = contra < 0
          ? _escudo ??= _desenhar(_resiste.$1, _resiste.$2)
          : _alvo ??= _desenhar(_fraco.$1, _fraco.$2);
      canvas
        ..save()
        ..translate(canto.dx, canto.dy - selo.altura * pixel)
        ..scale(pixel)
        ..drawPicture(selo.desenho)
        ..restore();
      canto = canto.translate((selo.largura + 1) * pixel, 0);
    }
    final qual = _qual;
    if (qual == null) return;
    final (:desenho, :largura, :altura) = _prontos[qual] ??= _desenhar(
      _desenhos[qual]!,
      rampaDaCondicao(qual),
    );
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

  static final _prontos = <Condicao, _Icone>{};
  static _Icone? _escudo, _alvo;

  static _Icone _desenhar(List<String> linhas, List<int> cores) {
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
