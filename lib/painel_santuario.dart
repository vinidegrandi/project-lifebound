import 'package:flame/components.dart' show SpriteAnimationData, Vector2;
import 'package:flame/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'avatar.dart';
import 'avatar_arte.dart';
import 'cena.dart';
import 'expedicao.dart';
import 'miniatura.dart';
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

/// Os botões do refúgio: lutar em destaque, a lojinha e o que é do herói.
class PainelSantuario extends StatelessWidget {
  const PainelSantuario({
    super.key,
    required this.avatar,
    required this.pontosLivres,
    required this.recado,
    required this.temLuta,
    required this.expedicao,
    required this.aoLutar,
    required this.aoAbrirExpedicao,
    required this.aoAbrirLoja,
    required this.aoAbrirAtributos,
    required this.aoAbrirHeroi,
    required this.aoAbrirRotina,
  });

  static const altura = 312.0;

  final Avatar avatar;
  final int pontosLivres;

  /// Frase no alto do painel.
  final String recado;

  /// Se ainda falta registrar alguma atividade hoje.
  final bool temLuta;
  final AgendaDaExpedicao expedicao;
  final VoidCallback aoLutar;
  final VoidCallback aoAbrirExpedicao;
  final VoidCallback aoAbrirLoja;
  final VoidCallback aoAbrirAtributos;
  final VoidCallback aoAbrirHeroi;
  final VoidCallback aoAbrirRotina;

  @override
  Widget build(BuildContext context) => Column(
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
      const SizedBox(height: 6),
      Row(
        spacing: 12,
        children: [
          // O ouro fica no que a pessoa ainda tem para fazer hoje.
          Expanded(
            child: Botao(
              rotulo: 'Lutar',
              desenho: Desenhos.espadas,
              principal: temLuta || !expedicao.podeEntrar,
              aoTocar: aoLutar,
            ),
          ),
          Expanded(
            child: Botao(
              rotulo: 'Expedição',
              desenho: Desenhos.chama,
              principal: !temLuta && expedicao.podeEntrar,
              // Na versão de teste elas não acabam.
              selo: expedicao.podeEntrar && !expedicao.progresso.teste
                  ? expedicao.tochas
                  : 0,
              descricaoDoSelo: expedicao.tochas == 1 ? 'tocha' : 'tochas',
              aoTocar: aoAbrirExpedicao,
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Row(
        spacing: 12,
        children: [
          BotaoDaLoja(aoTocar: aoAbrirLoja),
          Expanded(
            child: SizedBox(
              height: BotaoDaLoja.tamanho.height,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Botao.opcao(
                    rotulo: 'Atributos',
                    figura: const _Figura('icone_atributos.png'),
                    selo: pontosLivres,
                    descricaoDoSelo: 'para distribuir',
                    aoTocar: aoAbrirAtributos,
                  ),
                  Botao.opcao(
                    rotulo: 'Meu herói',
                    figura: _Retrato(avatar),
                    aoTocar: aoAbrirHeroi,
                  ),
                  Botao.opcao(
                    rotulo: 'Minha rotina',
                    figura: const _Figura('icone_rotina.png'),
                    aoTocar: aoAbrirRotina,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
    ],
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

const _ladoDaFigura = 36.0;

class _Figura extends StatelessWidget {
  const _Figura(this.arquivo);

  final String arquivo;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/$arquivo',
    width: _ladoDaFigura,
    height: _ladoDaFigura,
    fit: BoxFit.fill,
    filterQuality: FilterQuality.none,
  );
}

/// O rosto do herói da pessoa, sem nada na cabeça.
class _Retrato extends StatelessWidget {
  const _Retrato(this.avatar);

  final Avatar avatar;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _ladoDaFigura,
    child: Miniatura(
      () => desenharDescanso(avatar, Descanso.descansar, 0),
      chave: avatar,
      recorte: Rect.fromLTWH(
        46,
        (15 - (avatar.altura.escala - 1) * 24).roundToDouble(),
        18,
        18,
      ),
    ),
  );
}
