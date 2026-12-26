import 'dart:ui';

import 'package:flame/components.dart';

import 'avatar.dart';
import 'avatar_arte.dart';
import 'boss.dart';
import 'cena.dart';
import 'equipamento.dart';
import 'fogueira.dart';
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
  }) : super(centroX: 160, chaoY: 452, folga: 46, larguraMinima: 234);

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

  final _fogueira = Fogueira(Vector2(104, 456));

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await world.addAll([
      Fundo(await images.load(refugio.arquivo)),
      _fogueira,
      for (final MapEntry(key: b, value: onde) in estante.entries)
        if (trofeus.contains(b))
          SpriteComponent(
            sprite: Sprite(await images.load(b.trofeu)),
            position: onde - Vector2(22, 47),
            paint: Cena.pixelado,
          ),
      _HeroiDescansando(await folhaDoDescanso(avatar), Vector2(164, chaoY)),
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
        game._fogueira.soltarBrasa();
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
