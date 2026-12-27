import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/components.dart';

import 'malha.dart';
import 'tela.dart';

typedef Rampa = List<int>;

const _volta = 2 * pi;
final _sorte = Random();

double entre(double a, double b) => a + _sorte.nextDouble() * (b - a);
T algum<T>(List<T> lista) => lista[_sorte.nextInt(lista.length)];
double _mistura(double a, double b, double f) => a + (b - a) * f;
double _limita(double v) => v.clamp(0, 1).toDouble();

/// Um clarão redondo, somado ao que está embaixo.
typedef _Luz = ({double x, double y, double raio, int cor, double forca});

/// Onde um efeito se desenha: os pixels e a luz que ele joga em volta.
class Quadro {
  final malha = Malha();
  final _luzes = <_Luz>[];

  void luz(double x, double y, double raio, int cor, double forca) {
    if (forca > 0 && raio > 0) {
      _luzes.add((x: x, y: y, raio: raio, cor: cor, forca: _limita(forca)));
    }
  }
}

/// Algo que aparece, se mexe e some em [dura] segundos.
abstract class Visual {
  Visual(this.dura, {this.atras = false});

  final double dura;

  /// Fica atrás dos lutadores.
  final bool atras;
  double idade = 0;

  /// Quanto da vida já passou, de 0 a 1.
  double get k => idade / dura;

  void passar(double dt, Efeitos fx) {}
  void desenhar(Quadro q);
}

/// Pedacinho de luz, de pedra, de sangue ou de fumaça.
class Particula {
  Particula(
    this.x,
    this.y, {
    this.vx = 0,
    this.vy = 0,
    this.peso = 0,
    this.freio = 1,
    this.dura = .5,
    this.tamanho = 1,
    required this.cores,
    this.risca = false,
    this.encolhe = false,
    this.quica = false,
    this.mancha = false,
    this.alvo,
    this.espera = 0,
    this.curva = 0,
    this.balanca = 0,
  });

  double x, y, vx, vy;
  final double peso, freio, dura;
  final double tamanho;

  /// Do nascimento ao fim.
  final Rampa cores;

  /// Deixa um traço na direção em que voa.
  final bool risca;
  final bool encolhe;
  final bool quica;

  /// Gruda no chão, como o sangue.
  final bool mancha;

  /// Depois de [espera], vai até lá.
  final Ponto Function()? alvo;
  final double espera, curva;

  /// Vai de um lado para o outro enquanto cai, como uma pétala.
  final double balanca;

  double idade = 0;
  (double, double, double)? _partida;
}

/// Todos os efeitos em cena.
class Efeitos {
  Efeitos(this.chaoY);

  final double chaoY;
  final _visuais = <Visual>[];
  final _particulas = <Particula>[];

  /// O que gruda no monstro até ele cair: veneno, fogo ou sangue. Cada uma é
  /// chamada algumas vezes por segundo.
  final marcas = <void Function()>[];
  double _proximaMarca = 0;

  void add(Visual v) => _visuais.add(v);

  void particula(Particula p) {
    if (_particulas.length < 1400) _particulas.add(p);
  }

  void limpar() {
    _visuais.clear();
    _particulas.clear();
    marcas.clear();
  }

  /// Faíscas que voam entre os ângulos [de] e [ate], em graus: 0 é a direita e
  /// 90, para baixo.
  void faiscas(
    double x,
    double y,
    int quantas,
    Rampa cor, {
    double de = 0,
    double ate = 360,
    double forca = 150,
    double peso = 180,
    double dura = .5,
  }) {
    for (var i = 0; i < quantas; i++) {
      final a = entre(de, ate) * pi / 180, v = entre(forca * .15, forca);
      particula(
        Particula(
          x + cos(a) * entre(0, 3),
          y + sin(a) * entre(0, 3),
          vx: cos(a) * v,
          vy: sin(a) * v,
          peso: peso,
          freio: 3,
          dura: entre(.4, 1) * dura,
          tamanho: _sorte.nextInt(4) == 0 ? 2 : 1,
          cores: [cor[3], cor[2], cor[1]],
          risca: true,
        ),
      );
    }
  }

  static const terra = [0xc9b48c, 0x8a7a70, 0x5a4f66, 0x3f374b];

  /// [lado] é -1 ou 1. Com 0, a poeira sai para os dois.
  void poeira(double x, int quanta, {int lado = 0, Rampa cor = terra}) {
    for (var i = 0; i < quanta; i++) {
      final s = lado == 0 ? (_sorte.nextBool() ? 1 : -1) : lado;
      particula(
        Particula(
          x + entre(-4, 4),
          chaoY - entre(0, 2),
          vx: s * entre(10, 70),
          vy: -entre(3, 28),
          peso: 40,
          freio: 4,
          dura: entre(.3, .8),
          tamanho: entre(2, 4).floorToDouble(),
          cores: [cor[0], cor[1], cor[2]],
          encolhe: true,
        ),
      );
    }
  }

  void pedras(double x, int quantas, {Rampa cor = terra, double forca = 1}) {
    for (var i = 0; i < quantas; i++) {
      particula(
        Particula(
          x + entre(-10, 10),
          chaoY - 1,
          vx: entre(-80, 80) * forca,
          vy: -entre(60, 180) * forca,
          peso: 420,
          freio: .4,
          dura: entre(.7, 1.2),
          tamanho: entre(1, 4).floorToDouble(),
          cores: [cor[_sorte.nextInt(3) + 1]],
          quica: true,
        ),
      );
    }
  }

  static const _gotas = [0xe04048, 0xad1c30, 0x7a1024];

  /// Sangue que jorra e deixa manchas no chão.
  void sangue(
    double x,
    double y,
    int quanto, {
    double de = -150,
    double ate = 20,
    double forca = 130,
  }) {
    for (var i = 0; i < quanto; i++) {
      final a = entre(de, ate) * pi / 180, v = entre(forca * .2, forca);
      particula(
        Particula(
          x + entre(-3, 3),
          y + entre(-3, 3),
          vx: cos(a) * v,
          vy: sin(a) * v,
          peso: 380,
          freio: .8,
          dura: entre(1.4, 2.6),
          tamanho: entre(1, 3.4).floorToDouble(),
          cores: [_gotas[_sorte.nextInt(3)]],
          mancha: true,
        ),
      );
    }
  }

  /// Labaredas que sobem.
  void chamas(
    double x,
    double y,
    int quantas, {
    double largura = 8,
    double forca = 1,
    Rampa cor = const [0x9c2a14, 0xe0601e, 0xffae3c, 0xfff2a8],
  }) {
    for (var i = 0; i < quantas; i++) {
      particula(
        Particula(
          x + entre(-largura, largura),
          y + entre(-2, 2),
          vx: entre(-14, 14),
          vy: -entre(20, 80) * forca,
          freio: 1.2,
          dura: entre(.25, .7),
          tamanho: entre(2, 5).floorToDouble(),
          cores: [cor[3], cor[2], cor[2], cor[1], cor[1], cor[0]],
          encolhe: true,
        ),
      );
    }
  }

  /// Pétalas que caem devagar, espalhadas até [largura] para cada lado.
  void petalas(
    double x,
    double y,
    int quantas,
    Rampa cor, {
    double largura = 30,
    double forca = 0,
  }) {
    for (var i = 0; i < quantas; i++) {
      final a = entre(0, _volta), v = entre(.2, 1) * forca;
      particula(
        Particula(
          x + entre(-largura, largura),
          y + entre(-6, 6),
          vx: cos(a) * v + entre(-16, 6),
          vy: sin(a) * v + entre(4, 16),
          peso: 26,
          freio: 1.3,
          dura: entre(1.2, 2.8),
          tamanho: algum(const [1, 2, 2, 3]),
          cores: [cor[3], cor[2], cor[2], cor[1]],
          balanca: entre(16, 40),
        ),
      );
    }
  }

  void bolhas(
    double x,
    double y,
    int quantas,
    Rampa cor, {
    double largura = 14,
  }) {
    for (var i = 0; i < quantas; i++) {
      add(
        Bolha(
          x + entre(-largura, largura),
          y + entre(-6, 6),
          raio: entre(1.5, 4.4),
          cor: cor,
          dura: entre(.5, 1.3),
        ),
      );
    }
  }

  void passar(double dt) {
    if ((_proximaMarca -= dt) <= 0) {
      _proximaMarca = .07;
      for (final m in marcas) {
        m();
      }
    }
    var n = 0;
    for (final p in _particulas) {
      p.idade += dt;
      if (p.idade >= p.dura) continue;
      _particulas[n++] = p;
      final alvo = p.alvo;
      if (alvo != null && p.idade > p.espera) {
        final (x0, y0, quando) = p._partida ??= (p.x, p.y, p.idade);
        final u = _limita((p.idade - quando) / (p.dura - quando));
        final (ax, ay) = alvo();
        p.x = _mistura(x0, ax, u * u) + sin(u * pi) * p.curva;
        p.y = _mistura(y0, ay, u * u);
        continue;
      }
      final f = exp(-p.freio * dt);
      p.vx *= f;
      p.vy = p.vy * f + p.peso * dt;
      p.x += (p.vx + sin(p.idade * 5 + p.y * .1) * p.balanca) * dt;
      p.y += p.vy * dt;
      if (p.y > chaoY - 1 && p.vy > 0) {
        if (p.mancha) {
          p.y = chaoY + entre(-1, 5);
          p.vx = p.vy = 0;
          p.y = p.y.roundToDouble();
          _manchas.add((x: p.x, y: p.y, cor: p.cores[0], fim: entre(1.5, 4)));
          p.idade = p.dura;
        } else if (p.quica) {
          p.y = chaoY - 1;
          p.vy *= -.38;
          p.vx *= .6;
        }
      }
    }
    _particulas.length = n;
    for (final v in _visuais.toList()) {
      v.idade += dt;
      if (v.idade < v.dura) v.passar(dt, this);
    }
    _visuais.removeWhere((v) => v.idade >= v.dura);
    for (var i = _manchas.length - 1; i >= 0; i--) {
      final m = _manchas[i];
      m.fim - dt <= 0
          ? _manchas.removeAt(i)
          : _manchas[i] = (x: m.x, y: m.y, cor: m.cor, fim: m.fim - dt);
    }
  }

