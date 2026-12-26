import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/flame.dart';
import 'package:material_ui/material_ui.dart';

import 'boss.dart';
import 'cena.dart';
import 'painel_expedicao.dart' show Cabe;
import 'pecas.dart';
import 'progresso.dart';
import 'visual.dart';

const _meses = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

/// 'abril, agosto e dezembro': os meses em que o [boss] é o da vez.
String mesesDoBoss(Boss boss) {
  final nomes = [
    for (final (i, nome) in _meses.indexed)
      if (Boss.doMes(DateTime(2026, i + 1)) == boss) nome,
  ];
  if (nomes.length < 2) return nomes.join();
  return '${nomes.take(nomes.length - 1).join(', ')} e ${nomes.last}';
}

/// O botão da sala, no alto do refúgio, do outro lado do boss.
class BotaoDosTrofeus extends StatelessWidget {
  const BotaoDosTrofeus({super.key, required this.aoTocar});

  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Apertavel(
    rotulo: 'Sala de troféus',
    aoTocar: aoTocar,
    construir: (apertado) => Transform.translate(
      offset: Offset(0, apertado ? umPixel : 0),
      child: Container(
        decoration: const ShapeDecoration(
          shape: BordaPixel(),
          color: Cores.borda,
        ),
        padding: const EdgeInsets.all(umPixel),
        child: Container(
          width: 72,
          clipBehavior: Clip.hardEdge,
          decoration: const ShapeDecoration(
            shape: BordaPixel(),
            color: Cores.painel,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 4, 0, 2),
                child: Image.asset(
                  'assets/images/icone_trofeus.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                ),
              ),
              Container(
                height: 25,
                width: double.infinity,
                alignment: Alignment.center,
                color: const Color(0xFF292340),
                child: Text('Troféus', style: Letras.texto.copyWith(height: 1)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A sala de troféus: um armário com um nicho por boss. Tocar em um conta de
/// quem ele é, e os que faltam aparecem só na sombra.
class TelaTrofeus extends StatefulWidget {
  const TelaTrofeus({
    super.key,
    required this.progresso,
    required this.aoVoltar,
  });

  static const alturaDoPainel = 172.0;

  final Progresso progresso;
  final VoidCallback aoVoltar;

  @override
  State<TelaTrofeus> createState() => _TelaTrofeusState();
}

class _TelaTrofeusState extends State<TelaTrofeus>
    with SingleTickerProviderStateMixin {
  /// Segundos entre um brilho e outro no troféu escolhido.
  static const _espera = 3.0;

  late final _ganhos = widget.progresso.trofeus;

  /// Começa no mais recente.
  late Boss _escolhido = widget.progresso.duelos
      .lastWhere(
        (d) => d.venceu,
        orElse: () => (
          boss: Boss.values.first,
          quando: DateTime(0),
          forca: 0,
          venceu: false,
          sobra: 0,
        ),
      )
      .boss;

  /// O quadro das velas e o do brilho. A sala só se redesenha quando um muda.
  final _quadros = ValueNotifier((velas: 0, brilho: 0));
  late final _relogio = AnimationController.unbounded(vsync: this)
    ..addListener(_andar);
  double _desde = 0;
  _Arte? _arte;

  @override
  void initState() {
    super.initState();
    _carregar();
    if (!Cena.semMovimento) {
      _relogio.animateTo(1e6, duration: const Duration(seconds: 1000000));
    }
  }

  Future<void> _carregar() async {
    final imagens = await Future.wait([
      for (final nome in [
        'sala_trofeus.png',
        'sala_nichos.png',
        'sala_lustre.png',
        for (final b in Boss.values) b.trofeu,
      ])
        Flame.images.load(nome),
    ]);
    if (!mounted) return;
    setState(
      () => _arte = (
        sala: imagens[0],
        nichos: imagens[1],
        lustre: imagens[2],
        trofeus: Map.fromIterables(Boss.values, imagens.skip(3)),
      ),
    );
  }

  void _andar() {
    final agora = _relogio.value;
    final passo = ((agora - _desde) % _espera / .06).floor() + 1;
    _quadros.value = (
      velas: (agora * 7).floor() % 4,
      brilho: passo < _Medidas.quadrosDoBrilho ? passo : 0,
    );
  }

  void _escolher(Boss b) => setState(() {
    _escolhido = b;
    _desde = _relogio.value;
  });

  @override
  void dispose() {
    _relogio.dispose();
    _quadros.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, espaco) {
      final margem = MediaQuery.paddingOf(context);
      final painel = margem.bottom + TelaTrofeus.alturaDoPainel;
      final medidas = _Medidas(
        // A moldura cobre a beirada da sala.
        Size(espaco.maxWidth, espaco.maxHeight - painel + Moldura.beirada),
        margem.top,
        MediaQuery.devicePixelRatioOf(context),
      );
      return Stack(
        children: [
          Positioned.fill(
            bottom: painel - Moldura.beirada,
            child: Stack(
              children: [
                if (_arte case final arte?)
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _PintorDaSala(
                          arte,
                          medidas,
                          _ganhos,
                          _escolhido,
                          _quadros,
                        ),
                      ),
                    ),
                  ),
                for (final b in Boss.values)
                  Positioned.fromRect(
                    rect: medidas.naTela(_Medidas.nichoDe(b)),
                    child: Apertavel(
                      rotulo: _ganhos.contains(b)
                          ? 'Troféu: ${b.nome}'
                          : 'Troféu que falta: ${b.nome}',
                      marcado: b == _escolhido,
                      aoTocar: () => _escolher(b),
                      construir: (_) => const SizedBox.expand(),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: painel,
            child: Moldura(
              padding: EdgeInsets.fromLTRB(20, 12, 20, margem.bottom + 12),
              child: _painel(),
            ),
          ),
        ],
      );
    },
  );

  Widget _painel() {
    final b = _escolhido;
    final vitorias = [
      for (final d in widget.progresso.duelos)
        if (d.venceu && d.boss == b) d.quando,
    ]..sort();
    String dois(int n) => '$n'.padLeft(2, '0');
    final String texto;
    if (vitorias.isEmpty) {
      texto =
          'Vença a luta para ganhar este troféu. '
          '${b.feminino ? 'Ela' : 'Ele'} aparece em ${mesesDoBoss(b)}.';
    } else {
      final dia = vitorias.first;
      final data = '${dois(dia.day)}/${dois(dia.month)}/${dia.year}';
      texto = vitorias.length == 1
          ? 'Troféu ganho em $data.'
          : 'Troféu ganho em $data. '
                'De lá para cá, já são ${vitorias.length} vitórias.';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Cabecalho(
          lugar: 'Sala de troféus',
          volta: 'Voltar ao refúgio',
          aoVoltar: widget.aoVoltar,
          lado: Text(
            '${_ganhos.length} de ${Boss.values.length}',
            style: Letras.nome.copyWith(height: 1, color: Cores.texto),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Cabe(
            Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(b.nome, style: Letras.nome),
                  Text(texto, style: Letras.texto),
                ],
              ),
            ),
            alinhamento: Alignment.topLeft,
          ),
        ),
      ],
    );
  }
}

typedef _Arte = ({
  ui.Image sala,
  ui.Image nichos,
  ui.Image lustre,
  Map<Boss, ui.Image> trofeus,
});

/// Onde cada coisa fica, em pixels da arte de tool/arte_sala.py, e como isso
/// cabe na tela.
class _Medidas {
  factory _Medidas(Size tela, double topo, double densidade) {
    final livre = tela.height - topo;
    // Todo pixel da arte ocupa pixels inteiros do celular.
    final cabe = min(
      tela.width / (_armario.width + 2),
      livre / (_armario.height + 14),
    );
    final pontos = max(1, (cabe * densidade).floor()) / densidade;
    // Onde sobra altura, aparece mais do chão.
    final sobra = livre / pontos - _armario.height - 14;
    final chao = 12 + (sobra * .25).clamp(0, sala.height - _chao - 12);
    double inteiro(double v) => (v * densidade).round() / densidade;
    return _Medidas._(
      pontos,
      Offset(
        inteiro(tela.width / 2 - sala.width / 2 * pontos),
        inteiro(tela.height - (_chao + chao) * pontos),
      ),
    );
  }

  const _Medidas._(this.pontos, this.origem);

  static const sala = Size(320, 460);
  static const _chao = 420.0;
  static const _armario = Size(156, 206);
  static const nicho = Size(62, 78);
  static const lustre = Rect.fromLTWH(120, 146, 80, 64);

  /// De cada troféu, em tool/arte_trofeus.py.
  static const trofeu = Size(60, 72);
  static const quadrosDoBrilho = 9;

  /// Da esquerda para a direita e de cima para baixo.
  static Rect nichoDe(Boss b) =>
      Offset(b.index.isEven ? 93 : 165, b.index < 2 ? 244 : 330) & nicho;

  static Rect trofeuDe(Boss b) =>
      nichoDe(b).topLeft + const Offset(1, 3) & trofeu;

  /// Pontos da tela em um pixel da arte.
  final double pontos;
  final Offset origem;

  Rect naTela(Rect r) => r.topLeft * pontos + origem & r.size * pontos;

  @override
  bool operator ==(Object o) =>
      o is _Medidas && o.pontos == pontos && o.origem == origem;

  @override
  int get hashCode => Object.hash(pontos, origem);
}

class _PintorDaSala extends CustomPainter {
  _PintorDaSala(
    this.arte,
    this.medidas,
    this.ganhos,
    this.escolhido,
    this.quadros,
  ) : super(repaint: quadros);

  final _Arte arte;
  final _Medidas medidas;
  final Set<Boss> ganhos;
  final Boss escolhido;
  final ValueNotifier<({int velas, int brilho})> quadros;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final pixelado = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    void quadro(ui.Image folha, int n, Rect onde, [Paint? tinta]) =>
        canvas.drawImageRect(
          folha,
          Offset(onde.width * n, 0) & onde.size,
          medidas.naTela(onde),
          tinta ?? pixelado,
        );
    final sombra = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false
      ..colorFilter = const ColorFilter.mode(
        Color(0xFF3B3058),
        BlendMode.srcIn,
      );
    quadro(arte.sala, 0, Offset.zero & _Medidas.sala);
    quadro(arte.lustre, quadros.value.velas, _Medidas.lustre);
    for (final b in Boss.values) {
      final (ganho, aceso) = (ganhos.contains(b), b == escolhido);
      quadro(
        arte.nichos,
        (ganho ? 1 : 0) + (aceso ? 2 : 0),
        _Medidas.nichoDe(b),
      );
      quadro(
        arte.trofeus[b]!,
        ganho && aceso ? quadros.value.brilho : 0,
        _Medidas.trofeuDe(b),
        ganho ? null : sombra,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorDaSala a) =>
      a.arte != arte ||
      a.medidas != medidas ||
      a.escolhido != escolhido ||
      !identical(a.ganhos, ganhos);
}
