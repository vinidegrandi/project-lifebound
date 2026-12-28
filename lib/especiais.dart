import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart' show Vector2;

import 'arte_itens.dart' show Tintas;
import 'ataques.dart';
import 'efeitos.dart';
import 'equipamento.dart';
import 'folha.dart';
import 'golpes.dart';
import 'luta.dart';
import 'lutador.dart';
import 'poses.dart';
import 'som.dart';

part 'especiais/guerreiro.dart';
part 'especiais/rogue.dart';
part 'especiais/feiticeiro.dart';
part 'especiais/barbaro.dart';
part 'especiais/arqueiro.dart';
part 'especiais/samurai.dart';
part 'especiais/carcereiro.dart';

/// O golpe especial da arma: um por arma, com a cena que a condição dela pede.
/// Quanto mais rara a arma, maior o preparo, o cenário e o estrago.
class Especial extends Coreografia {
  Especial(super.arena, this.golpe);

  final Golpe golpe;

  /// O especial mostra a força toda, mas a barra só esvazia até onde deve.
  late final double _fatia = (monstro.vida - golpe.vidaRestante) / golpe.dano;

  @override
  int tira(int dano) => (dano * _fatia).round();

  /// De 0, comum, a 4, lendário.
  int get nivel => arma.raridade.index;
  double get casa => arena.casaDoHeroi;

  Future<void> executar() async {
    // A barra taparia a arma erguida e os saltos.
    heroi.comBarra = false;
    // Estes trazem a própria lua, e o céu não pode ficar com duas.
    if (_comLua.contains(arma)) arena.semLua = true;
    await _anunciar();
    await _cena();
    await _encerrar();
  }

  static const _comLua = {Arma.espada, Arma.foiceRubra, Arma.sussurro};

  // ------------------------------------------------------- começo, meio e fim

  /// Junta força. As armas raras param a luta para mostrar o nome do golpe.
  Future<void> _anunciar() async {
    final nome = nomeDoEspecial(arma);
    final x = heroi.position.x;
    heroi.pose(Gesto.carrega);
    som(Efeito.carga, .25 + .08 * nivel, 1.5 - .12 * nivel);
    final dura = const [.55, .7, .5, .6, .7][nivel];
    final mao = ponta(Gesto.carrega);
    // Luz que corre para a arma e aura que sobe dos pés
    fx.add(
      Emissor(dura + (nivel > 1 ? .7 : 0), .03, (i) {
        for (var j = 0; j <= nivel; j++) {
          final a = entre(0, 2 * pi), d = entre(24, 44 + nivel * 9);
          fx.particula(
            Particula(
              mao.$1 + cos(a) * d,
              mao.$2 + sin(a) * d,
              dura: entre(.2, .4),
              tamanho: algum(const [1, 1, 2]),
              cores: [cor[1], cor[2], cor[3]],
              alvo: () => mao,
              curva: entre(-12, 12),
            ),
          );
        }
        fx.particula(
          Particula(
            x + entre(-16, 18),
            chao,
            vy: -entre(40, 90 + nivel * 20),
            freio: .5,
            dura: entre(.25, .55),
            tamanho: algum(const [1, 2]),
            cores: [cor[3], cor[2], cor[1]],
          ),
        );
        if (i % 7 == 0) {
          fx.add(
            Onda.rasteira(x, chao, cor[2], raio: 26 + nivel * 6, largura: 3),
          );
        }
        if (nivel > 2 && i % 4 == 0) {
          fx.add(
            Relampago(
              mao,
              (mao.$1 + entre(-30, 30), mao.$2 + entre(-26, 34)),
              cor,
              largura: 1,
              torcao: 4,
              dura: .12,
            ),
          );
        }
      }),
    );
    arena
      ..escurecer(const [.25, .35, .5, .62, .74][nivel])
      ..zoom = const [1.08, 1.12, 1.2, 1.26, 1.32][nivel]
      ..focoX = x + (tipo.alcance ? 46 : 14);
    if (nivel < 2) {
      final v = arena.vista;
      arena.numero(
        nome,
        v.center.dx,
        max(chao - (chao - v.top) / arena.zoom + 22, chao - 146),
        cor[2],
        tamanho: 22,
        fixo: true,
      );
      await espera(dura);
    } else {
      await espera(dura);
      som(Efeito.sino, .5);
      await arena.anunciar(nome, cor, .85 + .12 * nivel);
    }
    fx.add(Estrela(mao.$1, mao.$2, cor[3], raio: 14 + 4.0 * nivel, dura: .2));
    arena.zoom = 1;
  }

