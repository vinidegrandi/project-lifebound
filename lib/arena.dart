import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/painting.dart' show TextStyle, Shadow;

import 'luta.dart';

enum Pose { parado, correndo, atacando, ferido, vitoria, caindo }

typedef Quadros = ({int de, int ate, double tempo, bool repete});

/// Cenário e lutadores. Os números de posição são pixels da arte.
class Arena extends FlameGame {
  Arena({required this.alturaPainel});

  /// Espaço, em pontos da tela, que o painel cobre embaixo.
  double alturaPainel;

  static const _larguraMinima = 170.0;
  static const _chaoY = 353.0;
  static const _centroX = 160.0;
  static const _heroiX = 121.0;
  static const _monstroX = 199.0;

  late final Lutador _heroi;
  late final Sprite _folhaMonstro;
  final _esperas = <({double fim, Completer<void> pronto})>[];
  final _sorte = Random();
  double _tempo = 0;
  double _tremor = 0;
  double _proximoTreino = 5;
  double _pontosPorPixel = 1;
  Vector2 _camera = Vector2.zero();
  bool _lutando = false;

  @override
  Color backgroundColor() => const Color(0xFF0D0B1E);

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;
    final pixelado = Paint()..filterQuality = FilterQuality.none;
    await world.add(
      SpriteComponent(sprite: await loadSprite('cenario.png'), paint: pixelado),
    );
    for (final (x, atraso) in [(100.0, 0.0), (222.0, .27)]) {
      final chama = SpriteAnimation.fromFrameData(
        await images.load('tocha.png'),
        SpriteAnimationData.sequenced(
          amount: 4,
          stepTime: .12 + atraso * .1,
          textureSize: Vector2(20, 40),
        ),
      );
      await world.add(
        SpriteAnimationComponent(
          animation: chama,
          position: Vector2(x, 296),
          anchor: Anchor.topCenter,
          paint: pixelado,
        ),
      );
    }
    _folhaMonstro = await loadSprite('brutamontes.png');
    _heroi = Lutador(
      folha: (await loadSprite('heroi.png')).image,
      quadro: Vector2(92, 80),
      pe: const Offset(38, 79),
      alturaBarra: 62,
      poses: const {
        Pose.parado: (de: 0, ate: 3, tempo: .2, repete: true),
        Pose.correndo: (de: 4, ate: 9, tempo: .08, repete: true),
        Pose.atacando: (de: 10, ate: 15, tempo: .08, repete: false),
        Pose.ferido: (de: 16, ate: 17, tempo: .14, repete: false),
        Pose.vitoria: (de: 18, ate: 19, tempo: .3, repete: true),
      },
    )..position = Vector2(_centroX - 6, _chaoY);
    await world.add(_heroi);
    _enquadrar();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) _enquadrar();
  }

  void _enquadrar() {
    // Zoom em pixels físicos inteiros, para todo pixel da arte ter o mesmo tamanho.
    final densidade = PlatformDispatcher.instance.views.first.devicePixelRatio;
    final escala = max(1, (size.x * densidade / _larguraMinima).floor());
    final zoom = escala / densidade;
    _pontosPorPixel = zoom;
    camera.viewfinder.zoom = zoom;
    final chaoNaTela = size.y - alturaPainel - 44;
    _camera = Vector2(
      _centroX - size.x / zoom / 2,
      max(0, _chaoY - chaoNaTela / zoom),
    );
    camera.viewfinder.position = _camera;
  }

  @override
  void update(double dt) {
    // Depois de voltar do segundo plano, não pula a animação inteira.
    dt = min(dt, .05);
    super.update(dt);
    _tempo += dt;
    for (final e in _esperas.where((e) => e.fim <= _tempo).toList()) {
      _esperas.remove(e);
      e.pronto.complete();
    }
    if (_tremor > 0) {
      _tremor = max(0, _tremor - dt);
      final f = _tremor > 0 ? 1 : 0;
      final passo = 1 / _pontosPorPixel;
      camera.viewfinder.position =
          _camera +
          Vector2(
            (_sorte.nextInt(5) - 2) * f * passo,
            (_sorte.nextInt(5) - 2) * f * passo,
          );
    }
    if (!_lutando && isLoaded && _tempo > _proximoTreino) {
      _proximoTreino = _tempo + 5 + _sorte.nextDouble() * 4;
      _heroi.pose(Pose.atacando, depois: Pose.parado);
    }
  }

  Future<void> _espera(double segundos) {
    final pronto = Completer<void>();
    _esperas.add((fim: _tempo + segundos, pronto: pronto));
    return pronto.future;
  }

  /// Reproduz a luta e termina quando o monstro cai.
  Future<void> lutar(Luta luta) async {
    await loaded;
    _lutando = true;
    final monstro = Lutador(
      folha: _folhaMonstro.image,
      quadro: Vector2(128, 92),
      pe: const Offset(62, 91),
      alturaBarra: 74,
      poses: const {
        Pose.parado: (de: 0, ate: 3, tempo: .22, repete: true),
        Pose.correndo: (de: 4, ate: 9, tempo: .11, repete: true),
        Pose.atacando: (de: 10, ate: 15, tempo: .1, repete: false),
        Pose.ferido: (de: 16, ate: 17, tempo: .14, repete: false),
        Pose.caindo: (de: 18, ate: 22, tempo: .16, repete: false),
      },
    )..position = Vector2(_camera.x + size.x / _pontosPorPixel + 50, _chaoY);
    await world.add(monstro);

    monstro.irPara(_monstroX, 1.3, Pose.correndo);
    await _espera(.5);
    // Recua de frente para o monstro.
    _heroi.irPara(_heroiX, .6, Pose.parado);
    await _espera(.9);
    _heroi.mostrarVida(luta.vidaHeroi);
    monstro.mostrarVida(luta.vidaMonstro);
    await _espera(.35);

    for (final g in luta.golpes) {
      final quem = g.doHeroi ? _heroi : monstro;
      final alvo = g.doHeroi ? monstro : _heroi;
      final casa = g.doHeroi ? _heroiX : _monstroX;
      quem.irPara(casa + (g.doHeroi ? 34 : -30), .16, Pose.correndo);
      await _espera(.16);
      quem.pose(Pose.atacando);
      await _espera(g.doHeroi ? .17 : .22);
      _acertar(alvo, g);
      await _espera(.32);
      quem.irPara(casa, .22, Pose.parado);
      if (g.vidaRestante == 0) break;
      await _espera(.34);
    }

    _heroi.esconderVida();
    await _espera(.35);
    _heroi.pose(Pose.vitoria);
    await _espera(.6);
    monstro.removeFromParent();
    unawaited(_descansar());
  }

  Future<void> _descansar() async {
    await _espera(1.6);
    _heroi.irPara(_centroX - 6, .6, Pose.correndo);
    await _espera(.6);
    _proximoTreino = _tempo + 4;
    _lutando = false;
  }

  /// Verdadeiro até o herói voltar ao centro, pronto para outra luta.
  bool get ocupada => _lutando;

  void _acertar(Lutador alvo, Golpe g) {
    alvo.vida = g.vidaRestante;
    alvo.piscar();
    if (g.vidaRestante == 0) {
      alvo.esconderVida();
      alvo.pose(Pose.caindo);
    } else {
      alvo.pose(Pose.ferido, depois: Pose.parado);
    }
    _tremor = g.critico || g.vidaRestante == 0 ? .28 : .12;
    final centro = alvo.position + Vector2(g.doHeroi ? -10 : 6, -34);
    world.add(
      _Numero(
        g.critico ? '${g.dano}!' : '${g.dano}',
        centro + Vector2(0, -12),
        g.critico
            ? const Color(0xFFFFDF83)
            : g.doHeroi
            ? const Color(0xFFFFFFFF)
            : const Color(0xFFFF8A6B),
        g.critico ? 21 : 16,
      ),
    );
    for (var i = 0; i < (g.critico ? 16 : 9); i++) {
      final angulo = -pi / 2 + (_sorte.nextDouble() - .5) * 2.6;
      final forca = 40 + _sorte.nextDouble() * 70;
      world.add(
        _Faisca(
          centro.clone(),
          Vector2(cos(angulo), sin(angulo)) * forca,
          i.isEven ? const Color(0xFFFFDF83) : const Color(0xFFF58A3C),
        ),
      );
    }
  }
}

