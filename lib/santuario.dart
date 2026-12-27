import 'dart:ui';

import 'package:flame/components.dart';

import 'avatar.dart';
import 'avatar_arte.dart';
import 'cena.dart';
import 'equipamento.dart';
import 'fogueira.dart';
import 'folha.dart';
import 'refugios.dart';
import 'som.dart';

/// O lugar seguro do jogo: o herói tira o elmo e se ocupa perto do fogo.
class Santuario extends Cena {
  Santuario({
    required super.alturaPainel,
    required this.refugio,
    required this.avatar,
  }) : super(centroX: 160, chaoY: 452, folga: 46, larguraMinima: 234);

  final Refugio refugio;
  final Avatar avatar;

  late final _fogueira = Fogueira(
    Vector2(104, 456 - refugio.fogo.altura),
    refugio.fogo.chama,
  );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await world.addAll([
      Fundo(await images.load(refugio.arquivo)),
      _fogueira,
      _HeroiDescansando(
        await folhaDoDescanso(avatar, refugio),
        Vector2(164, chaoY),
      ),
    ]);
  }
}

/// Segundos por quadro e som de cada ocupação.
({double tempo, Efeito? som}) _ritmo(Descanso d, Arma arma) => switch (d) {
  Descanso.descansar => (tempo: .3, som: null),
  Descanso.descascarBatata => (tempo: .16, som: Efeito.faca),
  Descanso.comer || Descanso.comerMaca => (tempo: .24, som: Efeito.comer),
  Descanso.aticarFogo => (tempo: .14, som: Efeito.graveto),
  Descanso.cuidarDaArma => (
    tempo: .13,
    // Arco e katana são lustrados com um pano, em silêncio.
    som: arma.tipo.limpa ? null : Efeito.amolar,
  ),
  Descanso.jogarMoeda => (tempo: .09, som: null),
  Descanso.envenenar => (tempo: .2, som: null),
  Descanso.ler => (tempo: .3, som: Efeito.papel),
  Descanso.orbe => (tempo: .16, som: null),
  Descanso.magiaNoFogo => (tempo: .13, som: Efeito.magia),
  Descanso.beber || Descanso.pocao || Descanso.cha => (tempo: .28, som: null),
  Descanso.emplumarFlecha => (tempo: .18, som: null),
  Descanso.passarinho => (tempo: .2, som: null),
  Descanso.meditar => (tempo: .36, som: null),
  Descanso.flauta => (tempo: .26, som: null),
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
  late final _ocupacoes = descansosDe(game.avatar.classe);
  Descanso _atual = Descanso.descansar;
  var _ultima = Descanso.descansar;
  int _voltas = 0;

  @override
  void onLoad() => _fazer(_sortear());

  Descanso _sortear() {
    final opcoes = [
      for (final o in _ocupacoes)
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
        texturePosition: Vector2(0, _quadro.y * _ocupacoes.indexOf(o)),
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
    if (_atual == Descanso.aticarFogo || _atual == Descanso.magiaNoFogo) {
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