  final _manchas = <({double x, double y, int cor, double fim})>[];

  void _desenhar(Quadro q, {required bool atras}) {
    final m = q.malha;
    if (atras) {
      for (final p in _manchas) {
        m
          ..opacidade = min(1, p.fim)
          ..retangulo(p.x - 1, p.y, 3, 1, p.cor)
          ..retangulo(p.x, p.y + 1, 2, 1, p.cor);
      }
    }
    for (final v in _visuais) {
      if (v.atras == atras) {
        m.opacidade = 1;
        v.desenhar(q);
      }
    }
    m.opacidade = 1;
    if (atras) return;
    for (final p in _particulas) {
      final k = p.idade / p.dura;
      final cor =
          p.cores[min(p.cores.length - 1, (k * p.cores.length).floor())];
      final s = p.encolhe
          ? max(1, (p.tamanho * (1 - k * .8)).round())
          : k > .7
          ? 1
          : p.tamanho;
      if (p.risca) {
        final v = sqrt(p.vx * p.vx + p.vy * p.vy);
        final n = (v / 26).floor().clamp(1, 6);
        for (var i = 0; i < n; i++) {
          m.retangulo(
            p.x - p.vx / (v + 1) * i,
            p.y - p.vy / (v + 1) * i,
            s,
            s,
            cor,
          );
        }
      } else {
        m.retangulo(p.x - s / 2, p.y - s / 2, s, s, cor);
      }
    }
  }
}

/// Uma das duas camadas de efeitos: atrás ou na frente dos lutadores.
class CamadaDeEfeitos extends Component {
  CamadaDeEfeitos(this.efeitos, {required this.atras, required super.priority});

  final Efeitos efeitos;
  final bool atras;
  final _quadro = Quadro();
  final _tinta = Paint()..isAntiAlias = false;

  static Image? _brilho;

  /// Um brilho redondo em degraus pontilhados, para a luz também ser pixel art.
  static Future<Image> _criarBrilho() {
    const n = 64;
    const bayer = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];
    final px = Uint8List(n * n * 4);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final dx = x - 31.5, dy = y - 31.5;
        final t = max(0, 1 - sqrt(dx * dx + dy * dy) / 31.5);
        final q = (t * t * 8 + bayer[(y & 3) * 4 + (x & 3)] / 16).floor() / 8;
        final a = (min(1, q) * 255).round();
        px.fillRange((y * n + x) * 4, (y * n + x) * 4 + 4, a);
      }
    }
    final pronta = Completer<Image>();
    decodeImageFromPixels(px, n, n, PixelFormat.rgba8888, pronta.complete);
    return pronta.future;
  }

  @override
  Future<void> onLoad() async => _brilho ??= await _criarBrilho();

  @override
  void update(double dt) {
    if (!atras) efeitos.passar(dt);
  }

  @override
  void render(Canvas canvas) {
    efeitos._desenhar(_quadro, atras: atras);
    _quadro.malha.despejar(canvas, _tinta);
    for (final v in efeitos._visuais.whereType<ArmaEspectral>()) {
      if (v.atras == atras) v.pintar(canvas);
    }
    final brilho = _brilho;
    if (brilho != null) {
      for (final l in _quadro._luzes) {
        canvas.drawImageRect(
          brilho,
          const Rect.fromLTWH(0, 0, 64, 64),
          Rect.fromCircle(
            center: Offset(l.x.roundToDouble(), l.y.roundToDouble()),
            radius: l.raio.roundToDouble(),
          ),
          Paint()
            ..filterQuality = FilterQuality.none
            ..blendMode = BlendMode.plus
            ..colorFilter = ColorFilter.mode(
              Color(l.cor | 0xFF000000).withValues(alpha: l.forca),
              BlendMode.modulate,
            ),
        );
      }
    }
    _quadro._luzes.clear();
  }
}

// ------------------------------------------------------------ golpes e impacto

/// A meia-lua que a lâmina deixa no ar, do ângulo [de] ao [ate].
class Corte extends Visual {
  Corte(
    this.x,
    this.y,
    this.cor, {
    this.raio = 36,
    this.largura = 16,
    this.de = -140,
    this.ate = 60,
    this.achata = 1,
    double dura = .28,
  }) : super(dura);

  final double x, y, raio, largura, de, ate, achata;
  final Rampa cor;

  @override
  void desenhar(Quadro q) {
    final v = 1 - pow(1 - _limita(k / .45), 2.4);
    final apaga = pow(_limita((k - .18) / .82), 1.6) * .92;
    final fim = _mistura(de, ate, v.toDouble());
    final ini = _mistura(de, ate, apaga.toDouble());
    if ((fim - ini).abs() < 2) return;
    final some = 1 - pow(_limita((k - .4) / .6), 1.5);
    const n = 20;
    for (final (i, fatia) in const [1.0, .66, .34].indexed) {
      final fora = <Ponto>[], dentro = <Ponto>[];
      for (var j = 0; j <= n; j++) {
        final u = j / n;
        final a = _mistura(ini, fim, u) * pi / 180;
        final ponta = u * .62 + .02 + (u > .92 ? (u - .92) * 4.4 : 0);
        final g = pow(sin(pi * min(1, ponta)), .8) * largura * fatia * some;
        final c = cos(a), s = sin(a) * achata;
        fora.add((x + c * raio, y + s * raio));
        dentro.add((x + c * (raio - g), y + s * (raio - g)));
      }
      q.malha.poligono([...fora, ...dentro.reversed], cor[i + 1]);
    }
    for (final f in const [.35, .7, 1.0]) {
      final a = _mistura(ini, fim, f) * pi / 180;
      q.luz(
        x + cos(a) * raio * .85,
        y + sin(a) * raio * .85 * achata,
        largura * 1.5,
        cor[1],
        .5 * (1 - k),
      );
    }
  }
}

/// O bote reto de uma ponta, para a direita.
class Estocada extends Visual {
  Estocada(
    this.x,
    this.y,
    this.cor, {
    this.comprimento = 56,
    this.largura = 9,
    double dura = .26,
  }) : super(dura);

  final double x, y, comprimento, largura;
  final Rampa cor;

  @override
  void desenhar(Quadro q) {
    final l = comprimento * (1 - pow(1 - _limita(k / .35), 2));
    final t = _limita((k - .3) / .7);
    final g = largura * pow(1 - t, 1.2), base = l * t * .8;
    for (final (i, fatia) in const [1.0, .62, .28].indexed) {
      q.malha.poligono([
        (x + base, y),
        (x + l * .72, y - g * fatia),
        (x + l * 1.08, y),
        (x + l * .72, y + g * fatia),
      ], cor[i + 1]);
    }
    q.luz(x + l * .8, y, largura * 2.4, cor[1], .5 * (1 - t));
  }
}

/// Um corte fino que atravessa tudo, no ângulo [angulo] em graus.
class Risco extends Visual {
  Risco(
    this.x,
    this.y,
    this.angulo,
    this.cor, {
    this.comprimento = 50,
    this.largura = 4,
    double dura = .22,
  }) : super(dura);

  final double x, y, angulo, comprimento, largura;
  final Rampa cor;

  @override
  void desenhar(Quadro q) {
    final s = pow(sin(pi * _limita(k * .9 + .1)), .6);
    final l = comprimento * min(1, k / .3), g = largura * s;
    final ux = cos(angulo * pi / 180), uy = sin(angulo * pi / 180);
    for (final (fatia, tom) in const [(1.0, 1), (.5, 3)]) {
      q.malha.poligono([
        (x - ux * l, y - uy * l),
        (x - uy * g * fatia, y + ux * g * fatia),
        (x + ux * l, y + uy * l),
        (x + uy * g * fatia, y - ux * g * fatia),
      ], cor[tom]);
    }
    q.luz(x, y, comprimento * .5, cor[1], .35 * (1 - k));
  }
}

class Onda extends Visual {
  Onda(
    this.x,
    this.y,
    this.cor, {
    this.raio = 40,
    this.achata = 1,
    this.largura = 6,
    double dura = .4,
    super.atras,
  }) : super(dura);

  /// Onda que corre pelo chão.
  Onda.rasteira(
    double x,
    double y,
    int cor, {
    double raio = 60,
    double largura = 8,
    double dura = .45,
  }) : this(
         x,
         y,
         cor,
         raio: raio,
         achata: .18,
         largura: largura,
         dura: dura,
         atras: true,
       );

  final double x, y, raio, achata, largura;
  final int cor;

  @override
  void desenhar(Quadro q) {
    final r = 3 + raio * (1 - pow(1 - k, 2.6));
    q.malha.anel(
      (x, y),
      r,
      r * achata,
      cor,
      max(1, largura * pow(1 - k, 1.4).toDouble()),
    );
  }
}

