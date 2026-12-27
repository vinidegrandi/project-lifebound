import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/flame.dart';
import 'package:material_ui/material_ui.dart';

import 'avatar.dart';
import 'momento.dart';
import 'pecas.dart';
import 'refugios.dart';
import 'visual.dart';

/// Abre a escolha do cenário. Fica no alto do refúgio, embaixo dos troféus.
class BotaoDosRefugios extends StatelessWidget {
  const BotaoDosRefugios({super.key, required this.aoTocar});

  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Apertavel(
    rotulo: 'Trocar de refúgio',
    aoTocar: aoTocar,
    construir: (apertado) => Transform.translate(
      offset: Offset(0, apertado ? umPixel : 0),
      child: Container(
        decoration: const ShapeDecoration(
          shape: BordaPixel(),
          color: Cores.borda,
        ),
        padding: const EdgeInsets.all(umPixel),
        child: Container(
          width: 72,
          height: 44,
          decoration: const ShapeDecoration(
            shape: BordaPixel(),
            color: Cores.painel,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 3,
            children: [
              const Icone(Desenhos.paisagem, cor: Cores.osso),
              Text('Cenário', style: Letras.texto.copyWith(height: 1)),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Os quatro refúgios da classe. Tocar em um que já se abriu leva o herói para
/// lá na hora, e os outros dizem em que nível se abrem.
class PainelRefugios extends StatelessWidget {
  const PainelRefugios({
    super.key,
    required this.classe,
    required this.nivel,
    required this.atual,
    required this.aoEscolher,
    required this.aoVoltar,
  });

  static const altura = 344.0;

  final Classe classe;
  final int nivel;
  final Refugio atual;
  final ValueChanged<Refugio> aoEscolher;
  final VoidCallback aoVoltar;

  @override
  Widget build(BuildContext context) {
    final todos = Refugio.da(classe).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Cabecalho(lugar: 'Refúgios', aoVoltar: aoVoltar),
        const SizedBox(height: 10),
        Expanded(
          child: LetraIgual(
            textos: todos.map((r) => r.nome),
            estilo: Letras.texto.copyWith(height: 1),
            colunas: 2,
            ocupado: 8 * umPixel,
            construir: (letra) => Column(
              spacing: 4 * umPixel,
              children: [
                for (var i = 0; i < todos.length; i += 2)
                  Expanded(
                    child: Row(
                      spacing: 4 * umPixel,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final r in todos.skip(i).take(2))
                          Expanded(child: _opcao(r, letra)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _opcao(Refugio r, TextStyle letra) {
    final aberto = r.nivel <= nivel;
    return Ladrilho(
      rotulo: aberto ? r.nome : '${r.nome}, abre no nível ${r.nivel}',
      marcado: r == atual,
      exclusivo: true,
      aoTocar: aberto ? () => aoEscolher(r) : null,
      padding: const EdgeInsets.all(2 * umPixel),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _Vista(r, aberto: aberto),
                if (!aberto)
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 6,
                    children: [
                      const Icone(Desenhos.cadeado, cor: Cores.texto),
                      Text(
                        'Nível ${r.nivel}',
                        style: Letras.nome.copyWith(height: 1),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 24,
            child: Center(
              child: Text(
                r.nome,
                maxLines: 1,
                style: letra.copyWith(
                  color: r == atual
                      ? Cores.osso
                      : aberto
                      ? Cores.texto
                      : Cores.apagado,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Um pedaço do cenário, com o fogo aceso, na hora de agora.
class _Vista extends StatefulWidget {
  _Vista(this.refugio, {required this.aberto}) : super(key: ValueKey(refugio));

  final Refugio refugio;
  final bool aberto;

  @override
  State<_Vista> createState() => _VistaState();
}

class _VistaState extends State<_Vista> {
  (ui.Image, ui.Image)? _arte;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final r = widget.refugio;
    final [cenario, fogo] = await Future.wait([
      Flame.images.load(r.arquivo),
      Flame.images.load(r.fogo.chama.arquivo),
    ]);
    if (mounted) setState(() => _arte = (cenario, fogo));
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomPaint(
      painter: _PintorDaVista(
        _arte,
        widget.refugio,
        Momento.de(DateTime.now()),
        widget.aberto,
        MediaQuery.devicePixelRatioOf(context),
      ),
    ),
  );
}

class _PintorDaVista extends CustomPainter {
  const _PintorDaVista(
    this.arte,
    this.refugio,
    this.momento,
    this.aberto,
    this.densidade,
  );

  final (ui.Image, ui.Image)? arte;
  final Refugio refugio;
  final Momento momento;
  final bool aberto;

  /// Pixels do celular em cada ponto da tela.
  final double densidade;

  /// O meio do que se vê no refúgio e a linha do chão que fica embaixo.
  static const _meio = 160.0;
  static const _base = 468.0;

  /// O tamanho de um pixel do cenário. É menor que o da tela, para o lugar
  /// caber, mas ocupa sempre pixels inteiros do celular.
  double _pixel(double largura) {
    var n = max(1, (densidade * 2 / 3).round());
    while (largura * densidade / n > 320) {
      n++;
    }
    return n / densidade;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()
      ..isAntiAlias = false
      ..filterQuality = FilterQuality.none;
    if (arte case (final cenario, final fogo)) {
      final pixel = _pixel(size.width);
      final (largura, altura) = (size.width / pixel, size.height / pixel);
      final esquerda = (_meio - largura / 2).roundToDouble();
      canvas
        ..save()
        ..scale(pixel)
        ..translate(-esquerda, altura - _base)
        ..drawImageRect(
          cenario,
          Rect.fromLTWH(
            momento.index * 320 + esquerda,
            _base - altura,
            largura,
            altura,
          ),
          Rect.fromLTWH(esquerda, _base - altura, largura, altura),
          tinta,
        )
        ..drawImageRect(
          fogo,
          const Rect.fromLTWH(0, 0, 40, 56),
          Rect.fromLTWH(84, 406 - refugio.fogo.altura, 40, 56),
          tinta,
        )
        ..restore();
    }
    if (arte == null || !aberto) {
      canvas.drawRect(
        Offset.zero & size,
        tinta..color = aberto ? Cores.noite : Cores.noite.withAlpha(196),
      );
    }
  }

  @override
  bool shouldRepaint(_PintorDaVista a) =>
      a.arte != arte ||
      a.refugio != refugio ||
      a.momento != momento ||
      a.aberto != aberto ||
      a.densidade != densidade;
}
