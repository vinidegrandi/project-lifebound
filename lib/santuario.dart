import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import 'cena.dart';

/// O lugar seguro do jogo: o herói descansa ao lado da fogueira.
class Santuario extends Cena {
  Santuario({required super.alturaPainel})
    : super(centroX: 160, chaoY: 372, folga: 40);

  static final _fogo = Vector2(104, 376);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    Future<SpriteAnimationComponent> animado(
      String arquivo,
      int quadros,
      double tempo,
      Vector2 quadro,
      Vector2 onde,
    ) async => SpriteAnimationComponent.fromFrameData(
      await images.load(arquivo),
      SpriteAnimationData.sequenced(
        amount: quadros,
        stepTime: tempo,
        textureSize: quadro,
      ),
      position: onde,
      paint: Cena.pixelado,
    );

    await world.addAll([
      SpriteComponent(
        sprite: await loadSprite('santuario.png'),
        paint: Cena.pixelado,
      ),
      _Clarao(_fogo + Vector2(0, -14)),
      _Sombra(Vector2(centroX, chaoY)),
      await animado(
        'fogueira.png',
        6,
        .11,
        Vector2(40, 56),
        _fogo - Vector2(20, 50),
      ),
      await animado(
        'heroi_descanso.png',
        6,
        .42,
        Vector2(96, 116),
        Vector2(centroX - 48, chaoY - 110),
      ),
      TimerComponent(
        period: .28,
        repeat: true,
        onTick: () => world.add(
          _Brasa(
            _fogo + Vector2(sorte.nextDouble() * 16 - 8, -18),
            sorte.nextDouble() * pi * 2,
          ),
        ),
      ),
    ]);
  }
}

class _Sombra extends PositionComponent {
  _Sombra(Vector2 onde) : super(position: onde);

  @override
  void render(Canvas canvas) => canvas.drawOval(
    const Rect.fromLTWH(-29, -5, 58, 10),
    Paint()..color = const Color(0x77090712),
  );
}

/// Luz da fogueira, tremulando em degraus.
class _Clarao extends PositionComponent {
  _Clarao(Vector2 onde) : super(position: onde);

  double _tempo = 0;

  @override
  void update(double dt) => _tempo += dt;

  @override
  void render(Canvas canvas) {
    final pulso = (sin(_tempo * 7) + sin(_tempo * 11.3)).roundToDouble();
    for (final raio in const [26.0, 44.0, 66.0]) {
      canvas.drawCircle(
        Offset.zero,
        raio + pulso,
        Paint()
          ..color = const Color(0x0CFF9A3C)
          ..blendMode = BlendMode.plus
          ..isAntiAlias = false,
      );
    }
  }
}

class _Brasa extends PositionComponent {
  _Brasa(Vector2 onde, this._fase) : super(position: onde);

  final double _fase;
  double _idade = 0;

  @override
  void update(double dt) {
    _idade += dt;
    position += Vector2(sin(_fase + _idade * 3) * 9, -26) * dt;
    if (_idade > 2.4) removeFromParent();
  }

  @override
  void render(Canvas canvas) => canvas.drawRect(
    const Rect.fromLTWH(0, 0, 1, 1),
    Paint()
      ..isAntiAlias = false
      ..color = _idade < .8
          ? const Color(0xFFFFDF83)
          : _idade < 1.7
          ? const Color(0xFFF58A3C)
          : const Color(0xFFAD2C36),
  );
}