/// A estrela branca do instante do impacto.
class Estrela extends Visual {
  Estrela(this.x, this.y, this.cor, {this.raio = 16, double dura = .16})
    : _angulo = entre(0, _volta),
      super(dura);

  final double x, y, raio, _angulo;
  final int cor;

  @override
  void desenhar(Quadro q) {
    final r = raio * (1 - k * .6);
    q.malha.poligono([
      for (var i = 0; i < 16; i++)
        (
          x +
              cos(_angulo + i / 16 * _volta) *
                  r *
                  (i.isOdd
                      ? .24
                      : i % 4 == 0
                      ? 1
                      : .62),
          y +
              sin(_angulo + i / 16 * _volta) *
                  r *
                  (i.isOdd
                      ? .24
                      : i % 4 == 0
                      ? 1
                      : .62),
        ),
    ], cor);
    q.luz(x, y, raio * 1.8, cor, .6 * (1 - k));
  }
}

/// Rachaduras no chão, que esfriam e somem.
class Rachadura extends Visual {
  Rachadura(this.x, this.y, this.cor, {int quantas = 7, double alcance = 22})
    : super(3.4, atras: true) {
    for (var i = 0; i < quantas; i++) {
      var a = _mistura(.08, pi - .08, (i + entre(.2, .8)) / quantas);
      var p = (0.0, 0.0);
      for (var j = 0; j < 4; j++) {
        final v = entre(.5, 1) * alcance * (1 - j * .18) / 2;
        final n = (p.$1 + cos(a) * v * 1.6, p.$2 + sin(a) * v * .42);
        _trechos.add((p, n, j));
        p = n;
        a += entre(-.6, .6);
      }
    }
  }

  final double x, y;
  final Rampa cor;
  final _trechos = <(Ponto, Ponto, int)>[];

  @override
  void desenhar(Quadro q) {
    final cresce = idade / .1;
    final tom = idade < .12
        ? cor[3]
        : idade < .7
        ? cor[2]
        : idade < 1.6
        ? cor[1]
        : 0x1d1628;
    q.malha.opacidade = min(1, (dura - idade) * 1.5);
    for (final ((ax, ay), (bx, by), j) in _trechos) {
      if (j / 4 < cresce) {
        q.malha.linha(
          (x + ax, y + 1 + ay),
          (x + bx, y + 1 + by),
          tom,
          j < 2 ? 2 : 1,
        );
      }
    }
    q.luz(x, y, 34, cor[1], .5 * (1 - idade / 1.2));
  }
}

// ------------------------------------------------------------------ elementos

/// Raio que se retorce de [a] até [b], com ramos.
class Relampago extends Visual {
  Relampago(
    this.a,
    this.b,
    this.cor, {
    this.largura = 2,
    this.torcao = 7,
    this.ramos = 0,
    double dura = .25,
    super.atras,
  }) : super(dura);

  final Ponto a, b;
  final Rampa cor;
  final double largura, torcao;
  final int ramos;
  double _refeito = -1;
  late List<Ponto> _pontos;
  final _galhos = <List<Ponto>>[];

  List<Ponto> _torce(Ponto a, Ponto b, int n, double torcao) {
    final dx = b.$1 - a.$1, dy = b.$2 - a.$2;
    final l = max(1, sqrt(dx * dx + dy * dy));
    return [
      a,
      for (var i = 1; i < n; i++)
        () {
          final o = entre(-torcao, torcao);
          return (
            a.$1 + dx * i / n - dy / l * o,
            a.$2 + dy * i / n + dx / l * o,
          );
        }(),
      b,
    ];
  }

  @override
  void desenhar(Quadro q) {
    if (_refeito < 0 || idade - _refeito > .045) {
      _refeito = idade;
      _pontos = _torce(a, b, 9, torcao);
      _galhos.clear();
      for (var i = 0; i < ramos; i++) {
        final (x, y) = _pontos[2 + _sorte.nextInt(6)];
        _galhos.add(
          _torce((x, y), (x + entre(-34, 34), y + entre(10, 44)), 5, 5),
        );
      }
    }
    final g = max(1, (largura * (1 - k)).round());
    void caminho(List<Ponto> p, int tom, int grossura) {
      for (var i = 1; i < p.length; i++) {
        q.malha.linha(p[i - 1], p[i], tom, grossura);
      }
    }

    for (final r in _galhos) {
      caminho(r, cor[1], 1);
    }
    caminho(_pontos, cor[1], g + 2);
    caminho(_pontos, cor[3], g);
    q
      ..luz(b.$1, b.$2, 26 + largura * 4, cor[1], .7 * (1 - k))
      ..luz((a.$1 + b.$1) / 2, (a.$2 + b.$2) / 2, 30, cor[0], .5 * (1 - k));
  }
}

/// Uma corrente que se estica de um ponto a outro, treme e some.
class Grilhao extends Visual {
  Grilhao(this.a, this.b, this.cor, {double dura = .8}) : super(dura);

  final Ponto a, b;
  final Rampa cor;

  @override
  void desenhar(Quadro q) {
    final (dx, dy) = (b.$1 - a.$1, b.$2 - a.$2);
    final l = max(1, sqrt(dx * dx + dy * dy));
    final n = (l * min(1, idade / .1) / 5).floor();
    // Ela chega folgada e fica reta.
    final folga = 6 * max(0, 1 - idade / .22);
    Ponto em(double d) {
      final f = sin(d / l * pi) * folga + sin(idade * 70 + d) * .5;
      return (a.$1 + dx * d / l - dy / l * f, a.$2 + dy * d / l + dx / l * f);
    }

    q.malha.opacidade = _limita((1 - k) / .2);
    for (var i = 0; i < n; i++) {
      final (de, ate) = (em(i * 5), em(i * 5 + 5));
      if (i.isEven) {
        q.malha
          ..linha(de, ate, cor[0], 4)
          ..linha(de, ate, cor[2], 2);
      } else {
        q.malha.linha(de, ate, cor[3]);
      }
    }
    q.malha.opacidade = 1;
    if (n > 0) q.luz(em(n * 5).$1, em(n * 5).$2, 16, cor[1], .4 * (1 - k));
  }
}

/// Coluna de luz, do alto da tela até o chão.
class Coluna extends Visual {
  Coluna(this.x, this.y, this.cor, {this.largura = 26, double dura = .5})
    : super(dura);

  final double x, y, largura;
  final Rampa cor;

  @override
  void desenhar(Quadro q) {
    final g =
        largura *
        (k < .15 ? k / .15 : pow(1 - (k - .15) / .85, 1.5).toDouble());
    for (final (i, fatia) in const [1.0, .66, .34].indexed) {
      final l = (g * fatia).round();
      q.malha.retangulo(x - l / 2, y - 260, l, 260, cor[i + 1]);
    }
    q.luz(x, y - 20, largura * 1.6, cor[1], .6 * (1 - k));
  }
}

/// Uma ponta que brota do chão: cristal de gelo, labareda, rocha ou espinho.
class Estaca extends Visual {
  Estaca(
    this.x,
    this.y,
    this.cor, {
    this.altura = 24,
    this.largura = 7,
    this.inclina = 0,
    this.firme = false,
    double dura = .5,
    super.atras,
  }) : super(dura);

  final double x, y, altura, largura, inclina;
  final Rampa cor;

  /// Fica em pé até se quebrar no fim, como o gelo e a pedra.
  final bool firme;

  @override
  void desenhar(Quadro q) {
    final cresce = min(1.0, idade / .09);
    final h = firme
        ? altura * cresce
        : altura * (k < .2 ? k / .2 : 1 - pow((k - .2) / .8, 2).toDouble());
    final g = firme ? largura : largura * (1 - k * .6);
    final ponta = (x + inclina * h / altura, y - h);
    if (firme) {
      // Lado claro e lado escuro, com um fio de luz na quina.
      q.malha
        ..poligono([(x - g, y + 1), ponta, (x + g, y + 1)], cor[1])
        ..poligono([(x - g, y + 1), ponta, (x - g * .1, y + 1)], cor[2])
        ..linha(ponta, (x - g * .2, y), cor[3]);
    } else {
      for (final (i, fatia) in const [1.0, .7, .36].indexed) {
        q.malha.poligono([
          (x - g * fatia, y + 1),
          (ponta.$1, y - h * (.5 + fatia / 2)),
          (x + g * fatia, y + 1),
        ], cor[i + 1]);
      }
      q.luz(x, y - h / 2, altura * .8, cor[1], .35 * (1 - k));
    }
  }

  @override
  void passar(double dt, Efeitos fx) {
    if (firme && idade + dt >= dura) {
      fx.faiscas(x, y - altura / 2, 6, cor, de: -170, ate: -10, forca: 110);
    }
  }
}

/// O bloco que prende o monstro congelado.
class BlocoDeGelo extends Visual {
  BlocoDeGelo(
    this.x,
    this.y,
    this.cor, {
    required this.largura,
    required this.altura,
    double dura = 1,
  }) : super(dura);

  final double x, y, largura, altura;
  final Rampa cor;

