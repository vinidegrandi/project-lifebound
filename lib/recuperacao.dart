import 'package:material_ui/material_ui.dart';

import 'pecas.dart';
import 'visual.dart';

/// Aparece no lugar do jogo quando nem o progresso nem a cópia dele abrem.
class Recuperacao extends StatelessWidget {
  const Recuperacao({
    super.key,
    required this.aoTentar,
    required this.aoComecar,
  });

  final VoidCallback aoTentar;
  final VoidCallback aoComecar;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Cores.noite,
    child: Janela(
      titulo: 'Seu progresso não abriu',
      conteudo: Text(
        'Os dados salvos neste aparelho estão danificados. Tente de novo. Se '
        'não der certo, comece um herói novo: os dados antigos ficam guardados '
        'à parte.',
        style: Letras.texto,
      ),
      botoes: [
        Botao(rotulo: 'Começar', aoTocar: aoComecar),
        Botao(rotulo: 'Tentar de novo', principal: true, aoTocar: aoTentar),
      ],
    ),
  );
}
