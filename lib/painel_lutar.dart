import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'atividades.dart';
import 'pecas.dart';
import 'rotina.dart';
import 'som.dart';
import 'visual.dart';

/// Lista do que a rotina da pessoa permite registrar. A luta acontece acima,
/// na arena.
class PainelLutar extends StatelessWidget {
  const PainelLutar({
    super.key,
    required this.semanas,
    required this.agora,
    required this.lutando,
    required this.rapido,
    required this.mensagem,
    this.vencida,
    this.eraRaro = false,
    required this.aoMudarPressa,
    required this.aoEscolher,
    required this.aoDesfazer,
    required this.aoVoltar,
  });

  /// Cresce em telas altas, sem tirar o lugar da arena nas baixas.
  static double altura(double tela) => min(440, max(372, tela * .5));

  final List<Semana> semanas;
  final DateTime agora;
  final bool lutando;

  /// Se a luta passa em dobro.
  final bool rapido;

  /// O que está acontecendo na arena.
  final String? mensagem;

  /// A atividade da luta que acabou de ser vencida, para mostrar o que rendeu.
  final Tarefa? vencida;

  /// O monstro dela pagou o dobro.
  final bool eraRaro;
  final VoidCallback aoMudarPressa;
  final ValueChanged<Tarefa> aoEscolher;

  /// Para o que já foi feito hoje.
  final ValueChanged<Tarefa> aoDesfazer;
  final VoidCallback aoVoltar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Cabecalho.recado(
        mensagem ?? 'O que você fez hoje?',
        forte: mensagem == null,
        detalhe: switch (vencida) {
          final t? => Ganhos.da(t, raro: eraRaro),
          null => null,
        },
        // Durante a luta não dá para voltar, e o lugar da seta é do recado.
        temVolta: !lutando,
        aoVoltar: aoVoltar,
        lado: lutando
            ? BotaoDaPressa(ligada: rapido, aoTocar: aoMudarPressa)
            : null,
      ),
      const SizedBox(height: 10),
      ExcludeSemantics(
        child: _Dias(
          filhos: [
            for (final (i, dia) in diasCurtos.indexed)
              Text(
                dia,
                textAlign: TextAlign.center,
                style: Letras.texto.copyWith(
                  height: 1,
                  color: i + 1 == agora.weekday ? Cores.ouroClaro : Cores.texto,
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 6),
      const Separador(),
      Expanded(
        child: Rolavel(
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 14),
            itemCount: semanas.length,
            separatorBuilder: (_, _) => const Separador(),
            itemBuilder: (_, i) => _Linha(
              semana: semanas[i],
              aoTocar: lutando
                  ? null
                  : switch (semanas[i].situacao) {
                      Situacao.aberta => () => aoEscolher(semanas[i].tarefa),
                      Situacao.feita => () => aoDesfazer(semanas[i].tarefa),
                      _ => null,
                    },
            ),
          ),
        ),
      ),
    ],
  );
}

/// As sete colunas da semana, iguais no alto da lista e em cada linha, e a da
/// conta, no fim.
class _Dias extends StatelessWidget {
  const _Dias({required this.filhos, this.conta});

  final List<Widget> filhos;
  final Widget? conta;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final filho in filhos) Expanded(child: filho),
      SizedBox(width: 58, child: conta),
    ],
  );
}

/// O ícone de cada atividade, na lista de lutas e no resumo da rotina.
List<String> desenhoDaAtividade(Atividade a) => switch (a) {
  Atividade.academia || Atividade.misto => Desenhos.halter,
  Atividade.corrida => Desenhos.bota,
  Atividade.esporte => Desenhos.taca,
  Atividade.trabalho => Desenhos.pergaminho,
  Atividade.procura => Desenhos.lupa,
  Atividade.casa => Desenhos.casa,
  Atividade.estudo => Desenhos.capelo,
  Atividade.leitura => Desenhos.livro,
  Atividade.alimentacao => Desenhos.maca,
  Atividade.sono => Desenhos.lua,
};

/// Uma atividade e a semana dela.
class _Linha extends StatelessWidget {
  const _Linha({required this.semana, required this.aoTocar});

  final Semana semana;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final t = semana.tarefa;
    final situacao = semana.situacao;
    final aberta = situacao == Situacao.aberta;
    final conta = '${semana.feitas} de ${t.agenda.porSemana}';
    final volta = aberta ? null : semana.volta;
    final desfaz = situacao == Situacao.feita;
    return Apertavel(
      rotulo:
          '${t.nome}, ${situacao.rotulo}, '
          '${volta == null ? conta : '$conta, volta $volta'}'
          '${desfaz ? '. Desfazer' : ''}',
      som: Efeito.abrir,
      volume: 1,
      aoTocar: aoTocar,
      construir: (apertado) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 38,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Icone(
                      desenhoDaAtividade(t.atividade),
                      cor: aberta
                          ? Cores.de(t.pontos.keys.first)
                          : Cores.apagado,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              t.nome,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Letras.nome.copyWith(
                                color: aberta ? null : Cores.texto,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (aberta)
                            _TeclaLutar(
                              apertada: apertado,
                              // Durante uma luta, as outras esperam.
                              ligada: aoTocar != null,
                            )
                          else ...[
                            Text(situacao.rotulo, style: Letras.texto),
                            if (situacao == Situacao.feita ||
                                situacao == Situacao.completa) ...[
                              const SizedBox(width: 8),
                              const Icone(Desenhos.certo, cor: Cores.bom),
                            ],
                          ],
                        ],
                      ),
                      if (aberta)
                        Ganhos.da(t)
                      else
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              volta == null ? '' : 'Volta $volta',
                              style: Letras.texto,
                            ),
                            if (desfaz)
                              Text(
                                'Desfazer',
                                style: Letras.texto.copyWith(
                                  color: apertado ? Cores.osso : null,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Cores.apagado,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            _Dias(
              conta: Text(
                conta,
                textAlign: TextAlign.right,
                style: Letras.texto.copyWith(height: 1),
              ),
              filhos: [for (final casa in semana.casas) _DiaDaSemana(casa)],
            ),
          ],
        ),
      ),
    );
  }
}

/// O toque vale na linha inteira; a tecla só mostra que ela é um botão.
class _TeclaLutar extends StatelessWidget {
  const _TeclaLutar({required this.apertada, required this.ligada});

  final bool apertada;
  final bool ligada;

  @override
  Widget build(BuildContext context) {
    final cor = ligada ? Cores.osso : Cores.apagado;
    return Tecla(
      face: ligada ? const Color(0xFF423B5B) : const Color(0xFF251F3A),
      luz: const Color(0xFF655D83),
      sombra: Cores.contorno,
      apertado: apertada,
      ligada: ligada,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 4, 8, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Text(
              Situacao.aberta.rotulo,
              style: Letras.texto.copyWith(height: 1, color: cor),
            ),
            Icone(Desenhos.espadas, cor: cor),
          ],
        ),
      ),
    );
  }
}

/// Cada situação tem uma forma, e não só uma cor.
class _DiaDaSemana extends StatelessWidget {
  const _DiaDaSemana(this.casa);

  final Casa casa;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 7 * umPixel,
    child: Center(
      child: switch (casa) {
        Casa.feita => const Icone(Desenhos.diaFeito, cor: Cores.ouro),
        Casa.marcada => const Icone(Desenhos.diaMarcado, cor: Cores.apagado),
        Casa.perdida => const Icone(Desenhos.diaPerdido, cor: Cores.perdido),
        Casa.vazia => const Icone(Desenhos.diaVazio, cor: Cores.linha),
      },
    ),
  );
}