class Lutador extends PositionComponent {
  Lutador({
    required Image folha,
    required Vector2 quadro,
    required this.pe,
    required this.alturaBarra,
    required Map<Pose, Quadros> poses,
  }) : _animacoes = {
         for (final MapEntry(:key, :value) in poses.entries)
           key: SpriteAnimation.spriteList(
             [
               for (var i = value.de; i <= value.ate; i++)
                 Sprite(
                   folha,
                   srcPosition: Vector2(quadro.x * i, 0),
                   srcSize: quadro,
                 ),
             ],
             stepTime: value.tempo,
             loop: value.repete,
           ),
       } {
    pose(Pose.parado);
  }

  final Map<Pose, SpriteAnimation> _animacoes;

  /// Ponto do quadro que encosta no chão.
  final Offset pe;
  final double alturaBarra;

  late SpriteAnimationTicker _ticker;
  Pose? _depois;
  double? _destino;
  double _velocidade = 0;
  double _brilho = 0;
  int vida = 0;
  int _vidaMaxima = 0;
  double _vidaNaBarra = 0;

  static final _pintura = Paint()..filterQuality = FilterQuality.none;
  static final _pinturaBranca = Paint()
    ..filterQuality = FilterQuality.none
    ..colorFilter = const ColorFilter.mode(
      Color(0xFFFFF4D0),
      BlendMode.srcATop,
    );

