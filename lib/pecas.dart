import 'dart:math';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'progresso.dart';
import 'rotina.dart';
import 'som.dart';
import 'visual.dart';

/// O alto de cada painel: a volta, o nome do lugar e, à direita, o que mais
/// importa ali.
class Cabecalho extends StatelessWidget {
  const Cabecalho({
    super.key,
    required String this.lugar,
    required this.aoVoltar,
    this.volta = 'Voltar',
    this.temVolta = true,
    this.lado,
  }) : recado = null,
       detalhe = null,
       forte = false;

  /// Com uma frase no lugar do nome, para quem conversa com a pessoa.
  const Cabecalho.recado(
    String this.recado, {
    super.key,
    this.detalhe,
    this.forte = false,
    required this.aoVoltar,
    this.volta = 'Voltar',
    this.temVolta = true,
    this.lado,
  }) : lugar = null;

  static const altura = 44.0;

  final String? lugar;
  final String? recado;

  /// Embaixo do recado, em uma linha só.
  final Widget? detalhe;

  /// O recado é uma pergunta curta, e não uma notícia.
  final bool forte;

  /// Nulo desliga o botão, sem tirá-lo do lugar.
  final VoidCallback? aoVoltar;

  /// O que o leitor de tela diz da seta.
  final String volta;
  final bool temVolta;
  final Widget? lado;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: altura,
    child: Row(
      children: [
        if (temVolta) ...[
          BotaoDeIcone(
            rotulo: volta,
            desenho: Desenhos.voltar,
            aoTocar: aoVoltar,
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Semantics(
            header: true,
            liveRegion: recado != null,
            child: switch (lugar) {
              final lugar? => FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(lugar, style: Letras.lugar),
              ),
              null => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recado!,
                    maxLines: detalhe == null ? 2 : 1,
                    style: forte
                        ? Letras.nome
                        : Letras.texto.copyWith(height: 1.1, color: Cores.osso),
                  ),
                  if (detalhe case final detalhe?)
                    FittedBox(fit: BoxFit.scaleDown, child: detalhe),
                ],
              ),
            },
          ),
        ),
        if (lado case final lado?) ...[const SizedBox(width: 12), lado],
      ],
    ),
  );
}

/// Liga e desliga a luta em dobro. Fica ao lado do recado, durante a luta.
class BotaoDaPressa extends StatelessWidget {
  const BotaoDaPressa({super.key, required this.ligada, required this.aoTocar});

  final bool ligada;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Ladrilho(
    rotulo: 'Duas vezes mais rápido',
    marcado: ligada,
    aoTocar: aoTocar,
    child: SizedBox(
      width: 52,
      height: Cabecalho.altura,
      child: Center(child: Text('2x', style: Letras.nome.copyWith(height: 1))),
    ),
  );
}

/// Tecla quadrada só com um ícone.
class BotaoDeIcone extends StatelessWidget {
  const BotaoDeIcone({
    super.key,
    required this.rotulo,
    required this.desenho,
    required this.aoTocar,
    this.velocidade = 1,
    this.repete = false,
  });

  static const lado = 44.0;

  final String rotulo;
  final List<String> desenho;
  final VoidCallback? aoTocar;

  /// Mais agudo ao pôr, mais grave ao tirar.
  final double velocidade;

  /// Ver [Apertavel.repete].
  final bool repete;

  @override
  Widget build(BuildContext context) => Apertavel(
    rotulo: rotulo,
    aoTocar: aoTocar,
    velocidade: velocidade,
    repete: repete,
    construir: (apertado) => SizedBox.square(
      dimension: lado,
      child: Tecla(
        face: aoTocar == null
            ? const Color(0xFF251F3A)
            : const Color(0xFF423B5B),
        luz: const Color(0xFF655D83),
        sombra: Cores.contorno,
        apertado: apertado,
        ligada: aoTocar != null,
        child: Center(
          child: Icone(
            desenho,
            cor: aoTocar == null ? const Color(0xFF5F587A) : Cores.osso,
          ),
        ),
      ),
    ),
  );
}

