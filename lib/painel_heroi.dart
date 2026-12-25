import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'avatar.dart';
import 'avatar_arte.dart';
import 'equipamento.dart';
import 'ficha.dart';
import 'miniatura.dart';
import 'progresso.dart';
import 'som.dart';
import 'visual.dart';

const _titulo = TextStyle(fontSize: 24, height: 1.1, color: Cores.osso);
const _texto = TextStyle(fontSize: 21, height: 1.15, color: Cores.texto);

/// Criação do herói. Cada escolha aparece na hora na arena, acima do painel.
class PainelHeroi extends StatefulWidget {
  const PainelHeroi({
    super.key,
    required this.atual,
    required this.progresso,
    required this.aoMudar,
    required this.aoTerminar,
    required this.aoCancelar,
  });

  static double altura(double tela, EdgeInsets margem) =>
      max(300, (tela - margem.vertical) * .62);

  /// Herói que a pessoa está mudando, ou nulo na primeira vez.
  final Avatar? atual;

  /// Os pontos da pessoa, para mostrar como ela ficaria em cada classe.
  final Progresso progresso;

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

  void _mudar(Avatar v, {bool atacar = false}) {
    Som.jogo.tocar(Efeito.toque, volume: .4);
    setState(() => _v = v);
    widget.aoMudar(v, atacar: atacar);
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
            onPressed: () => _mudar(
              Avatar.sortear(_sorte)
                  .com(armario: _v.armario, cobreCabeca: _v.cobreCabeca),
              atacar: true,
            ),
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
    _Grade(3, [
      for (final c in Classe.values)
        _Escolha(
          texto: c.nome,
          marcada: c == _v.classe,
          aoTocar: () => _mudar(_v.com(classe: c), atacar: true),
          desenho: Miniatura(
            () => desenharLuta(_v.com(classe: c), 0),
            chave: _v.com(classe: c),
            // Da cintura para cima, para os valores da classe caberem embaixo.
            recorte: const Rect.fromLTWH(20, 17, 72, 54),
          ),
        ),
    ]),
    const SizedBox(height: 8),
    Text(_v.classe.descricao, style: _texto),
    const SizedBox(height: 8),
    _Valores(widget.progresso, _v),
    ..._grupo(
      'Corpo',
      Sexo.values,
      (s) => s.nome,
      _v.sexo,
      (s) => _mudar(_v.com(sexo: s)),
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
      (p) => _mudar(_v.com(pele: p)),
    ),
    const _Titulo('Cabelo'),
    _Grade(5, [
      for (final c in Cabelo.values)
        _Escolha(
          texto: c.nome,
          marcada: c == _v.cabelo,
          aoTocar: () => _mudar(_v.com(cabelo: c)),
          desenho: _rosto(_v.com(cabelo: c)),
        ),
    ]),
    if (_v.cabelo != Cabelo.careca || (_v.barba && _v.sexo == Sexo.homem))
      ..._cores(
        'Cor do cabelo',
        CorDoCabelo.values,
        (c) => c.nome,
        (c) => c.rampa,
        _v.corDoCabelo,
        (c) => _mudar(_v.com(corDoCabelo: c)),
      ),
    if (_v.sexo == Sexo.homem) ...[
      const _Titulo('Barba'),
      _Grade(5, [
        for (final b in const [true, false])
          _Escolha(
            texto: b ? 'Com barba' : 'Sem barba',
            marcada: b == _v.barba,
            aoTocar: () => _mudar(_v.com(barba: b)),
            desenho: _rosto(_v.com(barba: b)),
          ),
      ]),
    ],
    ..._grupo(
      '${_v.equipamento.em(Vaga.cabeca).nome} na luta',
      const [true, false],
      (b) => b ? 'Mostrar' : 'Esconder',
      _v.cobreCabeca,
      (b) => _mudar(_v.com(cobreCabeca: b)),
    ),
    const SizedBox(height: 8),
    const Text(
      'Só muda a aparência. Escondida, a peça continua equipada e valendo.',
      style: _texto,
    ),
    const SizedBox(height: 8),
  ];

  /// O rosto sem nada na cabeça: na arena, um elmo fechado o esconde.
  Widget _rosto(Avatar v) => Miniatura(
    () => desenharDescanso(v, Descanso.descansar, 0),
    chave: v,
    recorte: Rect.fromLTWH(
      41,
      (10 - (v.altura.escala - 1) * 24).roundToDouble(),
      30,
      34,
    ),
  );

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

/// O que o herói vale na luta com os pontos de hoje, para comparar as classes.
class _Valores extends StatelessWidget {
  const _Valores(this.progresso, this.avatar);

  final Progresso progresso;
  final Avatar avatar;

  @override
  Widget build(BuildContext context) {
    final fichas = {
      for (final c in Classe.values)
        c: Ficha.de(progresso, avatar.com(classe: c)),
    };
    final classe = avatar.classe;
    return Column(
      spacing: 2,
      children: [
        for (final (nome, atributo, quanto, sufixo) in [
          ('Vida', Atributo.estamina, (Ficha f) => f.vida, ''),
          ('Dano', classe.atributoDoDano, (Ficha f) => f.dano, ''),
          ('Velocidade', Atributo.destreza, (Ficha f) => f.velocidade, '%'),
          ('Crítico', Atributo.inteligencia, (Ficha f) => f.critico, '%'),
        ])
          _linha(
            nome,
            Cores.de(atributo),
            quanto(fichas[classe]!),
            fichas.values.map(quanto).reduce(max),
            sufixo,
            classe.bonus[atributo] ?? 0,
          ),
      ],
    );
  }

  Widget _linha(
    String nome,
    Color cor,
    int valor,
    int maior,
    String sufixo,
    int bonus,
  ) => MergeSemantics(
    child: Row(
      children: [
        SizedBox(width: 88, child: Text(nome, style: _texto)),
        Expanded(
          child: Container(
            height: 10,
            color: Cores.noite,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: valor / maior,
              heightFactor: 1,
              child: ColoredBox(color: cor),
            ),
          ),
        ),
        SizedBox(
          width: 62,
          child: Text(
            '$valor$sufixo',
            textAlign: TextAlign.right,
            style: _texto.copyWith(color: Cores.osso),
          ),
        ),
        SizedBox(
          width: 54,
          child: Text(
            bonus == 0 ? '' : '${comSinal(bonus)}%',
            textAlign: TextAlign.right,
            style: _texto.copyWith(color: bonus > 0 ? Cores.bom : Cores.perigo),
          ),
        ),
      ],
    ),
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
