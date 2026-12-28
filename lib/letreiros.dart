import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart' show Shadow, TextStyle;

import 'avatar_arte.dart';
import 'cena.dart';
import 'efeitos.dart';
import 'estados.dart';
import 'visual.dart' show umPixel;

const _contorno = Color(0xFF0F0B18);

TextPaint _letra(Color cor, double tamanho) => TextPaint(
  style: TextStyle(
    fontFamily: 'Jersey',
    fontSize: tamanho,
    height: 1,
    color: cor,
    shadows: const [
      Shadow(color: _contorno, offset: Offset(1, 1)),
      Shadow(color: _contorno, offset: Offset(-1, 0)),
      Shadow(color: _contorno, offset: Offset(0, -1)),
    ],
  ),
);

/// A letra de [tamanho] ou a maior, abaixo dele, em que o [texto] cabe em
/// [largura].
TextPaint _queCaiba(Color cor, String texto, double tamanho, double largura) {
  var letra = _letra(cor, tamanho);
  while (tamanho > 8 && letra.getLineMetrics(texto).width > largura) {
    letra = _letra(cor, --tamanho);
  }
  return letra;
}

/// O dano, a cura ou um aviso, que sobe e some.
class Numero extends TextComponent {
  Numero(
    String texto,
    Vector2 onde,
    Color cor,
    double tamanho, {
    this.fixo = false,
  }) : super(
         text: texto,
         position: onde,
         anchor: Anchor.bottomCenter,
         priority: 10,
         textRenderer: _letra(cor, tamanho),
       );

  /// Fica mais tempo no lugar, para os golpes grandes.
  final bool fixo;
  double _idade = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _idade += dt;
    // Nasce grande e assenta.
    scale = Vector2.all(_idade < .08 ? 1.5 - _idade * 6 : 1);
    position.y -= dt * max(0, (fixo ? 34 : 60) - _idade * 110);
    if (_idade > (fixo ? 1.25 : .85)) removeFromParent();
  }
}

/// Escurece o fundo atrás dos lutadores e pisca nos impactos.
class Veu extends Component {
  Veu() : super(priority: 1);

  double alvo = 0;
  int cor = 0x07050f;
  double _escuro = 0;
  double _brilho = 0;
  int _corDoBrilho = 0xffffff;

  static const _tudo = Rect.fromLTWH(-200, -200, 800, 900);

  void piscar(double quanto, int cor) {
    _brilho = quanto;
    _corDoBrilho = cor;
  }

  @override
  void update(double dt) {
    _escuro += (alvo - _escuro) * min(1, dt * 7);
    _brilho = max(0, _brilho - dt * 3.2);
  }

  @override
  void render(Canvas canvas) {
    if (_escuro > .01) {
      canvas.drawRect(
        _tudo,
        Paint()..color = Color(cor | 0xFF000000).withValues(alpha: _escuro),
      );
    }
    if (_brilho > .01) {
      canvas.drawRect(
        _tudo,
        Paint()
          ..color = Color(_corDoBrilho | 0xFF000000)
              .withValues(alpha: min(1, _brilho)),
      );
    }
  }
}

/// O nome e a vida do boss, no alto da tela. Fica presa à tela, sem zoom nem
/// tremor.
class BarraDoBoss extends Component {
  BarraDoBoss({
    required this.nome,
    required this.vida,
    required this.estado,
    required this.cena,
  });

  final String nome;

  /// De 0 a 1.
  final double Function() vida;

  /// O ícone fica embaixo da barra, à esquerda: o meio é do nome dos golpes.
  final Estado estado;
  final Cena cena;
  double _idade = 0;

  late final _letras = _queCaiba(_ouro, nome, 27, cena.size.x - 24);
  static const _ouro = Color(0xFFFFDF83);

  @override
  void update(double dt) => _idade += dt;