/// Uma entre várias escolhas. A escolhida fica acesa pela fogueira; o ouro é só
/// do botão que conclui a tela.
class Ladrilho extends StatelessWidget {
  const Ladrilho({
    super.key,
    required this.rotulo,
    required this.marcado,
    required this.aoTocar,
    required this.child,
    this.exclusivo,
    this.halo,
    this.padding = EdgeInsets.zero,
    this.som = Efeito.toque,
  });

  /// O que o leitor de tela diz.
  final String rotulo;
  final bool marcado;
  final VoidCallback? aoTocar;
  final Widget child;
  final bool? exclusivo;

  /// Onde fica o centro da luz atrás de uma figura, a partir do alto. Nulo
  /// quando o ladrilho só tem texto.
  final double? halo;
  final EdgeInsets padding;
  final Efeito som;

  @override
  Widget build(BuildContext context) => Apertavel(
    rotulo: rotulo,
    marcado: marcado,
    exclusivo: exclusivo,
    aoTocar: aoTocar,
    som: som,
    volume: .4,
    construir: (apertado) => RepaintBoundary(
      child: CustomPaint(
        painter: _PintorDoLadrilho(marcado, apertado, halo),
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

class _PintorDoLadrilho extends CustomPainter {
  const _PintorDoLadrilho(this.aceso, this.apertado, this.halo);

  final bool aceso;
  final bool apertado;
  final double? halo;

  @override
  void paint(Canvas canvas, Size size) {
    const forma = BordaPixel();
    const p = umPixel;
    final tinta = Paint()..isAntiAlias = false;
    final r = Offset.zero & size;
    if (!aceso) {
      canvas.drawPath(
        forma.getOuterPath(r),
        tinta..color = apertado ? Cores.linha : const Color(0xFF2A243F),
      );
      return;
    }
    canvas
      ..drawPath(forma.getOuterPath(r), tinta..color = Cores.bronze)
      ..drawPath(
        forma.getOuterPath(r.deflate(p)),
        tinta..color = halo == null ? Cores.brasa : Cores.brasaEscura,
      );
    final halo_ = halo;
    if (halo_ == null) return;
    // Os anéis de luz da fogueira, com a mesma trama do cenário.
    final colunas = (size.width / p).floor();
    final linhas = (size.height / p).floor();
    final raio = max(size.width, halo_ * 1.7) / 2;
    final (meio, claro) = (Path(), Path());
    for (var y = 2; y < linhas - 2; y++) {
      for (var x = 2; x < colunas - 2; x++) {
        final perto =
            1 -
            Offset(
                  (x + .5) * p - size.width / 2,
                  (y + .5) * p - halo_,
                ).distance /
                raio;
        final ponto = Rect.fromLTWH(x * p, y * p, p, p);
        if (perto * 2.6 - 1.1 > trama(x, y)) {
          claro.addRect(ponto);
        } else if (perto * 2.6 > trama(x, y)) {
          meio.addRect(ponto);
        }
      }
    }
    canvas
      ..drawPath(meio, tinta..color = Cores.brasa)
      ..drawPath(claro, tinta..color = const Color(0xFF7A4B31));
  }

  @override
  bool shouldRepaint(_PintorDoLadrilho a) =>
      a.aceso != aceso || a.apertado != apertado || a.halo != halo;
}

/// Opções curtas lado a lado, com o mesmo tamanho.
class Fileira<T> extends StatelessWidget {
  const Fileira({
    super.key,
    required this.opcoes,
    required this.nome,
    required this.atual,
    required this.aoEscolher,
  });

  final List<T> opcoes;
  final String Function(T) nome;
  final T atual;
  final ValueChanged<T> aoEscolher;

  @override
  Widget build(BuildContext context) => LetraIgual(
    textos: opcoes.map(nome),
    estilo: Letras.texto.copyWith(height: 1),
    colunas: opcoes.length,
    construir: (letra) => Row(
      spacing: 2 * umPixel,
      children: [
        for (final o in opcoes)
          Expanded(
            child: Ladrilho(
              rotulo: nome(o),
              marcado: o == atual,
              aoTocar: () => aoEscolher(o),
              child: SizedBox(
                height: 44,
                child: Center(
                  child: Text(
                    nome(o),
                    maxLines: 1,
                    style: letra.copyWith(
                      color: o == atual ? Cores.osso : Cores.texto,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Um tamanho de letra só para textos vizinhos. Se o mais comprido não cabe na
/// tela, todos encolhem juntos.
class LetraIgual extends StatelessWidget {
  const LetraIgual({
    super.key,
    required this.textos,
    required this.estilo,
    required this.construir,
    this.colunas = 1,
    this.ocupado = 2 * umPixel,
  });

  final Iterable<String> textos;
  final TextStyle estilo;
  final Widget Function(TextStyle letra) construir;

  /// Quantos textos dividem a largura.
  final int colunas;

  /// O que mais ocupa a largura de cada coluna.
  final double ocupado;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, limites) {
      final vao = 2 * umPixel * (colunas - 1);
      final cabe = (limites.maxWidth - vao) / colunas - ocupado;
      final tinta = TextPainter(
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      );
      final base = DefaultTextStyle.of(context).style.merge(estilo);
      var maior = 0.0;
      for (final texto in textos) {
        tinta
          ..text = TextSpan(text: texto, style: base)
          ..layout();
        maior = max(maior, tinta.width);
      }
      tinta.dispose();
      return construir(
        maior <= cabe
            ? estilo
            : estilo.copyWith(fontSize: base.fontSize! * cabe / maior),
      );
    },
  );
}

/// Lista que rola, com o dedo ou arrastando o mouse. Enquanto houver mais, a
/// borda daquele lado escurece, e embaixo aparece uma seta.
class Rolavel extends StatefulWidget {
  const Rolavel({super.key, required this.child});

  final Widget child;

  @override
  State<Rolavel> createState() => _RolavelState();
}

class _RolavelState extends State<Rolavel> {
  bool _antes = false;
  bool _depois = false;

  bool _medir(ScrollMetrics m) {
    final (antes, depois) = (m.extentBefore > 4, m.extentAfter > 4);
    if (antes != _antes || depois != _depois) {
      setState(() {
        _antes = antes;
        _depois = depois;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: const ScrollBehavior().copyWith(
      dragDevices: PointerDeviceKind.values.toSet(),
    ),
    child: NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _medir(n.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) => _medir(n.metrics),
        child: CustomPaint(
          foregroundPainter: _PintorDaBorda(_antes, _depois),
          child: widget.child,
        ),
      ),
    ),
  );
}

class _PintorDaBorda extends CustomPainter {
  const _PintorDaBorda(this.antes, this.depois);

  static const _alto = 11;

  final bool antes;
  final bool depois;

  @override
  void paint(Canvas canvas, Size size) {
    if (antes) _sombra(canvas, size);
    if (!depois) return;
    canvas
      ..save()
      ..translate(0, size.height)
      ..scale(1, -1);
    _sombra(canvas, size);
    canvas.restore();
    // A seta, com um contorno para aparecer em cima de qualquer coisa.
    const p = umPixel;
    final tinta = Paint()..isAntiAlias = false;
    final meio = (size.width / 2 / p).roundToDouble() * p;
    for (final (cor, cresce) in const [
      (Cores.contorno, umPixel),
      (Cores.texto, 0.0),
    ]) {
      tinta.color = cor;
      for (var i = 0; i < 4; i++) {
        canvas.drawRect(
          Rect.fromLTRB(
            meio - (4 - i) * p + p / 2,
            size.height - (7 - i) * p,
            meio + (4 - i) * p - p / 2,
            size.height - (6 - i) * p,
          ).inflate(cresce),
          tinta,
        );
      }
    }
  }

  void _sombra(Canvas canvas, Size size) {
    const p = umPixel;
    final pontos = Path();
    final colunas = (size.width / p).ceil();
    for (var y = 0; y < _alto; y++) {
      for (var x = 0; x < colunas; x++) {
        if (1 - y / _alto > trama(x, y)) {
          pontos.addRect(Rect.fromLTWH(x * p, y * p, p, p));
        }
      }
    }
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawPath(
        pontos,
        Paint()
          ..isAntiAlias = false
          ..color = Cores.contorno,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_PintorDaBorda a) =>
      a.antes != antes || a.depois != depois;
}

/// O que uma atividade rende: '+2 inteligência', o XP e as moedas.
class Ganhos extends StatelessWidget {
  const Ganhos({
    super.key,
    required this.pontos,
    this.livres = 0,
    required this.xp,
    required this.moedas,
  });

  /// Um monstro [raro] paga mais.
  Ganhos.da(Tarefa t, {super.key, bool raro = false})
    : pontos = t.pontos,
      livres = t.livres,
      xp = t.atividade.xp,
      moedas = t.atividade.moedasDe(raro: raro);

  final Map<Atributo, int> pontos;

  /// Os que a pessoa põe onde quiser.
  final int livres;
  final int xp;
  final int moedas;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final MapEntry(:key, :value) in pontos.entries)
        Text(
          '+$value ${key.nome}',
          style: Letras.texto.copyWith(color: Cores.de(key)),
        ),
      if (livres > 0)
        Text('+$livres livre', style: Letras.texto.copyWith(color: Cores.osso)),
      Text('+$xp XP', style: Letras.texto),
      Moedas(moedas),
    ],
  );
}

/// Linha fina entre os itens de uma lista.
class Separador extends StatelessWidget {
  const Separador({super.key});

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Cores.linha,
    child: SizedBox(height: umPixel, width: double.infinity),
  );
}

/// Janela por cima do jogo, com a mesma moldura e os mesmos botões do painel.
class Janela extends StatelessWidget {
  const Janela({
    super.key,
    required this.titulo,
    required this.conteudo,
    required this.botoes,
  });

  final String titulo;
  final Widget conteudo;
  final List<Widget> botoes;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    elevation: 0,
    insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: _camada(
        Cores.contorno,
        _camada(
          const Color(0xFF7A7296),
          _camada(
            Cores.painel,
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(titulo, style: Letras.titulo),
                    ),
                    const SizedBox(height: 14),
                    conteudo,
                    const SizedBox(height: 20),
                    Row(
                      spacing: 10,
                      children: [for (final b in botoes) Expanded(child: b)],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  static Widget _camada(Color cor, Widget dentro) => DecoratedBox(
    decoration: ShapeDecoration(shape: const BordaPixel(), color: cor),
    child: Padding(padding: const EdgeInsets.all(umPixel), child: dentro),
  );
}

/// Quantas letras o campo tem e quantas cabem. O do Flutter é lido em inglês.
Widget contador(
  BuildContext context, {
  required int currentLength,
  required int? maxLength,
  required bool isFocused,
}) => Text(
  '$currentLength/$maxLength',
  semanticsLabel: switch (maxLength! - currentLength) {
    0 => 'Não cabem mais letras',
    1 => 'Cabe mais 1 letra',
    final restam => 'Cabem mais $restam letras',
  },
  style: Letras.texto,
);

/// Aparência de todo campo em que a pessoa escreve.
InputDecoration campoDeTexto({required String dica}) => InputDecoration(
  hintText: dica,
  hintStyle: Letras.nome.copyWith(color: Cores.apagado),
  filled: true,
  fillColor: Cores.noite,
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  enabledBorder: const OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: Cores.apagado, width: umPixel),
  ),
  focusedBorder: const OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: Cores.bronze, width: umPixel),
  ),
);
