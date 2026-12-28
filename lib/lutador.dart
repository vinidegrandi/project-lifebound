import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/sprite.dart';

import 'estados.dart';
import 'poses.dart';

/// Os movimentos que o herói e os monstros têm em comum. O herói também usa os
/// [Gesto]s.
enum Pose { parado, correndo, atacando, ferido, vitoria, caindo }

typedef Quadros = ({int de, int ate, double tempo, bool repete});

/// O herói ou o monstro em cena, com a barra de vida.
class Lutador extends PositionComponent {
  Lutador({
    required Image folha,
    required this.quadro,
    required this.pe,
    required this.alturaBarra,
    required Map<Enum, Quadros> poses,
    required Vector2 onde,
    int? colunas,
    this.larguraDaSombra = 40,
  }) : _chao = onde.y,
       super(position: onde, priority: 5) {
    juntar(folha, poses, colunas: colunas);
    pose(Pose.parado);
  }

  final _animacoes = <Enum, SpriteAnimation>{};

  /// Tamanho de cada quadro da folha.
  final Vector2 quadro;

  /// Ponto do quadro que encosta no chão.
  final Offset pe;
  final double alturaBarra;
  final double larguraDaSombra;
  final double _chao;

  late SpriteAnimationTicker _ticker;
  Enum _atual = Pose.parado;
  Enum? _depois;
  double? _destino;
  double _velocidade = 0;
  double _brilho = 0;
  int vida = 0;
  int _vidaMaxima = 0;
  double _vidaNaBarra = 0;

  /// O quanto a barra mostra, de 0 a 1. Ela esvazia aos poucos.
  double get fracaoDaVida =>
      _vidaMaxima == 0 ? 0 : (_vidaNaBarra / _vidaMaxima).clamp(0, 1);

  /// Mostra a barra de vida, se [mostrarVida] já a ligou.
  bool comBarra = true;

  /// O ícone de envenenado, sangrando, em chamas ou congelado. Aparece com a barra.
  final estado = Estado();

  /// Some da cena, como no golpe do rogue.
  bool visivel = true;

  /// Olha para o outro lado.
  bool deCostas = false;

  /// Pixels que treme no lugar.
  double treme = 0;

  /// Parado no quadro em que estava, como dentro do gelo.
  bool congelado = false;

  /// Cor por cima do corpo todo: gelo, veneno, brasa.
  Color? tinta;

  /// Deixa sombras desta cor por onde passa.
  int? rastro;
  final _sombras =
      <({Sprite sprite, Vector2 onde, bool deCostas, double fim})>[];
  double _proximaSombra = 0;

  static final _pintura = Paint()..filterQuality = FilterQuality.none;
  var _pinturaDoBrilho = Paint();

  static Paint _tingida(Color cor) => Paint()
    ..filterQuality = FilterQuality.none
    ..colorFilter = ColorFilter.mode(cor, BlendMode.srcATop);

  /// Acrescenta os movimentos de uma [folha] com [colunas] quadros por linha.
  void juntar(Image folha, Map<Enum, Quadros> poses, {int? colunas}) {
    for (final MapEntry(:key, :value) in poses.entries) {
      _animacoes[key] = SpriteAnimation.spriteList(
        [
          for (var i = value.de; i <= value.ate; i++)
            Sprite(
              folha,
              srcPosition: Vector2(
                quadro.x * (colunas == null ? i : i % colunas),
                quadro.y * (colunas == null ? 0 : i ~/ colunas),
              ),
              srcSize: quadro,
            ),
        ],
        stepTime: value.tempo,
        loop: value.repete,
      );
    }
  }

  bool sabe(Enum p) => _animacoes.containsKey(p);

  void pose(Enum p, {Enum? depois}) {
    _atual = p;
    _ticker = _animacoes[p]!.createTicker();
    _depois = depois;
  }

  /// Anda até [x] em [segundos] e então fica parado.
  void irPara(double x, double segundos, Pose durante) {
    _destino = x;
    _velocidade = (x - position.x).abs() / segundos;
    pose(durante);
  }

  bool get andando => _destino != null;

  void piscar([Color cor = const Color(0xFFFFF4D0), double segundos = .09]) {
    _brilho = segundos;
    _pinturaDoBrilho = _tingida(cor);
  }