  @override
  void desenhar(Quadro q) {
    final s = min(1.0, idade / .1);
    final l = largura * s, h = altura * s;
    final forma = [
      (x - l, y + 2),
      (x - l * 1.08, y - h * .5),
      (x - l * .7, y - h * .92),
      (x - l * .1, y - h * 1.06),
      (x + l * .62, y - h * .95),
      (x + l * 1.05, y - h * .55),
      (x + l, y + 2),
    ];
    q.malha
      ..opacidade = .5
      ..poligono(forma, cor[1])
      ..opacidade = .4
      ..poligono([
        (x - l, y + 2),
        (x - l * 1.08, y - h * .5),
        (x - l * .7, y - h * .92),
        (x - l * .2, y - h * .6),
        (x - l * .4, y + 2),
      ], cor[3])
      ..opacidade = .95;
    for (var i = 0; i < forma.length; i++) {
      q.malha.linha(
        forma[i],
        forma[(i + 1) % forma.length],
        cor[i < 4 ? 3 : 2],
      );
    }
    q.malha
      ..linha((x - l * .5, y - h * .8), (x - l * .72, y - h * .3), cor[3], 2)
      ..linha((x + l * .5, y - h * .2), (x + l * .7, y - h * .5), cor[3])
      ..opacidade = 1;
    q.luz(x, y - h / 2, altura * .8, cor[1], .3);
  }
}

/// Nuvem de veneno ou de tempestade, feita de bolas que se mexem.
class Nuvem extends Visual {
  Nuvem(
    this.x,
    this.y,
    this.cor, {
    this.largura = 30,
    this.altura = 14,
    this.opacidade = .55,
    double dura = 1.6,
    int bolas = 9,
    super.atras,
  }) : super(dura) {
    for (var i = 0; i < bolas; i++) {
      final f = bolas == 1 ? 0.0 : i / (bolas - 1) * 2 - 1;
      _bolas.add((
        f * largura,
        entre(-altura, altura) * .4,
        (1 - f * f * .55) * altura * entre(.75, 1.05),
        entre(0, _volta),
      ));
    }
  }

  final double x, y, largura, altura, opacidade;
  final Rampa cor;
  final _bolas = <(double, double, double, double)>[];

  @override
  void desenhar(Quadro q) {
    final v = min(1.0, min(k / .2, (1 - k) / .35));
    for (final (tom, sobe, fatia) in const [
      (0, 0.0, 1.0),
      (1, 2.0, .8),
      (2, 4.0, .45),
    ]) {
      q.malha.opacidade = opacidade * v;
      for (final (dx, dy, r, fase) in _bolas) {
        final raio = r * fatia * (.6 + .4 * v);
        q.malha.anel(
          (
            x + dx * (.8 + .2 * k) + sin(idade * 2 + fase) * 2,
            y + dy - sobe + cos(idade * 2.6 + fase) * 1.5,
          ),
          raio,
          raio * .8,
          cor[tom],
        );
      }
    }
  }
}

class Bolha extends Visual {
  Bolha(
    this.x,
    this.y, {
    required this.raio,
    required this.cor,
    double dura = 1,
  }) : _fase = entre(0, _volta),
       super(dura);

  final double x, y, raio, _fase;
  final Rampa cor;

  @override
  void desenhar(Quadro q) {
    final cx = x + sin(idade * 5 + _fase) * 2, cy = y - idade * 26;
    if (k > .85) {
      for (var i = 0; i < 5; i++) {
        final a = i / 5 * _volta;
        q.malha.retangulo(
          cx + cos(a) * raio * 1.7,
          cy + sin(a) * raio * 1.7,
          1,
          1,
          cor[3],
        );
      }
      return;
    }
    final r = raio * min(1.0, k / .2);
    q.malha
      ..opacidade = .5
      ..anel((cx, cy), r, r, cor[1])
      ..opacidade = 1
      ..anel((cx, cy), r, r, cor[2], 1)
      ..retangulo(cx - r * .5, cy - r * .5, 1, 1, cor[3]);
  }
}

// -------------------------------------------------------------- coisas do céu

/// A lua. [fase] vai de 0, um fio, a 1, cheia. Crescente como no céu do
/// Brasil: a parte acesa fica à esquerda, em forma de C.
class Lua extends Visual {
  Lua(
    this.x,
    this.y,
    this.cor, {
    this.raio = 30,
    this.fase = .3,
    double dura = 1.4,
  }) : super(dura, atras: true);

  final double x, y, raio, fase;
  final Rampa cor;

  @override
  void desenhar(Quadro q) {
    final v = min(1.0, min(idade / .25, (dura - idade) / .3));
    final r = raio * (.85 + .15 * v);
    q
      ..luz(x - r * .35, y, r * 2.2, cor[1], .4 * v)
      ..luz(x - r * .5, y, r * 1.3, cor[2], .35 * v);
    q.malha.opacidade = v;
    for (var dy = -r.floor(); dy <= r; dy++) {
      final meia = sqrt(max(0, r * r - dy * dy));
      // A sombra é outra elipse, que avança conforme a fase.
      final sombra = meia * (2 * fase - 1);
      final e = x - meia, d = x + sombra;
      if (d - e < 1) continue;
      q.malha.retangulo(e, y + dy, (d - e).round(), 1, cor[2]);
      final claro = fase > .9 ? .22 : .45;
      q.malha.retangulo(
        e,
        y + dy,
        max(1, ((d - e) * claro).round()),
        1,
        cor[3],
      );
    }
    if (fase > .2) {
      for (final (cx, cy, cr) in const [
        (-.72, -.2, .1),
        (-.6, .38, .13),
        (-.82, .12, .06),
      ]) {
        q.malha.anel((x + cx * r, y + cy * r), cr * r, cr * r, cor[1]);
      }
    }
  }
}

/// Os raios de luz que giram atrás de quem subiu de nível.
class Gloria extends Visual {
  Gloria(this.onde, {double dura = 2.6}) : super(dura, atras: true);

  final Ponto Function() onde;

  @override
  void desenhar(Quadro q) {
    final (x, y) = onde();
    final abre = 1 - pow(1 - min(1, idade / .3), 3).toDouble();
    final vida = abre * (k < .7 ? 1 : pow(1 - (k - .7) / .3, 1.6).toDouble());
    // Duas rodas de raios, em sentidos contrários.
    for (final (quantos, raio, gira, cor, abertura) in [
      (9, 92.0, .5, 0x5e3a1c, .11),
      (9, 66.0, -.75, 0x8a5626, .09),
      (6, 42.0, 1.1, 0xc98a34, .1),
    ]) {
      for (var i = 0; i < quantos; i++) {
        final a = i / quantos * _volta + idade * gira;
        final r = vida * raio * (i.isEven ? 1 : .8) + sin(idade * 9 + i) * 2;
        if (r < 4) continue;
        q.malha.poligono([
          (x, y),
          (x + cos(a - abertura) * r, y + sin(a - abertura) * r),
          (x + cos(a + abertura) * r, y + sin(a + abertura) * r),
        ], cor);
      }
    }
    q.malha
      ..anel((x, y), 25 * vida, 25 * vida, 0xdca03f)
      ..anel((x, y), 21 * vida, 21 * vida, 0xffdf83)
      ..anel((x, y), 15 * vida, 15 * vida, 0xfff4d0);
    q.luz(x, y, 90 * vida, 0xdca03f, .5 * vida);
  }
}

/// Um brilho de quatro pontas, que acende e apaga no lugar.
class Cintila extends Visual {
  Cintila(this.x, this.y, this.cor, {double dura = .55}) : super(dura);

  final double x, y;
  final int cor;

  @override
  void desenhar(Quadro q) {
    final r = (sin(k * pi) * 4).round();
    q.malha
      ..retangulo(x - r, y, r * 2 + 1, 1, cor)
      ..retangulo(x, y - r, 1, r * 2 + 1, cor);
    if (r > 1) q.malha.retangulo(x - 1, y - 1, 3, 3, 0xfff4d0);
  }
}

/// Um sol que cresce no alto e despenca.
class Sol extends Visual {
  Sol(
    this.onde,
    this.cor, {
    required this.raio,
    required double dura,
    this.gelado = false,
  }) : super(dura);

  /// O centro, conforme a vida passa de 0 a 1.
  final Ponto Function(double k) onde;
  final Rampa cor;
  final double raio;

  /// Um bloco de gelo, que cai sem fogo nem raios em volta.
  final bool gelado;

  @override
  void passar(double dt, Efeitos fx) {
    if (gelado) return;
    final (x, y) = onde(k);
    final r = raio * min(1.0, k / .5);
    fx.chamas(x, y - r * .6, 2, largura: r, cor: cor);
  }

  @override
  void desenhar(Quadro q) {
    final (x, y) = onde(k);
    final r = gelado ? raio : raio * min(1.0, k / .5);
    if (r < 1) return;
    if (gelado) return _bloco(q, x, y);
    for (var i = 0; i < 14; i++) {
      final a = i / 14 * _volta + idade * 1.6;
      final l = r * (i.isEven ? 1.55 : 1.3) + sin(idade * 18 + i * 2) * 2;
      q.malha.poligono([
        (x + cos(a - .17) * r * .95, y + sin(a - .17) * r * .95),
        (x + cos(a) * l, y + sin(a) * l),
        (x + cos(a + .17) * r * .95, y + sin(a + .17) * r * .95),
      ], cor[i.isEven ? 2 : 1]);
    }
    q.malha
      ..anel((x, y), r, r, cor[1])
      ..anel((x, y), r * .88, r * .88, cor[2])
      ..anel((x - r * .12, y - r * .12), r * .62, r * .62, cor[3]);
    q
      ..luz(x, y, r * 3, cor[1], .6)
      ..luz(x, y, r * 1.8, cor[2], .5);
  }

