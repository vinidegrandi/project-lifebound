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

/// O golpe especial da arma: um por arma, com a cena que a condição dela pede.
/// Quanto mais rara a arma, maior o preparo, o cenário e o estrago.
class Especial extends Coreografia {
  Especial(super.arena, this.golpe);

  final Golpe golpe;

  /// De 0, comum, a 4, lendário.
  int get nivel => arma.raridade.index;
  double get casa => arena.casaDoHeroi;

  Future<void> executar() async {
    await _anunciar();
    await _cena();
    await _encerrar();
  }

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
      ..focoX = x + 14;
    if (nivel < 2) {
      arena.numero(nome, x + 6, chao - 66, cor[2], tamanho: 15, fixo: true);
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
    Arma.espadaGlacial => _invernoSubito(),
    Arma.espadaFlamejante => _corteEmBrasa(),
    Arma.laminaDoTrovao => _juizoDoTrovao(),
    Arma.devoradora => _banqueteDeAlmas(),
    // Rogue
    Arma.adagaEnvenenada => _beijoVenenoso(),
    Arma.punhal => _pelasCostas(),
    Arma.kukri => _marcaDoCacador(),
    Arma.florete => _estocadaPerfeita(),
    Arma.krisDaVibora => _boteDaVibora(),
    Arma.presaDeGelo => _mordidaDoInverno(),
    Arma.foiceRubra => _colheitaRubra(),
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
    Arma.marretaVulcanica => _erupcao(),
    Arma.furiaDoTrovao => _marteloDosCeus(),
    // Arqueiro
    Arma.arco => _tiroCerteiro(),
    Arma.arcoLongo => _flechaPerfurante(),
    Arma.arcoDeEspinhos => _chuvaDeEspinhos(),
    Arma.arcoRecurvo => _rajada(),
    Arma.arcoDaVibora => _ninhoDeViboras(),
    Arma.arcoDoInverno => _nevasca(),
    Arma.arcoDaFenix => _vooDaFenix(),
    Arma.arcoDaTempestade => _ceuPartido(),
  };

  Future<void> _encerrar() async {
    monstro.vida = golpe.vidaRestante;
    arena.escurecer(0);
    await espera(.3);
    if (golpe.vidaRestante > 0) _marcar();
    await _voltar();
    arena
      ..zoom = 1
      ..ritmo = 1;
  }