  @override
  void render(Canvas canvas) {
    final entra = min(1.0, _idade / .5);
    final p = cena.pontosPorPixel;
    final meio = cena.size.x / 2, topo = cena.alturaBarra + 12;
    _letras.render(canvas, nome, Vector2(meio, topo), anchor: Anchor.topCenter);
    final largura = (cena.size.x - 40) * entra;
    final esquerda = meio - largura / 2;
    void barra(double y, double w, double h, int cor, [double borda = 0]) =>
        canvas.drawRect(
          Rect.fromLTWH(
            esquerda - borda,
            topo + 33 + y - borda,
            w + borda * 2,
            h + borda * 2,
          ),
          Paint()
            ..isAntiAlias = false
            ..color = Color(cor),
        );
    barra(0, largura, p * 6, 0xFF0F0B18, p);
    barra(0, largura, p * 6, 0xFF3A2036);
    final cheia = largura * vida();
    barra(0, cheia, p * 6, 0xFFC83438);
    barra(0, cheia, p * 2, 0xFFE8705A);
    estado.render(
      canvas,
      Offset(20 - p, topo + 33 + p * 7 + 5 + 14 * umPixel),
      umPixel,
    );
  }
}

/// A faixa que corta a tela com o rosto do herói e o nome do golpe especial.
/// Fica presa à tela, sem zoom nem tremor.
class Faixa extends PositionComponent {
  Faixa({
    required this.nome,
    required this.cor,
    required this.dura,
    required this.rosto,
    required this.alturaDoRosto,
    required double largura,
    required double meio,
    required double pixel,
  }) : _l = largura / pixel,
       super(position: Vector2(0, meio), scale: Vector2.all(pixel));

  final String nome;
  final Rampa cor;
  final double dura;

  /// A folha da luta: o rosto sai do primeiro quadro.
  final Image rosto;
  final double alturaDoRosto;

  /// Largura da tela, em pixels da arte.
  final double _l;
  double _idade = 0;

  static const _h = 17.0;

  /// Nomes compridos precisam caber ao lado do rosto.
  late final _texto = _queCaiba(_branco, nome, 26, _l - 74);
  static const _branco = Color(0xFFFFF4D0);

  @override
  void update(double dt) {
    _idade += dt;
    if (_idade >= dura) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final entra = 1 - pow(1 - min(1.0, _idade / .16), 3);
    final sai = min(1.0, (dura - _idade) / .12);
    final h = (_h * min(entra, sai)).roundToDouble();
    if (h < 1) return;
    void barra(double y, double altura, int c, [double opaca = 1]) =>
        canvas.drawRect(
          Rect.fromLTWH(0, y, _l, altura),
          Paint()
            ..isAntiAlias = false
            ..color = Color(c | 0xFF000000).withValues(alpha: opaca),
        );
    barra(-h, h * 2, 0x0b0814, .92);
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, -h, _l, h * 2));
    // Linhas de velocidade
    for (var i = 0; i < 12; i++) {
      final y = -h + 2 + (i * 7.3) % (h * 2 - 3);
      final l = 14.0 + i * 5 % 23;
      final x = _l - (_idade * (190 + i * 31) + i * 47) % (_l + 60);
      canvas.drawRect(
        Rect.fromLTWH(x.roundToDouble(), y.roundToDouble(), l, 1),
        Paint()
          ..isAntiAlias = false
          ..color = Color(cor[1] | 0xFF000000).withValues(alpha: .6),
      );
    }
    // O rosto, com o dobro do tamanho, entra pela esquerda
    const recorte = 32.0;
    canvas.drawImageRect(
      rosto,
      Rect.fromLTWH(
        peNaLuta.$1 - recorte / 2 + 2,
        peNaLuta.$2 - alturaDoRosto - 1,
        recorte,
        _h,
      ),
      Rect.fromLTWH(
        (-70 + 72 * entra).roundToDouble(),
        -_h,
        recorte * 2,
        _h * 2,
      ),
      Paint()..filterQuality = FilterQuality.none,
    );
    _texto.render(
      canvas,
      nome,
      Vector2(_l - 6 + 120 * (1 - entra) - _idade * 4, 1),
      anchor: Anchor.centerRight,
    );
    canvas.restore();
    barra(-h - 2, 2, cor[2]);
    barra(-h - 3, 1, cor[1]);
    barra(h, 2, cor[2]);
    barra(h + 2, 1, cor[1]);
  }
}
