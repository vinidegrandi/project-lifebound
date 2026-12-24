import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';

/// Base dos cenários: enquadra a arte em pixels inteiros, acima do painel.
/// As posições são pixels da arte.
abstract class Cena extends FlameGame {
  Cena({
    required this.alturaPainel,
    required this.centroX,
    required this.chaoY,
    required this.folga,
    this.larguraMinima = 170,
  });

  /// Espaço, em pontos da tela, que o painel cobre embaixo. Ao mudar, a câmera
  /// desliza até o novo lugar.
  double alturaPainel;

  /// Onde o herói pisa.
  final double centroX;
  final double chaoY;

  /// Distância, em pontos da tela, entre os pés do herói e o painel.
  final double folga;

  /// Quantos pixels da arte cabem na largura da tela, no mínimo.
  final double larguraMinima;

  static final pixelado = Paint()..filterQuality = FilterQuality.none;

  final sorte = Random();

  /// Segundos desde que a cena abriu.
  double tempo = 0;

  /// Segundos que faltam de tremor na tela.
  double tremor = 0;
  double _pontosPorPixel = 1;
  double _cameraY = 0;

  @override
  Color backgroundColor() => const Color(0xFF0D0B1E);

  double get _cameraX => centroX - size.x / _pontosPorPixel / 2;
  double get _alvoY =>
      max(0, chaoY - (size.y - alturaPainel - folga) / _pontosPorPixel);

  /// Primeiro pixel da arte fora da tela, à direita.
  double get bordaDireita => _cameraX + size.x / _pontosPorPixel;

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;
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
    final escala = max(1, (size.x * densidade / larguraMinima).floor());
    _pontosPorPixel = escala / densidade;
    camera.viewfinder.zoom = _pontosPorPixel;
    _cameraY = _alvoY;
    camera.viewfinder.position = Vector2(_cameraX, _cameraY);
  }

  @override
  void update(double dt) {
    // Depois de voltar do segundo plano, não pula a animação inteira.
    dt = min(dt, .05);
    super.update(dt);
    tempo += dt;
    if (!isLoaded) return;
    final falta = _alvoY - _cameraY;
    _cameraY = falta.abs() < .2 ? _alvoY : _cameraY + falta * min(1, dt * 12);
    tremor = max(0, tremor - dt);
    double treme() => tremor > 0 ? (sorte.nextInt(5) - 2) / _pontosPorPixel : 0;
    camera.viewfinder.position = Vector2(
      _cameraX + treme(),
      _cameraY + treme(),
    );
  }
}
