import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/components.dart';

import 'arte_bosses.dart';
import 'ataques.dart';
import 'atividades.dart';
import 'avatar.dart';
import 'avatar_arte.dart';
import 'boss.dart';
import 'cena.dart';
import 'efeitos.dart';
import 'equipamento.dart';
import 'especiais.dart';
import 'folha.dart';
import 'golpes_dos_bosses.dart';
import 'letreiros.dart';
import 'luta.dart';
import 'lutador.dart';
import 'poses.dart';
import 'som.dart';

/// Cenário e lutadores. As coreografias dos golpes estão em ataques.dart e
/// especiais.dart, e usam o que é público aqui.
class Arena extends Cena {
  Arena({
    required super.alturaPainel,
    required this._avatar,
    this.boss,
    this.bossEsperando = true,
    this.masmorra = false,
    this._funda = false,
  }) : super(
         centroX: 160,
         chaoY: 353,
         folga: 26,
         // O boss é enorme: a câmera se afasta para caber.
         larguraMinima: artesDosBosses[boss]?.vista ?? 170,
         ceuAMais: boss == null ? 0 : 75,
       );

  /// O da semana, quando a arena é a dele. Ele já está lá quando ela abre, se
  /// estiver [bossEsperando].
  final Boss? boss;
  final bool bossEsperando;
  late final arteDoBoss = artesDosBosses[boss];

  /// O salão das três portas, da expedição.
  final bool masmorra;

  /// Depois do chefe, o salão é frio, e o fogo das tochas, azul.
  bool _funda;
  final _tochas = <SpriteAnimationComponent>[];

  Avatar _avatar;
  Avatar get avatar => _avatar;
  Arma get arma => _avatar.equipamento.arma;

  /// Quem ataca de longe mantém distância do monstro.
  double get casaDoHeroi => switch ((boss, arma.tipo.alcance)) {
    (null, false) => 118,
    (null, true) => 104,
    (_, false) => 76,
    (_, true) => 66,
  };
  double get casaDoMonstro => boss != null
      ? 206
      : arma.tipo.alcance
      ? 212
      : 202;

  /// Do meio do corpo do monstro até onde os golpes acertam.
  double get frente => arteDoBoss?.frente ?? (tipo.grande ? 12 : 0);
  double get alturaDoMonstro => arteDoBoss?.altura ?? tipo.altura;
  double get larguraDoGelo =>
      arteDoBoss?.larguraDoGelo ?? (tipo.grande ? 36 : 24);

  (Efeito, double) get voz => _vozes[tipo]!;

  late Lutador heroi;

  /// Só vale durante uma luta.
  late Lutador monstro;
  late Monstro tipo;

  late final fx = Efeitos(chaoY);
  late final _veu = Veu();
  late Fundo _fundo;
  late Image _folhaDoMonstro;
  late Image _folhaDoHeroi;
  Image get folhaDoHeroi => _folhaDoHeroi;

  int _trocas = 0;
  final _esperas = <({double fim, Completer<void> pronto})>[];
  final _animacoes = <_Animacao>[];
  double _proximoTreino = 4;

  /// O tipo do dano do herói na luta, que muda a cor dos números.
  TipoDeDano causa = TipoDeDano.fisico;

  bool _lutando = false;