  Future<void> _cena() => switch (arma) {
    // Guerreiro
    Arma.espada => _luaCrescente(),
    Arma.maca => _quebraElmo(),
    Arma.cimitarra => _dancaDoDeserto(),
    Arma.marteloDeGuerra => _abalo(),
    Arma.bastarda => _guardaQuebrada(),
    Arma.espadaGlacial => _invernoSubito(),
    Arma.espadaFlamejante => _corteEmBrasa(),
    Arma.mataGigantes => _quedaDoTita(),
    Arma.laminaDoTrovao => _juizoDoTrovao(),
    Arma.juramento => _promessaCumprida(),
    Arma.devoradora => _banqueteDeAlmas(),
    // Rogue
    Arma.adagaEnvenenada => _beijoVenenoso(),
    Arma.punhal => _pelasCostas(),
    Arma.kukri => _marcaDoCacador(),
    Arma.florete => _estocadaPerfeita(),
    Arma.krisDaVibora => _boteDaVibora(),
    Arma.presaDeGelo => _mordidaDoInverno(),
    Arma.foiceRubra => _colheitaRubra(),
    Arma.viuvaNegra => _teiaDaViuva(),
    Arma.sussurro => _milSussurros(),
    // Feiticeiro
    Arma.cajado => _estilhacoArcano(),
    Arma.varinha => _faiscaTravessa(),
    Arma.cajadoDeFogo => _bolaDeFogo(),
    Arma.cajadoDeGelo => _lancasDeGelo(),
    Arma.cajadoDaSerpente => _abracoDaSerpente(),
    Arma.cajadoDaTempestade => _chamadoDaTempestade(),
    Arma.cetroSolar => _solDoMeioDia(),
    Arma.cajadoDoVazio => _fimDaLuz(),
    // Bárbaro
    Arma.machado => _giroDoNorte(),
    Arma.clava => _pancadaBruta(),
    Arma.machadoBarbado => _talhoFundo(),
    Arma.marreta => _rachaChao(),
    Arma.montante => _furiaDoCla(),
    Arma.machadoDoInverno => _avalanche(),
    Arma.quebraOssos => _fomeDeLobo(),
    Arma.marretaVulcanica => _erupcao(),
    Arma.primeiroRei => _terraPartida(),
    Arma.furiaDoTrovao => _marteloDosCeus(),
    // Arqueiro
    Arma.arco => _tiroCerteiro(),
    Arma.arcoLongo => _flechaPerfurante(),
    Arma.arcoDeEspinhos => _chuvaDeEspinhos(),
    Arma.arcoRecurvo => _rajada(),
    Arma.arcoDaVibora => _ninhoDeViboras(),
    Arma.arcoDoInverno => _nevasca(),
    Arma.arcoDeMarfim => _cacadaFinal(),
    Arma.arcoDaFenix => _vooDaFenix(),
    Arma.olhoDaAguia => _mergulhoDaAguia(),
    Arma.arcoDaTempestade => _ceuPartido(),
    // Samurai
    Arma.katana => _saqueVeloz(),
    Arma.bokken => _licaoDoMestre(),
    Arma.naginata => _moinhoDeVento(),
    Arma.uchigatana => _lirioVermelho(),
    Arma.tachi => _corteDoVento(),
    Arma.katanaDaGeada => _primeiraNeve(),
    Arma.nodachiDoDragao => _dragaoAscendente(),
    Arma.odachiDoCorvo => _revoada(),
    Arma.muramasa => _cemDemonios(),
    Arma.cerejeira => _ultimaPrimavera(),
    // Do Carcereiro
    Arma.chaveMestra => _trancafiar(),
    Arma.gazua => _arrombamento(),
    Arma.lanternaDaCela => _luzDaMasmorra(),
    Arma.bolaDeFerro => _penaPerpetua(),
    Arma.arcoDosGrilhoes => _milElos(),
    Arma.rompeGrades => _grandeFuga(),
  };

