import 'dart:async';
import 'dart:math';
import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';

import 'equipamento.dart';
import 'progresso.dart';
import 'som.dart';

/// Um pixel da interface, em pontos da tela: o mesmo tamanho de um pixel do
/// cenário. Bordas, cantos e ícones usam só múltiplos dele.
const umPixel = 2.0;

/// As mesmas cores usadas em tool/gerar_arte.py.
///
/// Cada uma tem um papel só. O ouro é o que a pessoa deve tocar agora, a moeda e
/// o XP. O que está escolhido fica aceso pela fogueira ([brasa] e [bronze]).
abstract final class Cores {
  static const noite = Color(0xFF0D0B1E);
  static const contorno = Color(0xFF0F0B18);
  static const painel = Color(0xFF1D1830);
  static const cartao = Color(0xFF332D49);
  static const linha = Color(0xFF3A3352);
  static const borda = Color(0xFF56506E);
  static const osso = Color(0xFFFFF4D0);
  static const texto = Color(0xFFC9C2DA);
  static const apagado = Color(0xFF9189AC);
  static const ouro = Color(0xFFDCA03F);
  static const ouroClaro = Color(0xFFFFDF83);
  static const ouroEscuro = Color(0xFFA8692A);
  static const tintaNoOuro = Color(0xFF2A1408);
  static const brasaEscura = Color(0xFF452A2C);
  static const brasa = Color(0xFF5C3528);
  static const brasaClara = Color(0xFF8A5836);
  static const bronze = Color(0xFFD39A5C);
  static const perigo = Color(0xFFFF8A6B);
  static const perdido = Color(0xFFC4655A);
  static const bom = Color(0xFF9BE08A);
  static const forca = ouro;
  static const destreza = Color(0xFF8CCB7A);
  static const inteligencia = Color(0xFF8FB8E8);
  static const estamina = Color(0xFFE8705A);
  static const sorte = Color(0xFFC79BF0);

  static Color daRaridade(Raridade r) => switch (r) {
    Raridade.comum => texto,
    Raridade.incomum => const Color(0xFF93D167),
    Raridade.raro => const Color(0xFF7DB8F5),
    Raridade.epico => const Color(0xFFCB9BF7),
    Raridade.lendario => const Color(0xFFFFB04A),
  };

  static Color de(Atributo a) => switch (a) {
    Atributo.forca => forca,
    Atributo.destreza => destreza,
    Atributo.inteligencia => inteligencia,
    Atributo.estamina => estamina,
    Atributo.sorte => sorte,
  };
}

/// Os quatro tamanhos de letra da interface.
///
/// As duas fontes são desenhadas em uma grade. A letra só sai nítida quando cada
/// quadrado dessa grade ocupa pixels inteiros do celular, então o tamanho se
/// ajusta à densidade da tela.
abstract final class Letras {
  /// Quantos quadrados da grade cabem na altura da letra.
  static const _jersey = 1400 / 75;
  static const _jacquard = 1260 / 60;

  static double _nitida(double grade, double alvo) {
    final densidade =
        PlatformDispatcher.instance.views.firstOrNull?.devicePixelRatio ?? 1;
    // Em telas de computador os degraus seriam grandes demais.
    if (densidade < 2) return alvo;
    return max(1, (alvo / grade * densidade).round()) / densidade * grade;
  }

  /// Título de painel, de uma ou duas palavras. É o único uso da letra gótica:
  /// uma frase inteira nela cansa de ler.
  static final lugar = TextStyle(
    fontFamily: 'Jacquard',
    fontSize: _nitida(_jacquard, 35),
    height: 1,
    color: Cores.osso,
  );

  /// Pergunta, aviso grande e número em destaque.
  static final titulo = TextStyle(
    fontSize: _nitida(_jersey, 31),
    height: 1.05,
    color: Cores.osso,
  );

  /// Botão, item de lista e o que a pessoa procura com os olhos.
  static final nome = TextStyle(
    fontSize: _nitida(_jersey, 25),
    height: 1.05,
    color: Cores.osso,
  );

  /// Todo o resto.
  static final texto = TextStyle(
    fontSize: _nitida(_jersey, 19),
    height: 1.2,
    color: Cores.texto,
  );
}

/// Retângulo com os cantos recortados em degraus, como numa caixa em pixel art.
class BordaPixel extends OutlinedBorder {
  const BordaPixel();

