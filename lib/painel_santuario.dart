import 'package:flame/components.dart' show SpriteAnimationData, Vector2;
import 'package:flame/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'cena.dart';
import 'expedicao.dart';
import 'rotina.dart';
import 'visual.dart';

/// O que ainda dá para registrar hoje, conforme a semana de cada atividade.
String recadoDoDia(List<Semana> semanas, {bool masmorra = false}) {
  final abertas = [
    for (final s in semanas)
      if (s.situacao == Situacao.aberta) s.tarefa.nome,
  ];
  final fim = masmorra ? 'A masmorra espera seu herói.' : 'Seu herói descansa.';
  return switch (abertas) {
    [] when semanas.any((s) => s.situacao == Situacao.feita) =>
      'Tudo feito por hoje. $fim',
    [] => 'Hoje é folga. $fim',
    [final nome] => 'O que você fez hoje? Falta uma luta: $nome.',
    _ => 'O que você fez hoje? Há ${abertas.length} lutas esperando.',
  };
}

/// Só o que a pessoa usa todo dia: lutar, a expedição e a lojinha. O resto fica
/// no menu, em painel_menu.dart.
class PainelSantuario extends StatelessWidget {
  const PainelSantuario({
    super.key,
    required this.pontosLivres,
    required this.recado,
    required this.temLuta,
    required this.expedicao,
    required this.aoLutar,
    required this.aoAbrirExpedicao,
    required this.aoAbrirLoja,
    required this.aoAbrirMenu,
  });

  static const altura = 240.0;
  static const _alturaDosBotoes = 154.0;

  final int pontosLivres;

  /// Frase no alto do painel.
  final String recado;

  /// Se ainda falta registrar alguma atividade hoje.
  final bool temLuta;
  final AgendaDaExpedicao expedicao;
  final VoidCallback aoLutar;
  final VoidCallback aoAbrirExpedicao;
  final VoidCallback aoAbrirLoja;
  final VoidCallback aoAbrirMenu;

  @override
  Widget build(BuildContext context) {
    // O ouro fica no que a pessoa ainda tem para fazer hoje.
    // A expedição pela metade vem antes: ela se perde quando o dia vira.
    final lutar =
        expedicao.emAndamento == null && (temLuta || !expedicao.podeEntrar);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          // Em telas estreitas a frase passa de duas linhas e encolhe.
          child: LayoutBuilder(
            builder: (_, espaco) => FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: espaco.maxWidth,
                child: Text(
                  recado,
                  textAlign: TextAlign.center,
                  style: Letras.texto,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: _alturaDosBotoes,
          child: Row(
            spacing: 14,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              BotaoDaLoja(aoTocar: aoAbrirLoja),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Botao.opcao(
                      rotulo: 'Lutar',
                      figura: _Simbolo(Desenhos.espadas, noOuro: lutar),
                      principal: lutar,
                      aoTocar: aoLutar,
                    ),
                    Botao.opcao(
                      rotulo: 'Expedição',
                      figura: _Simbolo(Desenhos.chama, noOuro: !lutar),
                      principal: !lutar,
                      // Na versão de teste elas não acabam.
                      selo: expedicao.podeEntrar && !expedicao.progresso.teste
                          ? expedicao.tochas
                          : 0,
                      descricaoDoSelo: expedicao.tochas == 1
                          ? 'tocha'
                          : 'tochas',
                      aoTocar: aoAbrirExpedicao,
                    ),
                    Botao.opcao(
                      rotulo: 'Menu',
                      figura: const _Simbolo(Desenhos.menu),
                      selo: pontosLivres,
                      descricaoDoSelo: 'pontos para distribuir',
                      aoTocar: aoAbrirMenu,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

/// O desenho à esquerda do nome, sempre na mesma largura.
class _Simbolo extends StatelessWidget {
  const _Simbolo(this.desenho, {this.noOuro = false});

  final List<String> desenho;
  final bool noOuro;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 30,
    child: Center(
      child: Icone(desenho, cor: noOuro ? Cores.tintaNoOuro : Cores.osso),
    ),
  );
}

/// A lojinha: o próprio desenho é o botão, com o nome no balcão.
class BotaoDaLoja extends StatefulWidget {
  const BotaoDaLoja({super.key, required this.aoTocar});

  final VoidCallback aoTocar;

  /// Dois pontos da tela para cada pixel de `assets/images/lojinha.png`.
  static const tamanho = Size(160, 148);

  @override
  State<BotaoDaLoja> createState() => _BotaoDaLojaState();
}

class _BotaoDaLojaState extends State<BotaoDaLoja> {
  /// Fica guardada para a animação não recomeçar quando o painel se refaz.
  late final Widget _cena = RepaintBoundary(
    child: SpriteAnimationWidget.asset(
      path: 'lojinha.png',
      data: SpriteAnimationData.sequenced(
        amount: 16,
        stepTime: .13,
        textureSize: Vector2(80, 74),
      ),
      // Quem pede menos movimento no celular vê a lojinha parada.
      playing: !Cena.semMovimento,
      paint: Cena.pixelado,
    ),
  );

  @override
  Widget build(BuildContext context) => Apertavel(
    rotulo: 'Loja',
    aoTocar: widget.aoTocar,
    construir: (apertado) => SizedBox.fromSize(
      size: BotaoDaLoja.tamanho,
      child: Transform.translate(
        offset: Offset(0, apertado ? 4 : 0),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _cena,
            Positioned(
              left: 0,
              right: 0,
              bottom: 2,
              height: 32,
              child: Center(
                child: Text(
                  'Loja',
                  style: Letras.nome.copyWith(
                    height: 1,
                    shadows: const [
                      Shadow(
                        color: Color(0xFF2E1A14),
                        offset: Offset(0, umPixel),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