  Future<void> _encerrar() async {
    monstro.vida = golpe.vidaRestante;
    arena.escurecer(0);
    await espera(.3);
    if (golpe.vidaRestante > 0) _marcar();
    await _voltar();
    heroi.comBarra = true;
    arena
      ..zoom = 1
      ..ritmo = 1
      ..semLua = false;
  }

  /// O efeito que fica no monstro depois do especial.
  void _marcar() {
    // Contra o boss, o especial sai duas vezes.
    fx.marcas.clear();
    final condicao = arma.condicao;
    if (condicao != null) monstro.estado.mostrar(condicao);
    switch (condicao) {
      case Condicao.veneno:
        monstro.tinta = Color(cor[1] | 0xFF000000).withValues(alpha: .3);
        fx.marcas.add(() {
          if (entre(0, 1) < .3) fx.bolhas(mx, my + 8, 1, cor);
        });
      case Condicao.sangramento:
        fx.marcas.add(() => fx.sangue(mx - 4, my, 1, forca: 40));
      case Condicao.fogo:
        fx.marcas.add(() {
          fx
            ..chamas(mx, chao - 6, 2, largura: 15)
            ..chamas(mx, my + 4, 1, largura: 16);
        });
      case Condicao.corrente:
        monstro.tinta = Color(cor[1] | 0xFF000000).withValues(alpha: .25);
        fx.marcas.add(() {
          if (entre(0, 1) < .12) fx.faiscas(mx, my, 1, cor, forca: 50);
        });
      case _:
        break;
    }
  }

  // ---------------------------------------------------------------- movimentos

  /// O dano do golpe [i] de [n]. O último, do arremate, é o maior.
  int _dano(int i, int n) {
    final ultimo = max(1, (golpe.dano * (n == 1 ? 1 : .55)).round());
    if (i == n - 1) return ultimo;
    final resto = golpe.dano - ultimo;
    return resto * (i + 1) ~/ (n - 1) - resto * i ~/ (n - 1);
  }

  /// O último golpe: tudo treme, e o chão racha conforme a raridade.
  void _arremate(int n, {double dy = 0, Rampa? cor, Efeito? batida}) {
    final c = cor ?? this.cor;
    final x = mx;
    acertar(
      _dano(n - 1, n),
      dy: dy,
      forca: 1.7 + nivel * .3,
      critico: true,
      cor: c,
      batida: batida ?? Efeito.corteForte,
    );
    som(Efeito.estrondo, .5 + .12 * nivel, 1.25 - .1 * nivel);
    arena
      ..clarao(.18 + .1 * nivel, c[3])
      ..tremer(.25 + .08 * nivel, 1.8 + nivel * .6)
      ..pausa = .08 + .025 * nivel;
    for (var i = 0; i <= nivel; i++) {
      fx.add(
        Onda.rasteira(
          x,
          chao,
          c[3 - i % 3],
          raio: 44 + i * 22,
          largura: 9 - i.toDouble(),
          dura: .4 + i * .1,
        ),
      );
    }
    fx
      ..add(
        Rachadura(x, chao, c, quantas: 4 + nivel * 2, alcance: 14 + nivel * 7),
      )
      ..pedras(x, 5 + nivel * 4)
      ..poeira(x, 10 + nivel * 5);
    if (golpe.critico) {
      arena.numero(
        'Crítico!',
        x - 4,
        my - 48 - nivel * 4,
        0xffdf83,
        tamanho: 15,
        fixo: true,
      );
    }
  }

