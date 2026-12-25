import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'folha.dart';
import 'tela.dart';

/// Pedaço de um quadro do herói. Redesenha quando a [chave] muda.
class Miniatura extends StatefulWidget {
  const Miniatura(
    this.desenhar, {
    super.key,
    required this.chave,
    required this.recorte,
  });

  final Tela Function() desenhar;
  final Object chave;
  final Rect recorte;

  @override
  State<Miniatura> createState() => _MiniaturaState();
}

class _MiniaturaState extends State<Miniatura> {
  ui.Image? _imagem;
  int _pedidos = 0;

  @override
  void initState() {
    super.initState();
    _desenhar();
  }

  @override
  void didUpdateWidget(Miniatura antiga) {
    super.didUpdateWidget(antiga);
    if (antiga.chave != widget.chave) _desenhar();
  }

  Future<void> _desenhar() async {
    final pedido = ++_pedidos;
    final nova = await imagemDe([widget.desenhar()]);
    if (!mounted || pedido != _pedidos) return nova.dispose();
    setState(() {
      _imagem?.dispose();
      _imagem = nova;
    });
  }

  @override
  void dispose() {
    _imagem?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: widget.recorte.width / widget.recorte.height,
    child: CustomPaint(painter: _PintorDeRecorte(_imagem, widget.recorte)),
  );
}

/// Uma [Miniatura] em que cada pixel da arte ocupa [pontos] inteiros da tela. O
/// que não cabe na largura fica cortado, sem encolher.
class Recorte extends StatelessWidget {
  const Recorte(
    this.desenhar, {
    super.key,
    required this.chave,
    required this.recorte,
    this.pontos = 2,
  });

  final Tela Function() desenhar;
  final Object chave;
  final Rect recorte;
  final double pontos;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: recorte.height * pontos,
    child: ClipRect(
      child: OverflowBox(
        maxWidth: double.infinity,
        child: SizedBox(
          width: recorte.width * pontos,
          child: Miniatura(desenhar, chave: chave, recorte: recorte),
        ),
      ),
    ),
  );
}

class _PintorDeRecorte extends CustomPainter {
  _PintorDeRecorte(this.imagem, this.recorte);

  final ui.Image? imagem;
  final Rect recorte;

  @override
  void paint(Canvas canvas, Size size) {
    if (imagem case final imagem?) {
      canvas.drawImageRect(
        imagem,
        recorte,
        Offset.zero & size,
        Paint()..filterQuality = FilterQuality.none,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorDeRecorte antigo) =>
      antigo.imagem != imagem || antigo.recorte != recorte;
}