  static const _p = umPixel;

  @override
  Path getOuterPath(Rect r, {TextDirection? textDirection}) =>
      Path()..addPolygon([
        Offset(r.left + 2 * _p, r.top),
        Offset(r.right - 2 * _p, r.top),
        Offset(r.right - 2 * _p, r.top + _p),
        Offset(r.right - _p, r.top + _p),
        Offset(r.right - _p, r.top + 2 * _p),
        Offset(r.right, r.top + 2 * _p),
        Offset(r.right, r.bottom - 2 * _p),
        Offset(r.right - _p, r.bottom - 2 * _p),
        Offset(r.right - _p, r.bottom - _p),
        Offset(r.right - 2 * _p, r.bottom - _p),
        Offset(r.right - 2 * _p, r.bottom),
        Offset(r.left + 2 * _p, r.bottom),
        Offset(r.left + 2 * _p, r.bottom - _p),
        Offset(r.left + _p, r.bottom - _p),
        Offset(r.left + _p, r.bottom - 2 * _p),
        Offset(r.left, r.bottom - 2 * _p),
        Offset(r.left, r.top + 2 * _p),
        Offset(r.left + _p, r.top + 2 * _p),
        Offset(r.left + _p, r.top + _p),
        Offset(r.left + 2 * _p, r.top + _p),
      ], true);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  OutlinedBorder copyWith({BorderSide? side}) => this;

  @override
  ShapeBorder scale(double t) => this;
}

/// Trama de pontos do cenário (o céu, a lua, a luz da fogueira), para passar de
/// uma cor à outra sem degradê: o ponto (x, y) acende quando a luz passa daqui.
double trama(int x, int y) =>
    (const [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5][(y & 3) * 4 +
            (x & 3)] +
        .5) /
    16;

/// Painel preso à borda de baixo da tela ou, com [noTopo], à de cima. A beirada
/// é uma moldura entalhada, que recebe a luz do cenário.
class Moldura extends StatelessWidget {
  const Moldura({
    super.key,
    required this.padding,
    required this.child,
    this.noTopo = false,
  });

  /// O que a beirada ocupa, somado ao [padding].
  static const beirada = 4 * umPixel;

  final EdgeInsets padding;
  final Widget child;
  final bool noTopo;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PintorDaMoldura(noTopo: noTopo),
    child: Padding(
      padding:
          padding +
          EdgeInsets.only(
            top: noTopo ? 0 : beirada,
            bottom: noTopo ? beirada : 0,
          ),
      child: child,
    ),
  );
}

class _PintorDaMoldura extends CustomPainter {
  const _PintorDaMoldura({required this.noTopo});

  final bool noTopo;

  @override
  void paint(Canvas canvas, Size size) {
    const p = umPixel;
    final tinta = Paint()..isAntiAlias = false;
    canvas.drawRect(Offset.zero & size, tinta..color = Cores.painel);
    if (noTopo) {
      canvas
        ..translate(0, size.height)
        ..scale(1, -1);
    }
    for (final (i, cor) in const [
      Cores.contorno,
      Color(0xFF7A7296),
      Cores.borda,
      Cores.contorno,
    ].indexed) {
      canvas.drawRect(
        Rect.fromLTWH(0, i * p, size.width, p),
        tinta..color = cor,
      );
    }
    // Rebites de bronze, como os da lojinha.
    for (final x in [7 * p, size.width - 10 * p]) {
      canvas
        ..drawRect(
          Rect.fromLTWH(x - p, 0, 5 * p, 5 * p),
          tinta..color = Cores.contorno,
        )
        ..drawRect(
          Rect.fromLTWH(x, p, 3 * p, 3 * p),
          tinta..color = Cores.ouroEscuro,
        )
        ..drawRect(
          Rect.fromLTWH(x, p, 2 * p, 2 * p),
          tinta..color = Cores.bronze,
        )
        ..drawRect(Rect.fromLTWH(x, p, p, p), tinta..color = Cores.osso);
    }
    if (noTopo) return;
    // A luz do cenário some aos poucos dentro do painel.
    tinta.color = const Color(0xFF292241);
    final colunas = (size.width / p).ceil();
    for (var y = 0; y < 9; y++) {
      for (var x = 0; x < colunas; x++) {
        if (.8 - y / 10 > trama(x, y)) {
          canvas.drawRect(Rect.fromLTWH(x * p, (y + 4) * p, p, p), tinta);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PintorDaMoldura antigo) => antigo.noTopo != noTopo;
}

/// Barra que enche em pixels inteiros: o XP e os valores do herói.
class Medidor extends StatelessWidget {
  const Medidor({super.key, required this.fracao, this.cor = Cores.ouro});

  final double fracao;
  final Color cor;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: fracao),
    duration: duracao(context, 600),
    curve: Curves.easeOutCubic,
    builder: (context, valor, _) => CustomPaint(
      size: const Size(double.infinity, 6 * umPixel),
      painter: _PintorDoMedidor(valor.clamp(0, 1), cor),
    ),
  );
}

class BarraDeXp extends Medidor {
  const BarraDeXp({super.key, required super.fracao});
}

class _PintorDoMedidor extends CustomPainter {
  const _PintorDoMedidor(this.fracao, this.cor);

