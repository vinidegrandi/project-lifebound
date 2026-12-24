import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'atividades.dart';
import 'progresso.dart';
import 'som.dart';
import 'visual.dart';

/// Lista do que a pessoa pode registrar. A luta acontece acima, na arena.
class PainelLutar extends StatelessWidget {
  const PainelLutar({
    super.key,
    required this.progresso,
    required this.agora,
    required this.lutando,
    required this.mensagem,
    required this.aoEscolher,
    required this.aoVoltar,
  });

  static const altura = 372.0;

  final Progresso progresso;
  final DateTime agora;
  final bool lutando;

  /// O que está acontecendo na arena.
  final String? mensagem;
  final ValueChanged<Atividade> aoEscolher;
  final VoidCallback aoVoltar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: 48,
        child: Center(
          child: Text(
            mensagem ?? 'O que você fez hoje?',
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontSize: 22, height: 1, color: Cores.osso),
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
            itemCount: Atividade.values.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final a = Atividade.values[i];
              return _Cartao(
                atividade: a,
                feitas: progresso.vezesNoDia(a, agora),
                aoTocar: !lutando && progresso.podeRegistrar(a, agora)
                    ? () => aoEscolher(a)
                    : null,
              );
            },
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

class _Cartao extends StatelessWidget {
  const _Cartao({
    required this.atividade,
    required this.feitas,
    required this.aoTocar,
  });

  final Atividade atividade;
  final int feitas;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final a = atividade;
    final esgotada = feitas >= a.porDia;
    final cor = switch (a.atributo) {
      Atributo.forca => Cores.forca,
      Atributo.inteligencia => Cores.inteligencia,
      Atributo.estamina => Cores.estamina,
    };
    final desenho = switch (a) {
      Atividade.academia => Desenhos.halter,
      Atividade.trabalho => Desenhos.pergaminho,
      Atividade.leitura => Desenhos.livro,
      Atividade.corrida => Desenhos.bota,
      Atividade.alimentacao => Desenhos.maca,
      Atividade.sono => Desenhos.lua,
    };
    final situacao = esgotada
        ? 'Feito hoje'
        : a.porDia > 1
        ? '$feitas de ${a.porDia}'
        : null;
    return Semantics(
      button: true,
      enabled: aoTocar != null,
      label:
          '${a.nome}, contra ${a.monstro.nome}${situacao == null ? '' : ', $situacao'}',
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
          opacity: esgotada ? .55 : 1,
          child: Container(
            height: 60,
            color: const Color(0xFF332D49),
            child: Row(
              children: [
                Container(width: 4, color: cor),
                SizedBox(
                  width: 48,
                  child: Center(child: Icone(desenho, cor: cor)),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.nome,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 25,
                          height: 1,
                          color: Cores.osso,
                        ),
                      ),
                      Text(
                        '+1 ${a.atributo.nome}, +${a.xp} XP',
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 18,
                          height: 1.1,
                          color: Cores.texto,
                        ),
                      ),
                    ],
                  ),
                ),
                if (situacao != null)
                  Text(
                    situacao,
                    style: const TextStyle(fontSize: 18, color: Cores.texto),
                  )
                else
                  const Icone(Desenhos.espadas, cor: Cores.ouroClaro),
                const SizedBox(width: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