  /// Sobe num salto mortal até [x], a [alto] pixels do chão.
  Future<void> _saltar(double x, double alto, {double dura = .4}) async {
    final de = heroi.position.x;
    heroi.pose(Gesto.salto);
    await espera(.05);
    fx
      ..poeira(de, 14)
      ..add(Onda.rasteira(de, chao, cor[2], raio: 34, largura: 5));
    som(Efeito.vento, .7);
    heroi
      ..pose(Gesto.mortal)
      ..rastro = cor[1];
    await anima(dura, (k) {
      heroi.position
        ..x = de + (x - de) * k
        ..y = chao - alto * (1 - pow(1 - k, 2.2));
    });
    heroi
      ..pose(Gesto.salto)
      ..rastro = null;
  }

  /// Despenca até o chão, em [x].
  Future<void> _cair(double x, {double dura = .11}) async {
    final (de, alto) = (heroi.position.x, heroi.position.y);
    heroi
      ..pose(Gesto.queda)
      ..rastro = cor[2];
    som(Efeito.vento, .8, .8);
    await anima(dura, (k) {
      heroi.position
        ..x = de + (x - de) * k
        ..y = alto + (chao - alto) * k * k;
    });
    heroi
      ..rastro = null
      ..pose(Gesto.pouso, depois: Pose.parado);
  }

  /// Volta para casa. De trás do monstro, passa por cima dele.
  Future<void> _voltar() async {
    final x = heroi.position.x;
    if (x > mx) {
      heroi
        ..deCostas = false
        ..pose(Gesto.mortal);
      som(Efeito.vento, .4, 1.3);
      await anima(.42, (k) {
        heroi.position
          ..x = x + (casa - x) * k
          ..y = chao - sin(k * pi) * (arena.alturaDoMonstro + 24);
      });
      heroi
        ..position.y = chao
        ..pose(Gesto.pouso, depois: Pose.parado);
      fx.poeira(casa, 6);
      await espera(.2);
      heroi.pose(Pose.parado);
    } else if (tipo.alcance) {
      heroi.pose(Pose.parado);
    } else {
      await recuar(mortal: tipo == TipoDeArma.adaga);
    }
  }

  /// Some numa nuvem de fumaça.
  void _sumir() {
    final x = heroi.position.x;
    fx.add(
      Nuvem(
        x,
        chao - 24,
        _fumaca,
        largura: 12,
        altura: 15,
        dura: .5,
        opacidade: .8,
      ),
    );
    som(Efeito.vento, .6, 1.4);
    heroi.visivel = false;
  }

  void _aparecer(double x, {bool deCostas = false}) {
    heroi
      ..position.x = x
      ..position.y = chao
      ..deCostas = deCostas
      ..visivel = true;
    fx.add(
      Nuvem(
        x,
        chao - 24,
        _fumaca,
        largura: 10,
        altura: 13,
        dura: .4,
        opacidade: .7,
      ),
    );
  }

  static const _fumaca = [0x1d1830, 0x332d49, 0x56506e, 0x9a8fb8];

  /// Atravessa o monstro num risco e para do outro lado, de costas para ele.
  Future<void> _atravessar({double dy = 0, double dura = .08}) async {
    final de = heroi.position.x, ida = de < mx, ate = mx + (ida ? 36 : -36);
    heroi
      ..deCostas = !ida
      ..pose(Gesto.investida)
      ..rastro = cor[1];
    som(Efeito.vento, .6, 1.4);
    fx.add(
      Risco(
        (de + ate) / 2,
        my + dy,
        ida ? dy * 1.4 : -dy * 1.4,
        cor,
        comprimento: (ate - de).abs() * .6,
        largura: 4 + nivel * .8,
        dura: .3,
      ),
    );
    await anima(dura, (k) => heroi.position.x = de + (ate - de) * k);
    heroi.rastro = null;
  }

  Future<void> _gesto(Gesto g, {double escala = 1, Rampa? cor}) async {
    heroi.pose(g);
    await espera(g.preparo);
    lamina(g, escala: escala, cor: cor);
    som(Efeito.vento, .5);
    await espera(.03);
  }