  final double fracao;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    const p = umPixel;
    final tinta = Paint()..isAntiAlias = false;
    final (l, a) = (size.width, size.height);
    canvas
      ..drawRect(
        Rect.fromLTWH(p, 0, l - 2 * p, a),
        tinta..color = Cores.contorno,
      )
      ..drawRect(Rect.fromLTWH(0, p, l, a - 2 * p), tinta);
    final cheio = ((l - 2 * p) * fracao / p).floor() * p;
    if (cheio <= 0) return;
    canvas
      ..drawRect(Rect.fromLTWH(p, p, cheio, a - 2 * p), tinta..color = cor)
      ..drawRect(
        Rect.fromLTWH(p, p, cheio, p),
        tinta..color = Color.lerp(cor, Cores.osso, .55)!,
      )
      ..drawRect(
        Rect.fromLTWH(p, a - 2 * p, cheio, p),
        tinta..color = Color.lerp(cor, Cores.contorno, .35)!,
      );
  }

  @override
  bool shouldRepaint(_PintorDoMedidor antigo) =>
      antigo.fracao != fracao || antigo.cor != cor;
}

/// Quanto dura uma animação da interface. Nada, se o celular pede menos
/// movimento.
Duration duracao(BuildContext context, int milissegundos) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: milissegundos);

/// O toque de todos os controles: som, teclado, leitor de tela e o afundar
/// enquanto o dedo está em cima, que quem constrói recebe em `apertado`.
class Apertavel extends StatefulWidget {
  const Apertavel({
    super.key,
    required this.rotulo,
    required this.aoTocar,
    required this.construir,
    this.marcado,
    this.exclusivo,
    this.som = Efeito.toque,
    this.volume = .5,
    this.velocidade = 1,
    this.repete = false,
  });

  /// O que o leitor de tela diz.
  final String rotulo;
  final VoidCallback? aoTocar;
  final Widget Function(bool apertado) construir;

  /// Se segurar o dedo repete o toque até soltar.
  final bool repete;

  /// Se está escolhido. Nulo em botões comuns.
  final bool? marcado;

  /// Numa pergunta: verdadeiro quando só uma resposta vale. Nulo fora delas.
  final bool? exclusivo;
  final Efeito som;
  final double volume;
  final double velocidade;

  @override
  State<Apertavel> createState() => _ApertavelState();
}

class _ApertavelState extends State<Apertavel> {
  bool _apertado = false;
  bool _emFoco = false;
  Timer? _repeticao;

  @override
  void didUpdateWidget(Apertavel antes) {
    super.didUpdateWidget(antes);
    if (widget.aoTocar == null) _soltar();
  }

  @override
  void dispose() {
    _soltar();
    super.dispose();
  }

  void _segurar() {
    setState(() => _apertado = true);
    _repetir(1);
  }

  /// Começa devagar, para dar para acertar um número, e depois dispara: quem
  /// volta ao jogo pode ter centenas de pontos para distribuir.
  void _repetir(int vez) {
    final rapido = vez > 20;
    _tocar(comSom: !rapido || vez % 4 == 0);
    _repeticao = Timer(
      Duration(milliseconds: rapido ? 20 : 90),
      () => _repetir(vez + 1),
    );
  }

  void _pararDeSegurar() {
    _soltar();
    setState(() => _apertado = false);
  }

