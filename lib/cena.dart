import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';

import 'momento.dart';

/// Base dos cenários: enquadra a arte em pixels inteiros, acima do painel.
/// As posições são pixels da arte.
abstract class Cena extends FlameGame {
  Cena({
    required this.alturaPainel,
    required this.centroX,
    required this.chaoY,
    required this.folga,
    this.larguraMinima = 170,
    this.ceuAMais = 0,
  });

  /// Espaço, em pontos da tela, que o painel cobre embaixo. Ao mudar, a câmera
  /// desliza até o novo lugar.
  double alturaPainel;

  /// Pontos da tela que a barra do alto cobre.
  double alturaBarra = 0;

  /// Onde o herói pisa.
  final double centroX;
  final double chaoY;

  /// Distância, em pontos da tela, entre os pés do herói e o painel.
  final double folga;

  /// Quantos pixels da arte cabem na largura da tela, no mínimo.
  final double larguraMinima;

  /// Quanto a câmera pode subir além do alto da arte, em telas compridas.
  final double ceuAMais;

  static final pixelado = Paint()..filterQuality = FilterQuality.none;

  final sorte = Random();

  /// Segundos desde que a cena abriu.
  double tempo = 0;

  /// Segundos que faltam de tremor na tela, e quantos pixels ela anda.
  double tremor = 0;
  double forcaDoTremor = 1;

  /// Segundos que faltam de cena parada, no instante de um impacto.
  double pausa = 0;

  /// Velocidade da cena. Menos que 1 é câmera lenta.
  double ritmo = 1;

  /// Quantas vezes mais rápido tudo acontece, quando a pessoa pede.
  double pressa = 1;

  /// Quanto a câmera chega perto de [focoX], sem tirar o chão do lugar.
  double zoom = 1;
  double focoX = 0;
  double _zoom = 1;
  double _foco = 0;

  /// A pessoa pediu menos movimento no celular.
  bool get calma => semMovimento;

  static bool get semMovimento =>
      PlatformDispatcher.instance.accessibilityFeatures.disableAnimations ||
      PlatformDispatcher.instance.accessibilityFeatures.reduceMotion;
  double _pontosPorPixel = 1;
  double _cameraY = 0;

  @override
  Color backgroundColor() => const Color(0xFF0D0B1E);

  double get _cameraX => centroX - size.x / _pontosPorPixel / 2;
  double get _alvoY =>
      max(-ceuAMais, chaoY - (size.y - alturaPainel - folga) / _pontosPorPixel);

  /// Primeiro pixel da arte fora da tela, à direita.
  double get bordaDireita => _cameraX + size.x / _pontosPorPixel;

  /// Pontos da tela em um pixel da arte, sem contar o zoom.
  double get pontosPorPixel => _pontosPorPixel;

  /// O pedaço da arte que aparece entre a barra e o painel, sem contar o zoom.
  Rect get vista => Rect.fromLTRB(
    _cameraX,
    _cameraY + alturaBarra / _pontosPorPixel,
    bordaDireita,
    _cameraY + (size.y - alturaPainel) / _pontosPorPixel,
  );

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

  /// Pontos da tela em um pixel da arte, para caberem [pixels] em [largura].
  /// Dá sempre pixels físicos inteiros, para todos terem o mesmo tamanho.
  static double escala(double largura, double pixels, double densidade) =>
      max(1, (largura * densidade / pixels).floor()) / densidade;

  void _enquadrar() {
    _pontosPorPixel = escala(
      size.x,
      larguraMinima,
      PlatformDispatcher.instance.views.first.devicePixelRatio,
    );
    camera.viewfinder.zoom = _pontosPorPixel;
    _zoom = 1;
    _foco = focoX = centroX;
    _cameraY = _alvoY;
    camera.viewfinder.position = Vector2(_cameraX, _cameraY);
  }