  /// Prende o monstro no gelo por [dura] segundos.
  void _congelar(double dura) {
    monstro
      ..estado.mostrar(Condicao.gelo)
      ..congelado = true
      ..tinta = const Color(0x885CADE3);
    fx.add(
      BlocoDeGelo(
        monstro.position.x,
        chao,
        Tintas.gelo,
        largura: arena.larguraDoGelo + 2,
        altura: arena.alturaDoMonstro + 8,
        dura: dura,
      ),
    );
    som(Efeito.gelo, .6);
  }

  /// O gelo se parte em volta do monstro.
  void _estilhacar(int quantos) {
    monstro
      ..congelado = false
      ..tinta = null;
    som(Efeito.gelo, .9, .9);
    fx.faiscas(mx, my, quantos, Tintas.gelo, forca: 230, dura: .8, peso: 320);
    for (var i = 0; i < quantos ~/ 2; i++) {
      fx.particula(
        Particula(
          mx + entre(-18, 18),
          chao - entre(4, arena.alturaDoMonstro),
          vx: entre(-110, 110),
          vy: -entre(30, 150),
          peso: 420,
          dura: entre(.6, 1.1),
          tamanho: entre(2, 5).floorToDouble(),
          cores: [Tintas.gelo[2], Tintas.gelo[1]],
          quica: true,
        ),
      );
    }
  }

  /// Raio que cai do céu em [x].
  void _raio(double x, {double largura = 3, double? y}) {
    final ate = y ?? chao;
    fx
      ..add(
        Relampago(
          (x + entre(-26, 26), chao - 230),
          (x, ate),
          Tintas.raio,
          largura: largura,
          torcao: 9,
          ramos: 2,
          dura: .28,
        ),
      )
      ..faiscas(x, ate, 10, Tintas.raio, de: -170, ate: -10, forca: 170);
    som(Efeito.trovao, .35 + largura * .08, entre(.9, 1.3));
  }

  /// Fileira que brota do chão, de [de] até [ate].
  Future<void> _fileira(
    double de,
    double ate,
    Rampa cor, {
    double passo = 9,
    double altura = 16,
    double cresce = 1.6,
    bool firme = false,
    double dura = .5,
  }) async {
    final n = ((ate - de) / passo).round();
    for (var i = 0; i <= n; i++) {
      final x = de + i * passo;
      fx
        ..add(
          Estaca(
            x,
            chao,
            cor,
            altura: altura + i * cresce + entre(-4, 4),
            largura: 4.5 + i * .3,
            inclina: entre(1, 7),
            firme: firme,
            dura: dura + (firme ? (n - i) * .028 : 0),
          ),
        )
        ..poeira(x, 2);
      arena.tremer(.08);
      await espera(.028);
    }
  }

  /// O monstro voa e cai. Termina na queda.
  Future<void> _lancar(double alto, {double dura = .5}) async {
    monstro
      ..pose(Pose.ferido)
      ..rastro = cor[1];
    if (arena.boss != null) alto *= .3;
    await anima(dura, (k) => monstro.position.y = chao - sin(k * pi) * alto);
    monstro
      ..rastro = null
      ..position.y = chao;
    fx
      ..poeira(mx, 16)
      ..add(Onda.rasteira(mx, chao, Efeitos.terra[0], raio: 40));
    som(Efeito.queda, .8);
    arena.tremer(.2, 2);
  }

  /// Almas que saem do monstro e entram no herói.
  Future<void> _roubarAlmas(int quantas) async {
    som(Efeito.fantasma, .6, .8);
    for (var i = 0; i < quantas; i++) {
      fx.add(
        Alma(
          (mx + entre(-14, 14), my + entre(-16, 14)),
          () => (heroi.position.x, heroi.position.y - 32),
          cor,
          dura: entre(.6, .85),
          curva: entre(24, 46) * (i.isEven ? -1 : 1),
        ),
      );
      await espera(.07);
    }
    await espera(.55);
    heroi.piscar(Color(cor[2] | 0xFF000000), .2);
    fx
      ..add(Onda(heroi.position.x, chao - 30, cor[2], raio: 34))
      ..faiscas(heroi.position.x, chao - 30, 18, cor, forca: 100, peso: -40);
  }
}
