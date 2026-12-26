import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import 'cena.dart';

/// O fogo do refúgio e da tela inicial: a chama, a luz dela e as brasas que
/// sobem. A posição é a base da chama, e a lenha faz parte do cenário.
class Fogueira extends PositionComponent with HasGameReference<Cena> {
  Fogueira(Vector2 onde) : super(position: onde);

  /// [altura]: até quantos pixels acima da lenha ela pode nascer.
  void soltarBrasa({double altura = 0}) {
    if (!isMounted) return;
    final sorte = game.sorte;
    add(
      _Brasa(
        Vector2(sorte.nextDouble() * 16 - 8, -18 - sorte.nextDouble() * altura),
        sorte.nextDouble() * pi * 2,
      ),
    );
  }

  @override
  Future<void> onLoad() async => addAll([
    _Clarao(Vector2(0, -14)),
    SpriteAnimationComponent.fromFrameData(
      await game.images.load('fogueira.png'),
      SpriteAnimationData.sequenced(
        amount: 6,
        stepTime: .11,
        textureSize: Vector2(40, 56),
      ),
      position: Vector2(-20, -50),
      paint: Cena.pixelado,
    ),
    TimerComponent(period: .28, repeat: true, onTick: soltarBrasa),
  ]);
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
    for (final raio in const [22.0, 38.0, 58.0]) {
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