  void _bloco(Quadro q, double x, double y) {
    final canto = [
      for (var i = 0; i < 6; i++)
        (
          x + cos(i / 6 * _volta + idade * 9) * raio * (i.isEven ? 1.15 : .9),
          y + sin(i / 6 * _volta + idade * 9) * raio * (i.isEven ? 1.15 : .9),
        ),
    ];
    q.malha
      ..poligono(canto, cor[1])
      ..poligono([canto[3], canto[4], canto[5], (x, y)], cor[2])
      ..linha(canto[4], (x, y), cor[3]);
    q.luz(x, y, raio * 2, cor[1], .3);
  }
}

/// O alvo que se fecha sobre o monstro.
class Mira extends Visual {
  Mira(this.x, this.y, this.cor, {required this.raio, double dura = .3})
    : super(dura);

  final double x, y, raio;
  final Rampa cor;

  @override
  void desenhar(Quadro q) {
    final r = raio * (1.25 - .25 * min(1.0, k / .4));
    q.malha
      ..opacidade = 1 - k * .6
      ..anel((x, y), r, r, cor[2], 1);
    for (var i = 0; i < 4; i++) {
      final c = cos(i * pi / 2), s = sin(i * pi / 2);
      q.malha.linha(
        (x + c * (r - 4), y + s * (r - 4)),
        (x + c * (r + 4), y + s * (r + 4)),
        cor[3],
      );
    }
  }
}

/// Buraco negro: engole o que está em volta e se fecha.
class BuracoNegro extends Visual {
  BuracoNegro(this.x, this.y, this.cor, {this.raio = 26, double dura = 1.6})
    : super(dura);

  final double x, y, raio;
  final Rampa cor;

  double get _tamanho =>
      raio * (k < .7 ? min(1.0, k / .3) : max(0, 1 - (k - .7) / .3));

  @override
  void passar(double dt, Efeitos fx) {
    if (k > .75) return;
    for (var i = 0; i < 4; i++) {
      final a = entre(0, _volta), d = entre(40, 95);
      fx.particula(
        Particula(
          x + cos(a) * d,
          y + sin(a) * d * .8,
          dura: entre(.3, .6),
          tamanho: algum(const [1, 1, 2]),
          cores: [cor[1], cor[2], cor[3]],
          alvo: () => (x, y),
          curva: entre(-24, 24),
        ),
      );
    }
  }

  @override
  void desenhar(Quadro q) {
    final r = _tamanho * (1 + .05 * sin(idade * 30));
    if (r < 1) return;
    q
      ..luz(x, y, r * 2.8, cor[0], .8)
      ..luz(x, y, r * 1.9, cor[1], .5);
    // Disco de luz girando em volta: metade passa atrás, metade na frente.
    void disco(double de, double ate) {
      for (var a = de; a < ate; a += 5) {
        final t = (a + idade * 540) * pi / 180, c = a * pi / 180;
        final brilho = .5 + .5 * sin(t);
        for (final (f, tom) in const [(1.9, 1), (1.65, 2), (1.42, 3)]) {
          if (brilho < .25 && tom == 3) continue;
          q.malha.retangulo(
            x + cos(c) * r * f,
            y + sin(c) * r * f * .3 - cos(c) * r * .22,
            2,
            brilho > .6 ? 2 : 1,
            cor[tom],
          );
        }
      }
    }

    disco(180, 360);
    q.malha
      ..anel((x, y), r + 2, r + 2, cor[2])
      ..anel((x, y), r + 1, r + 1, cor[3], 1)
      ..anel((x, y), r, r, 0x05030a);
    disco(0, 180);
  }
}

// ------------------------------------------------------------- bichos de magia

/// Uma ave de fogo que voa de [de] até [ate].
class Fenix extends Visual {
  Fenix(this.de, this.ate, this.cor, {this.tamanho = 1, required double dura})
    : super(dura);

  final Ponto de, ate;
  final Rampa cor;
  final double tamanho;

  Ponto get onde => (
    _mistura(de.$1, ate.$1, k),
    _mistura(de.$2, ate.$2, k) - sin(k * pi) * 16,
  );

  @override
  void passar(double dt, Efeitos fx) {
    final (x, y) = onde;
    fx.chamas(
      x - 12 * tamanho,
      y,
      5,
      largura: 8 * tamanho,
      forca: .5,
      cor: cor,
    );
  }

  @override
  void desenhar(Quadro q) {
    final (x, y) = onde;
    final t = tamanho * min(1.0, k / .15);
    final bate = sin(idade * 20);
    Ponto p(double a, double b) => (x + a * t, y + b * t);
    // Cauda, asas, corpo, cabeça
    for (final (i, d) in const [-7.0, 0.0, 7.0].indexed) {
      final o = sin(idade * 14 + i) * 3;
      q.malha
        ..poligono([
          p(-6, -3),
          p(-34, d + o - 3),
          p(-28, d + o + 2),
          p(-6, 3),
        ], cor[1])
        ..poligono([p(-6, -1), p(-26, d + o), p(-6, 1)], cor[2]);
    }
    for (final s in const [-1.0, 1.0]) {
      final alto = s * (18 + 8 * bate) - 4;
      q.malha
        ..poligono([
          p(6, 0),
          p(2, alto * .6),
          p(-12, alto * 1.25),
          p(-9, alto * .8),
          p(-19, alto * .85),
          p(-12, alto * .45),
          p(-20, alto * .35),
          p(-6, 0),
        ], cor[s < 0 ? 2 : 1])
        ..poligono([
          p(4, 0),
          p(0, alto * .5),
          p(-9, alto * .8),
          p(-4, 0),
        ], cor[3]);
    }
    q.malha
      ..poligono([
        p(-8, -4),
        p(8, -5),
        p(16, -7),
        p(12, 1),
        p(4, 5),
        p(-8, 4),
      ], cor[2])
      ..poligono([p(-4, -2), p(8, -3), p(12, -5), p(8, 1), p(0, 2)], cor[3])
      ..poligono([p(14, -7), p(22, -4), p(13, -2)], cor[1])
      ..retangulo(p(13, 0).$1, p(0, -6).$2, 2, 2, 0x2a0a0a);
    q
      ..luz(x, y, 46 * t, cor[1], .6)
      ..luz(x, y, 24 * t, cor[2], .5);
  }
}

/// Serpente que segue o [caminho], com a cabeça na frente.
class Serpente extends Visual {
  Serpente(
    this.caminho,
    this.cor, {
    this.grossura = 4,
    this.corpo = .5,
    this.chegada = .6,
    required double dura,
    super.atras,
  }) : super(dura);

  /// Onde a cabeça está quando [f] vai de 0 a 1.
  final Ponto Function(double f) caminho;
  final Rampa cor;
  final double grossura;

  /// Fatia do caminho que o corpo ocupa.
  final double corpo;

  /// Em que parte da vida a cabeça chega ao fim do caminho.
  final double chegada;

  @override
  void desenhar(Quadro q) {
    final cabeca = _limita(k / chegada);
    final some = min(1.0, (1 - k) / .2);
    q.malha.opacidade = some;
    final (hx, hy) = caminho(cabeca);
    final (ax, ay) = caminho(max(0, cabeca - .03));
    const n = 34;
    for (final (tom, fatia, sobe) in const [
      (0, 1.3, 0.0),
      (1, 1.0, 0.0),
      (2, .5, -1.0),
    ]) {
      for (var i = n; i > 0; i--) {
        final f = cabeca - corpo * i / n;
        if (f < 0) continue;
        final (x, y) = caminho(f);
        final r = grossura * fatia * (1 - pow(i / n, 3) * .8);
        q.malha.anel(
          (x, y + sobe),
          r,
          r,
          tom == 1 && i % 4 == 0 ? cor[0] : cor[tom],
        );
      }
    }
    // Cabeça: focinho, boca aberta, presas e olho
    final a = atan2(hy - ay, hx - ax), g = grossura;
    Ponto p(double d, double l) => (
      hx + cos(a) * d * g - sin(a) * l * g,
      hy + sin(a) * d * g + cos(a) * l * g,
    );
    q.malha
      ..poligono([
        p(-1, -1.5),
        p(1, -1.7),
        p(3, -.9),
        p(1.2, -.1),
        p(-.6, 0),
      ], cor[1])
      ..poligono([
        p(-1, 1.4),
        p(.8, 1.6),
        p(2.5, 1.2),
        p(.8, .4),
        p(-.6, 0),
      ], cor[1])
      ..poligono([p(-.6, -1.2), p(1, -1.4), p(2.4, -.9), p(.6, -.7)], cor[2])
      ..linha(p(2.3, -.8), p(2.1, 0), 0xffffff)
      ..linha(p(2, 1.1), p(1.9, .5), 0xffffff)
      ..retangulo(p(.9, -1).$1, p(.9, -1).$2, 2, 2, 0xffe060)
      ..opacidade = 1;
    q.luz(hx, hy, g * 5, cor[1], .5 * some);
  }
}

/// O dragão do Oriente: uma [Serpente] com crina, chifres e bigodes.
class Dragao extends Serpente {
  Dragao(
    super.caminho,
    super.cor, {
    super.grossura = 6,
    super.corpo = .6,
    super.chegada = .8,
    required super.dura,
  });

  Ponto get cabeca => caminho(_limita(k / chegada));

  @override
  void passar(double dt, Efeitos fx) {
    if (k > chegada) return;
    final (x, y) = cabeca;
    fx.chamas(x, y, 3, largura: grossura, forca: .5, cor: cor);
  }

