import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'orientacao_fixa.dart'
    if (dart.library.js_interop) 'orientacao_web.dart';

/// Quantos graus a imagem girou com o celular: 0 em pé, 90 com o alto dele para
/// a esquerda e 270 com o alto para a direita.
final ValueListenable<int> anguloDaTela = criarAnguloDaTela();

/// O jogo é só vertical. O navegador do iPhone não deixa travar a tela em pé;
/// então, quando ele vira a imagem, o jogo gira de volta e fica parado em
/// relação ao aparelho.
///
/// Em telas grandes nada gira: o jogo já fica em uma coluna em pé, no meio.
class SempreEmPe extends StatelessWidget {
  SempreEmPe({super.key, ValueListenable<int>? angulo, required this.child})
    : angulo = angulo ?? anguloDaTela;

  final ValueListenable<int> angulo;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: angulo,
    child: child,
    builder: (context, graus, filho) {
      final tela = MediaQuery.of(context);
      final virou =
          graus % 180 == 90 &&
          tela.size.width > tela.size.height &&
          tela.size.shortestSide < 600;
      final voltas = !virou
          ? 0
          : graus == 90
          ? 3
          : 1;
      return RotatedBox(
        quarterTurns: voltas,
        child: MediaQuery(
          data: virou
              ? tela.copyWith(
                  size: tela.size.flipped,
                  padding: _girar(tela.padding, voltas),
                  viewPadding: _girar(tela.viewPadding, voltas),
                  viewInsets: EdgeInsets.zero,
                )
              : tela,
          child: filho!,
        ),
      );
    },
  );

  /// As margens do recorte e da barra do celular, vistas pelo jogo girado.
  static EdgeInsets _girar(EdgeInsets m, int voltas) => voltas == 3
      ? EdgeInsets.fromLTRB(m.bottom, m.left, m.top, m.right)
      : EdgeInsets.fromLTRB(m.top, m.right, m.bottom, m.left);
}