  /// Conta as lutas: o descanso de uma não atrapalha a seguinte.
  int _lutas = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await world.add(
      _fundo = masmorra
          ? await _salao()
          : Fundo(
              await images.load('cenario.png'),
              ceuSemLua: (
                await images.load('ceu_sem_lua.png'),
                const Offset(178, 167),
              ),
            ),
    );
    for (final (x, atraso)
        in masmorra
            ? const [(131.0, 0.0), (189.0, .27)]
            : const [(100.0, 0.0), (222.0, .27)]) {
      final chama = SpriteAnimation.fromFrameData(
        await images.load('tocha.png'),
        SpriteAnimationData.sequenced(
          amount: 4,
          stepTime: .12 + atraso * .1,
          textureSize: Vector2(20, 40),
        ),
      );
      final tocha = SpriteAnimationComponent(
        animation: chama,
        position: Vector2(x, masmorra ? 270 : 296),
        anchor: Anchor.topCenter,
        paint: _fogo,
      );
      _tochas.add(tocha);
      await world.add(tocha);
    }
    await world.addAll([
      _veu,
      CamadaDeEfeitos(fx, atras: true, priority: 3),
      CamadaDeEfeitos(fx, atras: false, priority: 8),
    ]);
    heroi = await _criarHeroi(_avatar);
    await world.add(heroi);
    if (arteDoBoss case final arte? when bossEsperando) {
      _folhaDoMonstro = (await loadSprite(boss!.arquivo)).image;
      monstro = Lutador(
        folha: _folhaDoMonstro,
        quadro: quadroDoBoss,
        pe: peDoBoss,
        colunas: colunasDoBoss,
        alturaBarra: arte.altura,
        larguraDaSombra: arte.larguraDaSombra,
        poses: arte.poses,
        onde: Vector2(casaDoMonstro, chaoY),
      )..comBarra = false;
      await world.add(monstro);
    }
  }

  Future<Fundo> _salao() async => Fundo(
    await images.load(_funda ? 'masmorra_funda.png' : 'masmorra.png'),
    comCeu: false,
  );

  Paint get _fogo => !_funda
      ? Cena.pixelado
      : (Paint()
          ..filterQuality = FilterQuality.none
          // Troca o vermelho pelo azul.
          ..colorFilter = const ColorFilter.matrix([
            .1, .1, .9, 0, 0, //
            .1, .8, .2, 0, 0,
            .9, .2, .1, 0, 0,
            0, 0, 0, 1, 0,
          ]));

  /// Troca o salão, com a tela escura.
  Future<void> _descer(bool funda) async {
    if (funda == _funda) return;
    _funda = funda;
    final novo = await _salao();
    _fundo.removeFromParent();
    await world.add(_fundo = novo);
    for (final t in _tochas) {
      t.paint = _fogo;
    }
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
      onde: Vector2(boss == null ? centroX - 6 : casaDoHeroi, chaoY),
      // Na frente do boss, para as garras dele não taparem o herói.
    )..priority = boss == null ? 5 : 6;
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
    if (!_lutando &&
        boss == null &&
        !masmorra &&
        isLoaded &&
        tempo > _proximoTreino) {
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

  /// Um dia inteiro passa no céu em [segundos].
  void voarHoras(double segundos) {
    if (!calma) _fundo.voarHoras(segundos);
  }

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

  /// Reproduz a luta e termina quando o monstro cai ou, na expedição, o herói.
  /// Com [cores], o monstro muda de cor, como os raros.
  Future<void> lutar(Luta luta, Monstro tipo, {List<double>? cores}) async {
    await loaded;
    // A pessoa não esperou o fim da festa do nível: os raios saem com ela.
    if (_lutando) {
      fx.limpar();
      heroi.position.y = chaoY;
      escurecer(0);
    }
    _lutando = true;
    _lutas++;
    this.tipo = tipo;
    if (!masmorra) heroi.irPara(centroX - 6, .1, Pose.parado);
    final folha = (await loadSprite(tipo.arquivo)).image;
    _folhaDoMonstro = cores == null ? folha : await _pintada(folha, cores);
    monstro = Lutador(
      folha: _folhaDoMonstro,
      quadro: tipo.grande ? Vector2(192, 132) : Vector2(128, 92),
      pe: tipo.grande ? const Offset(98, 128) : const Offset(62, 91),
      alturaBarra: tipo.altura,
      larguraDaSombra: tipo.grande ? 66 : 40,
      poses: const {
        // Só os chefes da masmorra usam: seguram a arma no alto e a soltam.
        PoseDoBoss.prepara: (de: 11, ate: 11, tempo: 1, repete: false),
        PoseDoBoss.lanca: (de: 12, ate: 15, tempo: .13, repete: false),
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
    final (voz, tom) = this.voz;

    monstro.irPara(casaDoMonstro, 1.3, Pose.correndo);
    await espera(.5);
    // Recua de frente para o monstro.
    heroi.irPara(casaDoHeroi, .6, Pose.parado);
    Som.jogo.tocar(voz, velocidade: tom);
    await espera(.9);
    await golpes;
    heroi.mostrarVida(luta.vidaHeroi, luta.vidaNoComeco);
    monstro.mostrarVida(luta.vidaMonstro);
    await espera(.35);
    await _trocarGolpes(luta);
    if (!luta.venceu) return _cair();
    heroi.esconderVida();
    Som.jogo.tocar(voz, volume: .8, velocidade: tom * .75);
    await _desfazer();
    heroi.pose(Pose.vitoria);
    Som.jogo.tocar(Efeito.vitoria, volume: .8);
    await espera(.6);
    unawaited(_descansar());
  }

  /// Reproduz a luta contra o boss, que já está em cena. Termina quando um dos
  /// dois cai.
  Future<void> enfrentar(Luta luta, int nivel) async {
    await loaded;
    _lutando = true;
    final arte = arteDoBoss!;
    await _aprenderGolpes(heroi, _avatar);
    Som.jogo.tocar(arte.voz, velocidade: arte.tom);
    monstro.pose(PoseDoBoss.ruge);
    tremer(.7, 1.6);
    monstro.mostrarVida(luta.vidaMonstro);
    heroi.mostrarVida(luta.vidaHeroi);
    final barra = BarraDoBoss(
      nome: '${boss!.nome}, nível $nivel',
      vida: () => monstro.fracaoDaVida,
      estado: monstro.estado,
      cena: this,
    );
    camera.viewport.add(barra);
    await espera(.65);
    monstro.pose(Pose.parado);
    await espera(.45);
    await _trocarGolpes(luta);
    fx.marcas.clear();
    if (luta.venceu) {
      heroi.esconderVida();
      // O último golpe, em câmera lenta.
      ritmo = .35;
      clarao(.3);
      await espera(.2);
      ritmo = 1;
      Som.jogo.tocar(arte.voz, velocidade: arte.tom * .75);
      await _desfazer();
      heroi.pose(Pose.vitoria);
      Som.jogo.tocar(Efeito.vitoria);
    } else {
      await _cair();
    }
    barra.removeFromParent();
    await espera(.6);
  }

  /// O herói se apoia na arma e cai de joelhos.
  Future<void> _cair() async {
    heroi
      ..position.y = chaoY
      ..pose(Gesto.derrota);
    monstro
      ..estado.limpar()
      ..tinta = null
      ..treme = 0;
    escurecer(.45);
    Som.jogo.tocar(Efeito.sino, volume: .6, velocidade: .6);
    await espera(1.2);
    heroi.esconderVida();
  }

  static Future<Image> _pintada(Image folha, List<double> cores) {
    final gravador = PictureRecorder();
    Canvas(gravador).drawImage(
      folha,
      Offset.zero,
      Paint()..colorFilter = ColorFilter.matrix(cores),
    );
    return gravador.endRecording().toImage(folha.width, folha.height);
  }

  // ----------------------------------------------------------------- expedição

  /// Onde fica cada uma das três portas da [masmorra].
  static const portas = [102.0, 160.0, 218.0];
  static const _lugarDaPeca = 206.0;

  /// Avisa a tela a cada golpe que muda a vida do herói.
  void Function(int vida)? aoMudarVida;
  PositionComponent? _peca;
  PositionComponent? _lenha;

  /// O herói entra na [porta], tudo escurece e ele chega à sala seguinte.
  /// Com [funda], ela já é uma das de baixo.
  Future<void> passarPelaPorta(
    int porta, {
    String? peca,
    bool funda = false,
  }) async {
    await loaded;
    _lutando = true;
    _lutas++;
    final longe = (portas[porta] - heroi.position.x).abs();
    if (longe > 1) {
      heroi.deCostas = portas[porta] < heroi.position.x;
      final segundos = max(.15, longe / 95);
      heroi.irPara(portas[porta], segundos, Pose.correndo);
      await espera(segundos);
    }
    escurecer(1, 0x050409);
    Som.jogo.tocar(Efeito.madeira, volume: .5, velocidade: .8);
    await espera(.22);
    heroi.visivel = false;
    await espera(.35);
    await _descer(funda);
    await trocarPeca(peca);
    heroi
      ..deCostas = false
      ..position.x = vista.left - 24
      ..visivel = true;
    escurecer(0);
    heroi.irPara(casaDoHeroi, .9, Pose.correndo);
    await espera(1);
  }

  /// O que há no salão além do herói: o baú, o altar, a fogueira.
  Future<void> trocarPeca(String? arquivo) async {
    _peca?.removeFromParent();
    _lenha?.removeFromParent();
    _peca = _lenha = null;
    if (arquivo == null) return;
    final imagem = await images.load(arquivo);
    final peca = _peca = arquivo == 'fogueira.png'
        ? SpriteAnimationComponent.fromFrameData(
            imagem,
            SpriteAnimationData.sequenced(
              amount: 6,
              stepTime: .11,
              textureSize: Vector2(40, 56),
            ),
            position: Vector2(_lugarDaPeca - 20, chaoY - 48),
            paint: Cena.pixelado,
          )
        : SpriteComponent(
            sprite: Sprite(imagem),
            position: Vector2(_lugarDaPeca - 28, chaoY - imagem.height + 4),
            paint: Cena.pixelado,
          );
    if (arquivo == 'fogueira.png') {
      // As brasas e a lenha ficam atrás do fogo.
      _lenha = SpriteComponent(
        sprite: Sprite(await images.load('sala_lenha.png')),
        position: Vector2(_lugarDaPeca - 28, chaoY - 44),
        paint: Cena.pixelado,
      )..priority = 3;
      await world.add(_lenha!);
    }
    peca.priority = 4;
    await world.add(peca);
  }

  /// A vida que o herói ganhou ou perdeu fora de uma luta.
  Future<void> mudarVida(int quanto) async {
    if (quanto == 0) return;
    final x = heroi.position.x, y = chaoY - heroi.alturaBarra - 4;
    if (quanto > 0) {
      numero('+$quanto', x, y, 0x9be08a, tamanho: 20, fixo: true);
      heroi.piscar(const Color(0xFF9BE08A), .25);
      Som.jogo.tocar(Efeito.magia, volume: .5, velocidade: 1.3);
      fx.bolhas(x, chaoY - 24, 14, const [
        0x2f6350,
        0x55967a,
        0x9be08a,
        0xe4ffd8,
      ]);
    } else {
      numero('${-quanto}', x, y, 0xff8a6b, tamanho: 20, fixo: true);
      heroi
        ..piscar(const Color(0xFFFF8A6B), .2)
        ..pose(Pose.ferido, depois: Pose.parado);
      tremer(.25, 1.3);
      Som.jogo.tocar(Efeito.pancada, volume: .8);
      fx.sangue(x, chaoY - 30, 16);
    }
    await espera(.7);
  }

  /// Moedas que saltam do que está no salão ou do monstro que caiu.
  Future<void> chuvaDeMoedas(int quantas) async {
    Som.jogo.tocar(Efeito.confirmar, volume: .8, velocidade: 1.2);
    for (var i = 0; i < min(quantas, 24) + 6; i++) {
      fx.particula(
        Particula(
          _lugarDaPeca + entre(-8, 8),
          chaoY - 18,
          vx: entre(-50, 50),
          vy: -entre(70, 150),
          peso: 260,
          freio: .6,
          dura: entre(.9, 1.5),
          tamanho: 3,
          cores: const [0xfff4d0, 0xffdf83, 0xdca03f, 0xa8692a],
          quica: true,
        ),
      );
    }
    await espera(.7);
  }

  Future<void> _trocarGolpes(Luta luta) async {
    final ataques = Ataques(this);
    final doBoss = boss == null ? null : GolpesDoBoss(this);
    // Quem tem mais destreza também se mexe mais depressa.
    final agilidade = (1 + (luta.velocidade - 100) / 200).clamp(.85, 1.5);
    // Fica à vista a luta toda, para o dano menor não parecer um erro.
    monstro.estado.contra = luta.contra;
    causa = luta.causa;
    for (final g in luta.golpes) {
      // No golpe extra, o monstro ainda não perdeu a vez.
      if (g.condicao == null && !g.extra) monstro.estado.descongelar();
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
        await (doBoss?.executar(g) ?? ataques.doMonstro(g));
      } else if (g.especial) {
        await Especial(this, g).executar();
      } else {
        ritmo = agilidade;
        await ataques.doHeroi(g);
        ritmo = 1;
      }
      if (!g.doHeroi || g.cura > 0) aoMudarVida?.call(heroi.vida);
      if (g.vidaRestante == 0) break;
      await espera(.2);
    }
  }

  /// O herói sobe de nível: flutua no meio da cena, com os raios girando atrás
  /// dele, e cai comemorando.
  Future<void> celebrar(int nivel) async {
    await loaded;
    final luta = ++_lutas;
    // A pessoa pode começar outra luta no meio da festa.
    bool acabou() {
      if (luta == _lutas) return false;
      heroi.position.y = chaoY;
      escurecer(0);
      return true;
    }

    _lutando = true;
    const ouro = [0xfff4d0, 0xffdf83, 0xdca03f, 0xa8692a];
    final x = centroX;
    escurecer(.6);
    heroi.irPara(x, .4, Pose.correndo);
    await espera(.4);
    if (acabou()) return;

    // A luz se junta em volta dele, e ele sai do chão.
    Som.jogo.tocar(Efeito.carga, volume: .5);
    heroi.pose(Pose.parado);
    const sobe = 18.0;
    if (!calma) {
      for (var i = 0; i < 54; i++) {
        final a = entre(0, 2 * pi), r = entre(50, 95);
        fx.particula(
          Particula(
            x + cos(a) * r,
            chaoY - 30 + sin(a) * r * .7,
            dura: entre(.4, .7),
            tamanho: 2,
            cores: ouro,
            alvo: () => (x, heroi.position.y - 26),
            espera: entre(0, .2),
            curva: 30,
          ),
        );
      }
      unawaited(
        anima(.6, (k) {
          if (luta != _lutas) return;
          heroi.position.y = chaoY - sobe * (1 - cos(pi * k)) / 2;
        }),
      );
    }
    await espera(.6);
    if (acabou()) return;

    Som.jogo.tocar(Efeito.nivel);
    heroi.pose(Pose.vitoria);
    heroi.piscar(const Color(0xFFFFF4D0), .16);
    clarao(.55, 0xffdf83);
    fx
      ..add(Gloria(() => (x, heroi.position.y - 27)))
      ..add(Onda(x, chaoY - 40, 0xffdf83, raio: 80, dura: .5, atras: true))
      ..faiscas(x, chaoY - 44, calma ? 0 : 34, ouro, forca: 170, dura: .8);
    numero(
      'Nível $nivel!',
      x,
      chaoY - sobe - heroi.alturaBarra - 10,
      0xffdf83,
      tamanho: 28,
      fixo: true,
    );
    if (!calma) {
      // Duas fitas de faíscas sobem em espiral, em volta do corpo.
      fx.add(
        Emissor(1.5, .02, (i) {
          final a = i * .24 + (i.isEven ? 0 : pi);
          fx.particula(
            Particula(
              x + cos(a) * 25,
              chaoY + sin(a) * 5 - i % 38 * 1.9,
              vy: -26,
              dura: .5,
              tamanho: 2,
              cores: ouro,
              encolhe: true,
            ),
          );
        }),
      );
    }
    fx.add(
      Emissor(3, .11, (_) {
        final a = entre(0, 2 * pi), r = entre(30, 78);
        fx.add(
          Cintila(x + cos(a) * r, chaoY - 42 + sin(a) * r * .55, 0xffdf83),
        );
      }),
    );
    await espera(1.15);
    if (acabou()) return;

    if (!calma) {
      await anima(.2, (k) {
        if (luta == _lutas) heroi.position.y = chaoY - sobe * (1 - k * k);
      });
      if (acabou()) return;
      Som.jogo.tocar(Efeito.pancada, volume: .5, velocidade: .8);
      tremer(.18, 1.4);
      fx
        ..add(Onda.rasteira(x, chaoY, 0xffdf83, raio: 70))
        ..poeira(x, 16);
    }
    await espera(1.2);
    if (acabou()) return;
    escurecer(0);
    unawaited(_descansar());
  }

  /// O monstro cai e se desfaz nos próprios pixels, que sobem como experiência.
  Future<void> _desfazer() async {
    monstro
      ..esconderVida()
      ..congelado = false
      ..treme = 0
      ..tinta = null
      ..position.y = chaoY
      ..pose(Pose.caindo);
    fx.marcas.clear();
    Som.jogo.tocar(Efeito.queda);
    fx.poeira(monstro.position.x, boss == null ? 14 : 34);
    final folha = _folhaDoMonstro;
    final dados = await folha.toByteData(format: ImageByteFormat.rawRgba);
    await espera(boss == null ? .62 : 1.1);
    if (dados != null) _pixelsDoMonstro(dados, folha.width);
    monstro.removeFromParent();
    Som.jogo.tocar(Efeito.fantasma, volume: .5, velocidade: 1.5);
    await espera(.45);
  }

  void _pixelsDoMonstro(ByteData dados, int largura) {
    const passo = 2;
    final quadro = arteDoBoss?.ultimoQuadro ?? 22;
    final (l, a) = (monstro.quadro.x.toInt(), monstro.quadro.y.toInt());
    final porLinha = largura ~/ l;
    final canto = quadro ~/ porLinha * a * largura + quadro % porLinha * l;
    final alto = vista.top + 12;
    for (var y = 0; y < a; y += passo) {
      for (var x = 0; x < l; x += passo) {
        final i = (canto + y * largura + x) * 4;
        if (dados.getUint8(i + 3) == 0) continue;
        final cor =
            dados.getUint8(i) << 16 |
            dados.getUint8(i + 1) << 8 |
            dados.getUint8(i + 2);
        final sobe = sorte.nextDouble() < .35;
        final px = monstro.position.x + x - monstro.pe.dx;
        final py = chaoY + y - monstro.pe.dy;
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
    if (masmorra) return;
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
    Monstro.ogro: (Efeito.rugido, .9),
    Monstro.gargula: (Efeito.rugido, 1.15),
    Monstro.golem: (Efeito.rugido, .7),
    Monstro.andarilho: (Efeito.fantasma, .6),
    Monstro.mimico: (Efeito.madeira, .6),
    Monstro.bruxa: (Efeito.gosma, 1.2),
    Monstro.campeao: (Efeito.pancada, .7),
    Monstro.necromante: (Efeito.fantasma, .8),
    Monstro.serpente: (Efeito.vento, 1.5),
    Monstro.lobo: (Efeito.rugido, 1.4),
    Monstro.carnical: (Efeito.mastigar, .8),
    Monstro.alma: (Efeito.fantasma, 1.2),
    Monstro.carcereiro: (Efeito.rugido, .6),
    Monstro.minotauro: (Efeito.rugido, .8),
    Monstro.arauto: (Efeito.madeira, 1.3),
    Monstro.cavaleiro: (Efeito.pancada, .6),
    Monstro.ferreiro: (Efeito.estrondo, 1.2),
    Monstro.barqueiro: (Efeito.fantasma, .5),
    Monstro.olho: (Efeito.gosma, .7),
    Monstro.espantalho: (Efeito.vento, .8),
    Monstro.lodo: (Efeito.gosma, .9),
    Monstro.coruja: (Efeito.vento, 1.2),
    Monstro.grimorio: (Efeito.papel, .7),
    Monstro.javali: (Efeito.rugido, 1.25),
    Monstro.mariposa: (Efeito.vento, 1.8),
    Monstro.mandragora: (Efeito.fantasma, 1.5),
    Monstro.aranha: (Efeito.gosma, 1.5),
    Monstro.troll: (Efeito.rugido, .75),
    Monstro.rei: (Efeito.sino, .8),
    Monstro.condenado: (Efeito.rugido, .85),
  };
}

class _Animacao {
  _Animacao(this.inicio, this.dura, this.passo);
  final double inicio, dura;
  final void Function(double k) passo;
  final pronto = Completer<void>();
}
