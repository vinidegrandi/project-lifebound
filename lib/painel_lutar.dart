import 'dart:math';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'atividades.dart';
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
    required this.mensagem,
    required this.aoEscolher,
    required this.aoVoltar,
  });

  /// Cresce em telas altas, sem tirar o lugar da arena nas baixas.
  static double altura(double tela) => min(440, max(372, tela * .5));

  final List<Semana> semanas;
  final DateTime agora;
  final bool lutando;

  /// O que está acontecendo na arena.
  final String? mensagem;
  final ValueChanged<Tarefa> aoEscolher;
  final VoidCallback aoVoltar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: 44,
        child: Center(
          child: Text(
            mensagem ?? 'O que você fez hoje?',
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontSize: 22, height: 1, color: Cores.osso),
          ),
        ),
      ),
      const SizedBox(height: 4),
      Padding(
        padding: _Cartao.margemDaSemana,
        child: ExcludeSemantics(
          child: Row(
            spacing: _espaco,
            children: [
              for (final (i, dia) in diasCurtos.indexed)
                Expanded(
                  child: Container(
                    height: 22,
                    alignment: Alignment.center,
                    color: i + 1 == agora.weekday ? Cores.ouro : Cores.noite,
                    child: Text(
                      dia,
                      style: TextStyle(
                        fontSize: 17,
                        height: 1,
                        color: i + 1 == agora.weekday
                            ? Cores.tintaNoOuro
                            : Cores.texto,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 6),
      Expanded(
        child: ScrollConfiguration(
          // No computador, também rola arrastando com o mouse.
          behavior: const ScrollBehavior().copyWith(
            dragDevices: PointerDeviceKind.values.toSet(),
          ),
          child: ListView.separated(
            padding: EdgeInsets.zero,
            itemCount: semanas.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _Cartao(
              semana: semanas[i],
              aoTocar: !lutando && semanas[i].situacao == Situacao.aberta
                  ? () => aoEscolher(semanas[i].tarefa)
                  : null,
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Botao(
        rotulo: lutando ? 'Lutando...' : 'Voltar ao refúgio',
        aoTocar: lutando ? null : aoVoltar,
      ),
      const SizedBox(height: 14),
    ],
  );
}

/// Entre os sete dias da semana, no alto da lista e nos cartões.
const _espaco = 4.0;

class _Cartao extends StatelessWidget {
  const _Cartao({required this.semana, required this.aoTocar});

  static const margemDaSemana = EdgeInsets.only(left: 14, right: 12);

  final Semana semana;
  final VoidCallback? aoTocar;

  static List<String> _desenho(Atividade a) => switch (a) {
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

  @override
  Widget build(BuildContext context) {
    final t = semana.tarefa;
    final situacao = semana.situacao;
    final aberta = situacao == Situacao.aberta;
    final cor = Cores.de(t.pontos.keys.first);
    final conta = '${semana.feitas} de ${t.agenda.porSemana}';
    final volta = aberta ? null : semana.volta;
    final quando = volta == null ? conta : '$conta, volta $volta';
    const pequeno = TextStyle(fontSize: 18, height: 1.1, color: Cores.texto);
    return Semantics(
      button: true,
      enabled: aoTocar != null,
      label: '${t.nome}, ${situacao.rotulo}, $quando',
      onTap: aoTocar,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: aoTocar == null
            ? null
            : () {
                Som.jogo.tocar(Efeito.abrir);
                aoTocar!();
              },
        child: Opacity(
          opacity: aberta ? 1 : .6,
          child: Container(
            decoration: BoxDecoration(
              color: Cores.cartao,
              border: Border(left: BorderSide(color: cor, width: 4)),
            ),
            padding: EdgeInsets.fromLTRB(
              margemDaSemana.left - 4,
              9,
              margemDaSemana.right,
              9,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 34,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Icone(_desenho(t.atividade), cor: cor),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.nome,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 25,
                              height: 1,
                              color: Cores.osso,
                            ),
                          ),
                          Text(
                            '${descreverPontos(t.pontos)}, '
                            '+${t.atividade.xp} XP, '
                            '+${t.atividade.moedas}\u00A0moedas',
                            style: pequeno,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          spacing: 7,
                          children: [
                            Text(
                              situacao.rotulo,
                              style: pequeno.copyWith(
                                fontSize: aberta ? 22 : 18,
                                color: aberta ? Cores.ouroClaro : null,
                              ),
                            ),
                            if (aberta)
                              const Icone(
                                Desenhos.espadas,
                                cor: Cores.ouroClaro,
                                pixel: 1.5,
                              ),
                          ],
                        ),
                        Text(quando, style: pequeno),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Row(
                  spacing: _espaco,
                  children: [
                    for (final casa in semana.casas)
                      Expanded(
                        child: Container(
                          height: 9,
                          decoration: BoxDecoration(
                            color: switch (casa) {
                              Casa.feita => Cores.ouro,
                              Casa.perdida => Cores.perdido,
                              _ => Cores.noite,
                            },
                            border: casa == Casa.marcada
                                ? Border.all(color: Cores.ouro, width: 2)
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
