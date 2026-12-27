import 'package:material_ui/material_ui.dart';

import 'avatar.dart';
import 'avatar_arte.dart';
import 'equipamento.dart';
import 'miniatura.dart';

/// O desenho de uma arma ou de uma peça de roupa, no corpo do [avatar].
class FiguraDoItem extends StatelessWidget {
  const FiguraDoItem(this.item, {super.key, required this.avatar});

  final Item item;
  final Avatar avatar;

  @override
  Widget build(BuildContext context) {
    if (item case final Arma arma) {
      return Recorte(
        () => desenharIcone(arma),
        chave: arma,
        recorte: Rect.fromLTWH(
          0,
          0,
          ladoDoIcone.toDouble(),
          ladoDoIcone.toDouble(),
        ),
      );
    }
    // Sempre no mesmo corpo, para as peças ficarem no lugar do recorte.
    final manequim = Avatar(
      classe: item.classe ?? avatar.classe,
      sexo: avatar.sexo,
      pele: avatar.pele,
      cabelo: Cabelo.raspado,
      corDoCabelo: avatar.corDoCabelo,
      barba: false,
    ).vestindo(avatar.equipamento.com(item));
    return Recorte(
      () => desenharLuta(manequim, 0, soRoupa: true),
      chave: manequim,
      pontos: 3,
      recorte: switch (item.vaga) {
        Vaga.cabeca => const Rect.fromLTWH(37, 35, 30, 24),
        Vaga.torso => const Rect.fromLTWH(34, 56, 30, 24),
        Vaga.pernas => const Rect.fromLTWH(35, 69, 30, 24),
        _ => const Rect.fromLTWH(35, 71, 30, 24),
      },
    );
  }
}
