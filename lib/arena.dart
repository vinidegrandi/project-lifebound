import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/painting.dart' show TextStyle, Shadow;

import 'arte_itens.dart';
import 'atividades.dart';
import 'avatar.dart';
import 'avatar_arte.dart';
import 'cena.dart';
import 'equipamento.dart';
import 'folha.dart';
import 'luta.dart';
import 'som.dart';

enum Pose { parado, correndo, atacando, ferido, vitoria, caindo }

typedef Quadros = ({int de, int ate, double tempo, bool repete});

/// Cenário e lutadores.
class Arena extends Cena {
  Arena({required super.alturaPainel, required this._avatar})
    : super(centroX: 160, chaoY: 353, folga: 26);

  Avatar _avatar;

  Arma get _arma => _avatar.equipamento.arma;

  /// Quem ataca de longe mantém distância do monstro.
  double get _heroiX => _arma.tipo.alcance ? 110 : 121;
  double get _monstroX => _arma.tipo.alcance ? 210 : 199;

  /// Quanto o monstro para antes do herói, para golpear.
  static const _braco = 48.0;

  /// Segundos por quadro do ataque. O golpe acerta no começo do terceiro.
  double get _ritmo => _arma.tipo.alcance ? .11 : .08;

  late Lutador _heroi;
  int _trocas = 0;
  final _esperas = <({double fim, Completer<void> pronto})>[];
  double _proximoTreino = 5;
  bool _lutando = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await world.add(Fundo(await images.load('cenario.png')));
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
          paint: Cena.pixelado,
        ),
      );
    }
    _heroi = await _criarHeroi(_avatar);
    await world.add(_heroi);
  }

  Future<Lutador> _criarHeroi(Avatar v) async => Lutador(
    folha: await folhaDaLuta(v),
    quadro: Vector2(larguraDaLuta.toDouble(), alturaDaLuta.toDouble()),
    pe: Offset(peNaLuta.$1, peNaLuta.$2),
    alturaBarra: alturaNaLuta(v),
    poses: {
      Pose.parado: (de: 0, ate: 3, tempo: .2, repete: true),
      Pose.correndo: (de: 4, ate: 9, tempo: .08, repete: true),
      Pose.atacando: (de: 10, ate: 15, tempo: _ritmo, repete: false),
      Pose.ferido: (de: 16, ate: 17, tempo: .14, repete: false),
      Pose.vitoria: (de: 18, ate: 19, tempo: .3, repete: true),
    },
  )..position = Vector2(centroX - 6, chaoY);

  /// Troca o herói em cena, na tela de criação. Com [atacar], ele mostra o
  /// golpe da classe.
  Future<void> vestir(Avatar v, {bool atacar = false}) async {
    await loaded;
    final troca = ++_trocas;
    _avatar = v;
    final novo = await _criarHeroi(v);
    // Só vale a última escolha, se a pessoa tocar em várias seguidas.
    if (troca != _trocas) {
      return;
    }
    _heroi.removeFromParent();
    _heroi = novo;
    await world.add(novo);
    if (atacar) _proximoTreino = tempo + .3;
  }

  @override
  void update(double dt) {
    super.update(dt);
    for (final e in _esperas.where((e) => e.fim <= tempo).toList()) {
      _esperas.remove(e);
      e.pronto.complete();
    }
    if (!_lutando && isLoaded && tempo > _proximoTreino) {
      _proximoTreino = tempo + 5 + sorte.nextDouble() * 4;
      unawaited(_treinar());
    }
  }

  Future<void> _treinar() async {
    final quem = _heroi..pose(Pose.atacando, depois: Pose.parado);
    if (!_arma.tipo.alcance) return;
    await _espera(_ritmo * 2);
    if (quem == _heroi && !_lutando) await _disparar(bordaDireita + 20);
  }

  /// Solta a flecha ou a magia e termina quando ela chega a [ate].
  Future<void> _disparar(double ate) async {
    final (dx, dy) = saidaDoProjetil(_avatar);
    final magia = _arma.tipo == TipoDeArma.cajado;
    final projetil = _Projetil(
      await folhaDoProjetil(_avatar),
      _heroi.position + Vector2(dx, dy),
      ate: ate,
      velocidade: magia ? 230 : 330,
    );
    Som.jogo.tocar(
      magia ? Efeito.fantasma : Efeito.golpe,
      volume: magia ? .3 : .6,
      velocidade: magia ? 2 : 1.6,
    );
    await world.add(projetil);
    await _espera(projetil.duracao);
  }

  Future<void> _espera(double segundos) {
    final pronto = Completer<void>();
    _esperas.add((fim: tempo + segundos, pronto: pronto));
    return pronto.future;
  }

  /// Reproduz a luta e termina quando o monstro cai.
  Future<void> lutar(Luta luta, Monstro tipo) async {
    await loaded;
    _lutando = true;
    _heroi.irPara(centroX - 6, .1, Pose.parado);
    final monstro = Lutador(
      folha: (await loadSprite(tipo.arquivo)).image,
      quadro: Vector2(128, 92),
      pe: const Offset(62, 91),
      alturaBarra: tipo.altura,
      poses: const {
        Pose.parado: (de: 0, ate: 3, tempo: .22, repete: true),
        Pose.correndo: (de: 4, ate: 9, tempo: .11, repete: true),
        Pose.atacando: (de: 10, ate: 15, tempo: .1, repete: false),
        Pose.ferido: (de: 16, ate: 17, tempo: .14, repete: false),
        Pose.caindo: (de: 18, ate: 22, tempo: .16, repete: false),
      },
    )..position = Vector2(bordaDireita + 50, chaoY);
    await world.add(monstro);
    final (voz, tom) = _vozes[tipo]!;

    monstro.irPara(_monstroX, 1.3, Pose.correndo);
    await _espera(.5);
    // Recua de frente para o monstro.
    _heroi.irPara(_heroiX, .6, Pose.parado);
    Som.jogo.tocar(voz, velocidade: tom);
    await _espera(.9);
    _heroi.mostrarVida(luta.vidaHeroi);
    monstro.mostrarVida(luta.vidaMonstro);
    await _espera(.35);

    for (final g in luta.golpes) {
      if (g.condicao != null) {
        _efeitoDaArma(monstro, g);
        if (g.vidaRestante == 0) {
          Som.jogo.tocar(voz, volume: .8, velocidade: tom * .75);
          await _espera(.32);
          break;
        }
        await _espera(.42);
        continue;
      }
      final quem = g.doHeroi ? _heroi : monstro;
      final alvo = g.doHeroi ? monstro : _heroi;
      final casa = g.doHeroi ? _heroiX : _monstroX;
      if (g.doHeroi && _arma.tipo.alcance) {
        quem.pose(Pose.atacando);
        await _espera(_ritmo * 2);
        await _disparar(_monstroX - 14);
      } else {
        quem.irPara(
          g.doHeroi ? _heroiX + 34 : _heroiX + _braco,
          g.doHeroi ? .16 : (_monstroX - _heroiX - _braco) / 190,
          Pose.correndo,
        );
        await _espera(.16);
        while (quem.andando) {
          await _espera(.02);
        }
        quem.pose(Pose.atacando);
        Som.jogo.tocar(
          Efeito.golpe,
          volume: .6,
          velocidade: !g.doHeroi
              ? .7
              : _arma.tipo == TipoDeArma.machado
              ? .8
              : 1,
        );
        await _espera(g.doHeroi ? .17 : .22);
      }
      _acertar(alvo, g);
      if (g.vidaRestante == 0) {
        Som.jogo.tocar(voz, volume: .8, velocidade: tom * .75);
      }
      await _espera(.32);
      if (quem.position.x != casa) quem.irPara(casa, .22, Pose.parado);
      if (g.vidaRestante == 0) break;
      await _espera(.34);
    }

    _heroi.esconderVida();
    await _espera(.35);
    _heroi.pose(Pose.vitoria);
    Som.jogo.tocar(Efeito.vitoria, volume: .8);
    await _espera(.6);
    monstro.removeFromParent();
    unawaited(_descansar());
  }

  Future<void> _descansar() async {
    await _espera(1.6);
    _heroi.irPara(centroX - 6, .6, Pose.correndo);
    await _espera(.6);
    _proximoTreino = tempo + 4;
    _lutando = false;
  }

  /// Som que cada monstro faz ao chegar e ao cair, e em que velocidade.
  static const _vozes = {
    Monstro.brutamontes: (Efeito.rugido, .9),
    Monstro.papelada: (Efeito.papel, .8),
    Monstro.tijolos: (Efeito.rugido, .7),
    Monstro.bota: (Efeito.pancada, .7),
    Monstro.porta: (Efeito.madeira, .6),
    Monstro.louca: (Efeito.corteForte, 1.3),
    Monstro.bola: (Efeito.rugido, 1.3),
    Monstro.grimorio: (Efeito.papel, .6),
    Monstro.lesma: (Efeito.gosma, .8),
    Monstro.sofa: (Efeito.madeira, .8),
    Monstro.hamburguer: (Efeito.mastigar, .8),
    Monstro.insonia: (Efeito.fantasma, 1.2),
  };

  void _acertar(Lutador alvo, Golpe g) {
    // Varia um pouco o tom, para golpes seguidos não soarem iguais.
    final tom = .92 + sorte.nextDouble() * .16;
    Som.jogo.tocar(
      g.doHeroi ? Efeito.corte : Efeito.pancada,
      volume: .8,
      velocidade: tom,
    );
    if (g.critico) {
      Som.jogo.tocar(Efeito.corteForte, volume: .5, velocidade: tom);
    }
    if (g.vidaRestante == 0) Som.jogo.tocar(Efeito.queda);
    alvo.vida = g.vidaRestante;
    alvo.piscar();
    if (g.vidaRestante == 0) {
      alvo.esconderVida();
      alvo.pose(Pose.caindo);
    } else {
      alvo.pose(Pose.ferido, depois: Pose.parado);
    }
    tremor = g.critico || g.vidaRestante == 0 ? .28 : .12;
    final centro = alvo.position + Vector2(g.doHeroi ? -10 : 6, -34);
    final brilho = brilhoDaArma(_arma);
    final (
      clara,
      escura,
    ) = g.doHeroi && (_arma.tipo == TipoDeArma.cajado || _arma.condicao != null)
        ? (Color(0xFF000000 | brilho[3]), Color(0xFF000000 | brilho[1]))
        : (const Color(0xFFFFDF83), const Color(0xFFF58A3C));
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
    _faiscas(centro, g.critico ? 16 : 9, clara, escura);
  }

  /// Veneno, fogo, gelo e os outros, logo depois do golpe.
  void _efeitoDaArma(Lutador monstro, Golpe g) {
    final condicao = g.condicao!;
    final cor = rampaDaCondicao(condicao);
    Som.jogo.tocar(
      switch (condicao) {
        Condicao.veneno => Efeito.gosma,
        Condicao.sangramento => Efeito.corte,
        Condicao.fogo => Efeito.graveto,
        Condicao.gelo => Efeito.corteForte,
        Condicao.raio || Condicao.dreno => Efeito.fantasma,
      },
      volume: .4,
      velocidade: condicao == Condicao.gelo ? 1.8 : 1.4,
    );
    monstro.vida = g.vidaRestante;
    final centro = monstro.position + Vector2(-6, -30);
    world.add(
      _Numero(
        condicao == Condicao.gelo ? 'Congelado!' : '${g.dano}',
        centro + Vector2(8, -14),
        Color(0xFF000000 | cor[2]),
        16,
      ),
    );
    _faiscas(
      centro,
      12,
      Color(0xFF000000 | cor[2]),
      Color(0xFF000000 | cor[1]),
    );
    if (g.cura > 0) {
      _heroi.vida += g.cura;
      world.add(
        _Numero(
          '+${g.cura}',
          _heroi.position + Vector2(0, -44),
          Color(0xFF000000 | cor[2]),
          16,
        ),
      );
    }
    monstro.piscar(Color(0xFF000000 | cor[2]));
    if (g.vidaRestante == 0) {
      Som.jogo.tocar(Efeito.queda);
      monstro.esconderVida();
      monstro.pose(Pose.caindo);
    }
  }

  void _faiscas(Vector2 centro, int quantas, Color clara, Color escura) {
    for (var i = 0; i < quantas; i++) {
      final angulo = -pi / 2 + (sorte.nextDouble() - .5) * 2.6;
      final forca = 40 + sorte.nextDouble() * 70;
      world.add(
        _Faisca(
          centro.clone(),
          Vector2(cos(angulo), sin(angulo)) * forca,
          i.isEven ? clara : escura,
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
  var _pinturaDoBrilho = Paint();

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

  bool get andando => _destino != null;

  void piscar([Color cor = const Color(0xFFFFF4D0)]) {
    _brilho = .09;
    _pinturaDoBrilho = Paint()
      ..filterQuality = FilterQuality.none
      ..colorFilter = ColorFilter.mode(cor, BlendMode.srcATop);
  }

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
      overridePaint: _brilho > 0 ? _pinturaDoBrilho : _pintura,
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

class _Projetil extends SpriteAnimationComponent {
  _Projetil(
    Image folha,
    Vector2 onde, {
    required this.ate,
    required this.velocidade,
  }) : duracao = max(0, (ate - onde.x) / velocidade),
       super.fromFrameData(
         folha,
         SpriteAnimationData.sequenced(
           amount: 2,
           stepTime: .07,
           textureSize: Vector2(
             larguraDoProjetil.toDouble(),
             alturaDoProjetil.toDouble(),
           ),
         ),
         position: onde,
         anchor: Anchor.center,
         priority: 8,
         paint: Cena.pixelado,
       );

  final double ate;
  final double velocidade;
  final double duracao;

  @override
  void update(double dt) {
    super.update(dt);
    position.x += velocidade * dt;
    if (position.x >= ate) removeFromParent();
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