  void _soltar() {
    _repeticao?.cancel();
    _repeticao = null;
  }

  void _tocar({bool comSom = true}) {
    if (comSom) {
      Som.jogo.tocar(
        widget.som,
        volume: widget.volume,
        velocidade: widget.velocidade,
      );
    }
    widget.aoTocar?.call();
  }

  @override
  Widget build(BuildContext context) {
    final ativo = widget.aoTocar != null;
    final pergunta = widget.exclusivo != null;
    return Semantics(
      button: !pergunta,
      enabled: ativo,
      selected: pergunta ? null : widget.marcado,
      checked: pergunta ? widget.marcado : null,
      inMutuallyExclusiveGroup: widget.exclusivo,
      label: widget.rotulo,
      onTap: ativo ? _tocar : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: ativo,
        mouseCursor: ativo
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (foco) => setState(() => _emFoco = foco),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _tocar();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: ativo ? _tocar : null,
          onTapDown: (_) => setState(() => _apertado = true),
          onTapUp: (_) => setState(() => _apertado = false),
          onTapCancel: () => setState(() => _apertado = false),
          onLongPressStart: ativo && widget.repete ? (_) => _segurar() : null,
          onLongPressUp: widget.repete ? _pararDeSegurar : null,
          onLongPressCancel: widget.repete ? _soltar : null,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: _emFoco
                  ? Border.all(color: Cores.ouroClaro, width: umPixel)
                  : null,
            ),
            child: widget.construir(_apertado && ativo),
          ),
        ),
      ),
    );
  }
}

/// Tecla em relevo: a face, um fio de luz em cima e a sombra embaixo, que some
/// quando afunda.
class Tecla extends StatelessWidget {
  const Tecla({
    super.key,
    required this.face,
    required this.luz,
    required this.sombra,
    required this.apertado,
    required this.child,
    this.ligada = true,
  });

  /// Quanto a sombra aparece embaixo da face.
  static const relevo = 2 * umPixel;

  final Color face;
  final Color luz;
  final Color sombra;
  final bool apertado;

  /// Desligada, fica rente ao painel, sem relevo.
  final bool ligada;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PintorDaTecla(face, luz, sombra, apertado, ligada),
    child: Padding(
      padding: EdgeInsets.only(
        top: apertado ? relevo : 0,
        bottom: apertado ? 0 : relevo,
      ),
      child: child,
    ),
  );
}

class _PintorDaTecla extends CustomPainter {
  const _PintorDaTecla(
    this.face,
    this.luz,
    this.sombra,
    this.apertado,
    this.ligada,
  );

  final Color face;
  final Color luz;
  final Color sombra;
  final bool apertado;
  final bool ligada;

  @override
  void paint(Canvas canvas, Size size) {
    const forma = BordaPixel();
    const p = umPixel;
    final tinta = Paint()..isAntiAlias = false;
    final r = Offset.zero & size;
    final frente = Rect.fromLTRB(
      0,
      apertado ? Tecla.relevo : 0,
      r.right,
      r.bottom - (apertado ? 0 : Tecla.relevo),
    );
    if (!ligada) {
      canvas.drawPath(forma.getOuterPath(frente), tinta..color = face);
      return;
    }
    canvas
      ..drawPath(
        forma.getOuterPath(
          r.topLeft + Offset(0, frente.top) &
              Size(r.width, r.height - frente.top),
        ),
        tinta..color = sombra,
      )
      ..drawPath(forma.getOuterPath(frente), tinta..color = face)
      ..drawRect(
        Rect.fromLTRB(2 * p, frente.top, r.right - 2 * p, frente.top + p),
        tinta..color = luz,
      )
      ..drawRect(Rect.fromLTWH(p, frente.top + p, p, p), tinta)
      ..drawRect(Rect.fromLTWH(r.right - 2 * p, frente.top + p, p, p), tinta);
  }

  @override
  bool shouldRepaint(_PintorDaTecla a) =>
      a.face != face || a.apertado != apertado || a.ligada != ligada;
}

/// Botão de pedra ou, quando é a ação [principal], de ouro. Cada tela tem no
/// máximo um de ouro.
class Botao extends StatelessWidget {
  const Botao({
    super.key,
    required this.rotulo,
    required this.aoTocar,
    this.desenho,
    this.principal = false,
    this.perigoso = false,
    this.selo = 0,
    this.descricaoDoSelo = '',
  }) : figura = null;

