import 'package:material_ui/material_ui.dart';

import 'equipamento.dart';
import 'progresso.dart';
import 'som.dart';

/// As mesmas cores usadas em tool/gerar_arte.py.
abstract final class Cores {
  static const noite = Color(0xFF0D0B1E);
  static const contorno = Color(0xFF0F0B18);
  static const painel = Color(0xFF1D1830);
  static const borda = Color(0xFF56506E);
  static const texto = Color(0xFFC9C2DA);
  static const apagado = Color(0xFF6B6486);
  static const osso = Color(0xFFFFF4D0);
  static const ouro = Color(0xFFDCA03F);
  static const ouroClaro = Color(0xFFFFDF83);
  static const ouroEscuro = Color(0xFFA8692A);
  static const perigo = Color(0xFFFF8A6B);
  static const bom = Color(0xFF9BE08A);
  static const forca = ouro;
  static const destreza = Color(0xFF8CCB7A);
  static const inteligencia = Color(0xFF8FB8E8);
  static const estamina = Color(0xFFE8705A);
  static const cartao = Color(0xFF332D49);
  static const perdido = Color(0xFF8C4A4A);
  static const tintaNoOuro = Color(0xFF2A1408);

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
  };
}

/// Retângulo com os cantos recortados em degraus, como numa caixa em pixel art.
class BordaPixel extends OutlinedBorder {
  const BordaPixel();

  static const _p = 3.0;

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

/// Painel preso à borda de baixo da tela ou, com [noTopo], à de cima.
class Moldura extends StatelessWidget {
  const Moldura({
    super.key,
    required this.padding,
    required this.child,
    this.noTopo = false,
  });

  final EdgeInsets padding;
  final Widget child;
  final bool noTopo;

  Border _linha(Color cor) {
    final lado = BorderSide(color: cor, width: 3);
    return noTopo ? Border(bottom: lado) : Border(top: lado);
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Cores.painel,
      border: _linha(Cores.contorno),
    ),
    child: Container(
      margin: EdgeInsets.only(top: noTopo ? 0 : 3, bottom: noTopo ? 3 : 0),
      decoration: BoxDecoration(border: _linha(Cores.borda)),
      padding: padding,
      child: child,
    ),
  );
}

class BarraDeXp extends StatelessWidget {
  const BarraDeXp({super.key, required this.fracao});

  final double fracao;

  @override
  Widget build(BuildContext context) => Container(
    height: 14,
    padding: const EdgeInsets.all(3),
    color: Cores.contorno,
    alignment: Alignment.centerLeft,
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: fracao),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOut,
      builder: (context, valor, _) => FractionallySizedBox(
        widthFactor: valor,
        heightFactor: 1,
        child: const ColoredBox(color: Cores.ouro),
      ),
    ),
  );
}

/// O toque de todos os botões: som, leitor de tela e o afundar enquanto o dedo
/// está em cima, que quem constrói recebe em `apertado`.
class Apertavel extends StatefulWidget {
  const Apertavel({
    super.key,
    required this.rotulo,
    required this.aoTocar,
    required this.construir,
  });

  /// O que o leitor de tela diz.
  final String rotulo;
  final VoidCallback? aoTocar;
  final Widget Function(bool apertado) construir;

  @override
  State<Apertavel> createState() => _ApertavelState();
}

class _ApertavelState extends State<Apertavel> {
  bool _apertado = false;

  void _tocar() {
    Som.jogo.tocar(Efeito.toque, volume: .5);
    widget.aoTocar?.call();
  }

  @override
  Widget build(BuildContext context) {
    final ativo = widget.aoTocar != null;
    return Semantics(
      button: true,
      enabled: ativo,
      label: widget.rotulo,
      onTap: ativo ? _tocar : null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: ativo ? _tocar : null,
        onTapDown: (_) => setState(() => _apertado = true),
        onTapUp: (_) => setState(() => _apertado = false),
        onTapCancel: () => setState(() => _apertado = false),
        child: widget.construir(_apertado && ativo),
      ),
    );
  }
}

