import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'avatar.dart';
import 'avatar_arte.dart';
import 'folha.dart';
import 'som.dart';
import 'tela.dart';
import 'visual.dart';

const _titulo = TextStyle(fontSize: 24, height: 1.1, color: Cores.osso);
const _texto = TextStyle(fontSize: 21, height: 1.15, color: Cores.texto);

/// Criação do herói. Cada escolha aparece na hora na arena, acima do painel.
class PainelHeroi extends StatefulWidget {
  const PainelHeroi({
    super.key,
    required this.atual,
    required this.aoMudar,
    required this.aoTerminar,
    required this.aoCancelar,
  });

  static double altura(double tela, EdgeInsets margem) =>
      max(300, (tela - margem.vertical) * .62);

  /// Herói que a pessoa está mudando, ou nulo na primeira vez.
  final Avatar? atual;

  /// Mostra o rascunho em cena. Com `atacar`, também o golpe da classe.
  final void Function(Avatar avatar, {required bool atacar}) aoMudar;
  final ValueChanged<Avatar> aoTerminar;
  final VoidCallback aoCancelar;

  @override
  State<PainelHeroi> createState() => _PainelHeroiState();
}

class _PainelHeroiState extends State<PainelHeroi> {
  static final _sorte = Random();

  late Avatar _v = widget.atual ?? const Avatar();

  /// Com [rosto], o herói aparece sem o elmo, para a pessoa ver o que mudou.
  void _mudar(Avatar v, {bool atacar = false, bool rosto = false}) {
    Som.jogo.tocar(Efeito.toque, volume: .4);
    setState(() => _v = v);
    widget.aoMudar(rosto ? v.com(cobreCabeca: false) : v, atacar: atacar);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                widget.atual == null ? 'Crie seu herói' : 'Seu herói',
                style: _titulo.copyWith(fontSize: 30),
              ),
            ),
          ),
          TextButton(
            onPressed: () => _mudar(Avatar.sortear(_sorte), atacar: true),
            style: TextButton.styleFrom(
              foregroundColor: Cores.ouroClaro,
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              textStyle: const TextStyle(fontFamily: 'Jersey', fontSize: 21),
            ),
            child: const Text('Sortear'),
          ),
        ],
      ),
      const SizedBox(height: 6),
      Expanded(
        child: ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(
            dragDevices: ui.PointerDeviceKind.values.toSet(),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _opcoes(),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Row(
        spacing: 14,
        children: [
          if (widget.atual != null)
            Expanded(
              child: Botao(rotulo: 'Voltar', aoTocar: widget.aoCancelar),
            ),
          Expanded(
            child: Botao(
              rotulo: 'Pronto',
              principal: true,
              aoTocar: () => widget.aoTerminar(_v),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
    ],
  );

  List<Widget> _opcoes() => [
    _Grade(5, [
      for (final c in Classe.values)
        _Escolha(
          texto: c.nome,
          marcada: c == _v.classe,
          aoTocar: () => _mudar(_v.com(classe: c), atacar: true),
          desenho: _Miniatura(
            () => desenharLuta(_v.com(classe: c), 0),
            chave: _v.com(classe: c),
            recorte: const Rect.fromLTWH(22, 16, 66, 78),
          ),
        ),
    ]),
    const SizedBox(height: 8),
    Text(_v.classe.descricao, style: _texto),
    ..._grupo(
      'Corpo',
      Sexo.values,
      (s) => s.nome,
      _v.sexo,
      (s) => _mudar(_v.com(sexo: s), rosto: true),
    ),
    ..._grupo(
      'Altura',
      Altura.values,
      (a) => a.nome,
      _v.altura,
      (a) => _mudar(_v.com(altura: a)),
    ),
    ..._grupo(
      'Largura',
      Largura.values,
      (l) => l.nome,
      _v.largura,
      (l) => _mudar(_v.com(largura: l)),
    ),
    ..._cores(
      'Pele',
      Pele.values,
      (p) => p.nome,
      (p) => p.rampa,
      _v.pele,
      (p) => _mudar(_v.com(pele: p), rosto: true),
    ),
    const _Titulo('Cabelo'),
    _Grade(5, [
      for (final c in Cabelo.values)
        _Escolha(
          texto: c.nome,
          marcada: c == _v.cabelo,
          aoTocar: () => _mudar(_v.com(cabelo: c), rosto: true),
          desenho: _Miniatura(
            () => desenharDescanso(_v.com(cabelo: c), Descanso.descansar, 0),
            chave: _v.com(cabelo: c),
            recorte: Rect.fromLTWH(
              41,
              (10 - (_v.altura.escala - 1) * 24).roundToDouble(),
              30,
              34,
            ),
          ),
        ),
    ]),
    if (_v.cabelo != Cabelo.careca || (_v.barba && _v.sexo == Sexo.homem))
      ..._cores(
        'Cor do cabelo',
        CorDoCabelo.values,
        (c) => c.nome,
        (c) => c.rampa,
        _v.corDoCabelo,
        (c) => _mudar(_v.com(corDoCabelo: c), rosto: true),
      ),
    if (_v.sexo == Sexo.homem)
      ..._grupo(
        'Barba',
        const [true, false],
        (b) => b ? 'Com barba' : 'Sem barba',
        _v.barba,
        (b) => _mudar(_v.com(barba: b), rosto: true),
      ),
    ..._grupo(
      '${_v.equipamento.chapeu.nome} na luta',
      const [true, false],
      (b) => b ? 'Usar' : 'Cabeça à mostra',
      _v.cobreCabeca,
      (b) => _mudar(_v.com(cobreCabeca: b)),
    ),
    const SizedBox(height: 8),
  ];

  List<Widget> _grupo<T>(
    String titulo,
    List<T> opcoes,
    String Function(T) nome,
    T atual,
    ValueChanged<T> aoEscolher,
  ) => [
    _Titulo(titulo),
    _Grade(opcoes.length, [
      for (final o in opcoes)
        _Escolha(
          texto: nome(o),
          marcada: o == atual,
          aoTocar: () => aoEscolher(o),
        ),
    ]),
  ];

  List<Widget> _cores<T>(
    String titulo,
    List<T> opcoes,
    String Function(T) nome,
    List<int> Function(T) rampa,
    T atual,
    ValueChanged<T> aoEscolher,
  ) => [
    _Titulo(titulo, detalhe: nome(atual)),
    _Grade(8, [
      for (final o in opcoes)
        Semantics(
          button: true,
          selected: o == atual,
          label: '$titulo: ${nome(o)}',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => aoEscolher(o),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                border: Border.all(
                  color: o == atual ? Cores.osso : Cores.painel,
                  width: 3,
                ),
              ),
              padding: const EdgeInsets.all(3),
              child: ColoredBox(color: Color(0xFF000000 | rampa(o)[2])),
            ),
          ),
        ),
    ]),
  ];
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, {this.detalhe});

  final String texto;
  final String? detalhe;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          text: texto,
          children: [
            if (detalhe != null) TextSpan(text: '  $detalhe', style: _texto),
          ],
        ),
        style: _titulo,
      ),
    ),
  );
}