  /// Mais baixo, para uma lista de opções: a [figura] fica à esquerda, e os
  /// nomes, alinhados.
  const Botao.opcao({
    super.key,
    required this.rotulo,
    required Widget this.figura,
    required this.aoTocar,
    this.principal = false,
    this.selo = 0,
    this.descricaoDoSelo = '',
  }) : desenho = null,
       perigoso = false;

  static const altura = 56.0;

  final String rotulo;
  final VoidCallback? aoTocar;
  final List<String>? desenho;
  final Widget? figura;
  final bool principal;

  /// Apaga alguma coisa: o nome fica vermelho.
  final bool perigoso;

  /// Número em destaque no canto. Zero não aparece.
  final int selo;

  /// O que o leitor de tela diz depois do número do [selo].
  final String descricaoDoSelo;

  @override
  Widget build(BuildContext context) {
    final ligado = aoTocar != null;
    final (face, luz, sombra, tinta) = !ligado
        ? (
            const Color(0xFF292340),
            Cores.painel,
            Cores.painel,
            const Color(0xFFA9A1C2),
          )
        : principal
        ? (Cores.ouro, Cores.ouroClaro, Cores.ouroEscuro, Cores.tintaNoOuro)
        : (
            const Color(0xFF423B5B),
            const Color(0xFF655D83),
            Cores.contorno,
            perigoso ? Cores.perigo : Cores.osso,
          );
    final figura = this.figura;
    return Apertavel(
      rotulo: selo > 0 ? '$rotulo, $selo $descricaoDoSelo' : rotulo,
      aoTocar: aoTocar,
      construir: (apertado) => Stack(
        clipBehavior: Clip.none,
        children: [
          SizedBox(
            height: figura == null ? altura : 46,
            child: Tecla(
              face: face,
              luz: luz,
              sombra: sombra,
              apertado: apertado,
              ligada: ligado,
              child: Align(
                alignment: figura == null
                    ? Alignment.center
                    : Alignment.centerLeft,
                child: Padding(
                  // O número no canto não pode cobrir o fim do nome.
                  padding: figura == null
                      ? const EdgeInsets.symmetric(horizontal: 10)
                      : EdgeInsets.fromLTRB(6, 0, selo > 0 ? 15 : 6, 0),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        if (figura != null) ...[
                          figura,
                          const SizedBox(width: 8),
                        ],
                        if (desenho case final desenho?) ...[
                          Icone(desenho, cor: tinta),
                          const SizedBox(width: 10),
                        ],
                        Text(rotulo, style: Letras.nome.copyWith(color: tinta)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (selo > 0) Positioned(top: -10, right: -8, child: Selo('$selo')),
        ],
      ),
    );
  }
}

/// Etiqueta no canto de um botão: o que espera a pessoa ali ou, [apagado], só
/// uma informação.
class Selo extends StatelessWidget {
  const Selo(this.texto, {super.key, this.apagado = false});

  final String texto;
  final bool apagado;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 28),
    height: 26,
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: 7),
    decoration: ShapeDecoration(
      shape: const BordaPixel(),
      color: apagado ? Cores.contorno : Cores.ouroClaro,
    ),
    child: Text(
      texto,
      style: Letras.texto.copyWith(
        height: 1,
        color: apagado ? Cores.texto : Cores.tintaNoOuro,
      ),
    ),
  );
}

/// Desenhos de um bit: cada '#' é um pixel.
abstract final class Desenhos {
  static const moeda = [
    '..####..',
    '.######.',
    '###..###',
    '##.##.##',
    '##.##.##',
    '###..###',
    '.######.',
    '..####..',
  ];
  static const espada = [
    '........###',
    '.......####',
    '......####.',
    '.....####..',
    '#...####...',
    '##.####....',
    '.#####.....',
    '..###......',
    '.#####.....',
    '##..##.....',
    '#....#.....',
  ];
  static const elmo = [
    '...#####...',
    '..#######..',
    '.#########.',
    '.#########.',
    '.#.......#.',
    '.####.####.',
    '.####.####.',
    '.####.####.',
    '..###.###..',
    '...##.##...',
  ];
  static const camisa = [
    '..##...##..',
    '.####.####.',
    '###########',
    '###########',
    '##.#####.##',
    '...#####...',
    '...#####...',
    '...#####...',
    '...#####...',
    '...#####...',
  ];
  static const calca = [
    '.#######.',
    '.#######.',
    '.#######.',
    '.###.###.',
    '.###.###.',
    '.##...##.',
    '.##...##.',
    '.##...##.',
    '.##...##.',
    '.##...##.',
  ];
  static const halter = [
    '..##.....##..',
    '..##.....##..',
    '#.##.....##.#',
    '#.#########.#',
    '#.##.....##.#',
    '..##.....##..',
    '..##.....##..',
  ];
  static const pena = [
    '.........###',
    '.......####.',
    '.....######.',
    '....###.###.',
    '...###.####.',
    '..###.####..',
    '..##.#####..',
    '..#.####....',
    '.#.####.....',
    '.#..........',
    '#...........',
  ];
  static const livro = [
    '.####...####.',
    '#....#.#....#',
    '#.##..#..##.#',
    '#.....#.....#',
    '#.##..#..##.#',
    '#.....#.....#',
    '#.##..#..##.#',
    '#....###....#',
    '.####...####.',
  ];
  static const coracao = [
    '..##...##..',
    '.####.####.',
    '####.######',
    '###.#######',
    '###########',
    '.#########.',
    '..#######..',
    '...#####...',
    '....###....',
    '.....#.....',
  ];
  static const trevo = [
    '..##...##..',
    '.####.####.',
    '.####.####.',
    '..###.###..',
    '....#.#....',
    '..###.###..',
    '.####.####.',
    '.####.####.',
    '..##.#.##..',
    '.....##....',
    '......##...',
  ];
  static const lapis = [
    '......##.',
    '.....#.##',
    '....#.##.',
    '...#.#...',
    '..#.#....',
    '.#.#.....',
    '.##......',
    '#........',
  ];
  static const espadas = [
    '##.......##',
    '###.....###',
    '.###...###.',
    '..###.###..',
    '...#####...',
    '....###....',
    '#..#####..#',
    '.####.####.',
    '..##...##..',
    '.#.##.##.#.',
    '#...#.#...#',
  ];
  static const pergaminho = [
    '.#########.',
    '#.#.......#',
    '###.####..#',
    '..#.......#',
    '..#.#####.#',
    '..#.......#',
    '..#.####..#',
    '..#.......#',
    '..#.....###',
    '..#.....#.#',
    '...#######.',
  ];
  static const bota = [
    '..#####....',
    '..#...#....',
    '..#...#....',
    '..#...#....',
    '..#...#....',
    '..#....##..',
    '.#.......#.',
    '.#........#',
    '.##########',
    '.###..#####',
  ];
  static const maca = [
    '......##...',
    '.....##....',
    '..###.###..',
    '.#########.',
    '##.########',
    '##.########',
    '###########',
    '.#########.',
    '.#########.',
    '..###.###..',
  ];
  static const lua = [
    '...####....',
    '..###......',
    '.###.....#.',
    '.###....###',
    '.###.....#.',
    '.####......',
    '..####...#.',
    '...#######.',
    '.....###...',
  ];
  static const casa = [
    '.....#.....',
    '....###....',
    '...#####...',
    '..#######..',
    '.#########.',
    '###########',
    '.#.......#.',
    '.#..###..#.',
    '.#..#.#..#.',
    '.#..#.#..#.',
    '.####.####.',
  ];
  static const broto = [
    '.##.....##.',
    '####...####',
    '#####.#####',
    '.####.####.',
    '..###.###..',
    '....###....',
    '.....#.....',
    '.....#.....',
    '..#######..',
    '..#######..',
    '...#####...',
  ];
  static const novelo = [
    '#........#.',
    '.#......#..',
    '..#.##.#...',
    '..######...',
    '.##.##.##..',
    '##.##.##.#.',
    '#.##.##.##.',
    '.##.##.###.',
    '##.##.####.',
    '.########..',
    '...####..##',
  ];
  static const peao = [
    '...###...',
    '..#####..',
    '..#####..',
    '...###...',
    '..#####..',
    '...###...',
    '...###...',
    '..#####..',
    '.#######.',
    '#########',
  ];
  static const lupa = [
    '..####.....',
    '.#....#....',
    '#......#...',
    '#......#...',
    '#......#...',
    '#......#...',
    '.#....##...',
    '..####.##..',
    '........##.',
    '.........##',
    '..........#',
  ];
  static const taca = [
    '.#########.',
    '###.#######',
    '#.#.#####.#',
    '#.#.#####.#',
    '.##.######.',
    '..#######..',
    '...#####...',
    '....###....',
    '.....#.....',
    '...#####...',
    '..#######..',
  ];
  static const capelo = [
    '.....#.....',
    '...#####...',
    '.#########.',
    '###########',
    '.#########.',
    '...#####..#',
    '..#.###.#.#',
    '..#.....#.#',
    '..##...##.#',
    '....###...#',
  ];
  static const certo = [
    '.......##',
    '......##.',
    '##...##..',
    '.##.##...',
    '..###....',
    '...#.....',
  ];
  static const seta = [
    '#########',
    '.#######.',
    '..#####..',
    '...###...',
    '....#....',
  ];
  static const som = [
    '....#...#..',
    '...##.#..#.',
    '.####..#.#.',
    '.####..#.#.',
    '.####..#.#.',
    '...##.#..#.',
    '....#...#..',
  ];
  static const engrenagem = [
    '....###....',
    '.##.###.##.',
    '.#########.',
    '..###.###..',
    '####...####',
    '###.....###',
    '####...####',
    '..###.###..',
    '.#########.',
    '.##.###.##.',
    '....###....',
  ];
  static const semSom = [
    '....#......',
    '...##.#...#',
    '.####..#.#.',
    '.####...#..',
    '.####..#.#.',
    '...##.#...#',
    '....#......',
  ];
  static const menu = [
    '###########',
    '###########',
    '...........',
    '...........',
    '###########',
    '###########',
    '...........',
    '...........',
    '###########',
    '###########',
  ];
  static const mais = [
    '...##...', '...##...', '...##...', '########', //
    '########', '...##...', '...##...', '...##...',
  ];
  static const menos = ['########', '########'];
  static const voltar = [
    '....##....',
    '...##.....',
    '..##......',
    '.#########',
    '##########',
    '.#########',
    '..##......',
    '...##.....',
    '....##....',
  ];
  static const dado = [
    '.#########.',
    '#.........#',
    '#.##...##.#',
    '#.##...##.#',
    '#.........#',
    '#....##...#',
    '#....##...#',
    '#.........#',
    '#.##...##.#',
    '#.##...##.#',
    '.#########.',
  ];
  static const caixa = [
    '###########', '#.........#', '#.........#', '#.........#', //
    '#.........#', '#.........#', '#.........#', '#.........#', //
    '#.........#', '#.........#', '###########',
  ];
  static const losango = [
    '.....#.....', '....#.#....', '...#...#...', '..#.....#..', //
    '.#.......#.', '#.........#', '.#.......#.', '..#.....#..', //
    '...#...#...', '....#.#....', '.....#.....',
  ];
  static const certinho = [
    '......#',
    '.....##',
    '#...##.',
    '##.##..',
    '.###...',
    '..#....',
  ];
  static const diaFeito = [
    '.#####.', '#######', '#######', '#######', //
    '#######', '#######', '.#####.',
  ];
  static const diaMarcado = [
    '.#####.', '#.....#', '#.....#', '#.....#', //
    '#.....#', '#.....#', '.#####.',
  ];
  static const diaPerdido = [
    '#.....#', '.#...#.', '..#.#..', '...#...', //
    '..#.#..', '.#...#.', '#.....#',
  ];
  static const diaVazio = ['###'];
  static const olho = [
    '...#####...',
    '.##.....##.',
    '#...###...#',
    '#..#####..#',
    '#...###...#',
    '.##.....##.',
    '...#####...',
  ];
  static const alvo = [
    '...#.#...',
    '.###.###.',
    '.#.....#.',
    '##..#..##',
    '...###...',
    '##..#..##',
    '.#.....#.',
    '.###.###.',
    '...#.#...',
  ];
  static const escudo = [
    '####.####',
    '#########',
    '####.####',
    '###...###',
    '####.####',
    '####.####',
    '.###.###.',
    '..#####..',
    '....#....',
  ];
  static const chama = [
    '....#....',
    '....##...',
    '...###.#.',
    '.#.#####.',
    '.#######.',
    '####.####',
    '###...###',
    '.##...##.',
    '..##.##..',
  ];
  static const paisagem = [
    '#############',
    '#...........#',
    '#..##.......#',
    '#..##...#...#',
    '#......###..#',
    '#..#..#####.#',
    '#.#########.#',
    '#############',
  ];
  static const cadeado = [
    '..#####..',
    '.##...##.',
    '.##...##.',
    '#########',
    '####.####',
    '####.####',
    '#########',
    '#########',
  ];
  static const chave = [
    '.###.......',
    '##.##......',
    '#...#######',
    '#...#######',
    '##.##..#.##',
    '.###...#.##',
  ];
  static const punhal = [
    '.......##',
    '......###',
    '.....###.',
    '....###..',
    '#..###...',
    '####.....',
    '.##......',
    '#.##.....',
  ];
  static const ampulheta = [
    '#########',
    '.#.....#.',
    '.#.###.#.',
    '..#.#.#..',
    '...#.#...',
    '..#.#.#..',
    '.#.###.#.',
    '.#######.',
    '#########',
  ];
  static const sopro = [
    '....###..',
    '...#...#.',
    '.......#.',
    '#######..',
    '.........',
    '########.',
    '........#',
    '.....#..#',
    '......##.',
  ];
  static const bolsa = [
    '..##.##..',
    '...###...',
    '....#....',
    '..#####..',
    '.###.###.',
    '###...###',
    '####.####',
    '#########',
    '.#######.',
  ];
  static const estrela = [
    '....#....',
    '....#....',
    '...###...',
    '#########',
    '..#####..',
    '..#####..',
    '.###.###.',
    '.#.....#.',
  ];
  static const gema = ['..#..', '.###.', '#####', '.###.', '..#..'];
}

/// Exemplos: '+2' e '−2'.
String comSinal(int n) => n < 0 ? '\u2212${-n}' : '+$n';

class Icone extends StatelessWidget {
  const Icone(this.desenho, {super.key, required this.cor, this.pixel = 2});

  final List<String> desenho;
  final Color cor;
  final double pixel;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(desenho.first.length * pixel, desenho.length * pixel),
    painter: _PintorIcone(desenho, cor, pixel),
  );
}

class _PintorIcone extends CustomPainter {
  _PintorIcone(this.desenho, this.cor, this.pixel);