  void pose(Pose p, {Pose? depois}) {
    _ticker = _animacoes[p]!.createTicker();
    _depois = depois;
  }

  /// Anda até [x] em [segundos] e então fica parado.
  void irPara(double x, double segundos, Pose durante) {
    _destino = x;
    _velocidade = (x - position.x).abs() / segundos;
    pose(durante);
  }

  void piscar() => _brilho = .09;

  void mostrarVida(int maxima) {
    vida = _vidaMaxima = maxima;
    _vidaNaBarra = maxima.toDouble();
  }

  void esconderVida() => _vidaMaxima = 0;

  @override
  void update(double dt) {
    _ticker.update(dt);
    if (_depois != null && _ticker.done()) pose(_depois!);
    _brilho = max(0, _brilho - dt);
    _vidaNaBarra += (vida - _vidaNaBarra) * min(1, dt * 9);
    final destino = _destino;
    if (destino != null) {
      final falta = destino - position.x;
      final passo = _velocidade * dt;
      if (falta.abs() <= passo) {
        position.x = destino;
        _destino = null;
        // Quem foi golpeado ou começou a atacar no caminho mantém essa pose.
        if (identical(_ticker.spriteAnimation, _animacoes[Pose.correndo])) {
          pose(Pose.parado);
        }
      } else {
        position.x += passo * falta.sign;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawOval(
      const Rect.fromLTWH(-19, -4, 40, 7),
      Paint()..color = const Color(0x66090712),
    );
    _ticker.getSprite().render(
      canvas,
      position: Vector2(-pe.dx, -pe.dy),
      overridePaint: _brilho > 0 ? _pinturaBranca : _pintura,
    );
    if (_vidaMaxima > 0) {
      const largura = 40.0;
      final topo = -alturaBarra - 9;
      void barra(double x, double y, double w, double h, int cor) =>
          canvas.drawRect(
            Rect.fromLTWH(x, y, w, h),
            Paint()
              ..color = Color(cor)
              ..isAntiAlias = false,
          );
      final cheio = largura * (_vidaNaBarra / _vidaMaxima).clamp(0, 1);
      barra(-largura / 2 - 1, topo - 1, largura + 2, 6, 0xFF0F0B18);
      barra(-largura / 2, topo, largura, 4, 0xFF3A2036);
      barra(-largura / 2, topo, cheio, 4, 0xFFAD2C36);
      barra(-largura / 2, topo, cheio, 1, 0xFFE8705A);
    }
  }
}

class _Numero extends TextComponent {
  _Numero(String texto, Vector2 onde, Color cor, double tamanho)
    : super(
        text: texto,
        position: onde,
        anchor: Anchor.bottomCenter,
        priority: 10,
        textRenderer: TextPaint(
          style: TextStyle(
            fontFamily: 'Jersey',
            fontSize: tamanho,
            color: cor,
            shadows: const [
              Shadow(color: Color(0xFF0F0B18), offset: Offset(1, 1)),
              Shadow(color: Color(0xFF0F0B18), offset: Offset(-1, 0)),
              Shadow(color: Color(0xFF0F0B18), offset: Offset(0, -1)),
            ],
          ),
        ),
      );

  double _idade = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _idade += dt;
    position.y -= dt * max(0, 60 - _idade * 110);
    if (_idade > .85) removeFromParent();
  }
}

class _Faisca extends PositionComponent {
  _Faisca(Vector2 onde, this._velocidade, Color cor)
    : _tinta = Paint()
        ..color = cor
        ..isAntiAlias = false,
      super(position: onde, priority: 9);

  final Vector2 _velocidade;
  final Paint _tinta;
  double _idade = 0;

  @override
  void update(double dt) {
    _idade += dt;
    _velocidade.y += 260 * dt;
    position += _velocidade * dt;
    if (_idade > .45) removeFromParent();
  }

  @override
  void render(Canvas canvas) => canvas.drawRect(
    Rect.fromLTWH(0, 0, _idade > .28 ? 1 : 2, _idade > .28 ? 1 : 2),
    _tinta,
  );
}