  @override
  void desenhar(Quadro q) {
    final ate = _limita(k / chegada), some = min(1.0, (1 - k) / .2);
    q.malha.opacidade = some;
    // A crina, em pontas que ondulam ao longo das costas
    for (var i = 26; i > 0; i--) {
      final f = ate - corpo * i / 26;
      if (f < .01) continue;
      final (x, y) = caminho(f);
      final (ax, ay) = caminho(f - .01);
      final d = atan2(y - ay, x - ax);
      final g = grossura * (1 - pow(i / 26, 3) * .7);
      final o = sin(idade * 14 + i) * g * .5;
      for (final lado in const [-1.0, 1.0]) {
        final (nx, ny) = (-sin(d) * lado, cos(d) * lado);
        q.malha.poligono([
          (
            x + nx * g * .6 + cos(d) * g * .6,
            y + ny * g * .6 + sin(d) * g * .6,
          ),
          (
            x + nx * g * 2.1 - cos(d) * (g + o),
            y + ny * g * 2.1 - sin(d) * (g + o),
          ),
          (
            x + nx * g * .6 - cos(d) * g * .6,
            y + ny * g * .6 - sin(d) * g * .6,
          ),
        ], cor[i.isEven ? 0 : 1]);
      }
      if (i % 4 == 0) q.luz(x, y, g * 4, cor[1], .22 * some);
    }
    super.desenhar(q);
    q.malha.opacidade = some;
    final (hx, hy) = caminho(ate);
    final (ax, ay) = caminho(max(0, ate - .03));
    final a = atan2(hy - ay, hx - ax), g = grossura;
    Ponto p(double d, double l) => (
      hx + cos(a) * d * g - sin(a) * l * g,
      hy + sin(a) * d * g + cos(a) * l * g,
    );
    for (final s in const [-1.0, 1.0]) {
      final o = sin(idade * 12 + s) * .5;
      q.malha
        // Chifres
        ..poligono([
          p(-.2, s * 1.2),
          p(-2.4, s * 2.6),
          p(-4, s * 2.3),
          p(-1.2, s * .8),
        ], 0xfff4d0)
        ..linha(p(-2.2, s * 2.4), p(-2.8, s * 3.6), 0xe2d0a0, 2)
        // Bigodes
        ..linha(p(2.6, s * .8), p(1, s * 2.6 + o), cor[3])
        ..linha(p(1, s * 2.6 + o), p(-1.6, s * 3 - o), cor[2]);
    }
    q.malha.opacidade = 1;
  }
}

/// Máscara de demônio que voa pelo [caminho].
class Oni extends Visual {
  Oni(
    this.caminho,
    this.cor, {
    this.escala = 2,
    this.paraTras = false,
    required double dura,
    super.atras,
  }) : super(dura);

  final Ponto Function(double k) caminho;
  final Rampa cor;
  final double escala;

  /// Olha para a esquerda.
  final bool paraTras;

  static const _rosto = [
    'w...........w',
    'ww.........ww',
    '.ww.xxxxx.ww.',
    '.xwx#####xwx.',
    '.x#########x.',
    'x#xx#####xx#x',
    'x##oox#xoo##x',
    'x+##ox#xo##+x',
    'x++###+###++x',
    '.x#+#+++#+#x.',
    '.x#xxxxxxx#x.',
    '.x#wxwxwxw#x.',
    '..x#wxxxw#x..',
    '...xx###xx...',
    '.....xxx.....',
  ];

  /// Dobra o desenho arredondando as escadas (Scale2x), para o rosto grande
  /// não ficar feito de blocos.
  static List<String> _dobrar(List<String> d) {
    String em(int x, int y) =>
        y < 0 || y >= d.length || x < 0 || x >= d[y].length ? '.' : d[y][x];
    final saida = <String>[];
    for (var y = 0; y < d.length; y++) {
      final cima = StringBuffer(), baixo = StringBuffer();
      for (var x = 0; x < d[y].length; x++) {
        final p = em(x, y);
        final (a, b) = (em(x, y - 1), em(x + 1, y));
        final (c, e) = (em(x - 1, y), em(x, y + 1));
        cima
          ..write(c == a && c != e && a != b ? a : p)
          ..write(a == b && a != c && b != e ? b : p);
        baixo
          ..write(e == c && e != b && c != a ? c : p)
          ..write(b == e && b != a && e != c ? e : p);
      }
      saida
        ..add('$cima')
        ..add('$baixo');
    }
    return saida;
  }

  static final _grande = _dobrar(_dobrar(_rosto));

  @override
  void desenhar(Quadro q) {
    final (x, y) = caminho(k);
    final v = min(1.0, min(k / .15, (1 - k) / .2));
    final s = escala;
    // Labareda fria atrás da cabeça
    for (var i = 0; i < 7; i++) {
      final a = (i - 3) * .32;
      final l = (11 + 2.4 * sin(idade * 16 + i * 2)) * s;
      q.malha
        ..opacidade = .55 * v
        ..poligono([
          (x + sin(a - .2) * 6 * s, y - cos(a - .2) * 5 * s),
          (x + sin(a) * l, y - cos(a) * l),
          (x + sin(a + .2) * 6 * s, y - cos(a + .2) * 5 * s),
        ], cor[i.isEven ? 1 : 0]);
    }
    q.malha.opacidade = v;
    final (desenho, t) = s < 4 ? (_rosto, s) : (_grande, s / 4);
    final (x0, y0) = (x - 6.5 * s, y - 7.5 * s);
    for (final (l, linha) in desenho.indexed) {
      final n = linha.length;
      String em(int c) => linha[paraTras ? n - 1 - c : c];
      for (var c = 0; c < n;) {
        // Os iguais, lado a lado, viram um retângulo só.
        final letra = em(c), de = c;
        while (c < n && em(c) == letra) {
          c++;
        }
        final tom = switch (letra) {
          'x' => cor[0] >> 1 & 0x7f7f7f,
          '#' => cor[1],
          '+' => cor[2],
          'o' => 0xffe98a,
          'w' => 0xfff4d0,
          _ => null,
        };
        if (tom == null) continue;
        final a = (x0 + de * t).round(), b = (x0 + c * t).round();
        final e = (y0 + l * t).round(), f = (y0 + (l + 1) * t).round();
        q.malha.retangulo(a, e, b - a, f - e, tom);
      }
    }
    q.malha.opacidade = 1;
    q
      ..luz(x, y, 14 * s, cor[1], .5 * v)
      ..luz(x - 2.5 * s, y - s, 4 * s, 0xffb040, .5 * v)
      ..luz(x + 2.5 * s, y - s, 4 * s, 0xffb040, .5 * v);
  }
}

/// Flor que se abre: larga, como a de cerejeira, ou de pétalas finas que se
/// enrolam, como o lírio-aranha.
class Flor extends Visual {
  Flor(
    this.x,
    this.y,
    this.cor, {
    this.raio = 40,
    this.petalas = 5,
    this.fina = false,
    double dura = .9,
    super.atras,
  }) : super(dura);

  final double x, y, raio;
  final Rampa cor;
  final int petalas;
  final bool fina;

  @override
  void desenhar(Quadro q) {
    final abre = 1 - pow(1 - _limita(k / .35), 3).toDouble();
    final v = min(1.0, (1 - k) / .3), r = raio * abre;
    q.malha.opacidade = v;
    Ponto em(double a, double d) => (x + cos(a) * d, y + sin(a) * d);
    if (fina) {
      // Os fios, compridos e virados para cima, saem por trás das pétalas.
      for (var i = 0; i < 7; i++) {
        final a = -pi / 2 + (i - 3) * .42;
        var antes = (x, y);
        for (var j = 1; j <= 6; j++) {
          final t = j / 6;
          final (px, py) = em(a + (i - 3) * .1 * t, r * 1.35 * t);
          final agora = (px, py + r * .3 * t * t);
          q.malha.linha(antes, agora, cor[2]);
          antes = agora;
        }
        q.malha.retangulo(antes.$1 - 1, antes.$2 - 1, 3, 2, 0xffdf83);
      }
    }
    for (var i = 0; i < petalas; i++) {
      final a = i / petalas * _volta - pi / 2 + (1 - abre) * .8;
      if (fina) {
        // Cada pétala é uma fita que se enrola na ponta.
        for (final (tom, folga) in const [(0, 2.0), (1, 0.0), (2, -2.0)]) {
          final fora = <Ponto>[], dentro = <Ponto>[];
          var (px, py, d) = (x, y, a);
          for (var j = 0; j <= 12; j++) {
            final t = j / 12;
            final g = max(.5, raio * .11 * sin((.12 + t * .88) * pi) + folga);
            fora.add((px - sin(d) * g, py + cos(d) * g));
            dentro.add((px + sin(d) * g, py - cos(d) * g));
            px += cos(d) * r / 11;
            py += sin(d) * r / 11;
            d += t * t * .62;
          }
          q.malha.poligono([...fora, ...dentro.reversed], cor[tom]);
        }
      } else {
        for (final (fatia, larga, tom) in const [
          (1.0, 1.0, 1),
          (.93, .88, 3),
          (.72, .62, 2),
          (.42, .5, 1),
        ]) {
          final d = r * fatia;
          Ponto b(double da, double f) => em(a + da * larga, d * f);
          q.malha.poligono([
            (x, y),
            b(-.4, .4),
            b(-.52, .66),
            b(-.42, .88),
            b(-.18, 1),
            b(0, .87),
            b(.18, 1),
            b(.42, .88),
            b(.52, .66),
            b(.4, .4),
          ], cor[tom]);
        }
      }
    }
    if (fina) {
      q.malha
        ..anel((x, y), raio * .1, raio * .1, cor[3])
        ..anel((x, y), raio * .05, raio * .05, 0xffdf83);
    } else {
      for (var i = 0; i < petalas * 2; i++) {
        final a = i / petalas * pi + .2;
        final (px, py) = em(a, r * (i.isEven ? .36 : .26));
        q.malha
          ..linha((x, y), (px, py), cor[0])
          ..retangulo(px - 1, py - 1, 2, 2, 0xffdf83);
      }
      q.malha.anel((x, y), raio * .07, raio * .07, cor[0]);
    }
    q.malha.opacidade = 1;
    q.luz(x, y, raio * 1.7, cor[1], .5 * v);
  }
}

