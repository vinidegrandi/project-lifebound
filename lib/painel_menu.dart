import 'package:material_ui/material_ui.dart';

import 'avatar.dart';
import 'avatar_arte.dart';
import 'boss.dart';
import 'miniatura.dart';
import 'painel_boss.dart';
import 'pecas.dart';
import 'visual.dart';

/// Tudo o que não precisa ficar à mostra no refúgio. O que o jogo ganhar daqui
/// para a frente entra aqui, em mais uma fileira.
class PainelMenu extends StatelessWidget {
  const PainelMenu({
    super.key,
    required this.avatar,
    required this.pontosLivres,
    required this.boss,
    required this.aoAbrirHeroi,
    required this.aoAbrirAtributos,
    required this.aoAbrirRotina,
    required this.aoAbrirCenario,
    required this.aoAbrirTrofeus,
    required this.aoAbrirBoss,
    required this.aoAbrirAjustes,
    required this.aoVoltar,
  });

  static const altura = 312.0;
  static const _colunas = 3;
  static const _vao = 10.0;

  final Avatar avatar;
  final int pontosLivres;
  final AgendaDoBoss boss;
  final VoidCallback aoAbrirHeroi;
  final VoidCallback aoAbrirAtributos;
  final VoidCallback aoAbrirRotina;
  final VoidCallback aoAbrirCenario;
  final VoidCallback aoAbrirTrofeus;
  final VoidCallback aoAbrirBoss;

  /// Nulo onde não há nada para ajustar: o botão some.
  final VoidCallback? aoAbrirAjustes;
  final VoidCallback aoVoltar;

  @override
  Widget build(BuildContext context) {
    final esperando = boss.aberta != null;
    final (prazo, leitura) = prazoDoBoss(boss);
    final itens = [
      _Item(
        'Meu herói',
        // O rosto do herói da pessoa, sem nada na cabeça.
        figura: Miniatura(
          () => desenharRosto(avatar),
          chave: avatar,
          recorte: Rect.fromLTWH(
            41,
            (11 - (avatar.altura.escala - 1) * 24).roundToDouble(),
            28,
            28,
          ),
        ),
        aoTocar: aoAbrirHeroi,
      ),
      _Item(
        'Atributos',
        figura: const _Desenho('icone_atributos.png'),
        selo: pontosLivres > 0 ? '$pontosLivres' : null,
        leitura: pontosLivres > 0 ? '$pontosLivres para distribuir' : null,
        aoTocar: aoAbrirAtributos,
      ),
      _Item(
        'Minha rotina',
        figura: const _Desenho('icone_rotina.png'),
        aoTocar: aoAbrirRotina,
      ),
      _Item(
        'Cenário',
        figura: const _Desenho('icone_cenario.png'),
        aoTocar: aoAbrirCenario,
      ),
      _Item(
        'Troféus',
        figura: const _Desenho('icone_trofeus.png'),
        aoTocar: aoAbrirTrofeus,
      ),
      _Item(
        'Boss',
        figura: _Desenho(boss.boss.rosto, naSombra: !esperando),
        selo: esperando ? 'agora' : prazo,
        apagado: !esperando,
        leitura: '${boss.boss.nome}, $leitura',
        aoTocar: aoAbrirBoss,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Cabecalho(
          lugar: 'Menu',
          aoVoltar: aoVoltar,
          lado: switch (aoAbrirAjustes) {
            final abrir? => BotaoDeIcone(
              rotulo: 'Ajustes',
              desenho: Desenhos.engrenagem,
              aoTocar: abrir,
            ),
            null => null,
          },
        ),
        const SizedBox(height: 14),
        Expanded(
          child: LetraIgual(
            textos: itens.map((i) => i.nome),
            estilo: Letras.texto.copyWith(height: 1, color: Cores.osso),
            colunas: _colunas,
            ocupado: 6 * umPixel,
            construir: (letra) => Column(
              spacing: _vao,
              children: [
                for (var i = 0; i < itens.length; i += _colunas)
                  Expanded(
                    child: Row(
                      spacing: _vao,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final item in itens.skip(i).take(_colunas))
                          Expanded(child: _Botao(item, letra)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

class _Item {
  const _Item(
    this.nome, {
    required this.figura,
    required this.aoTocar,
    this.selo,
    this.apagado = false,
    this.leitura,
  });

  final String nome;
  final Widget figura;
  final VoidCallback aoTocar;

  /// No canto do botão. [apagado] quando não há nada para fazer ali.
  final String? selo;
  final bool apagado;

  /// O que o leitor de tela diz depois do nome.
  final String? leitura;
}

class _Botao extends StatelessWidget {
  const _Botao(this.item, this.letra);

  final _Item item;
  final TextStyle letra;

  @override
  Widget build(BuildContext context) => Apertavel(
    rotulo: item.leitura == null ? item.nome : '${item.nome}, ${item.leitura}',
    aoTocar: item.aoTocar,
    construir: (apertado) => Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        Tecla(
          face: const Color(0xFF423B5B),
          luz: const Color(0xFF655D83),
          sombra: Cores.contorno,
          apertado: apertado,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              SizedBox.square(dimension: _Desenho.lado, child: item.figura),
              Text(item.nome, maxLines: 1, style: letra),
            ],
          ),
        ),
        if (item.selo case final selo?)
          Positioned(
            top: -8,
            right: -6,
            child: Selo(selo, apagado: item.apagado),
          ),
      ],
    ),
  );
}

class _Desenho extends StatelessWidget {
  const _Desenho(this.arquivo, {this.naSombra = false});

  static const lado = 56.0;

  final String arquivo;
  final bool naSombra;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/$arquivo',
    fit: BoxFit.fitWidth,
    alignment: Alignment.topCenter,
    filterQuality: FilterQuality.none,
    color: naSombra ? const Color(0x731D1830) : null,
    colorBlendMode: BlendMode.srcATop,
  );
}
