import 'package:material_ui/material_ui.dart';

import 'rotina.dart';
import 'visual.dart';

/// O que se usa pouco e não precisa ocupar o refúgio.
class PainelAjustes extends StatelessWidget {
  const PainelAjustes({
    super.key,
    required this.agora,
    required this.aoPularDia,
    required this.aoRecomecar,
    required this.aoVoltar,
  });

  static const altura = 312.0;

  /// O dia do jogo, que o botão de teste adianta.
  final DateTime agora;
  final VoidCallback aoPularDia;

  /// Nulo quando ainda não há o que apagar.
  final VoidCallback? aoRecomecar;
  final VoidCallback aoVoltar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: 34,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Semantics(
            header: true,
            child: const Text(
              'Ajustes',
              style: TextStyle(fontSize: 28, height: 1, color: Cores.osso),
            ),
          ),
        ),
      ),
      Expanded(
        child: _Linha(
          nome: 'Pular um dia',
          descricao:
              'Teste. No jogo, hoje é ${diasLongos[agora.weekday - 1]}, '
              '${'${agora.day}'.padLeft(2, '0')}/'
              '${'${agora.month}'.padLeft(2, '0')}.',
          acao: 'Pular',
          aoTocar: aoPularDia,
        ),
      ),
      Expanded(
        child: _Linha(
          nome: 'Recomeçar',
          descricao: aoRecomecar == null
              ? 'Ainda não há registros.'
              : 'Apaga todo o progresso.',
          acao: 'Apagar',
          aoTocar: aoRecomecar,
        ),
      ),
      const SizedBox(height: 6),
      Botao(rotulo: 'Voltar', aoTocar: aoVoltar),
      const SizedBox(height: 14),
    ],
  );
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.nome,
    required this.descricao,
    required this.acao,
    required this.aoTocar,
  });

  final String nome;
  final String descricao;
  final String acao;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 3,
          children: [
            Text(
              nome,
              style: const TextStyle(
                fontSize: 25,
                height: 1,
                color: Cores.osso,
              ),
            ),
            Text(
              descricao,
              style: const TextStyle(
                fontSize: 19,
                height: 1.1,
                color: Cores.texto,
              ),
            ),
          ],
        ),
      ),
      SizedBox(
        width: 104,
        child: Botao(rotulo: acao, aoTocar: aoTocar),
      ),
    ],
  );
}
