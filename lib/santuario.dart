import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import 'cena.dart';
import 'refugios.dart';
import 'som.dart';

/// O lugar seguro do jogo: o herói tira o elmo e se ocupa perto da fogueira.
class Santuario extends Cena {
  Santuario({required super.alturaPainel, required this.refugio})
    : super(centroX: 160, chaoY: 452, folga: 46, larguraMinima: 234);

  final Refugio refugio;

  static final _fogo = Vector2(104, 456);

  void soltarBrasa() => world.add(
    _Brasa(
      _fogo + Vector2(sorte.nextDouble() * 16 - 8, -18),
      sorte.nextDouble() * pi * 2,
    ),
  );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await world.addAll([
      SpriteComponent(
        sprite: await loadSprite(refugio.arquivo),
        paint: Cena.pixelado,
      ),
      _Clarao(_fogo + Vector2(0, -14)),
      SpriteAnimationComponent.fromFrameData(
        await images.load('fogueira.png'),
        SpriteAnimationData.sequenced(
          amount: 6,
          stepTime: .11,
          textureSize: Vector2(40, 56),
        ),
        position: _fogo - Vector2(20, 50),
        paint: Cena.pixelado,
      ),
      _HeroiDescansando(
        await images.load('heroi_fogueira.png'),
        Vector2(164, chaoY),
      ),
      TimerComponent(period: .28, repeat: true, onTick: soltarBrasa),
    ]);
  }
}

/// Cada linha da folha heroi_fogueira.png, na mesma ordem.
enum _Ocupacao {
  descansar(.3),
  descascarBatata(.16, Efeito.faca),
  comer(.24, Efeito.comer),
  aticarFogo(.14, Efeito.graveto),
  amolarEspada(.13, Efeito.amolar);

  const _Ocupacao(this.tempo, [this.som]);

  final double tempo;
  final Efeito? som;
}

/// Alterna pequenas ocupações, com uma pausa entre uma e outra.
class _HeroiDescansando extends SpriteAnimationComponent
    with HasGameReference<Santuario> {
  _HeroiDescansando(this._folha, Vector2 onde)
    : super(position: onde - Vector2(52, 62), paint: Cena.pixelado);

  static final _quadro = Vector2(92, 68);

  final Image _folha;
  _Ocupacao _atual = _Ocupacao.descansar;
  var _ultima = _Ocupacao.descansar;
  int _voltas = 0;

  @override
  void onLoad() => _fazer(_sortear());

  _Ocupacao _sortear() {
    final opcoes = [
      for (final o in _Ocupacao.values)
        if (o != _Ocupacao.descansar && o != _ultima) o,
    ];
    return _ultima = opcoes[game.sorte.nextInt(opcoes.length)];
  }

  void _fazer(_Ocupacao o) {
    _atual = o;
    _voltas = 0;
    animation = SpriteAnimation.fromFrameData(
      _folha,
      SpriteAnimationData.sequenced(
        amount: 8,
        stepTime: o.tempo,
        textureSize: _quadro,
        texturePosition: Vector2(0, _quadro.y * o.index),
        loop: false,
      ),
    );
    _aoRepetir();
  }

  /// Som e brasas, em algumas repetições para não cansar.
  void _aoRepetir() {
    if (_voltas % 2 == 0 && _atual.som != null) {
      Som.jogo.tocar(
        _atual.som!,
        volume: .16,
        velocidade: .9 + game.sorte.nextDouble() * .2,
      );
    }
    if (_atual == _Ocupacao.aticarFogo) {
      for (var i = 0; i < 4; i++) {
        game.soltarBrasa();
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!(animationTicker?.done() ?? false)) return;
    _voltas++;
    final duracao = _atual == _Ocupacao.descansar ? 3 : 9;
    if (_voltas * _atual.tempo * 8 < duracao) {
      animationTicker!.reset();
      _aoRepetir();
    } else {
      _fazer(_atual == _Ocupacao.descansar ? _sortear() : _Ocupacao.descansar);
    }
  }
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
