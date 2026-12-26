import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import 'avatar.dart';
import 'avatar_arte.dart';
import 'boss.dart';
import 'cena.dart';
import 'equipamento.dart';
import 'folha.dart';
import 'refugios.dart';
import 'som.dart';

/// O lugar seguro do jogo: o herói tira o elmo e se ocupa perto da fogueira.
class Santuario extends Cena {
  Santuario({
    required super.alturaPainel,
    required this.refugio,
    required this.avatar,
    this.trofeus = const {},
  }) : super(
         centroX: 160,
         chaoY: 452,
         folga: folgaDoChao,
         larguraMinima: larguraVista,
       );

  static const folgaDoChao = 46.0;
  static const larguraVista = 234.0;

  final Refugio refugio;
  final Avatar avatar;

  /// Os bosses já vencidos.
  final Set<Boss> trofeus;

  /// Onde fica o troféu de cada um, dos dois lados da fogueira e do herói. Os
  /// do fundo vêm primeiro.
  static final estante = {
    Boss.relogio: Vector2(60, 428),
    Boss.dragao: Vector2(212, 440),
    Boss.hidra: Vector2(252, 468),
    Boss.preguica: Vector2(66, 470),
  };

  static final _fogo = Vector2(104, 456);

  /// [altura]: até quantos pixels acima da lenha ela pode nascer.
  void soltarBrasa({double altura = 0}) => world.add(
    _Brasa(
      _fogo +
          Vector2(
            sorte.nextDouble() * 16 - 8,
            -18 - sorte.nextDouble() * altura,
          ),
      sorte.nextDouble() * pi * 2,
    ),
  );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await world.addAll([
      Fundo(await images.load(refugio.arquivo)),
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
      for (final MapEntry(key: b, value: onde) in estante.entries)
        if (trofeus.contains(b))
          SpriteComponent(
            sprite: Sprite(await images.load(b.trofeu)),
            position: onde - Vector2(22, 47),
            paint: Cena.pixelado,
          ),
      _HeroiDescansando(await folhaDoDescanso(avatar), Vector2(164, chaoY)),
      TimerComponent(period: .28, repeat: true, onTick: soltarBrasa),
    ]);
  }
}

/// Segundos por quadro e som de cada ocupação.
({double tempo, Efeito? som}) _ritmo(Descanso d, Arma arma) => switch (d) {
  Descanso.descansar => (tempo: .3, som: null),
  Descanso.descascarBatata => (tempo: .16, som: Efeito.faca),
  Descanso.comer => (tempo: .24, som: Efeito.comer),
  Descanso.aticarFogo => (tempo: .14, som: Efeito.graveto),
  Descanso.cuidarDaArma => (
    tempo: .13,
    // Cajado e arco são lustrados com um pano, em silêncio.
    som: arma.tipo.limpa ? null : Efeito.amolar,
  ),
};

/// Alterna pequenas ocupações, com uma pausa entre uma e outra.
class _HeroiDescansando extends SpriteAnimationComponent
    with HasGameReference<Santuario> {
  _HeroiDescansando(this._folha, Vector2 onde)
    : super(
        position: onde - Vector2(origemDoDescanso.$1, origemDoDescanso.$2),
        paint: Cena.pixelado,
      );

  static final _quadro = Vector2(
    larguraDoDescanso.toDouble(),
    alturaDoDescanso.toDouble(),
  );

  final Image _folha;
  Descanso _atual = Descanso.descansar;
  var _ultima = Descanso.descansar;
  int _voltas = 0;

  @override
  void onLoad() => _fazer(_sortear());

  Descanso _sortear() {
    final opcoes = [
      for (final o in Descanso.values)
        if (o != Descanso.descansar && o != _ultima) o,
    ];
    return _ultima = opcoes[game.sorte.nextInt(opcoes.length)];
  }

  void _fazer(Descanso o) {
    _atual = o;
    _voltas = 0;
    animation = SpriteAnimation.fromFrameData(
      _folha,
      SpriteAnimationData.sequenced(
        amount: quadrosDoDescanso,
        stepTime: _ritmo(o, game.avatar.equipamento.arma).tempo,
        textureSize: _quadro,
        texturePosition: Vector2(0, _quadro.y * o.index),
        loop: false,
      ),
    );
    _aoRepetir();
  }

  /// Som e brasas, em algumas repetições para não cansar.
  void _aoRepetir() {
    final som = _ritmo(_atual, game.avatar.equipamento.arma).som;
    if (_voltas % 2 == 0 && som != null) {
      Som.jogo.tocar(
        som,
        volume: .16,
        velocidade: .9 + game.sorte.nextDouble() * .2,
      );
    }
    if (_atual == Descanso.aticarFogo) {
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
    final duracao = _atual == Descanso.descansar ? 3 : 9;
    final volta =
        _ritmo(_atual, game.avatar.equipamento.arma).tempo * quadrosDoDescanso;
    if (_voltas * volta < duracao) {
      animationTicker!.reset();
      _aoRepetir();
    } else {
      _fazer(_atual == Descanso.descansar ? _sortear() : Descanso.descansar);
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