  @override
  void update(double dt) {
    // Depois de voltar do segundo plano, não pula a animação inteira.
    dt = min(dt, .05) * pressa;
    final real = dt;
    if (pausa > 0) {
      pausa -= dt;
      dt = 0;
    }
    dt *= ritmo;
    super.update(dt);
    tempo += dt;
    if (!isLoaded) return;
    final falta = _alvoY - _cameraY;
    _cameraY = falta.abs() < .2 ? _alvoY : _cameraY + falta * min(1, real * 12);
    tremor = max(0, tremor - real);
    if (tremor == 0) forcaDoTremor = 1;
    _zoom += ((calma ? 1 : zoom) - _zoom) * min(1, real * 9);
    if ((_zoom - 1).abs() < .004 && zoom == 1) _zoom = 1;
    _foco += (focoX - _foco) * min(1, real * 9);
    final alcance = calma ? 1 : (2 * forcaDoTremor).round();
    double treme() => tremor > 0
        ? (sorte.nextInt(2 * alcance + 1) - alcance) / _pontosPorPixel
        : 0;
    camera.viewfinder
      ..zoom = _pontosPorPixel * _zoom
      ..position = Vector2(
        _foco - (_foco - _cameraX) / _zoom + treme(),
        chaoY - (chaoY - _cameraY) / _zoom + treme(),
      );
  }
}

/// Arte de fundo, com um quadro por [Momento] lado a lado na mesma imagem.
/// Acompanha o relógio do celular, também com o jogo aberto. Em volta, continua
/// espelhada, para as telas em que cabe mais do que ela.
class Fundo extends PositionComponent {
  Fundo(this._folha, {this.ceuSemLua, this.comCeu = true});

  /// Segundos que um momento leva para dar lugar ao outro.
  static const _transicao = 3.0;

  final Image _folha;

  /// Sem céu, há um quadro só: a masmorra é igual a qualquer hora.
  final bool comCeu;

  /// O pedaço do céu da noite onde fica a lua, sem ela, e onde ele começa.
  final (Image, Offset)? ceuSemLua;

  bool semLua = false;
  double _cobertura = 0;

  Momento _atual = Momento.de(DateTime.now());
  Momento? _anterior;
  double _mudanca = 0;
  double _semOlhar = 0;

  /// Segundos de um dia inteiro no céu, e quantos já passaram.
  double _voo = 0;
  double _voado = 0;

  /// Os momentos passam todos, um depois do outro, e o céu volta à hora certa.
  void voarHoras(double segundos) {
    _voo = segundos;
    _voado = 0;
  }

  @override
  void update(double dt) {
    if (_voado < _voo) _voado += dt;
    _cobertura = (_cobertura + (semLua ? dt : -dt) * 4).clamp(0, 1);
    if (_anterior != null) {
      _mudanca += dt / _transicao;
      if (_mudanca >= 1) _anterior = null;
      return;
    }
    _semOlhar += dt;
    if (_semOlhar < 1) return;
    _semOlhar = 0;
    final agora = Momento.de(DateTime.now());
    if (agora == _atual) return;
    _anterior = _atual;
    _atual = agora;
    _mudanca = 0;
  }

  @override
  void render(Canvas canvas) {
    if (_voado < _voo) {
      const todos = Momento.values;
      final horas = _voado / _voo * todos.length;
      Momento em(int n) => todos[(_atual.index + n) % todos.length];
      _quadro(canvas, em(horas.floor()), 1);
      return _quadro(canvas, em(horas.floor() + 1), horas % 1);
    }
    final anterior = _anterior;
    if (anterior != null) _quadro(canvas, anterior, 1);
    _quadro(canvas, _atual, anterior == null ? 1 : _mudanca);
    if (ceuSemLua case (final ceu, final onde)?
        when _cobertura > 0 && _atual == Momento.noite) {
      canvas.drawImage(ceu, onde, _tinta(_cobertura));
    }
  }

  void _quadro(Canvas canvas, Momento m, double opacidade) {
    final largura = _folha.width / (comCeu ? Momento.values.length : 1);
    final altura = _folha.height.toDouble();
    final inteiro = Rect.fromLTWH(0, 0, largura, altura);
    final tinta = _tinta(opacidade);
    void pinta() => canvas.drawImageRect(
      _folha,
      inteiro.translate(comCeu ? largura * m.index : 0, 0),
      inteiro,
      tinta,
    );
    // O que ficar fora da tela não custa nada.
    for (final (x, sx) in [(0.0, 1.0), (0.0, -1.0), (largura * 2, -1.0)]) {
      for (final (y, sy) in [(0.0, 1.0), (0.0, -1.0), (altura * 2, -1.0)]) {
        canvas
          ..save()
          ..translate(x, y)
          ..scale(sx, sy);
        pinta();
        canvas.restore();
      }
    }
  }

  static Paint _tinta(double opacidade) => Paint()
    ..filterQuality = FilterQuality.none
    // Suavizada, a emenda entre as cópias apareceria como um risco.
    ..isAntiAlias = false
    ..color = Color.fromRGBO(0, 0, 0, opacidade);
}