  /// Com [atual], a barra já começa com o que falta.
  void mostrarVida(int maxima, [int? atual]) {
    _vidaMaxima = maxima;
    vida = atual ?? maxima;
    _vidaNaBarra = vida.toDouble();
  }

  void esconderVida() {
    _vidaMaxima = 0;
    estado.limpar();
  }

  @override
  void update(double dt) {
    if (!congelado) _ticker.update(dt);
    if (_depois != null && _ticker.done()) pose(_depois!);
    estado.update(dt);
    _brilho = max(0, _brilho - dt);
    _vidaNaBarra += (vida - _vidaNaBarra) * min(1, dt * 9);
    if (rastro != null && visivel && (_proximaSombra -= dt) <= 0) {
      _proximaSombra = .028;
      _sombras.add((
        sprite: _ticker.getSprite(),
        onde: position.clone(),
        deCostas: deCostas,
        fim: .2,
      ));
      _corDaSombra = rastro!;
    }
    for (var i = _sombras.length - 1; i >= 0; i--) {
      final s = _sombras[i];
      if (s.fim <= dt) {
        _sombras.removeAt(i);
      } else {
        _sombras[i] = (
          sprite: s.sprite,
          onde: s.onde,
          deCostas: s.deCostas,
          fim: s.fim - dt,
        );
      }
    }
    final destino = _destino;
    if (destino != null) {
      final falta = destino - position.x;
      final passo = _velocidade * dt;
      if (falta.abs() <= passo) {
        position.x = destino;
        _destino = null;
        // Quem foi golpeado ou começou a atacar no caminho mantém essa pose.
        if (_atual == Pose.correndo) pose(Pose.parado);
      } else {
        position.x += passo * falta.sign;
      }
    }
  }

  int _corDaSombra = 0;

  void _corpo(
    Canvas canvas,
    Sprite sprite,
    Offset onde,
    Paint tinta,
    bool lado,
  ) {
    canvas
      ..save()
      ..translate(onde.dx, onde.dy);
    if (lado) canvas.scale(-1, 1);
    sprite.render(
      canvas,
      position: Vector2(-pe.dx, -pe.dy),
      overridePaint: tinta,
    );
    canvas.restore();
  }

  @override
  void render(Canvas canvas) {
    for (final s in _sombras) {
      _corpo(
        canvas,
        s.sprite,
        Offset(
          (s.onde.x - position.x).roundToDouble(),
          (s.onde.y - position.y).roundToDouble(),
        ),
        Paint()
          ..filterQuality = FilterQuality.none
          ..color = Color.fromRGBO(0, 0, 0, s.fim * 3)
          ..colorFilter = ColorFilter.mode(
            Color(_corDaSombra | 0xFF000000),
            BlendMode.srcATop,
          ),
        s.deCostas,
      );
    }
    if (!visivel) return;
    // No ar, a sombra fica no chão e diminui.
    final altura = _chao - position.y;
    final s = (1 - altura / 150).clamp(.3, 1.0);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(1, altura - .5),
        width: larguraDaSombra * s,
        height: (4 + larguraDaSombra * .075) * s,
      ),
      Paint()..color = const Color(0x66090712),
    );
    final tinta = this.tinta;
    _corpo(
      canvas,
      _ticker.getSprite(),
      Offset(treme == 0 ? 0 : (Random().nextDouble() * 2 - 1) * treme, 0),
      _brilho > 0
          ? _pinturaDoBrilho
          : tinta == null
          ? _pintura
          : _tingida(tinta),
      deCostas,
    );
    if (_vidaMaxima > 0 && comBarra) {
      const largura = 40.0;
      final topo = altura - alturaBarra - 9;
      void barra(double x, double y, double w, double h, int cor) =>
          canvas.drawRect(
            Rect.fromLTWH(x, y, w, h),
            Paint()
              ..color = Color(cor)
              ..isAntiAlias = false,
          );
      final cheio = largura * fracaoDaVida;
      barra(-largura / 2 - 1, topo - 1, largura + 2, 6, 0xFF0F0B18);
      barra(-largura / 2, topo, largura, 4, 0xFF3A2036);
      barra(-largura / 2, topo, cheio, 4, 0xFFAD2C36);
      barra(-largura / 2, topo, cheio, 1, 0xFFE8705A);
      estado.render(canvas, Offset(-largura / 2 - 1, topo - 2), 1);
    }
  }
}