/// Botão de pedra ou, quando é a ação [principal], de ouro.
class Botao extends StatelessWidget {
  const Botao({
    super.key,
    required this.rotulo,
    required this.aoTocar,
    this.desenho,
    this.principal = false,
  }) : figura = null,
       selo = 0,
       descricaoDoSelo = '';

  /// Mais baixo, para uma lista de opções: a [figura] fica à esquerda, e os
  /// nomes, alinhados.
  const Botao.opcao({
    super.key,
    required this.rotulo,
    required Widget this.figura,
    required this.aoTocar,
    this.selo = 0,
    this.descricaoDoSelo = '',
  }) : desenho = null,
       principal = false;

  final String rotulo;
  final VoidCallback? aoTocar;
  final List<String>? desenho;
  final Widget? figura;
  final bool principal;

  /// Número em destaque no canto. Zero não aparece.
  final int selo;

  /// O que o leitor de tela diz depois do número do [selo].
  final String descricaoDoSelo;

  @override
  Widget build(BuildContext context) {
    final (face, lado, tinta) = aoTocar == null
        ? (
            const Color(0xFF292340),
            const Color(0xFF211C34),
            const Color(0xFFA9A1C2),
          )
        : principal
        ? (Cores.ouro, Cores.ouroEscuro, Cores.tintaNoOuro)
        : (const Color(0xFF494263), const Color(0xFF312B47), Cores.osso);
    final figura = this.figura;
    return Apertavel(
      rotulo: selo > 0 ? '$rotulo, $selo $descricaoDoSelo' : rotulo,
      aoTocar: aoTocar,
      construir: (apertado) => Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: figura == null ? 62 : 46,
            decoration: ShapeDecoration(shape: const BordaPixel(), color: lado),
            padding: EdgeInsets.only(
              top: apertado ? 5 : 0,
              bottom: apertado ? 1 : 6,
            ),
            child: Container(
              decoration: ShapeDecoration(
                shape: const BordaPixel(),
                color: face,
              ),
              alignment: figura == null
                  ? Alignment.center
                  : Alignment.centerLeft,
              padding: EdgeInsets.symmetric(
                horizontal: figura == null ? 10 : 5,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    if (figura != null) ...[figura, const SizedBox(width: 7)],
                    if (desenho case final desenho?) ...[
                      Icone(desenho, cor: tinta, pixel: 2),
                      const SizedBox(width: 10),
                    ],
                    Text(
                      rotulo,
                      style: TextStyle(
                        fontSize: figura == null ? 29 : 24,
                        height: 1,
                        color: tinta,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (selo > 0)
            Positioned(
              top: -11,
              right: -8,
              child: Container(
                constraints: const BoxConstraints(minWidth: 28),
                height: 28,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: const ShapeDecoration(
                  shape: BordaPixel(),
                  color: Cores.ouroClaro,
                ),
                child: Text(
                  '$selo',
                  style: const TextStyle(
                    fontSize: 22,
                    height: 1,
                    color: Cores.tintaNoOuro,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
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
  static const mais = [
    '...##...', '...##...', '...##...', '########', //
    '########', '...##...', '...##...', '...##...',
  ];
  static const menos = ['########', '########'];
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

/// Quantia com a moeda do jogo.
class Moedas extends StatelessWidget {
  const Moedas(this.quantas, {super.key, this.tamanho = 22, this.cor});

  final int quantas;
  final double tamanho;
  final Color? cor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Icone(Desenhos.moeda, cor: cor ?? Cores.ouro),
      Text(
        '$quantas',
        semanticsLabel: '$quantas moedas',
        style: TextStyle(
          fontSize: tamanho,
          height: 1,
          color: cor ?? Cores.ouroClaro,
        ),
      ),
    ],
  );
}
