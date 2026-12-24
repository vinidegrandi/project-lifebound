import 'package:material_ui/material_ui.dart';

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
}

/// Retângulo com os cantos recortados em degraus, como numa caixa em pixel art.
class _BordaPixel extends OutlinedBorder {
  const _BordaPixel();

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

/// Painel de baixo, preso às bordas da tela.
class Moldura extends StatelessWidget {
  const Moldura({super.key, required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Cores.painel,
      border: Border(top: BorderSide(color: Cores.contorno, width: 3)),
    ),
    child: Container(
      margin: const EdgeInsets.only(top: 3),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Cores.borda, width: 3)),
      ),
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

class BotaoAcademia extends StatefulWidget {
  const BotaoAcademia({super.key, required this.rotulo, required this.aoTocar});

  final String rotulo;
  final VoidCallback? aoTocar;

  @override
  State<BotaoAcademia> createState() => _BotaoAcademiaState();
}

class _BotaoAcademiaState extends State<BotaoAcademia> {
  bool _apertado = false;

  @override
  Widget build(BuildContext context) {
    final ativo = widget.aoTocar != null;
    final face = ativo ? Cores.ouro : const Color(0xFF342E4C);
    final lado = ativo ? Cores.ouroEscuro : const Color(0xFF262138);
    final tinta = ativo ? const Color(0xFF2A1408) : const Color(0xFFA9A1C2);
    final desce = _apertado && ativo ? 5.0 : 0.0;
    return Semantics(
      button: true,
      enabled: ativo,
      label: widget.rotulo,
      onTap: widget.aoTocar,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: widget.aoTocar,
        onTapDown: (_) => setState(() => _apertado = true),
        onTapUp: (_) => setState(() => _apertado = false),
        onTapCancel: () => setState(() => _apertado = false),
        child: Container(
          height: 66,
          decoration: ShapeDecoration(shape: const _BordaPixel(), color: lado),
          padding: EdgeInsets.only(top: desce, bottom: 6 - desce),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: const _BordaPixel(),
              color: face,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Halter(cor: tinta, pixel: 3),
                const SizedBox(width: 14),
                Text(
                  widget.rotulo,
                  style: TextStyle(fontSize: 34, height: 1, color: tinta),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Halter extends StatelessWidget {
  const Halter({super.key, required this.cor, required this.pixel});

  final Color cor;
  final double pixel;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(13 * pixel, 7 * pixel),
    painter: _PintorHalter(cor, pixel),
  );
}

class _PintorHalter extends CustomPainter {
  _PintorHalter(this.cor, this.pixel);

  final Color cor;
  final double pixel;

  static const _desenho = [
    '..##.....##..',
    '..##.....##..',
    '#.##.....##.#',
    '#.#########.#',
    '#.##.....##.#',
    '..##.....##..',
    '..##.....##..',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()
      ..color = cor
      ..isAntiAlias = false;
    for (final (y, linha) in _desenho.indexed) {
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
  bool shouldRepaint(_PintorHalter antigo) =>
      antigo.cor != cor || antigo.pixel != pixel;
}