  final List<String> desenho;
  final Color cor;
  final double pixel;

  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()
      ..color = cor
      ..isAntiAlias = false;
    for (final (y, linha) in desenho.indexed) {
      for (var x = 0; x < linha.length; x++) {
        if (linha[x] == '#') {
          canvas.drawRect(
            Rect.fromLTWH(x * pixel, y * pixel, pixel, pixel),
            tinta,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PintorIcone antigo) =>
      antigo.desenho != desenho || antigo.cor != cor || antigo.pixel != pixel;
}

/// Quantas chaves da masmorra, no azul das tochas do Carcereiro.
class Chaves extends StatelessWidget {
  const Chaves(this.quantas, {super.key, this.tamanho, this.cor});

  static const _azul = Color(0xFF8FD0DC);

  final int quantas;

  /// Nulo usa o tamanho dos textos comuns.
  final double? tamanho;
  final Color? cor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Icone(Desenhos.chave, cor: cor ?? _azul),
      Text(
        '$quantas',
        semanticsLabel: quantas == 1 ? '1 chave' : '$quantas chaves',
        style: Letras.texto.copyWith(
          fontSize: tamanho,
          height: 1,
          color: cor ?? _azul,
        ),
      ),
    ],
  );
}

/// Quantia com a moeda do jogo.
class Moedas extends StatelessWidget {
  const Moedas(this.quantas, {super.key, this.tamanho, this.cor});

  final int quantas;

  /// Nulo usa o tamanho dos textos comuns.
  final double? tamanho;
  final Color? cor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Icone(Desenhos.moeda, cor: cor ?? Cores.ouro),
      Text(
        '$quantas',
        semanticsLabel: quantas == 1 ? '1 moeda' : '$quantas moedas',
        style: Letras.texto.copyWith(
          fontSize: tamanho,
          height: 1,
          color: cor ?? Cores.ouroClaro,
        ),
      ),
    ],
  );
}
