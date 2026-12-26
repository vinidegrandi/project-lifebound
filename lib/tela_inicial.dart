import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import 'cena.dart';
import 'fogueira.dart';
import 'som.dart';
import 'visual.dart';

/// O cenário da abertura: um santuário vazio, com a espada fincada ao lado da
/// fogueira e o castelo no fim da estrada. A arte sai de tool/arte_abertura.py.
class Abertura extends Cena {
  Abertura()
    : super(
        alturaPainel: TelaInicial.alturaDoConvite,
        centroX: 160,
        chaoY: 500,
        folga: folgaDoChao,
        larguraMinima: larguraVista,
      );

  static const folgaDoChao = 44.0;
  static const larguraVista = 234.0;

  /// Na altura do chão, no meio da tela.
  final fogueira = Fogueira(Vector2(160, 500));

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await world.addAll([
      Fundo(await images.load('abertura.png'), comCeu: false),
      SpriteAnimationComponent.fromFrameData(
        await images.load('abertura_espada.png'),
        SpriteAnimationData.sequenced(
          amount: 10,
          stepTime: .12,
          textureSize: Vector2(72, 64),
        ),
        position: Vector2(182, 445),
        paint: Cena.pixelado,
      ),
      fogueira,
    ]);
  }
}

/// A abertura do jogo: a logo e o convite sobre o cenário dela. Qualquer toque
/// começa, e é ele que libera o som no iPhone.
///
/// Enquanto o jogo carrega, web/index.html mostra a mesma logo e a mesma
/// fogueira, nos mesmos lugares. Ao mudar uma medida daqui, mude lá também.
class TelaInicial extends StatelessWidget {
  const TelaInicial({super.key, required this.cena, required this.aoComecar});

  final Abertura cena;
  final VoidCallback aoComecar;

  /// Espaço do convite, embaixo da fogueira, sem contar a margem do celular.
  static const alturaDoConvite = 72.0;

  /// Pixels da arte, da base da chama até a ponta.
  static const _chama = 50;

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
          min(largura, altura * .56 / Logo.altura * Abertura.larguraVista),
          Abertura.larguraVista,
          densidade,
        );
        final livre =
            altura -
            margem.bottom -
            alturaDoConvite -
            Abertura.folgaDoChao -
            _chama * Cena.escala(largura, Abertura.larguraVista, densidade) -
            margem.top -
            Logo.altura * pixel;
        double inteiro(double x) => (x * densidade).round() / densidade;
        return Stack(
          children: [
            Positioned.fill(child: GameWidget(game: cena, autofocus: false)),
            Positioned(
              left: inteiro((largura - Logo.largura * pixel) / 2),
              top: inteiro(margem.top + max(8, livre * .16)),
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