  /// O efeito que fica no monstro depois do especial.
  void _marcar() {
    final aviso = switch (arma.condicao) {
      Condicao.veneno => 'Envenenado!',
      Condicao.sangramento => 'Sangrando!',
      Condicao.fogo => 'Em chamas!',
      _ => null,
    };
    if (aviso == null) return;
    arena.numero(aviso, mx, my - 20, cor[2], fixo: true);
    fx.marcas.add(switch (arma.condicao) {
      Condicao.veneno => () {
        if (entre(0, 1) < .3) fx.bolhas(mx, my + 8, 1, cor);
      },
      Condicao.sangramento => () => fx.sangue(mx - 4, my, 1, forca: 40),
      _ => () => fx.chamas(mx, chao - 6, 2, largura: 13, forca: .8),
    });
    if (arma.condicao == Condicao.veneno) {
      monstro.tinta = Color(cor[1] | 0xFF000000).withValues(alpha: .3);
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
        my - 40,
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
          ..y = chao - sin(k * pi) * (arena.tipo.altura + 24);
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
    final de = heroi.position.x, ida = de < mx, ate = mx + (ida ? 42 : -42);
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
      ..congelado = true
      ..tinta = const Color(0x885CADE3);
    fx.add(
      BlocoDeGelo(
        mx,
        chao,
        Tintas.gelo,
        largura: 26,
        altura: arena.tipo.altura + 8,
        dura: dura,
      ),
    );
    som(Efeito.gelo, .6);
    arena.numero('Congelado!', mx, my - 24, Tintas.gelo[2], fixo: true);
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
          chao - entre(4, arena.tipo.altura),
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

  // ----------------------------------------------------------------- guerreiro

  /// Salta diante da lua crescente e desce com um corte do mesmo formato.
  Future<void> _luaCrescente() async {
    const luar = [0x4b5f86, 0x9fc4e8, 0xfff0c0, 0xfffbe8];
    final x = mx - 44, alto = chao - 72;
    fx.add(Lua(x + 4, alto - 26, luar, raio: 34, dura: 1.35));
    arena
      ..escurecer(.55)
      ..focoX = x + 20;
    som(Efeito.sino, .3, .8);
    await _saltar(x, 72);
    arena.ritmo = arena.calma ? 1 : .25;
    fx.add(Estrela(x - 22, alto - 64, 0xffffff, raio: 16, dura: .1));
    await espera(.1);
    arena.ritmo = 1;
    await _cair(mx - 34);
    fx.add(
      Corte(
        mx - 30,
        chao - 46,
        luar,
        raio: 62,
        largura: 34,
        de: -140,
        ate: 64,
        dura: .5,
      ),
    );
    _arremate(1, cor: luar);
    await espera(.35);
  }

  Future<void> _quebraElmo() async {
    await investir(mx - 44);
    await _gesto(Gesto.golpe1);
    acertar(_dano(0, 2), batida: Efeito.pancada);
    await espera(.16);
    await _saltar(mx - 40, 42, dura: .28);
    await _cair(mx - 36);
    final x = mx - 2, y = chao - arena.tipo.altura - 4;
    fx
      ..add(Estrela(x, y + 8, 0xffffff, raio: 34, dura: .2))
      ..add(Onda(x, y + 8, cor[2], raio: 44, largura: 9));
    _arremate(2, dy: -14, batida: Efeito.pancada);
    // Estrelinhas de tontura
    fx.add(
      Emissor(.7, .05, (i) {
        for (final f in const [0.0, 2.1, 4.2]) {
          final a = i * .5 + f;
          fx.particula(
            Particula(
              x + cos(a) * 17,
              y - 4 + sin(a) * 4,
              dura: .09,
              tamanho: 3,
              cores: const [0xffdf83],
            ),
          );
        }
      }),
    );
    await espera(.6);
  }

  /// Gira duas vezes, com o corte levantando areia.
  Future<void> _dancaDoDeserto() async {
    const n = 5;
    await investir(mx - 42);
    heroi.pose(Gesto.giro);
    for (var i = 0; i < n - 1; i++) {
      final ida = i.isEven;
      fx
        ..add(
          Corte(
            heroi.position.x,
            chao - 28 - i * 3,
            cor,
            raio: 46,
            largura: 15,
            de: ida ? 200 : 20,
            ate: ida ? -20 : 200,
            achata: .36,
            dura: .24,
          ),
        )
        ..poeira(heroi.position.x, 6, cor: Tintas.areia.reversed.toList());
      som(Efeito.vento, .5, 1.2);
      acertar(_dano(i, n), dy: 6 - i * 5, forca: .8);
      fx.sangue(mx - 8, my, 8);
      await espera(.13);
    }
    await _gesto(Gesto.golpe1, escala: 1.4);
    _arremate(n);
    fx.sangue(mx - 6, my, 60, forca: 190);
    som(Efeito.gosma, .5, 1.4);
    await espera(.3);
  }

  /// Bate no chão de longe. A pedra corre até o monstro e o joga para cima.
  Future<void> _abalo() async {
    await _saltar(heroi.position.x + 8, 40, dura: .3);
    await _cair(heroi.position.x + 6);
    final x = heroi.position.x + 24;
    som(Efeito.estrondo, .7);
    arena
      ..tremer(.3, 2.4)
      ..pausa = .07;
    fx
      ..add(Rachadura(x, chao, Tintas.pedra, quantas: 7))
      ..add(Onda.rasteira(x, chao, 0xfff4d0, raio: 50));
    await _fileira(x + 6, mx, Tintas.pedra, altura: 10, firme: true, dura: .45);
    acertar(_dano(0, 2), dy: 10, batida: Efeito.pancada, empurra: false);
    await _lancar(46);
    _arremate(2, dy: 6, batida: Efeito.pancada);
    await espera(.3);
  }

  /// Crava a espada, e o gelo corre pelo chão até prender o monstro.
  Future<void> _invernoSubito() async {
    heroi.pose(Gesto.conjura);
    _neve(1.6);
    await espera(.3);
    heroi.pose(Gesto.pouso);
    final x = heroi.position.x + 26;
    som(Efeito.gelo, .7);
    fx
      ..add(Onda.rasteira(x, chao, cor[3], raio: 56))
      ..add(Rachadura(x, chao, cor, quantas: 6));
    arena.tremer(.2, 1.6);
    await _fileira(x, mx - 14, cor, firme: true, dura: .75, altura: 14);
    acertar(_dano(0, 2), dy: 8, batida: Efeito.gelo, empurra: false);
    _congelar(.95);
    arena
      ..zoom = 1.18
      ..focoX = mx - 10;
    await espera(.5);
    await investir(mx - 46);
    heroi.pose(Gesto.carrega);
    await espera(.16);
    await _atravessar();
    arena.zoom = 1;
    await espera(.14);
    _estilhacar(60);
    _arremate(2, batida: Efeito.gelo);
    await espera(.4);
  }

  /// Flocos que o vento leva pela tela.
  void _neve(double dura, {double forca = 1}) {
    final v = arena.vista;
    fx.add(
      Emissor(dura, .02, (_) {
        for (var i = 0; i < forca; i++) {
          fx.particula(
            Particula(
              entre(v.left - 30, v.right),
              entre(v.top, chao - 10),
              vx: entre(40, 90) * forca,
              vy: entre(20, 50),
              freio: .1,
              dura: entre(.5, 1.1),
              tamanho: algum(const [1, 1, 2]),
              cores: [cor[3], cor[2]],
            ),
          );
        }
      }),
    );
  }

  /// Três cortes que deixam fogo e uma cruz que explode.
  Future<void> _corteEmBrasa() async {
    const n = 4;
    await investir(mx - 44);
    for (final (i, g) in const [
      Gesto.golpe1,
      Gesto.golpe2,
      Gesto.golpe1,
    ].indexed) {
      await _gesto(g, escala: 1.2);
      acertar(_dano(i, n), dy: i == 1 ? -8 : 2, batida: Efeito.labareda);
      fx.chamas(mx, my + 8, 16, largura: 14);
      await espera(.13);
    }
    heroi.pose(Gesto.golpe3);
    for (final a in const [-45.0, 45.0]) {
      fx.add(Risco(mx, my, a, cor, comprimento: 48, largura: 6, dura: .5));
      som(Efeito.corte, .6);
      await espera(.09);
    }
    await espera(.1);
    fx.add(Coluna(mx, chao, cor, largura: 34, dura: .6));
    for (final (dx, h) in const [
      (-22.0, 26.0),
      (-11.0, 40.0),
      (0.0, 58.0),
      (11.0, 42.0),
      (22.0, 28.0),
    ]) {
      fx.add(Estaca(mx + dx, chao, cor, altura: h, largura: 9, dura: .7));
    }
    som(Efeito.labareda, 1, .8);
    _arremate(n, batida: Efeito.labareda);
    fx
      ..chamas(mx, chao - 4, 60, largura: 30, forca: 1.8)
      ..add(Emissor(.8, .04, (_) => fx.chamas(mx, chao - 2, 4, largura: 26)));
    await espera(.5);
  }

  /// O raio desce na espada, o herói vira raio, e a tempestade termina.
  Future<void> _juizoDoTrovao() async {
    const n = 5;
    heroi.pose(Gesto.conjura);
    final v = arena.vista;
    fx.add(
      Nuvem(
        v.center.dx,
        v.top + 26,
        Tintas.marinho,
        largura: 96,
        altura: 24,
        dura: 3.4,
        opacidade: .9,
        bolas: 13,
        atras: true,
      ),
    );
    await espera(.35);
    final p = ponta(Gesto.conjura);
    for (var i = 0; i < 3; i++) {
      _raio(p.$1, y: p.$2, largura: 2.0 + i);
      heroi.piscar(Color(cor[2] | 0xFF000000), .1);
      arena.tremer(.12, 1.4);
      await espera(.13);
    }
    arena
      ..clarao(.35, cor[3])
      ..focoX = mx
      ..zoom = 1.12;
    for (var i = 0; i < 4; i++) {
      await _atravessar(dy: const [0.0, -10.0, 8.0, -4.0][i], dura: .06);
      acertar(_dano(i, n), forca: .9, empurra: false, batida: Efeito.corte);
      fx.add(
        Relampago(
          (mx - 46, my + entre(-12, 12)),
          (mx + 46, my + entre(-12, 12)),
          cor,
        ),
      );
      await espera(.09);
    }
    heroi
      ..deCostas = false
      ..pose(Gesto.pouso);
    arena.zoom = 1;
    await espera(.25);
    for (final dx in const [-34.0, 28.0, -16.0, 14.0]) {
      _raio(mx + dx);
      arena.tremer(.1, 2);
      await espera(.07);
    }
    _raio(mx, largura: 7);
    fx.add(Coluna(mx, chao, cor, largura: 38, dura: .55));
    _arremate(n, batida: Efeito.trovao);
    await espera(.5);
  }

  /// Dois cortes de sombra, uma boca que se fecha e as almas que saem dela.
  Future<void> _banqueteDeAlmas() async {
    const n = 4;
    await investir(mx - 46);
    for (final (i, g) in const [Gesto.golpe1, Gesto.golpe2].indexed) {
      await _gesto(g, escala: 1.5);
      acertar(_dano(i, n), forca: 1.2, dy: i * -8.0);
      await espera(.16);
    }
    await recuar(mortal: true);
    heroi.pose(Gesto.conjura);
    arena
      ..escurecer(.88, 0x0a0414)
      ..focoX = mx - 14
      ..zoom = 1.14;
    som(Efeito.rugido, .7, .55);
    monstro.treme = 1.5;
    final boca = Mandibula(mx - 2, my + 2, cor, largura: 44, dura: 1.5);
    fx
      ..add(boca)
      ..add(Emissor(.6, .03, (_) => _puxar(3)));
    await espera(boca.dura * Mandibula.fecha);
    monstro.treme = 0;
    acertar(_dano(2, n), forca: 2, batida: Efeito.mastigar);
    arena
      ..tremer(.4, 3.4)
      ..clarao(.3, cor[2]);
    som(Efeito.estrondo, .8);
    await _roubarAlmas(9);
    arena.zoom = 1;
    await _saltar(mx - 40, 66, dura: .3);
    await _cair(mx - 36);
    fx
      ..add(
        Corte(
          mx - 28,
          chao - 46,
          cor,
          raio: 78,
          largura: 44,
          de: -150,
          ate: 70,
          dura: .55,
        ),
      )
      ..add(Coluna(mx, chao, cor, largura: 40, dura: .6));
    _arremate(n);
    await espera(.5);
  }

  /// Fiapos de sombra puxados para o monstro.
  void _puxar(int quantos) {
    for (var i = 0; i < quantos; i++) {
      final a = entre(0, 2 * pi), d = entre(50, 90);
      fx.particula(
        Particula(
          mx + cos(a) * d,
          my + sin(a) * d * .8,
          dura: entre(.3, .5),
          tamanho: algum(const [1, 2, 3]),
          cores: [cor[0], cor[1], cor[2]],
          alvo: () => (mx, my),
          curva: entre(-20, 20),
        ),
      );
    }
  }

  // --------------------------------------------------------------------- rogue

  /// Some, reaparece colado no monstro e deixa o veneno.
  Future<void> _beijoVenenoso() async {
    _sumir();
    await espera(.22);
    _aparecer(mx - 36);
    await _gesto(Gesto.golpe1, escala: 1.3);
    acertar(_dano(0, 2), forca: 1.1);
    await espera(.12);
    await _gesto(Gesto.golpe3, escala: 1.4);
    _nuvemDeVeneno();
    _arremate(2, batida: Efeito.gosma);
    await espera(.35);
  }

  void _nuvemDeVeneno() {
    fx
      ..add(
        Nuvem(
          mx,
          my + 4,
          cor,
          largura: 24 + nivel * 7,
          altura: 16 + nivel * 3,
          dura: 1.5 + nivel * .3,
          opacidade: .42,
        ),
      )
      ..add(
        Emissor(
          1 + nivel * .3,
          .06,
          (_) => fx.bolhas(
            mx,
            my + 10,
            1 + nivel ~/ 2,
            cor,
            largura: 18 + nivel * 5,
          ),
        ),
      );
    som(Efeito.gosma, .7, .9);
    monstro.tinta = Color(cor[1] | 0xFF000000).withValues(alpha: .35);
  }

  Future<void> _pelasCostas() async {
    _sumir();
    await espera(.32);
    _aparecer(mx + 36, deCostas: true);
    heroi.pose(Gesto.golpe3);
    fx.add(Estrela(mx + 26, chao - 52, 0xffffff, raio: 12, dura: .16));
    som(Efeito.sino, .4, 1.4);
    await espera(Gesto.golpe3.preparo);
    fx
      ..add(Risco(mx, my, 200, cor, comprimento: 46, largura: 6, dura: .34))
      ..add(
        Corte(
          mx + 28,
          chao - 34,
          cor,
          raio: 40,
          largura: 15,
          de: -20,
          ate: -240,
        ),
      );
    _arremate(1);
    await espera(.3);
  }

  /// Atravessa duas vezes. A marca em X abre só depois.
  Future<void> _marcaDoCacador() async {
    const n = 3;
    await _atravessar(dy: -8);
    acertar(_dano(0, n), dy: -6, empurra: false);
    await espera(.14);
    await _atravessar(dy: 8);
    acertar(_dano(1, n), dy: 6, empurra: false);
    heroi
      ..deCostas = true
      ..pose(Gesto.conjura);
    await espera(.34);
    for (final a in const [-38.0, 38.0]) {
      fx.add(Risco(mx, my, a, cor, comprimento: 44, largura: 6, dura: .4));
    }
    _arremate(n);
    fx.sangue(mx, my, 70, de: -180, ate: 0, forca: 200);
    som(Efeito.gosma, .5, 1.4);
    await espera(.3);
    heroi.deCostas = false;
  }

  /// Uma saraivada de estocadas e a última, perfeita.
  Future<void> _estocadaPerfeita() async {
    const n = 7;
    await investir(mx - 44);
    for (var i = 0; i < n - 1; i++) {
      heroi.pose(Gesto.golpe1);
      heroi.position.x = mx - 44 + entre(-3, 3);
      final y = my + const [0.0, -12.0, 8.0, -5.0, 12.0, -16.0][i];
      fx.add(Estocada(mx - 40, y, cor, comprimento: 46, largura: 4, dura: .18));
      som(Efeito.vento, .4, 1.6);
      await espera(.02);
      acertar(_dano(i, n), dy: y - my, forca: .6, empurra: false);
      await espera(.05);
    }
    heroi.pose(Gesto.carrega);
    final p = ponta(Gesto.carrega);
    fx.add(Estrela(p.$1, p.$2, 0xffffff, raio: 15, dura: .24));
    som(Efeito.sino, .6);
    await espera(.26);
    heroi.pose(Gesto.golpe1);
    await espera(.05);
    fx.add(Estocada(mx - 46, my, cor, comprimento: 96, largura: 13, dura: .4));
    for (var i = 0; i < 3; i++) {
      fx.add(
        Onda(
          mx - 10 + i * 16,
          my,
          cor[3 - i],
          raio: 24 - i * 4,
          achata: 1.6,
          largura: 4,
          dura: .24 + i * .06,
        ),
      );
    }
    _arremate(n);
    await espera(.35);
  }

  /// O veneno vira serpente e morde antes da lâmina.
  Future<void> _boteDaVibora() async {
    heroi.pose(Gesto.golpe1);
    final de = ponta(Gesto.golpe1, 2);
    som(Efeito.gosma, .6, .7);
    // Ondula pelo ar e desce sobre a cabeça do monstro.
    final (x1, y1) = (mx - 4, my - 12);
    fx.add(
      Serpente(
        (f) => (
          de.$1 + (x1 - de.$1) * f,
          de.$2 +
              (y1 - de.$2) * f -
              sin(f * pi) * 38 +
              sin(f * 13) * 9 * (1 - f),
        ),
        cor,
        grossura: 5,
        corpo: .7,
        chegada: .5,
        dura: .95,
      ),
    );
    await espera(.48);
    acertar(_dano(0, 3), dy: -10, forca: 1.3, batida: Efeito.mastigar);
    _nuvemDeVeneno();
    await espera(.3);
    await _atravessar();
    acertar(_dano(1, 3), empurra: false);
    await espera(.16);
    heroi
      ..deCostas = true
      ..pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    fx.add(
      Corte(
        mx + 30,
        chao - 34,
        cor,
        raio: 50,
        largura: 20,
        de: -20,
        ate: -240,
        dura: .4,
      ),
    );
    _arremate(3, batida: Efeito.gosma);
    fx.bolhas(mx, my, 22, cor, largura: 30);
    await espera(.4);
    heroi.deCostas = false;
  }

  /// Presas de gelo se fecham sobre o monstro, e o herói as parte.
  Future<void> _mordidaDoInverno() async {
    heroi.pose(Gesto.golpe2);
    _neve(1.4);
    som(Efeito.gelo, .6, .8);
    final boca = Mandibula(mx, my, cor, largura: 32, dura: 1, olhos: false);
    fx.add(boca);
    await espera(boca.dura * Mandibula.fecha);
    acertar(_dano(0, 3), forca: 1.5, batida: Efeito.gelo, empurra: false);
    _congelar(.9);
    await espera(.42);
    await _atravessar(dy: -8);
    acertar(_dano(1, 3), dy: -8, empurra: false);
    await espera(.1);
    await _atravessar(dy: 8);
    heroi.pose(Gesto.conjura);
    await espera(.2);
    _estilhacar(60);
    _arremate(3, batida: Efeito.gelo);
    await espera(.35);
    heroi.deCostas = false;
  }

  /// Sob a lua vermelha, foices vêm de todos os lados.
  Future<void> _colheitaRubra() async {
    const n = 6;
    final v = arena.vista;
    arena.escurecer(.72, 0x1c0410);
    fx.add(
      Lua(
        mx - 26,
        max(v.top + 58, chao - 118),
        const [0x2a0610, 0x7a1024, 0xc02438, 0xe85050],
        raio: 32,
        fase: 1,
        dura: 3.2,
      ),
    );
    som(Efeito.fantasma, .5, .6);
    await espera(.35);
    _sumir();
    arena.focoX = mx;
    await espera(.2);
    for (var i = 0; i < n - 1; i++) {
      final esquerda = i.isEven;
      _aparecer(mx + (esquerda ? -40 : 40), deCostas: !esquerda);
      heroi.pose(Gesto.golpe2);
      fx
        ..add(
          Corte(
            mx + (esquerda ? -14 : 14),
            my + const [4.0, -6.0, 10.0, -10.0, 0.0][i],
            cor,
            raio: 48,
            largura: 22,
            de: esquerda ? -140 : -40,
            ate: esquerda ? 60 : -240,
            dura: .32,
          ),
        )
        ..sangue(
          mx,
          my,
          16,
          de: esquerda ? -70 : -180,
          ate: esquerda ? 10 : -110,
          forca: 170,
        );
      som(Efeito.corte, .7, 1.1 + i * .06);
      acertar(_dano(i, n), forca: 1.1, empurra: false, dy: entre(-10, 10));
      await espera(.15);
      heroi.visivel = false;
    }
    await espera(.22);
    _aparecer(mx - 46);
    heroi.pose(Gesto.golpe3);
    som(Efeito.sino, .5, .7);
    await espera(Gesto.golpe3.preparo + .1);
    fx.add(
      Corte(
        mx - 20,
        my - 4,
        cor,
        raio: 86,
        largura: 50,
        de: -160,
        ate: 74,
        dura: .62,
      ),
    );
    _arremate(n);
    fx.sangue(mx, my, 130, de: -180, ate: 0, forca: 260);
    som(Efeito.gosma, .7, 1.2);
    // Chuva vermelha
    fx.add(
      Emissor(1, .02, (_) {
        fx.particula(
          Particula(
            entre(v.left, v.right),
            v.top,
            vy: entre(200, 300),
            freio: 0,
            dura: 1.6,
            cores: [cor[2]],
            risca: true,
            mancha: true,
          ),
        );
      }),
    );
    await espera(.7);
  }

  /// Tudo escurece. Só se veem os cortes, que estouram juntos no fim.
  Future<void> _milSussurros() async {
    const n = 15;
    arena.escurecer(.93, 0x05030c);
    fx.add(
      Lua(
        mx - 50,
        chao - 112,
        const [0x1c1038, 0x6a33b8, 0xcfb0f4, 0xf4e8ff],
        raio: 20,
        fase: .16,
        dura: 4,
      ),
    );
    await espera(.25);
    await _atravessar();
    heroi.visivel = false;
    monstro
      ..pose(Pose.ferido)
      ..treme = 1.4;
    arena
      ..focoX = mx
      ..zoom = 1.24;
    for (var i = 0; i < n - 1; i++) {
      final a = i * 137.0 + entre(-18, 18);
      final x = mx + entre(-16, 14), y = my + entre(-18, 18);
      final c = i % 3 == 2
          ? const [0x43206a, 0xd6507c, 0xff9ac0, 0xffffff]
          : cor;
      fx
        ..add(
          Risco(
            x,
            y,
            a,
            c,
            comprimento: entre(44, 74),
            largura: entre(3, 5.5),
            dura: .24,
          ),
        )
        ..faiscas(x, y, 5, c, forca: 170, dura: .35);
      final d = _dano(i, n);
      monstro
        ..vida = max(1, monstro.vida - d)
        ..piscar(Color(c[2] | 0xFF000000), .03);
      if (d > 0) arena.numero('$d', x, y - 8, c[2], tamanho: 13);
      som(i.isEven ? Efeito.corte : Efeito.faca, .45, entre(1.1, 1.7));
      arena.tremer(.06, 1.4);
      // A silhueta do rogue pisca entre um corte e outro
      if (i % 3 == 0) {
        _aparecerSombra(mx + (i.isEven ? 34 : -34), i.isOdd);
      }
      await espera(.058);
    }
    monstro.treme = 0;
    heroi.visivel = false;
    await espera(.12);
    heroi
      ..position.x = mx + 44
      ..deCostas = false
      ..visivel = true
      ..pose(Gesto.conjura);
    arena.zoom = 1.3;
    await espera(.42);
    som(Efeito.sino, .7);
    fx.add(Estrela(mx + 62, chao - 32, 0xffffff, raio: 12, dura: .2));
    await espera(.2);
    for (var i = 0; i < 9; i++) {
      fx.add(
        Risco(
          mx,
          my,
          i * 20.0 + entre(-5, 5),
          cor,
          comprimento: entre(70, 112),
          largura: entre(5, 9),
          dura: entre(.4, .65),
        ),
      );
    }
    fx
      ..add(Onda(mx, my, cor[2], raio: 110, largura: 11, dura: .55))
      ..faiscas(mx, my, 90, cor, forca: 330, dura: .9);
    arena.zoom = 1;
    _arremate(n);
    await _roubarAlmas(6);
  }

  void _aparecerSombra(double x, bool deCostas) {
    heroi
      ..position.x = x
      ..deCostas = deCostas
      ..visivel = true
      ..pose(Gesto.golpe2)
      ..piscar(Color(cor[1] | 0xFF000000), .2);
  }

  // ---------------------------------------------------------------- feiticeiro

  /// Três cristais se formam em volta do cajado e partem um a um.
  Future<void> _estilhacoArcano() async {
    const n = 3;
    heroi.pose(Gesto.conjura);
    final x = heroi.position.x + 14;
    final lugares = [
      (x - 16, chao - 82),
      (x + 6, chao - 92),
      (x + 28, chao - 82),
    ];
    for (final (i, (a, b)) in lugares.indexed) {
      fx
        ..add(Estrela(a, b, cor[3], raio: 9))
        // Parado no ar até a hora de partir
        ..add(
          Tiro(
            (a, b),
            (a + 1.5, b),
            cor,
            forma: FormaDoTiro.estilhaco,
            dura: .3 + i * .15 - i * .08,
          ),
        );
      som(Efeito.sino, .25, 1.2 + i * .2);
      await espera(.08);
    }
    await espera(.14);
    for (final (i, p) in lugares.indexed) {
      fx.add(
        Tiro(
          p,
          (mx - 8, my + (i - 1) * 8),
          cor,
          forma: FormaDoTiro.estilhaco,
          tamanho: 1.2,
          dura: .13,
        ),
      );
      som(Efeito.magia, .5, 1.2);
      await espera(.13);
      if (i < n - 1) {
        acertar(_dano(i, n), dy: (i - 1) * 8.0, batida: Efeito.gelo);
        await espera(.02);
      }
    }
    _arremate(n, batida: Efeito.gelo);
    fx.faiscas(mx, my, 30, cor, forca: 220, dura: .7);
    await espera(.35);
  }

  /// Uma faísca que quica pelo cenário antes de acertar.
  Future<void> _faiscaTravessa() async {
    heroi.pose(Gesto.golpe2);
    await espera(Gesto.golpe2.preparo);
    var de = ponta(Gesto.golpe2, 2);
    final v = arena.vista;
    final volta = [
      (mx - 42, chao - 4.0),
      (mx - 4, max(v.top + 44, chao - 112)),
      (mx + 36, chao - 6.0),
      (mx - 50, chao - 74.0),
      (mx - 6, my),
    ];
    for (final (i, p) in volta.indexed) {
      fx.add(
        Tiro(
          de,
          p,
          cor,
          forma: FormaDoTiro.orbe,
          tamanho: .8 + i * .16,
          dura: .13,
        ),
      );
      som(Efeito.magia, .35, 1.2 + i * .15);
      await espera(.13);
      de = p;
      if (i < volta.length - 1) {
        fx
          ..add(Estrela(p.$1, p.$2, cor[3], raio: 10))
          ..faiscas(p.$1, p.$2, 9, cor, forca: 120);
      }
    }
    _arremate(1, batida: Efeito.magia);
    fx.faiscas(mx, my, 34, cor, forca: 230, dura: .8);
    await espera(.35);
  }

  Future<void> _bolaDeFogo() async {
    heroi.pose(Gesto.golpe3);
    final p = ponta(Gesto.golpe3, 2);
    som(Efeito.labareda, .6, .8);
    // Cresce acima do cajado e voa em curva.
    fx.add(
      Sol(
        (k) {
          final u = max(0.0, (k - .55) / .45);
          return (
            p.$1 + (mx - p.$1) * u,
            p.$2 - 12 + (my - p.$2 + 12) * u * u - sin(u * pi) * 16,
          );
        },
        cor,
        raio: 11,
        dura: .75,
      ),
    );
    await espera(.75 * .55);
    som(Efeito.vento, .6, .8);
    await espera(.75 * .45);
    _explodir(1);
    _arremate(1, batida: Efeito.labareda);
    await espera(.4);
  }

  /// Bola de fogo que se abre no monstro.
  void _explodir(double t) {
    som(Efeito.labareda, .9, .8);
    fx
      ..add(Onda(mx, my, cor[3], raio: 34 * t, largura: 14 * t, dura: .3))
      ..add(Onda(mx, my, cor[1], raio: 52 * t, largura: 12 * t, dura: .45))
      ..chamas(mx, my + 6, (46 * t).round(), largura: 24 * t, forca: 1.4)
      ..faiscas(mx, my, (40 * t).round(), cor, forca: 230 * t, dura: .8);
    for (var i = 0; i < 6 * t; i++) {
      fx.add(
        Estaca(
          mx + entre(-26, 26) * t,
          chao,
          cor,
          altura: entre(18, 42) * t,
          largura: 7,
          dura: entre(.4, .8),
        ),
      );
    }
  }

  /// Lanças de gelo caem do alto, em diagonal, e prendem o monstro.
  Future<void> _lancasDeGelo() async {
    const n = 5;
    heroi.pose(Gesto.golpe2);
    _neve(1.1);
    await espera(Gesto.golpe2.preparo);
    for (var i = 0; i < n - 1; i++) {
      final x = mx + const [-16.0, 10.0, -4.0, 16.0][i];
      fx.add(
        Tiro(
          (x - 74, chao - 158),
          (x - 4, chao - 16),
          cor,
          forma: FormaDoTiro.estilhaco,
          tamanho: 1.6,
          dura: .15,
        ),
      );
      await espera(.12);
      acertar(
        _dano(i, n),
        dx: x - mx + 8,
        dy: 6,
        forca: .9,
        batida: Efeito.gelo,
        empurra: false,
      );
      fx.add(
        Estaca(
          x,
          chao,
          cor,
          altura: 24,
          largura: 6,
          inclina: -9,
          firme: true,
          dura: .9 - i * .12,
        ),
      );
    }
    _congelar(.62);
    heroi.pose(Gesto.golpe3);
    await espera(.6);
    _estilhacar(44);
    _arremate(n, batida: Efeito.gelo);
    await espera(.35);
  }

  /// Uma serpente enorme sai do chão, se enrola no monstro e dá o bote.
  Future<void> _abracoDaSerpente() async {
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    final x = mx, alto = arena.tipo.altura;
    fx
      ..add(Rachadura(x, chao, cor, quantas: 8))
      ..pedras(x, 14)
      ..poeira(x, 18);
    som(Efeito.estrondo, .5, 1.2);
    som(Efeito.gosma, .8, .6);
    arena.tremer(.4, 1.8);
    // Sobe em espiral. A volta de trás passa atrás do monstro.
    (double, double) espiral(double f) {
      if (f > .8) {
        // Do alto, desce sobre a cabeça.
        final u = (f - .8) / .2;
        return (x - 26 + 22 * u, chao - alto - 34 + 30 * u * u);
      }
      final u = f / .8;
      return (
        x - cos(u * 4.5 * pi) * (26 - 2 * u) * min(1, u * 6 + .2),
        chao + 2 - u * (alto + 36),
      );
    }

    fx.add(
      Serpente(espiral, cor, grossura: 7, corpo: .95, chegada: .62, dura: 1.9),
    );
    monstro.treme = 1;
    for (var i = 0; i < 3; i++) {
      await espera(.26);
      acertar(
        _dano(i, 4),
        dy: 14 - i * 12.0,
        forca: .9,
        batida: Efeito.gosma,
        empurra: false,
      );
    }
    await espera(.4);
    monstro.treme = 0;
    _nuvemDeVeneno();
    _arremate(4, dy: -12, batida: Efeito.mastigar);
    fx.bolhas(mx, my, 24, cor, largura: 32);
    await espera(.5);
  }

  /// Uma nuvem negra se fecha sobre o monstro, e os raios caem nela.
  Future<void> _chamadoDaTempestade() async {
    const n = 6;
    heroi.pose(Gesto.golpe2);
    await espera(Gesto.golpe2.preparo);
    final y = chao - 116;
    _tempestade(mx, y, 46, 2.4);
    await espera(.4);
    heroi.pose(Gesto.conjura);
    for (var i = 0; i < n - 1; i++) {
      final x = mx + const [-18.0, 14.0, -6.0, 20.0, -12.0][i];
      fx
        ..add(Relampago((x + entre(-12, 12), y + 8), (x, chao), cor, ramos: 1))
        ..faiscas(x, chao, 10, cor, de: -170, ate: -10, forca: 160);
      som(Efeito.trovao, .4, entre(1, 1.4));
      acertar(
        _dano(i, n),
        dx: x - mx + 8,
        dy: entre(-8, 8),
        forca: .9,
        batida: Efeito.golpe,
        empurra: false,
      );
      await espera(.13);
    }
    await espera(.22);
    fx
      ..add(Relampago((mx, y), (mx, chao), cor, largura: 7, ramos: 4, dura: .4))
      ..add(Coluna(mx, chao, cor, largura: 26, dura: .4));
    _arremate(n, batida: Efeito.trovao);
    await espera(.45);
  }

  void _tempestade(double x, double y, double largura, double dura) {
    som(Efeito.trovao, .4, .6);
    fx
      ..add(
        Nuvem(
          x,
          y,
          const [0x1a1c34, 0x2f3558, 0x4d5582, 0x7a84b4],
          largura: largura,
          altura: 19,
          dura: dura,
          opacidade: .95,
          bolas: 11,
        ),
      )
      ..add(
        Emissor(dura - .5, .02, (_) {
          fx.particula(
            Particula(
              x + entre(-largura, largura),
              y + 10,
              vx: -30,
              vy: entre(230, 300),
              freio: 0,
              dura: (chao - y - 12) / 260,
              cores: const [0x8fb8e8, 0x566f9a],
              risca: true,
            ),
          );
        }),
      );
  }

  /// Um sol nasce sobre o monstro, clareia tudo e despenca.
  Future<void> _solDoMeioDia() async {
    heroi.pose(Gesto.golpe2);
    await espera(Gesto.golpe2.preparo);
    heroi.pose(Gesto.conjura);
    final v = arena.vista;
    final alto = max(v.top + 52, chao - 126);
    const dura = 1.7;
    arena
      ..escurecer(.55, 0x5a1c08)
      ..focoX = mx - 20;
    som(Efeito.labareda, .8, .55);
    fx.add(
      Sol(
        (k) {
          final u = max(0.0, (k - .78) / .22);
          return (mx - 2, alto + (chao - 20 - alto) * u * u);
        },
        cor,
        raio: 27,
        dura: dura,
      ),
    );
    // O calor sobe do chão antes da queda.
    fx.add(
      Emissor(
        dura * .8,
        .05,
        (_) => fx.chamas(mx + entre(-40, 40), chao, 2, largura: 6, forca: 1.3),
      ),
    );
    monstro.treme = 1;
    await espera(dura * .4);
    acertar(_dano(0, 3), forca: .9, batida: Efeito.labareda, empurra: false);
    await espera(dura * .3);
    acertar(_dano(1, 3), forca: .9, batida: Efeito.labareda, empurra: false);
    await espera(dura * .3);
    monstro.treme = 0;
    _explodir(1.7);
    fx
      ..add(Coluna(mx, chao, cor, largura: 64, dura: .8))
      ..add(Onda(mx, my, cor[2], raio: 120, largura: 14, dura: .6))
      ..add(
        Emissor(
          1,
          .03,
          (_) => fx.chamas(mx + entre(-44, 44), chao, 3, largura: 6),
        ),
      );
    _arremate(3, batida: Efeito.labareda);
    await espera(.75);
  }

  /// Um buraco negro engole a luz, o monstro e, por fim, ele mesmo.
  Future<void> _fimDaLuz() async {
    const n = 5;
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    final (p, y) = (ponta(Gesto.golpe3, 3), my - 6);
    fx.add(
      Tiro(p, (mx, y), cor, forma: FormaDoTiro.orbe, tamanho: 1.2, dura: .4),
    );
    som(Efeito.magia, .6, .5);
    await espera(.4);
    arena
      ..escurecer(.95, 0x020106)
      ..focoX = mx
      ..zoom = 1.16;
    som(Efeito.carga, .7, .55);
    heroi.pose(Gesto.carrega);
    final x = mx;
    fx.add(BuracoNegro(x, y, cor, raio: 25, dura: 2.2));
    monstro
      ..treme = 2
      ..tinta = const Color(0x8836186A);
    for (var i = 0; i < n - 1; i++) {
      await espera(.34);
      acertar(_dano(i, n), forca: .9, batida: Efeito.fantasma, empurra: false);
      fx.add(Onda(x, y, cor[1], raio: 60, largura: 3, dura: .4));
    }
    // Encolhe com o buraco
    await anima(.5, (k) => monstro.scale = Vector2.all(1 - .8 * k * k));
    monstro
      ..treme = 0
      ..visivel = false;
    await espera(.34);
    monstro
      ..visivel = true
      ..tinta = null
      ..scale = Vector2.all(1);
    arena.zoom = 1;
    fx
      ..add(Onda(x, y, cor[3], raio: 140, largura: 16, dura: .6))
      ..add(Onda(x, y, cor[1], raio: 100, largura: 12, dura: .5))
      ..add(Coluna(x, chao, cor, largura: 50, dura: .7))
      ..faiscas(x, y, 110, cor, forca: 340, dura: 1);
    _arremate(n);
    await _roubarAlmas(8);
  }

  // ------------------------------------------------------------------- bárbaro

  /// Avança girando com o machado aberto.
  Future<void> _girar(double ate, int voltas, int n, {double raio = 48}) async {
    final de = heroi.position.x;
    heroi.pose(Gesto.giro);
    unawaited(
      anima(voltas * .15, (k) => heroi.position.x = de + (ate - de) * k),
    );
    for (var i = 0; i < voltas; i++) {
      final ida = i.isEven;
      fx.add(
        Corte(
          heroi.position.x,
          chao - 30,
          cor,
          raio: raio,
          largura: raio * .36,
          de: ida ? 200 : 20,
          ate: ida ? -20 : 200,
          achata: .34,
          dura: .26,
        ),
      );
      fx.poeira(heroi.position.x, 5);
      som(Efeito.vento, .6, .8);
      await espera(.15);
      if (heroi.position.x > mx - 74) {
        acertar(
          _dano(min(i, n - 2), n) ~/ (i >= n - 1 ? 2 : 1),
          forca: .9,
          dy: entre(-8, 8),
        );
      }
    }
  }

  Future<void> _giroDoNorte() async {
    const n = 4;
    await _girar(mx - 46, 4, n);
    await _gesto(Gesto.golpe3, escala: 1.15);
    _arremate(n);
    await espera(.3);
  }

  /// Uma pancada só, que joga o monstro longe.
  Future<void> _pancadaBruta() async {
    await investir(mx - 46);
    heroi.pose(Gesto.golpe2);
    await espera(.05);
    som(Efeito.rugido, .4, 1.2);
    await espera(.05);
    lamina(Gesto.golpe2, escala: 1.4);
    acertar(
      _dano(0, 2),
      forca: 1.8,
      dy: -4,
      batida: Efeito.pancada,
      empurra: false,
    );
    fx.add(Estrela(mx - 8, my, 0xffffff, raio: 30, dura: .2));
    await _lancar(72, dura: .6);
    _arremate(2, dy: 8, batida: Efeito.pancada);
    await espera(.3);
  }

  /// Engancha o monstro, puxa e abre um talho.
  Future<void> _talhoFundo() async {
    await investir(mx - 52);
    await _gesto(Gesto.golpe1, escala: 1.15);
    acertar(_dano(0, 2), empurra: false);
    fx.sangue(mx - 8, my, 16);
    await espera(.1);
    final de = mx;
    await anima(.12, (k) => monstro.position.x = de - 12 * k);
    await _gesto(Gesto.golpe3, escala: 1.35);
    _arremate(2);
    fx.sangue(mx - 6, my, 64, forca: 210);
    som(Efeito.gosma, .6, 1.2);
    // O corte continua jorrando
    fx.add(
      Emissor(
        .7,
        .04,
        (_) => fx.sangue(mx - 8, my, 4, de: -130, ate: -50, forca: 150),
      ),
    );
    await espera(.45);
  }

  /// Cai com a marreta e abre o chão debaixo do monstro.
  Future<void> _rachaChao() async {
    await _saltar(mx - 52, 58);
    await _cair(mx - 48);
    som(Efeito.estrondo, .9, .9);
    fx
      ..add(Rachadura(mx - 18, chao, Tintas.pedra, quantas: 11, alcance: 42))
      ..add(Onda.rasteira(mx - 20, chao, 0xfff4d0, raio: 80))
      ..pedras(mx - 14, 22);
    arena
      ..tremer(.4, 3)
      ..pausa = .1;
    acertar(_dano(0, 2), batida: Efeito.pancada, empurra: false);
    await espera(.2);
    for (final (dx, h) in const [
      (-22.0, 22.0),
      (20.0, 26.0),
      (-10.0, 36.0),
      (10.0, 40.0),
      (0.0, 50.0),
    ]) {
      fx
        ..add(
          Estaca(
            mx + dx,
            chao,
            Tintas.pedra,
            altura: h,
            largura: 8,
            inclina: dx * .4,
            firme: true,
            dura: .7,
          ),
        )
        ..pedras(mx + dx, 4);
      await espera(.03);
    }
    _arremate(2, batida: Efeito.pancada);
    await espera(.55);
  }

  /// Giros, um corte que levanta e a espada do clã, gigante, que cai do céu.
  Future<void> _furiaDoCla() async {
    const n = 6;
    await _girar(mx - 48, 5, n, raio: 58);
    await _gesto(Gesto.golpe2, escala: 1.5);
    acertar(_dano(4, n), forca: 1.5, empurra: false);
    unawaited(_lancar(34, dura: .4));
    await _saltar(mx - 48, 60, dura: .3);
    heroi.pose(Gesto.salto);
    await _armaDoCeu(escala: 3.4, dura: .5);
    await _cair(mx - 46);
    _arremate(n);
    await espera(.45);
  }

  /// A arma do herói, enorme e feita de luz, cai de ponta sobre o monstro.
  Future<void> _armaDoCeu({
    required double escala,
    required double dura,
  }) async {
    final imagem = await imagemDaArma(arma);
    final x = mx, alto = chao - 40;
    final ate = 1 - .12 / dura;
    fx.add(
      ArmaEspectral(
        imagem,
        (k) {
          final u = max(0.0, (k - ate + .22) / .22).clamp(0, 1).toDouble();
          return ((x, alto - 130 * (1 - u * u)), 180);
        },
        cor,
        escala: escala,
        dura: dura + .15,
      ),
    );
    som(Efeito.sino, .5, .7);
    await espera(dura - .1);
    som(Efeito.vento, 1, .6);
  }

  /// O grito derruba a montanha: blocos de gelo caem do céu.
  Future<void> _avalanche() async {
    const n = 7;
    heroi.pose(Gesto.conjura);
    som(Efeito.rugido, .6, .9);
    fx.add(Onda(heroi.position.x, chao - 34, cor[2], raio: 70, largura: 5));
    _neve(2.2, forca: 2);
    arena.tremer(.8, 1.4);
    await espera(.45);
    for (var i = 0; i < n - 1; i++) {
      final x = mx + const [-20.0, 14.0, -4.0, 22.0, -12.0, 6.0][i];
      _blocoQueCai(x, 5.0 + i);
      await espera(.12);
      if (i > 0) {
        acertar(
          _dano(i - 1, n),
          dx: entre(-8, 14),
          forca: .9,
          batida: Efeito.pancada,
          empurra: false,
        );
      }
    }
    await espera(.14);
    _congelar(1);
    await _saltar(mx - 48, 70);
    await _cair(mx - 44);
    fx.add(
      Corte(
        mx - 26,
        chao - 44,
        cor,
        raio: 58,
        largura: 30,
        de: -150,
        ate: 66,
        dura: .45,
      ),
    );
    _estilhacar(70);
    _arremate(n, batida: Efeito.gelo);
    await _fileira(
      mx + 10,
      mx + 46,
      cor,
      firme: true,
      altura: 20,
      cresce: -2,
      dura: .5,
    );
    await espera(.2);
  }

  void _blocoQueCai(double x, double raio) {
    final alto = chao - 190;
    fx.add(
      Sol(
        (k) => (x - 18 * (1 - k), alto + (chao - 8 - alto) * k * k),
        cor,
        raio: raio,
        dura: .26,
        gelado: true,
      ),
    );
    Future<void> cair() async {
      await espera(.26);
      fx
        ..faiscas(x, chao - 6, 12, cor, de: -170, ate: -10, forca: 170)
        ..add(Onda.rasteira(x, chao, cor[2], raio: 26, largura: 4))
        ..poeira(x, 6, cor: cor.reversed.toList());
      som(Efeito.gelo, .3, entre(.8, 1.2));
      arena.tremer(.12, 2);
    }

    unawaited(cair());
  }

  /// A marreta abre um vulcão debaixo do monstro.
  Future<void> _erupcao() async {
    const n = 6;
    const magma = [0x7a1a0c, 0xe0601e, 0xffae3c, 0xfff2a8];
    await _saltar(mx - 54, 64);
    await _cair(mx - 50);
    som(Efeito.estrondo, 1, .8);
    final x = mx;
    fx
      ..add(Rachadura(x - 20, chao, magma, quantas: 13, alcance: 50))
      ..add(Rachadura(x + 14, chao, magma, quantas: 9, alcance: 38))
      ..add(Onda.rasteira(x - 20, chao, magma[2], raio: 90));
    arena
      ..tremer(1.4, 2)
      ..escurecer(.68, 0x2a0804)
      ..pausa = .1;
    acertar(_dano(0, n), batida: Efeito.pancada, empurra: false);
    // O chão ferve antes de estourar
    fx.add(
      Emissor(
        .55,
        .03,
        (_) => fx.chamas(x + entre(-34, 34), chao, 2, largura: 4),
      ),
    );
    som(Efeito.carga, .5, .8);
    await espera(.6);
    som(Efeito.labareda, 1, .6);
    monstro
      ..pose(Pose.ferido)
      ..treme = 2;
    unawaited(anima(1, (k) => monstro.position.y = chao - sin(k * pi) * 30));
    fx
      ..add(Coluna(x, chao, magma, largura: 46, dura: 1.2))
      ..add(
        Emissor(1, .025, (_) {
          fx
            ..chamas(x, chao - 6, 5, largura: 16, forca: 3.4)
            ..particula(
              Particula(
                x + entre(-8, 8),
                chao - 20,
                vx: entre(-120, 120),
                vy: -entre(180, 330),
                peso: 460,
                freio: .3,
                dura: 1.6,
                tamanho: entre(3, 6).floorToDouble(),
                cores: [magma[3], magma[2], magma[1], magma[0]],
                quica: true,
              ),
            );
        }),
      );
    for (var i = 1; i < n - 1; i++) {
      acertar(
        _dano(i, n),
        dx: entre(-6, 14),
        dy: entre(-12, 8),
        forca: 1,
        cor: magma,
        batida: Efeito.labareda,
        empurra: false,
      );
      arena.tremer(.25, 2.4);
      await espera(.22);
    }
    await espera(.14);
    monstro
      ..treme = 0
      ..position.y = chao;
    for (final dx in const [-34.0, -18.0, 0.0, 18.0, 34.0]) {
      fx.add(
        Estaca(
          x + dx,
          chao,
          magma,
          altura: 52 - dx.abs() * .8,
          largura: 10,
          dura: .8,
        ),
      );
    }
    _arremate(n, cor: magma, batida: Efeito.pancada);
    fx.add(
      Emissor(
        1,
        .04,
        (_) => fx.chamas(x + entre(-40, 40), chao, 3, largura: 4),
      ),
    );
    await espera(.7);
  }

  /// O martelo sobe girando, a tempestade se fecha, e ele volta gigante.
  Future<void> _marteloDosCeus() async {
    const n = 7;
    final v = arena.vista;
    heroi.pose(Gesto.golpe2);
    await espera(Gesto.golpe2.preparo);
    final imagem = await imagemDaArma(arma);
    final (px, py) = ponta(Gesto.golpe2, 2);
    fx.add(
      ArmaEspectral(
        imagem,
        (k) => ((px + (mx - px) * k, py - 190 * k), k * 1080),
        cor,
        escala: 1,
        dura: .5,
      ),
    );
    som(Efeito.vento, .9, .8);
    heroi.pose(Gesto.conjura);
    await espera(.4);
    fx
      ..add(
        Nuvem(
          v.center.dx,
          v.top + 26,
          Tintas.marinho,
          largura: 104,
          altura: 27,
          dura: 3.6,
          opacidade: .95,
          bolas: 15,
          atras: true,
        ),
      )
      ..add(
        Nuvem(
          mx,
          v.top + 20,
          const [0x1a1c34, 0x2f3558, 0x4d5582, 0x7a84b4],
          largura: 60,
          altura: 20,
          dura: 3.4,
          opacidade: .9,
        ),
      );
    som(Efeito.trovao, .6, .6);
    arena.focoX = mx - 20;
    await espera(.45);
    for (var i = 0; i < n - 1; i++) {
      final x = mx + const [-30.0, 24.0, -10.0, 34.0, -22.0, 8.0][i];
      _raio(x, largura: 3);
      acertar(
        _dano(i, n),
        dx: (x - mx) * .4 + 8,
        forca: 1,
        batida: Efeito.golpe,
        empurra: false,
      );
      arena
        ..tremer(.14, 2)
        ..clarao(.12, cor[3]);
      await espera(.13);
    }
    await espera(.2);
    arena
      ..escurecer(.9)
      ..zoom = 1.08;
    // Os raios seguram o martelo no alto antes da queda.
    fx.add(
      Emissor(.5, .06, (_) {
        final y = chao - 150;
        fx.add(
          Relampago(
            (mx + entre(-70, 70), v.top),
            (mx + entre(-16, 16), y),
            cor,
            largura: 1.5,
            dura: .14,
          ),
        );
      }),
    );
    await _armaDoCeu(escala: 4, dura: .75);
    arena.zoom = 1;
    fx
      ..add(Coluna(mx, chao, cor, largura: 72, dura: .8))
      ..add(Onda(mx, chao - 30, cor[2], raio: 140, largura: 16, dura: .6));
    for (var i = 0; i < 9; i++) {
      final a = -pi * (i + .5) / 9;
      fx.add(
        Relampago(
          (mx, chao - 14),
          (mx + cos(a) * entre(60, 110), chao + sin(a) * entre(50, 120)),
          cor,
          largura: 3,
          dura: entre(.3, .6),
        ),
      );
    }
    _raio(mx, largura: 9);
    _arremate(n, batida: Efeito.trovao);
    fx.faiscas(mx, chao - 20, 90, cor, de: -180, ate: 0, forca: 340, dura: 1);
    await espera(.75);
  }

  // ------------------------------------------------------------------ arqueiro

  /// Mira com calma: o alvo se fecha, e a flecha não erra.
  Future<void> _tiroCerteiro() async {
    heroi.pose(Gesto.carrega);
    for (var i = 0; i < 3; i++) {
      fx.add(Mira(mx - 4, my, cor, raio: 30 - i * 8, dura: .26));
      som(Efeito.sino, .2, 1.1 + i * .2);
      await espera(.17);
    }
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    await atirar(Gesto.golpe3, tamanho: 1.8, dura: .1);
    _arremate(1);
    fx.add(Risco(mx, my, 0, cor, comprimento: 60, largura: 5, dura: .3));
    await espera(.35);
  }

  /// Atravessa o monstro e segue até sumir.
  Future<void> _flechaPerfurante() async {
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    final (x, y) = ponta(Gesto.golpe3, 3);
    final fim = arena.bordaDireita + 40;
    fx
      ..add(Tiro((x, y), (fim, y), cor, tamanho: 2, dura: .22))
      ..add(Estocada(x, y, cor, comprimento: fim - x, largura: 6, dura: .5));
    som(Efeito.corda, .8, .8);
    await espera(.09);
    for (var i = 0; i < 4; i++) {
      fx.add(
        Onda(
          mx - 30 + i * 22,
          y,
          cor[3 - i % 3],
          raio: 18 - i * 2,
          achata: 1.7,
          largura: 3,
          dura: .24 + i * .05,
        ),
      );
    }
    _arremate(1, dy: y - my);
    fx.faiscas(mx + 12, y, 26, cor, de: -40, ate: 40, forca: 260);
    await espera(.35);
  }

  /// Atira para o alto e espera a chuva.
  Future<void> _atirarParaCima({double tamanho = 1.2}) async {
    heroi.pose(Gesto.conjura);
    await espera(Gesto.conjura.tempo * 2);
    final (x, y) = ponta(Gesto.conjura, 2);
    fx.add(Tiro((x, y), (x + 170, y - 190), cor, tamanho: tamanho, dura: .3));
    som(Efeito.corda, .7);
    await espera(.34);
  }

  Future<void> _chuvaDeEspinhos() async {
    const n = 8;
    await _atirarParaCima();
    for (var i = 0; i < n - 1; i++) {
      final x = mx + const [-18.0, 8.0, -6.0, 18.0, -12.0, 14.0, 2.0][i];
      fx.add(
        Tiro(
          (x - 46, chao - 180),
          (x, chao - 12),
          cor,
          forma: FormaDoTiro.espinho,
          tamanho: 1.1,
          dura: .15,
        ),
      );
      som(Efeito.vento, .3, 1.6);
      await espera(.09);
      acertar(
        _dano(i, n),
        dx: x - mx + 8,
        dy: entre(-10, 8),
        forca: .7,
        empurra: false,
      );
      fx.sangue(x, my, 7, forca: 110);
    }
    await espera(.16);
    // Os espinhos brotam de dentro para fora
    for (final (dx, h, l) in const [
      (-14.0, 30.0, -14.0),
      (12.0, 32.0, 14.0),
      (-4.0, 44.0, -5.0),
      (5.0, 40.0, 6.0),
    ]) {
      fx.add(
        Estaca(
          mx + dx,
          chao,
          Tintas.vinho,
          altura: h,
          largura: 5,
          inclina: l,
          firme: true,
          dura: .55,
        ),
      );
    }
    _arremate(n);
    fx.sangue(mx, my, 56, de: -180, ate: 0, forca: 200);
    await espera(.45);
  }

  Future<void> _rajada() async {
    const n = 7;
    for (var i = 0; i < n - 1; i++) {
      final g = i.isEven ? Gesto.golpe1 : Gesto.golpe2;
      heroi.pose(g);
      // Já com a flecha no arco, para sair mais rápido
      await espera(.05);
      final (x, y) = ponta(g, 2);
      final dy = const [0.0, 6.0, -10.0, 10.0, -4.0, 4.0][i];
      fx.add(Tiro((x, y), (mx - 8, my + dy), cor, dura: .1));
      som(Efeito.corda, .5, 1.1 + i * .05);
      unawaited(
        espera(.1).then(
          (_) => acertar(_dano(i, n), dy: dy, forca: .7, empurra: i.isEven),
        ),
      );
      await espera(.07);
    }
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    await atirar(Gesto.golpe3, tamanho: 2, dura: .1);
    _arremate(n);
    await espera(.35);
  }

  /// Três flechas que viram víboras no caminho.
  Future<void> _ninhoDeViboras() async {
    const n = 4;
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    final (x, y) = ponta(Gesto.golpe3, 3);
    som(Efeito.corda, .8);
    som(Efeito.gosma, .7, .7);
    for (var i = 0; i < 3; i++) {
      final alto = const [-52.0, 0.0, 34.0][i],
          dy = const [-14.0, 0.0, 12.0][i];
      final (ax, ay) = (mx - 6, my + dy);
      fx.add(
        Serpente(
          (f) => (
            x + (ax - x) * f,
            min(
              chao - 3,
              y +
                  (ay - y) * f +
                  sin(f * pi) * alto +
                  sin(f * 15 + i) * 6 * (1 - f),
            ),
          ),
          cor,
          grossura: 4,
          corpo: .55,
          chegada: .42 + i * .1,
          dura: 1.1,
        ),
      );
    }
    for (var i = 0; i < 3; i++) {
      await espera(i == 0 ? .46 : .11);
      acertar(
        _dano(i, n),
        dy: const [-14.0, 0.0, 12.0][i],
        batida: Efeito.mastigar,
        empurra: false,
      );
    }
    _nuvemDeVeneno();
    await espera(.35);
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    await atirar(Gesto.golpe3, tamanho: 1.8, dura: .1);
    _arremate(n, batida: Efeito.gosma);
    fx.bolhas(mx, my, 24, cor, largura: 32);
    await espera(.4);
  }

  Future<void> _nevasca() async {
    const n = 5;
    _neve(2.4, forca: 3);
    som(Efeito.vento, .8, .5);
    await espera(.25);
    for (var i = 0; i < 3; i++) {
      final g = i.isEven ? Gesto.golpe1 : Gesto.golpe2;
      heroi.pose(g);
      await espera(g.preparo);
      await atirar(
        g,
        forma: FormaDoTiro.estilhaco,
        tamanho: 1.2,
        dura: .1,
        dy: const [0.0, 8.0, -8.0][i],
      );
      acertar(
        _dano(i, n),
        dy: const [0.0, 8.0, -8.0][i],
        batida: Efeito.gelo,
        empurra: false,
      );
      fx.add(
        Estaca(
          mx + const [-16.0, 14.0, 0.0][i],
          chao,
          cor,
          altura: 26,
          largura: 7,
          inclina: const [-6.0, 7.0, 0.0][i],
          firme: true,
          dura: 1.2 - i * .2,
        ),
      );
    }
    _congelar(.95);
    arena
      ..zoom = 1.16
      ..focoX = (heroi.position.x + mx) / 2;
    heroi.pose(Gesto.carrega);
    await espera(.55);
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    await atirar(
      Gesto.golpe3,
      forma: FormaDoTiro.estilhaco,
      tamanho: 2.4,
      dura: .12,
    );
    arena.zoom = 1;
    _estilhacar(70);
    _arremate(n, batida: Efeito.gelo);
    await espera(.4);
  }

  /// A flecha vira uma ave de fogo, que atravessa o monstro, sobe e mergulha.
  Future<void> _vooDaFenix() async {
    heroi.pose(Gesto.golpe3);
    await espera(Gesto.golpe3.preparo);
    final p = ponta(Gesto.golpe3, 3);
    final borda = arena.bordaDireita + 30;
    som(Efeito.corda, .8, .8);
    som(Efeito.labareda, .9, .8);
    fx
      ..add(Fenix(p, (borda, my - 6), cor, tamanho: 1.1, dura: .55))
      ..add(Onda(p.$1, p.$2, cor[2], raio: 40, largura: 7, dura: .3));
    await espera(.38);
    acertar(_dano(0, 3), forca: 1.4, batida: Efeito.labareda);
    fx.chamas(mx, my + 8, 30, largura: 18);
    await espera(.4);
    // Volta por cima, da direita para a esquerda, e mergulha
    final v = arena.vista;
    final alto = max(v.top + 40, chao - 140);
    arena
      ..escurecer(.7, 0x2a0804)
      ..focoX = mx - 10;
    som(Efeito.fantasma, .5, 1.5);
    fx.add(
      Fenix(
        (v.left - 20, alto + 40),
        (mx - 40, alto),
        cor,
        tamanho: 1.5,
        dura: .6,
      ),
    );
    await espera(.6);
    fx.add(
      Fenix((mx - 40, alto), (mx + 2, chao - 14), cor, tamanho: 1.8, dura: .24),
    );
    som(Efeito.vento, 1, .7);
    await espera(.24);
    _explodir(1.5);
    fx.add(Coluna(mx, chao, cor, largura: 44, dura: .7));
    acertar(_dano(1, 3), forca: 1, batida: Efeito.labareda, empurra: false);
    _arremate(3, batida: Efeito.labareda);
    // Penas em brasa
    fx.add(
      Emissor(1, .03, (_) {
        fx.particula(
          Particula(
            mx + entre(-60, 60),
            chao - entre(60, 130),
            vx: entre(-16, 16),
            vy: entre(16, 40),
            freio: .2,
            dura: entre(.8, 1.4),
            tamanho: algum(const [1, 2, 3]),
            cores: [cor[3], cor[2], cor[1], cor[0]],
          ),
        );
      }),
    );
    await espera(.7);
  }

  /// A flecha racha o céu, e pela fenda cai a tempestade.
  Future<void> _ceuPartido() async {
    const n = 11;
    await _atirarParaCima(tamanho: 1.8);
    final v = arena.vista;
    final y = max(v.top + 30, chao - 150);
    arena
      ..clarao(.45, cor[3])
      ..tremer(.5, 2.4)
      ..focoX = mx - 14;
    som(Efeito.trovao, 1, .7);
    // A fenda no céu
    fx
      ..add(
        Relampago(
          (v.left - 10, y + 12),
          (v.right + 10, y - 8),
          cor,
          largura: 5,
          torcao: 10,
          ramos: 5,
          dura: .5,
        ),
      )
      ..add(
        Nuvem(
          mx - 20,
          y - 14,
          Tintas.marinho,
          largura: 100,
          altura: 24,
          dura: 3.4,
          opacidade: .95,
          bolas: 15,
          atras: true,
        ),
      )
      ..add(
        Emissor(2.4, .09, (_) {
          fx.add(
            Relampago(
              (mx - 90, y + entre(-4, 8)),
              (mx + 60, y + entre(-8, 6)),
              cor,
              largura: 1.6,
              torcao: 8,
              dura: .14,
              atras: true,
            ),
          );
        }),
      );
    await espera(.5);
    for (var i = 0; i < n - 1; i++) {
      final x =
          mx +
          const [
            -26.0,
            12.0,
            -8.0,
            24.0,
            -18.0,
            4.0,
            18.0,
            -14.0,
            28.0,
            -2.0,
          ][i];
      fx
        ..add(Tiro((x - 34, y), (x, chao - 8), cor, tamanho: 1.4, dura: .11))
        ..add(Relampago((x - 34, y), (x, chao), cor, largura: 1.5, dura: .2));
      await espera(.075);
      acertar(
        _dano(i, n),
        dx: (x - mx) * .5 + 8,
        dy: entre(-12, 10),
        forca: .8,
        batida: Efeito.golpe,
        empurra: false,
      );
      fx.faiscas(x, chao - 4, 6, cor, de: -160, ate: -20, forca: 150);
      if (i.isEven) som(Efeito.trovao, .3, entre(1.1, 1.5));
      arena.tremer(.1, 1.8);
    }
    arena.escurecer(.92);
    heroi.pose(Gesto.golpe3);
    await espera(.42);
    for (final dx in const [-14.0, 14.0, 0.0]) {
      fx.add(
        Relampago(
          (mx + dx * 2, y - 10),
          (mx + dx * .4, chao),
          cor,
          largura: dx == 0 ? 11 : 6,
          torcao: 7,
          ramos: 4,
          dura: .5,
        ),
      );
    }
    fx
      ..add(Coluna(mx, chao, cor, largura: 66, dura: .75))
      ..add(Onda(mx, chao - 30, cor[2], raio: 130, largura: 15, dura: .6))
      ..faiscas(mx, chao - 20, 90, cor, de: -180, ate: 0, forca: 330, dura: 1);
    som(Efeito.trovao, 1, .6);
    _arremate(n, batida: Efeito.trovao);
    await espera(.75);
  }
}
