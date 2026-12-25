import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/components.dart';

import 'ataques.dart';
import 'atividades.dart';
import 'avatar.dart';
import 'avatar_arte.dart';
import 'cena.dart';
import 'efeitos.dart';
import 'equipamento.dart';
import 'especiais.dart';
import 'folha.dart';
import 'letreiros.dart';
import 'luta.dart';
import 'lutador.dart';
import 'poses.dart';
import 'som.dart';

/// Cenário e lutadores. As coreografias dos golpes estão em ataques.dart e
/// especiais.dart, e usam o que é público aqui.
class Arena extends Cena {
  Arena({required super.alturaPainel, required this._avatar})
    : super(centroX: 160, chaoY: 353, folga: 26);

  Avatar _avatar;
  Avatar get avatar => _avatar;
  Arma get arma => _avatar.equipamento.arma;

  /// Quem ataca de longe mantém distância do monstro.
  double get casaDoHeroi => arma.tipo.alcance ? 104 : 118;
  double get casaDoMonstro => arma.tipo.alcance ? 212 : 202;

  late Lutador heroi;

  /// Só vale durante uma luta.
  late Lutador monstro;
  late Monstro tipo;

  late final fx = Efeitos(chaoY);
  late final _veu = Veu();
  late final Fundo _fundo;
  late Image _folhaDoHeroi;
  Image get folhaDoHeroi => _folhaDoHeroi;

  int _trocas = 0;
  final _esperas = <({double fim, Completer<void> pronto})>[];
  final _animacoes = <_Animacao>[];
  double _proximoTreino = 4;
  bool _lutando = false;