/// Uma cerejeira, que cresce atrás dos lutadores e perde as pétalas no fim.
class ArvoreEmFlor extends Visual {
  ArvoreEmFlor(this.x, this.y, this.cor, {this.altura = 104, double dura = 5})
    : super(dura, atras: true) {
    _florir();
  }

  final double x, y, altura;
  final Rampa cor;

  static const _tronco = [0x24141c, 0x4a2a30, 0x6e4444];

  /// As partes da copa: centro e raio, em alturas da árvore.
  static const _copas = [
    (-.62, .62, .2), (-.44, .8, .24), (-.2, .92, .26), (.08, .98, .27), //
    (.36, .86, .25), (.6, .68, .2), (-.3, .66, .2), (.22, .72, .22),
    (-.78, .5, .13), (.78, .52, .13), (-.02, .78, .2),
  ];

  /// Lado de cada tufo de flores, em pixels.
  static const _lado = 2;

  /// Fileiras de flores: posição, comprimento, tom, e a hora em que cada uma
  /// se abre e cai, de 0 a 1.
  final _flores = <(int, int, int, int, double, double)>[];

  /// Cada copa é um monte de tufos pequenos, claros em cima e escuros embaixo.
  void _florir() {
    final h = altura;
    final tufos = <(double, double, double, double)>[
      for (final (ax, ay, r) in _copas) ...[
        (ax * h, -ay * h, r * h * .86, -1),
        for (var i = 0; i < 26; i++)
          () {
            final a = entre(0, _volta), d = sqrt(entre(0, 1)) * r * h * .92;
            final (tx, ty) = (cos(a) * d, sin(a) * d * .8);
            return (
              ax * h + tx,
              -ay * h + ty,
              entre(3, 7),
              // Quem está mais no alto da copa pega mais luz.
              .5 - ty / (r * h) * .5 - tx / (r * h) * .12,
            );
          }(),
      ],
    ];
    final n = (h * .95 / _lado).ceil();
    for (var l = (-h * 1.28 / _lado).floor(); l < 0; l++) {
      for (var c = -n; c <= n; c++) {
        final (px, py) = (c * _lado + 1.0, l * _lado + 1.0);
        double? luz;
        for (final (tx, ty, r, claro) in tufos) {
          final (dx, dy) = ((px - tx) / r, (py - ty) / r);
          final d = dx * dx + dy * dy;
          if (d > 1) continue;
          final aqui = claro < 0 ? .12 : claro * .85 - dy * .3 - dx * .1;
          // Os tufos de cima cobrem os de baixo.
          if (luz == null || claro >= 0) luz = aqui;
        }
        if (luz == null) continue;
        luz += entre(-.09, .09);
        final tom = luz < .2
            ? 0
            : luz < .5
            ? 1
            : luz < .82
            ? 2
            : 3;
        final longe = sqrt(px * px + pow(py + h * .55, 2)) / h;
        final (abre, cai) = (longe.clamp(0, 1) * .8, entre(0, 1));
        // Junta com a vizinha do mesmo tom, para desenhar menos.
        if (_flores.isNotEmpty) {
          final (ux, uy, ul, ut, ua, uc) = _flores.last;
          if (uy == l * _lado && ut == tom && ux + ul == c * _lado && ul < 6) {
            _flores.last = (ux, uy, ul + _lado, ut, ua, uc);
            continue;
          }
        }
        _flores.add((c * _lado, l * _lado, _lado, tom, abre, cai));
      }
    }
  }

  /// As pétalas vão todas embora de uma vez.
  bool despida = false;
  double _sai = 0;

  @override
  void passar(double dt, Efeitos fx) {
    if (despida) {
      if (_sai == 0) {
        for (final (ax, ay, r) in _copas) {
          fx.petalas(
            x + ax * altura,
            y - ay * altura,
            16,
            cor,
            largura: r * altura,
            forca: 130,
          );
        }
      }
      _sai += dt;
    } else if (idade > .5 && _sorte.nextDouble() < dt * 26) {
      final (ax, ay, r) = algum(_copas);
      fx.petalas(x + ax * altura, y - ay * altura, 1, cor, largura: r * altura);
    }
  }

  @override
  void desenhar(Quadro q) {
    final v = min(1.0, (dura - idade) / .4), h = altura;
    final cresce = 1 - pow(1 - _limita(idade / .5), 3).toDouble();
    Ponto p(double a, double b) => (x + a * h * cresce, y - b * h * cresce);
    q.malha.opacidade = v;
    // Tronco torto e galhos
    for (final (tom, f) in const [(0, 1.0), (1, .62), (2, .24)]) {
      q.malha.poligono([
        p(-.13 * f, -.01),
        p(-.06 * f - .02, .22),
        p(-.05 * f + .03, .5),
        p(.03 + .05 * f, .5),
        p(.06 * f, .24),
        p(.14 * f, -.01),
      ], _tronco[tom]);
    }
    for (final (a0, b0, a1, b1, g) in const [
      (.02, .44, -.3, .64, 5), (-.3, .64, -.6, .62, 3), //
      (.04, .46, .3, .7, 5), (.3, .7, .58, .68, 3), (.03, .46, .04, .8, 4),
    ]) {
      q.malha
        ..linha(p(a0, b0), p(a1, b1), _tronco[0], g)
        ..linha(p(a0, b0), p(a1, b1), _tronco[1], g - 2);
    }
    final flor = _limita((idade - .3) / .55), queda = _sai / .4;
    final brisa = [
      for (var i = 0; i < 8; i++) (sin(idade * 1.7 + i * .8) * 1.3).round(),
    ];
    for (final (fx, fy, l, tom, abre, cai) in _flores) {
      if (abre > flor || cai < queda) continue;
      q.malha.retangulo(
        x + fx + brisa[-fy ~/ 12 % 8],
        y + fy,
        l,
        _lado,
        cor[tom],
      );
    }
    q.malha.opacidade = 1;
    q.luz(x, y - h * .75, h * .95, cor[1], .2 * v * flor * (1 - min(1, queda)));
  }
}

/// A lâmina girando como hélice, em volta de um ponto que anda.
class Roda extends Visual {
  Roda(this.onde, this.cor, {this.raio = 34, required double dura})
    : super(dura);

  final Ponto Function() onde;
  final Rampa cor;
  final double raio;

  @override
  void desenhar(Quadro q) {
    final (x, y) = onde();
    final v = min(1.0, min(k / .1, (1 - k) / .15)), giro = idade * 24;
    for (final volta in const [0.0, pi]) {
      for (final (fatia, tom) in const [(1.0, 1), (.7, 2), (.35, 3)]) {
        final fora = <Ponto>[], dentro = <Ponto>[];
        for (var i = 0; i <= 14; i++) {
          final u = i / 14, a = giro + volta - (1 - u) * 2.3 * fatia;
          final g = raio * .42 * fatia * u;
          fora.add((x + cos(a) * raio, y + sin(a) * raio));
          dentro.add((x + cos(a) * (raio - g), y + sin(a) * (raio - g)));
        }
        q.malha
          ..opacidade = .85 * v
          ..poligono([...fora, ...dentro.reversed], cor[tom]);
      }
    }
    q.malha
      ..anel((x, y), raio, raio, cor[2], 1)
      ..opacidade = 1;
    q.luz(x, y, raio * 1.5, cor[1], .35 * v);
  }
}

/// Coluna de vento que gira e afunila perto do chão.
class Redemoinho extends Visual {
  Redemoinho(this.x, this.y, this.cor, {this.altura = 96, double dura = 1})
    : super(dura);

  final double x, y, altura;
  final Rampa cor;

  @override
  void passar(double dt, Efeitos fx) {
    if (k > .8) return;
    final a = entre(0, _volta), h = entre(0, .9);
    fx.particula(
      Particula(
        x + cos(a) * (8 + 26 * h),
        y - h * altura,
        vx: -sin(a) * 90,
        vy: -entre(40, 110),
        freio: .6,
        dura: entre(.4, .8),
        tamanho: algum(const [1, 2, 2]),
        cores: algum(const [
          [0xb8d070, 0x82b856, 0x528a3e],
          [0xfff4d0, 0xe2d0a0, 0xb39a73],
        ]),
      ),
    );
  }

  @override
  void desenhar(Quadro q) {
    final v = min(1.0, min(k / .15, (1 - k) / .25));
    q.malha.opacidade = .8 * v;
    for (var i = 0; i < 13; i++) {
      final h = i / 12, raio = 7 + 30 * pow(h, 1.4);
      final cx = x + sin(idade * 7 + h * 4) * 5 * h;
      final comeca = idade * (17 - h * 6) + i * 1.3;
      for (var j = 0; j < 16; j++) {
        final a = comeca + j * .2, s = sin(a);
        q.malha.retangulo(
          cx + cos(a) * raio,
          y - h * altura + s * raio * .24,
          j > 11 ? 3 : 2,
          j > 8 ? 2 : 1,
          cor[s < 0
              ? 1
              : j > 10
              ? 3
              : 2],
        );
      }
    }
    q.malha.opacidade = 1;
    q.luz(x, y - altura * .4, 44, cor[1], .25 * v);
  }
}

