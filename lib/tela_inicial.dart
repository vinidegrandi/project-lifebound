import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'cena.dart';
import 'santuario.dart';
import 'som.dart';
import 'visual.dart';

/// A abertura do jogo: a logo no céu do refúgio, com o herói na fogueira.
/// Qualquer toque começa, e é ele que libera o som no iPhone.
///
/// Enquanto o jogo carrega, web/index.html mostra a mesma logo e a mesma
/// fogueira, nos mesmos lugares. Ao mudar uma medida daqui, mude lá também.
class TelaInicial extends StatelessWidget {
  const TelaInicial({super.key, required this.aoComecar});

  final VoidCallback aoComecar;

  /// Espaço do convite, embaixo do herói, sem contar a margem do celular.
  static const alturaDoConvite = 96.0;

  /// Pixels da arte, do chão até o alto da cabeça do herói sentado.
  static const _heroi = 50;

  @override
  Widget build(BuildContext context) => Apertavel(
    rotulo: 'Strivebound. Toque para começar',
    som: Efeito.labareda,
    aoTocar: aoComecar,
    construir: (_) => LayoutBuilder(
      builder: (context, espaco) {
        final Size(width: largura, height: altura) = espaco.biggest;
        final margem = MediaQuery.paddingOf(context);
        final densidade = MediaQuery.devicePixelRatioOf(context);
        // A logo tem os pixels do tamanho dos do cenário, menos em telas baixas.
        final pixel = Cena.escala(
          min(largura, altura * .56 / Logo.altura * Santuario.larguraVista),
          Santuario.larguraVista,
          densidade,
        );
        final livre =
            altura -
            margem.bottom -
            alturaDoConvite -
            Santuario.folgaDoChao -
            _heroi * Cena.escala(largura, Santuario.larguraVista, densidade) -
            margem.top -
            Logo.altura * pixel;
        double inteiro(double x) => (x * densidade).round() / densidade;
        return Stack(
          children: [
            // Começa nos pés do herói.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: margem.bottom + alturaDoConvite + Santuario.folgaDoChao,
              child: const CustomPaint(painter: _Penumbra()),
            ),
            Positioned(
              left: inteiro((largura - Logo.largura * pixel) / 2),
              top: inteiro(margem.top + max(8, livre * .4)),
              child: Logo(pixel: pixel),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: margem.bottom,
              height: alturaDoConvite,
              child: const Center(child: _Convite()),
            ),
          ],
        );
      },
    ),
  );
}

/// A logo, com o pano da espada ao vento e um brilho de vez em quando. A arte
/// sai de tool/arte_logo.py.
class Logo extends StatefulWidget {
  const Logo({super.key, required this.pixel});

  static const imagem = AssetImage('assets/images/logo.png');

  /// Medidas de um quadro, em pixels da arte.
  static const largura = 204;
  static const altura = 154;
  static const _quadros = 12;

  /// A cada quantas voltas do pano o brilho passa.
  static const _voltas = 4;

  /// Pontos da tela em um pixel da arte.
  final double pixel;

  @override
  State<Logo> createState() => _LogoState();
}

class _LogoState extends State<Logo> with SingleTickerProviderStateMixin {
  late final _tempo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300 * Logo._voltas),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _tempo.value = 0;
    } else if (!_tempo.isAnimating) {
      _tempo.repeat();
    }
  }

  @override
  void dispose() {
    _tempo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pixel;
    return RepaintBoundary(
      child: SizedBox(
        width: Logo.largura * p,
        height: Logo.altura * p,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            child: AnimatedBuilder(
              animation: _tempo,
              builder: (_, folha) {
                final n = (_tempo.value * Logo._quadros * Logo._voltas).floor();
                final brilha = n ~/ Logo._quadros == Logo._voltas - 1;
                return Transform.translate(
                  offset: Offset(
                    -(n % Logo._quadros) * Logo.largura * p,
                    brilha ? -Logo.altura * p : 0,
                  ),
                  child: folha,
                );
              },
              child: Image(
                image: Logo.imagem,
                width: Logo.largura * Logo._quadros * p,
                height: Logo.altura * 2 * p,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.none,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pisca devagar, como nos jogos antigos.
class _Convite extends StatefulWidget {
  const _Convite();

  @override
  State<_Convite> createState() => _ConviteState();
}

class _ConviteState extends State<_Convite>
    with SingleTickerProviderStateMixin {
  late final _tempo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  /// Aceso em dois terços do tempo e apagado no resto, sem meio-termo.
  static final _pisca = TweenSequence([
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 2),
    TweenSequenceItem(tween: ConstantTween(0.0), weight: 1),
  ]);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _tempo.value = 0;
    } else if (!_tempo.isAnimating) {
      _tempo.repeat();
    }
  }

  @override
  void dispose() {
    _tempo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _tempo.drive(_pisca),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        'Toque para começar',
        style: Letras.titulo.copyWith(
          shadows: [
            for (final onde in [
              const Offset(umPixel, 0),
              const Offset(-umPixel, 0),
              const Offset(0, umPixel),
              const Offset(0, -umPixel),
              const Offset(0, 2 * umPixel),
            ])
              Shadow(color: Cores.contorno, offset: onde),
          ],
        ),
      ),
    ),
  );
}

/// Escurece o chão aos poucos, na trama do cenário, para o convite ser lido
/// também de dia.
class _Penumbra extends CustomPainter {
  const _Penumbra();

  @override
  void paint(Canvas canvas, Size size) {
    const p = umPixel;
    final pontos = Path();
    final linhas = (size.height / p).ceil();
    for (var y = 0; y < linhas; y++) {
      for (var x = 0; x < size.width / p; x++) {
        if (y / linhas * 1.2 > trama(x, y)) {
          pontos.addRect(Rect.fromLTWH(x * p, y * p, p, p));
        }
      }
    }
    canvas.drawPath(
      pontos,
      Paint()
        ..isAntiAlias = false
        ..color = Cores.contorno.withValues(alpha: .75),
    );
  }

  @override
  bool shouldRepaint(_Penumbra antigo) => false;
}
