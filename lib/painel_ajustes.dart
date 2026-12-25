import 'package:material_ui/material_ui.dart';

import 'pecas.dart';
import 'rotina.dart';
import 'visual.dart';

/// O que se usa pouco e não precisa ocupar o refúgio.
class PainelAjustes extends StatelessWidget {
  const PainelAjustes({
    super.key,
    required this.agora,
    required this.aoPularDia,
    this.diasPulados = 0,
    required this.aoVoltarParaHoje,
    required this.aoRecomecar,
    required this.aoVoltar,
  });

  /// Com dias pulados, há uma linha a mais, para voltar.
  static double altura(int diasPulados) => diasPulados == 0 ? 248 : 372;

  /// O dia do jogo, que o botão de teste adianta.
  final DateTime agora;
  final VoidCallback aoPularDia;

  /// Quantos dias o jogo está à frente do celular.
  final int diasPulados;
  final VoidCallback aoVoltarParaHoje;

  /// Nulo quando ainda não há o que apagar.
  final VoidCallback? aoRecomecar;
  final VoidCallback aoVoltar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Cabecalho(lugar: 'Ajustes', aoVoltar: aoVoltar),
      const SizedBox(height: 8),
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
      if (diasPulados > 0) ...[
        const Separador(),
        Expanded(
          child: _Linha(
            nome: 'Voltar para hoje',
            descricao:
                'O jogo está $diasPulados '
                '${diasPulados == 1 ? 'dia' : 'dias'} à frente. '
                'Você não perde nada.',
            acao: 'Voltar',
            aoTocar: aoVoltarParaHoje,
          ),
        ),
      ],
      const Separador(),
      Expanded(
        child: _Linha(
          nome: 'Recomeçar',
          descricao: aoRecomecar == null
              ? 'Ainda não há registros.'
              : 'Apaga todo o progresso.',
          acao: 'Apagar',
          perigosa: true,
          aoTocar: aoRecomecar,
        ),
      ),
      const SizedBox(height: 8),
    ],
  );
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.nome,
    required this.descricao,
    required this.acao,
    required this.aoTocar,
    this.perigosa = false,
  });

  final String nome;
  final String descricao;
  final String acao;
  final VoidCallback? aoTocar;
  final bool perigosa;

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
            Text(nome, style: Letras.nome),
            Text(descricao, style: Letras.texto),
          ],
        ),
      ),
      SizedBox(
        width: 104,
        child: Botao(rotulo: acao, perigoso: perigosa, aoTocar: aoTocar),
      ),
    ],
  );
}