/// Alma arrancada do monstro, que voa até o herói.
class Alma extends Visual {
  Alma(this.de, this.para, this.cor, {double dura = .9, this.curva = 0})
    : super(dura);

  final Ponto de;
  final Ponto Function() para;
  final Rampa cor;
  final double curva;

  static const _rosto = ['.###.', '#####', '#.#.#', '#####', '.#.#.'];

  Ponto _em(double k) {
    final u = k * k * (3 - 2 * k);
    final (x, y) = para();
    return (_mistura(de.$1, x, u), _mistura(de.$2, y, u) + sin(k * pi) * curva);
  }

  @override
  void desenhar(Quadro q) {
    for (var i = 7; i > 0; i--) {
      final (x, y) = _em(max(0, k - i * .035));
      final r = 3.4 - i * .4;
      q.malha
        ..opacidade = .75 - i * .08
        ..anel((x, y + sin(idade * 16 + i) * 1.2), r, r, cor[i > 4 ? 0 : 1]);
    }
    final (x, y) = _em(k);
    q.malha
      ..opacidade = 1
      ..anel((x, y), 4, 4, cor[1]);
    for (final (l, linha) in _rosto.indexed) {
      for (var c = 0; c < linha.length; c++) {
        q.malha.retangulo(
          x - 2 + c,
          y - 2 + l,
          1,
          1,
          linha[c] == '#' ? cor[3] : 0x14081f,
        );
      }
    }
    q.luz(x, y, 15, cor[1], .6);
  }
}

/// Mandíbula de sombra que se fecha sobre o monstro.
class Mandibula extends Visual {
  Mandibula(
    this.x,
    this.y,
    this.cor, {
    this.largura = 40,
    this.olhos = true,
    double dura = .8,
  }) : super(dura);

  /// Quando os dentes se encontram.
  static const fecha = .45;

  final double x, y, largura;
  final Rampa cor;
  final bool olhos;

  @override
  void desenhar(Quadro q) {
    final abre = k < fecha ? pow(1 - k / fecha, 2.2) * 58 + 1 : 1.0;
    q.malha.opacidade = min(1, (1 - k) / .3);
    for (final s in const [-1.0, 1.0]) {
      final base = y + s * abre;
      final l = largura;
      q.malha
        ..poligono([
          (x - l, base),
          (x - l * .9, base + s * 16),
          (x - l * .4, base + s * 26),
          (x + l * .4, base + s * 26),
          (x + l * .9, base + s * 16),
          (x + l, base),
        ], cor[0])
        ..poligono([
          (x - l * .86, base + s * 3),
          (x - l * .7, base + s * 13),
          (x - l * .3, base + s * 21),
          (x + l * .3, base + s * 21),
          (x + l * .7, base + s * 13),
          (x + l * .86, base + s * 3),
        ], cor[0] ~/ 2 & 0x7f7f7f);
      const dentes = 7;
      for (var i = 0; i < dentes; i++) {
        final c = x - l + (i + .5) * 2 * l / dentes, g = l / dentes;
        final alto = i.isEven ? 13.0 : 9.0;
        q.malha
          ..poligono([
            (c - g, base + s * 2),
            (c, base - s * alto),
            (c + g, base + s * 2),
          ], cor[2])
          ..poligono([
            (c - g * .6, base + s * 2),
            (c, base - s * alto * .8),
            (c, base + s * 2),
          ], cor[3]);
      }
    }
    // Olhos acesos acima da boca
    for (final s in olhos ? const [-1.0, 1.0] : const <double>[]) {
      final ex = x + s * largura * .42, ey = y - abre - 14;
      q.malha.poligono([
        (ex - 6 * s, ey + 2),
        (ex + 7 * s, ey - 5),
        (ex + 3 * s, ey + 3),
      ], cor[3]);
      q.luz(ex, ey, 14, cor[2], .8);
    }
    q.luz(x, y, largura * 1.4, cor[1], .5 * (1 - k));
  }
}

// ------------------------------------------------------------------ projéteis

enum FormaDoTiro { flecha, orbe, estilhaco, espinho }

/// Algo que voa de [de] até [ate] e avisa quando chega.
class Tiro extends Visual {
  Tiro(
    this.de,
    this.ate,
    this.cor, {
    this.forma = FormaDoTiro.flecha,
    this.tamanho = 1,
    this.arco = 0,
    this.aoChegar,
    required double dura,
  }) : super(dura);

  final Ponto de, ate;
  final Rampa cor;
  final FormaDoTiro forma;
  final double tamanho;

  /// Quanto a trajetória sobe no meio.
  final double arco;
  final void Function()? aoChegar;

  Ponto _em(double k) => (
    _mistura(de.$1, ate.$1, k),
    _mistura(de.$2, ate.$2, k) - sin(k * pi) * arco,
  );

  @override
  void passar(double dt, Efeitos fx) {
    if (idade + dt >= dura) {
      aoChegar?.call();
    } else if (cor[1] != 0x9fb2c8 && _sorte.nextDouble() < .7) {
      final (x, y) = _em(k);
      fx.particula(
        Particula(
          x + entre(-3, 3) * tamanho,
          y + entre(-3, 3) * tamanho,
          vx: entre(-20, 20),
          vy: entre(-20, 20),
          dura: entre(.15, .4),
          tamanho: algum(const [1, 2]),
          cores: [cor[3], cor[2], cor[1]],
        ),
      );
    }
  }

  @override
  void desenhar(Quadro q) {
    final (x, y) = _em(k);
    final (px, py) = _em(max(0, k - .04));
    final a = k == 0
        ? atan2(ate.$2 - de.$2, ate.$1 - de.$1)
        : atan2(y - py, x - px);
    final t = tamanho;
    Ponto p(double d, double l) => (
      x + cos(a) * d * t - sin(a) * l * t,
      y + sin(a) * d * t + cos(a) * l * t,
    );
    switch (forma) {
      case FormaDoTiro.flecha || FormaDoTiro.espinho:
        final haste = forma == FormaDoTiro.flecha ? 0xe2d0a0 : cor[1];
        q.malha
          ..opacidade = .55
          ..poligono([p(-34, 0), p(-8, -1.6), p(-8, 1.6)], cor[2])
          ..opacidade = 1
          ..linha(p(-13, 0), p(0, 0), haste, t > 1.4 ? 2 : 1)
          ..poligono([p(6, 0), p(-1, -2.6), p(1, 0), p(-1, 2.6)], cor[2])
          ..poligono([p(6, 0), p(0, -1), p(0, 1)], cor[3])
          ..linha(p(-13, 0), p(-16, -2), cor[1])
          ..linha(p(-13, 0), p(-16, 2), cor[1]);
      case FormaDoTiro.orbe:
        q.malha
          ..poligono([p(-22, sin(idade * 40) * 2), p(0, -4), p(0, 4)], cor[1])
          ..poligono([p(-13, 0), p(0, -2.6), p(0, 2.6)], cor[2])
          ..anel((x, y), 5.4 * t, 5.4 * t, cor[1])
          ..anel((x, y), 4 * t, 4 * t, cor[2])
          ..anel((x - t, y - t), 2.2 * t, 2.2 * t, cor[3]);
      case FormaDoTiro.estilhaco:
        q.malha
          ..poligono([p(12, 0), p(-2, -3.4), p(-9, 0), p(-2, 3.4)], cor[1])
          ..poligono([p(12, 0), p(-2, -3.4), p(-9, 0)], cor[2])
          ..linha(p(-7, -.4), p(9, -.4), cor[3]);
    }
    q.luz(x, y, 15 * t, cor[1], .6);
  }
}

/// Uma arma enorme e transparente, feita só de luz.
class ArmaEspectral extends Visual {
  ArmaEspectral(
    this.imagem,
    this.onde,
    this.cor, {
    this.escala = 3,
    required double dura,
  }) : super(dura);

  final Image imagem;

  /// Centro e giro em graus, conforme a vida passa de 0 a 1.
  final (Ponto, double) Function(double k) onde;
  final Rampa cor;
  final double escala;

  @override
  void desenhar(Quadro q) {
    final ((x, y), _) = onde(k);
    q.luz(x, y, 22 * escala, cor[1], .5);
  }

  /// Vai por cima da malha, por ser uma imagem.
  void pintar(Canvas canvas) {
    final ((x, y), giro) = onde(k);
    final v = min(1.0, min(k / .15, (1 - k) / .15));
    canvas
      ..save()
      ..translate(x.roundToDouble(), y.roundToDouble())
      ..rotate(giro * pi / 180)
      ..scale(escala)
      ..translate(-imagem.width / 2, -imagem.height / 2)
      ..drawImage(
        imagem,
        Offset.zero,
        Paint()
          ..filterQuality = FilterQuality.none
          ..color = Color.fromRGBO(0, 0, 0, v * .92)
          ..colorFilter = ColorFilter.mode(
            Color(cor[2] | 0xFF000000).withValues(alpha: .45),
            BlendMode.srcATop,
          ),
      )
      ..restore();
  }
}

/// Repete [faz] a cada tantos segundos.
class Emissor extends Visual {
  Emissor(super.dura, this.cada, this.faz, {this.vezes});

  final double cada;
  final void Function(int i) faz;
  final int? vezes;
  int _feitos = 0;

  @override
  void passar(double dt, Efeitos fx) {
    while (_feitos * cada <= idade && (vezes == null || _feitos < vezes!)) {
      faz(_feitos++);
    }
  }

  @override
  void desenhar(Quadro q) {}
}