/// Linhas de [colunas] iguais. A última fica alinhada com as outras.
class _Grade extends StatelessWidget {
  const _Grade(this.colunas, this.filhos);

  static const _espaco = 6.0;

  final int colunas;
  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) => Column(
    spacing: _espaco,
    children: [
      for (var i = 0; i < filhos.length; i += colunas)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _espaco,
            children: [
              for (var j = i; j < i + colunas; j++)
                Expanded(
                  child: j < filhos.length ? filhos[j] : const SizedBox(),
                ),
            ],
          ),
        ),
    ],
  );
}

class _Escolha extends StatelessWidget {
  const _Escolha({
    required this.texto,
    required this.marcada,
    required this.aoTocar,
    this.desenho,
  });

  final String texto;
  final bool marcada;
  final VoidCallback aoTocar;
  final Widget? desenho;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: marcada,
    label: texto,
    onTap: aoTocar,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: aoTocar,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        decoration: ShapeDecoration(
          shape: const BordaPixel(),
          color: marcada ? Cores.ouro : Cores.cartao,
        ),
        padding: const EdgeInsets.fromLTRB(3, 5, 3, 7),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ?desenho,
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                texto,
                style: TextStyle(
                  fontSize: desenho == null ? 21 : 18,
                  height: 1.1,
                  color: marcada ? Cores.tintaNoOuro : Cores.osso,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Pedaço de um quadro do herói. Redesenha quando a [chave] muda.
class _Miniatura extends StatefulWidget {
  const _Miniatura(this.desenhar, {required this.chave, required this.recorte});

  final Tela Function() desenhar;
  final Avatar chave;
  final Rect recorte;

  @override
  State<_Miniatura> createState() => _MiniaturaState();
}

class _MiniaturaState extends State<_Miniatura> {
  ui.Image? _imagem;
  int _pedidos = 0;

  @override
  void initState() {
    super.initState();
    _desenhar();
  }

  @override
  void didUpdateWidget(_Miniatura antiga) {
    super.didUpdateWidget(antiga);
    if (antiga.chave != widget.chave) _desenhar();
  }

  Future<void> _desenhar() async {
    final pedido = ++_pedidos;
    final nova = await imagemDe([widget.desenhar()]);
    if (!mounted || pedido != _pedidos) return nova.dispose();
    setState(() {
      _imagem?.dispose();
      _imagem = nova;
    });
  }

  @override
  void dispose() {
    _imagem?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: widget.recorte.width / widget.recorte.height,
    child: CustomPaint(painter: _PintorDeRecorte(_imagem, widget.recorte)),
  );
}

class _PintorDeRecorte extends CustomPainter {
  _PintorDeRecorte(this.imagem, this.recorte);

  final ui.Image? imagem;
  final Rect recorte;

  @override
  void paint(Canvas canvas, Size size) {
    if (imagem case final imagem?) {
      canvas.drawImageRect(
        imagem,
        recorte,
        Offset.zero & size,
        Paint()..filterQuality = FilterQuality.none,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorDeRecorte antigo) =>
      antigo.imagem != imagem || antigo.recorte != recorte;
}