  /// Conta as lutas: o descanso de uma não atrapalha a seguinte.
  int _lutas = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await world.add(
      _fundo = Fundo(
        await images.load('cenario.png'),
        ceuSemLua: (
          await images.load('ceu_sem_lua.png'),
          const Offset(178, 167),
        ),
      ),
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
          paint: Cena.pixelado,
        ),
      );
    }
    await world.addAll([
      _veu,
      CamadaDeEfeitos(fx, atras: true, priority: 3),
      CamadaDeEfeitos(fx, atras: false, priority: 8),
    ]);
    heroi = await _criarHeroi(_avatar);
    await world.add(heroi);
  }

  Future<Lutador> _criarHeroi(Avatar v) async {
    final folha = await folhaDaLuta(v);
    _folhaDoHeroi = folha;
    return Lutador(
      folha: folha,
      quadro: Vector2(larguraDaLuta.toDouble(), alturaDaLuta.toDouble()),
      pe: Offset(peNaLuta.$1, peNaLuta.$2),
      alturaBarra: alturaNaLuta(v),
      poses: const {
        Pose.parado: (de: 0, ate: 3, tempo: .2, repete: true),
        Pose.correndo: (de: 4, ate: 9, tempo: .08, repete: true),
        Pose.atacando: (de: 10, ate: 15, tempo: .08, repete: false),
        Pose.ferido: (de: 16, ate: 17, tempo: .14, repete: false),
        Pose.vitoria: (de: 18, ate: 19, tempo: .3, repete: true),
      },
      onde: Vector2(centroX - 6, chaoY),
    );
  }

  /// Os quadros dos golpes só são desenhados quando alguém vai lutar.
  Future<void> _aprenderGolpes(Lutador quem, Avatar v) async {
    final gestos = v.equipamento.arma.tipo.gestos;
    if (quem.sabe(gestos.first)) return;
    quem.juntar(await folhaDosGestos(v, gestos), {
      for (final (i, g) in gestos.indexed)
        g: (
          de: i * quadrosPorLinha,
          ate: i * quadrosPorLinha + g.quadros - 1,
          tempo: g.tempo,
          repete: g.repete,
        ),
    }, colunas: quadrosPorLinha);
  }

  /// Troca o herói em cena, na criação e na loja. Com [atacar], ele mostra o
  /// golpe da classe.
  Future<void> vestir(Avatar v, {bool atacar = false}) async {
    await loaded;
    final troca = ++_trocas;
    final novo = await _criarHeroi(v);
    // Só vale a última escolha, se a pessoa tocar em várias seguidas.
    if (troca != _trocas) return;
    _avatar = v;
    heroi.removeFromParent();
    heroi = novo;
    fx.limpar();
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
    for (final a in _animacoes.toList()) {
      final k = min(1.0, (tempo - a.inicio) / a.dura);
      a.passo(k);
      if (k == 1) {
        _animacoes.remove(a);
        a.pronto.complete();
      }
    }
    if (!_lutando && isLoaded && tempo > _proximoTreino) {
      _proximoTreino = tempo + 5 + sorte.nextDouble() * 4;
      unawaited(_treinar());
    }
  }

  Future<void> _treinar() async {
    final quem = heroi;
    await _aprenderGolpes(quem, _avatar);
    if (quem == heroi && !_lutando) await Ataques(this).treinar();
  }

  // ------------------------------------------------ o que as coreografias usam

  Future<void> espera(double segundos) {
    final pronto = Completer<void>();
    _esperas.add((fim: tempo + segundos, pronto: pronto));
    return pronto.future;
  }

  /// Chama [passo] a cada quadro, de 0 a 1, durante [segundos].
  Future<void> anima(double segundos, void Function(double k) passo) {
    final a = _Animacao(tempo, max(.001, segundos), passo);
    _animacoes.add(a);
    return a.pronto.future;
  }

  /// O fundo escurece até [quanto], de 0 a 1. Os lutadores continuam claros.
  void escurecer(double quanto, [int cor = 0x07050f]) => _veu
    ..alvo = quanto
    ..cor = cor;

  /// Tira a lua do cenário, para o céu não ficar com duas.
  set semLua(bool v) => _fundo.semLua = v;

  void clarao(double quanto, [int cor = 0xfff4d0]) =>
      _veu.piscar(calma ? quanto * .25 : quanto, cor);

  void tremer(double segundos, [double forca = 1]) {
    tremor = max(tremor, segundos);
    forcaDoTremor = max(forcaDoTremor, forca);
  }

  void numero(
    String texto,
    double x,
    double y,
    int cor, {
    double tamanho = 16,
    bool fixo = false,
  }) => world.add(
    Numero(texto, Vector2(x, y), Color(cor | 0xFF000000), tamanho, fixo: fixo),
  );

  /// A faixa com o rosto do herói e o nome do golpe.
  Future<void> anunciar(String nome, Rampa cor, double segundos) async {
    camera.viewport.add(
      Faixa(
        nome: nome,
        cor: cor,
        dura: segundos,
        rosto: _folhaDoHeroi,
        alturaDoRosto: alturaDoRosto(_avatar),
        largura: size.x,
        meio: alturaBarra + (size.y - alturaPainel - alturaBarra) * .3,
        pixel: pontosPorPixel,
      ),
    );
    await espera(segundos);
  }

  // ---------------------------------------------------------------------- luta

  /// Reproduz a luta e termina quando o monstro cai.
  Future<void> lutar(Luta luta, Monstro tipo) async {
    await loaded;
    _lutando = true;
    _lutas++;
    this.tipo = tipo;
    heroi.irPara(centroX - 6, .1, Pose.parado);
    final folha = (await loadSprite(tipo.arquivo)).image;
    monstro = Lutador(
      folha: folha,
      quadro: Vector2(128, 92),
      pe: const Offset(62, 91),
      alturaBarra: tipo.altura,
      poses: const {
        Pose.parado: (de: 0, ate: 3, tempo: .22, repete: true),
        Pose.correndo: (de: 4, ate: 9, tempo: .11, repete: true),
        Pose.atacando: (de: 10, ate: 15, tempo: .1, repete: false),
        Pose.ferido: (de: 16, ate: 17, tempo: .14, repete: false),
        Pose.caindo: (de: 18, ate: 22, tempo: .14, repete: false),
      },
      onde: Vector2(bordaDireita + 50, chaoY),
    );
    await world.add(monstro);
    final golpes = _aprenderGolpes(heroi, _avatar);
    final (voz, tom) = _vozes[tipo]!;

    monstro.irPara(casaDoMonstro, 1.3, Pose.correndo);
    await espera(.5);
    // Recua de frente para o monstro.
    heroi.irPara(casaDoHeroi, .6, Pose.parado);
    Som.jogo.tocar(voz, velocidade: tom);
    await espera(.9);
    await golpes;
    heroi.mostrarVida(luta.vidaHeroi);
    monstro.mostrarVida(luta.vidaMonstro);
    await espera(.35);

    final ataques = Ataques(this);
    // Quem tem mais destreza também se mexe mais depressa.
    final agilidade = (1 + (luta.velocidade - 100) / 200).clamp(.85, 1.5);
    for (final g in luta.golpes) {
      if (g.virada || g.extra) {
        numero(
          g.virada ? 'Última força!' : 'Golpe extra!',
          // Longe da borda, que some quando a câmera se aproxima do monstro.
          max(heroi.position.x, vista.left + 66),
          chaoY - heroi.alturaBarra - 12,
          g.virada ? 0xffdf83 : 0x8ccb7a,
          tamanho: g.virada ? 20 : 16,
          fixo: true,
        );
        if (g.virada) {
          Som.jogo.tocar(Efeito.carga, volume: .7);
          heroi.piscar(const Color(0xFFFFDF83), .3);
          await espera(.5);
        }
      }
      if (g.condicao != null) {
        await ataques.condicao(g);
      } else if (!g.doHeroi) {
        await ataques.doMonstro(g);
      } else if (g.especial) {
        await Especial(this, g).executar();
      } else {
        ritmo = agilidade;
        await ataques.doHeroi(g);
        ritmo = 1;
      }
      if (g.vidaRestante == 0) break;
      await espera(.2);
    }

    heroi.esconderVida();
    Som.jogo.tocar(voz, volume: .8, velocidade: tom * .75);
    await _desfazer(folha);
    heroi.pose(Pose.vitoria);
    Som.jogo.tocar(Efeito.vitoria, volume: .8);
    await espera(.6);
    unawaited(_descansar());
  }

  /// O monstro cai e se desfaz nos próprios pixels, que sobem como experiência.
  Future<void> _desfazer(Image folha) async {
    monstro
      ..esconderVida()
      ..congelado = false
      ..treme = 0
      ..tinta = null
      ..position.y = chaoY
      ..pose(Pose.caindo);
    fx.marcas.clear();
    Som.jogo.tocar(Efeito.queda);
    fx.poeira(monstro.position.x, 14);
    final dados = await folha.toByteData(format: ImageByteFormat.rawRgba);
    await espera(.62);
    if (dados != null) _pixelsDoMonstro(dados, folha.width);
    monstro.removeFromParent();
    Som.jogo.tocar(Efeito.fantasma, volume: .5, velocidade: 1.5);
    await espera(.45);
  }

  void _pixelsDoMonstro(ByteData dados, int largura) {
    const quadro = 22, passo = 2;
    final alto = vista.top + 12;
    for (var y = 0; y < 92; y += passo) {
      for (var x = 0; x < 128; x += passo) {
        final i = (y * largura + quadro * 128 + x) * 4;
        if (dados.getUint8(i + 3) == 0) continue;
        final cor =
            dados.getUint8(i) << 16 |
            dados.getUint8(i + 1) << 8 |
            dados.getUint8(i + 2);
        final sobe = sorte.nextDouble() < .35;
        final px = monstro.position.x + x - 62, py = chaoY + y - 91;
        fx.particula(
          Particula(
            px,
            py,
            vx: entre(-34, 34),
            vy: -entre(4, 60),
            peso: sobe ? -10 : 120,
            freio: 1.6,
            dura: sobe ? entre(.8, 1.4) : entre(.4, 1),
            tamanho: 2,
            cores: sobe ? [cor, 0xffdf83, 0xfff4d0] : [cor],
            quica: !sobe,
            alvo: sobe ? () => (vista.center.dx, alto) : null,
            espera: entre(.2, .5),
            curva: entre(-26, 26),
          ),
        );
      }
    }
  }

  Future<void> _descansar() async {
    final luta = _lutas;
    await espera(1.6);
    if (luta != _lutas) return;
    heroi.irPara(centroX - 6, .6, Pose.correndo);
    await espera(.6);
    if (luta != _lutas) return;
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
}

class _Animacao {
  _Animacao(this.inicio, this.dura, this.passo);
  final double inicio, dura;
  final void Function(double k) passo;
  final pronto = Completer<void>();
}
