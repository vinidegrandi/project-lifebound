import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'atividades.dart';
import 'progresso.dart';
import 'rotina.dart';
import 'som.dart';
import 'visual.dart';

const _texto = TextStyle(fontSize: 21, height: 1.15, color: Cores.texto);
const _rotulo = TextStyle(fontSize: 23, height: 1.1, color: Cores.osso);

/// Um emprego ou esporte ainda sendo respondido.
class _Rascunho {
  _Rascunho({this.nome, this.atributo, String texto = '', required this.agenda})
    : campo = TextEditingController(text: texto);

  /// Separa o que veio da lista do que a pessoa escreveu.
  _Rascunho.de(Pratica p, {required bool naLista})
    : this(
        nome: naLista ? p.nome : null,
        texto: naLista ? '' : p.nome,
        atributo: p.atributo,
        agenda: p.agenda,
      );

  /// Escolhido na lista. Nulo quando a pessoa escreve o próprio.
  String? nome;
  final TextEditingController campo;
  Atributo? atributo;
  Agenda agenda;

  bool get pronto =>
      atributo != null && (nome != null || campo.text.trim().isNotEmpty);

  Pratica get pratica =>
      (nome: nome ?? campo.text.trim(), atributo: atributo!, agenda: agenda);
}

/// Perguntas sobre a vida da pessoa, das quais sai o que ela pode registrar.
class Formulario extends StatefulWidget {
  const Formulario({
    super.key,
    required this.atual,
    required this.jaJoga,
    required this.agora,
    this.inicio,
    required this.aoTerminar,
    required this.aoCancelar,
    required this.aoMudarDePasso,
  });

  /// Respostas que a pessoa está revendo, ou nulo na primeira vez.
  final Rotina? atual;

  /// Tem progresso de antes de o formulário existir.
  final bool jaJoga;
  final DateTime agora;

  /// Quando as respostas começam a valer, ou nulo se for na hora.
  final DateTime? inicio;
  final ValueChanged<Rotina> aoTerminar;
  final VoidCallback aoCancelar;

  /// A abertura (passo 0) pede um painel menor que as perguntas.
  final ValueChanged<int> aoMudarDePasso;

  @override
  State<Formulario> createState() => _FormularioState();
}

class _FormularioState extends State<Formulario> {
  static const _perguntas = 5;
  static const _resumo = _perguntas + 1;

  final _rolagem = ScrollController();
  late int _passo = widget.atual == null ? 0 : 1;

  late Ocupacao? _ocupacao = widget.atual?.ocupacao;
  late final _empregos = [
    for (final e in widget.atual?.empregos ?? const <Pratica>[])
      _Rascunho.de(e, naLista: atributoDaProfissao(e.nome) == e.atributo),
  ];
  late Treino? _treino = widget.atual?.treino;
  late Agenda _agendaDoTreino =
      widget.atual?.agendaDoTreino ?? const Agenda({1, 3, 5});

  /// Nulo até a pessoa escolher um esporte ou dizer que não pratica.
  late List<_Rascunho>? _esportes = widget.atual == null
      ? null
      : [
          for (final e in widget.atual!.esportes)
            _Rascunho.de(e, naLista: esportes.containsKey(e.nome)),
        ];
  late Map<Estudo, Agenda>? _estudos = widget.atual == null
      ? null
      : {...widget.atual!.estudos};
  late final Set<Atividade> _habitos = {...?widget.atual?.habitos};

  @override
  void dispose() {
    _rolagem.dispose();
    for (final r in [..._empregos, ...?_esportes]) {
      r.campo.dispose();
    }
    super.dispose();
  }

  Rotina get _rotina => Rotina(
    desde: widget.atual?.desde ?? widget.agora,
    ocupacao: _ocupacao!,
    empregos: [for (final e in _empregos) e.pratica],
    treino: _treino!,
    agendaDoTreino: _treino == Treino.nenhum ? null : _agendaDoTreino,
    esportes: [for (final e in _esportes!) e.pratica],
    estudos: _estudos!,
    habitos: {
      for (final h in habitos)
        if (_habitos.contains(h)) h,
    },
  );

  bool get _podeSeguir => switch (_passo) {
    1 => _ocupacao != null && _empregos.every((e) => e.pronto),
    2 => _treino != null,
    3 => _esportes?.every((e) => e.pronto) ?? false,
    4 => _estudos != null,
    5 => _rotina.tarefas.isNotEmpty,
    _ => true,
  };

  void _ir(int passo) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _passo = passo);
    if (_rolagem.hasClients) _rolagem.jumpTo(0);
    widget.aoMudarDePasso(passo);
  }

  void _seguir() =>
      _passo == _resumo ? widget.aoTerminar(_rotina) : _ir(_passo + 1);

  VoidCallback? get _voltar => _passo == 0
      ? null
      : _passo == 1 && widget.atual != null
      ? widget.aoCancelar
      : () => _ir(_passo - 1);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (_passo >= 1 && _passo <= _perguntas) ...[
        _Andamento(passo: _passo, total: _perguntas),
        const SizedBox(height: 12),
      ],
      Expanded(
        child: ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(
            dragDevices: PointerDeviceKind.values.toSet(),
          ),
          child: SingleChildScrollView(
            controller: _rolagem,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: switch (_passo) {
                0 => _abertura(),
                1 => _perguntaDoTrabalho(),
                2 => _perguntaDoTreino(),
                3 => _perguntaDoEsporte(),
                4 => _perguntaDoEstudo(),
                5 => _perguntaDosHabitos(),
                _ => _resumoDaRotina(),
              },
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          if (_voltar case final voltar?) ...[
            Expanded(
              child: Botao(
                rotulo: _passo == 1 && widget.atual != null
                    ? 'Cancelar'
                    : 'Voltar',
                aoTocar: voltar,
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 2,
            child: Botao(
              rotulo: switch (_passo) {
                0 => 'Começar',
                _perguntas => 'Ver minhas batalhas',
                _resumo =>
                  widget.inicio == null
                      ? 'Entrar no refúgio'
                      : 'Salvar mudanças',
                _ => 'Continuar',
              },
              principal: true,
              aoTocar: _podeSeguir ? _seguir : null,
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
    ],
  );

  Widget _titulo(String texto) => Semantics(
    header: true,
    child: Text(
      texto,
      style: const TextStyle(fontSize: 32, height: 1.02, color: Cores.osso),
    ),
  );

  List<Widget> _abertura() => [
    _titulo('Antes da jornada, conte como é a sua vida'),
    const Text(
      'São 5 perguntas rápidas. As respostas decidem quais atividades você '
      'pode registrar e em quais dias.',
      style: _texto,
    ),
    if (widget.jaJoga)
      const Text(
        'Seu nível, seu XP e seus pontos continuam com você.',
        style: _texto,
      ),
  ];

  // ---------------------------------------------------------------- trabalho

  /// Exemplo: 'segunda-feira, 28/12'.
  static String _segunda(DateTime d) =>
      'segunda-feira, ${'${d.day}'.padLeft(2, '0')}/'
      '${'${d.month}'.padLeft(2, '0')}';

  List<Widget> _perguntaDoTrabalho() => [
    if (widget.inicio case final inicio?)
      Text(
        'O que você mudar aqui passa a valer na ${_segunda(inicio)}.',
        style: _texto.copyWith(color: Cores.ouroClaro),
      ),
    _titulo('Com o que você trabalha?'),
    ..._emprego(0),
    if (_ocupacao == Ocupacao.trabalho)
      _Opcao(
        texto: 'Tenho dois empregos',
        marcada: _empregos.length == 2,
        varias: true,
        aoTocar: () => setState(() {
          if (_empregos.length == 2) {
            _empregos.removeLast();
          } else {
            _empregos.add(_Rascunho(agenda: const Agenda({6, 7})));
            _segundoEscolhido = false;
          }
        }),
      ),
    if (_empregos.length == 2) ...[
      ..._emprego(1),
      const Text(
        'Cada emprego vira uma luta separada, com seu próprio atributo.',
        style: _texto,
      ),
    ],
    if (_ocupacao == Ocupacao.desempregado)
      const Text(
        'Procurar emprego também é batalha. Essa atividade entra na sua '
        'lista, de segunda a sexta.',
        style: _texto,
      ),
    if (_ocupacao == Ocupacao.casa)
      const Text(
        'Cuidar da casa entra na sua lista, todos os dias.',
        style: _texto,
      ),
    if (_ocupacao == Ocupacao.estudante || _ocupacao == Ocupacao.aposentado)
      const Text(
        'A atividade "Trabalhar" fica fora da sua lista.',
        style: _texto,
      ),
  ];

  /// Falso enquanto o segundo emprego não foi escolhido nem escrito.
  late bool _segundoEscolhido = _empregos.length == 2;

  /// Pergunta do emprego [i]: 0 é o principal e 1 é o segundo.
  List<Widget> _emprego(int i) {
    final e = i < _empregos.length ? _empregos[i] : null;
    final escolhido = e != null && (i == 0 || _segundoEscolhido);
    final escreve = escolhido && e.nome == null;
    return [
      _CampoDeLista(
        rotulo: i == 0 ? 'Trabalho principal' : 'Segundo emprego',
        valor: escolhido
            ? e.nome ?? _outro
            : i == 0 && _ocupacao != Ocupacao.trabalho
            ? _ocupacao?.nome
            : null,
        grupos: {
          if (i == 0)
            'Situação': [
              for (final o in Ocupacao.values)
                if (o != Ocupacao.trabalho) o.nome,
            ],
          for (final MapEntry(:key, value: (_, nomes)) in profissoes.entries)
            key: nomes,
          'Não achei o meu': const [_outro],
        },
        aoEscolher: (valor) => setState(() {
          final situacao = Ocupacao.values.where((o) => o.nome == valor);
          if (i == 0 && situacao.isNotEmpty) {
            _ocupacao = situacao.first;
            _empregos.clear();
            return;
          }
          if (i == 0) {
            _ocupacao = Ocupacao.trabalho;
            if (_empregos.isEmpty) {
              _empregos.add(_Rascunho(agenda: const Agenda(diasUteis)));
            }
          } else {
            _segundoEscolhido = true;
          }
          _empregos[i]
            ..nome = valor == _outro ? null : valor
            ..atributo = atributoDaProfissao(valor);
        }),
      ),
      if (escreve) ...[
        _CampoDeTexto(
          rotulo: i == 0
              ? 'Qual é o seu trabalho?'
              : 'Qual é o segundo emprego?',
          dica: 'Ex.: luthier',
          campo: e.campo,
          aoMudar: () => setState(() {}),
        ),
        const Text('Ele exige mais de você...', style: _rotulo),
        Column(
          spacing: 8,
          children: [
            for (final (atributo, texto) in const [
              (Atributo.forca, 'Força do corpo'),
              (Atributo.estamina, 'Fôlego: em pé, na rua ou com gente'),
              (Atributo.inteligencia, 'A cabeça'),
            ])
              _Opcao(
                texto: texto,
                marcada: e.atributo == atributo,
                aoTocar: () => setState(() => e.atributo = atributo),
              ),
          ],
        ),
      ],
      if (escolhido && e.atributo != null) ...[
        _Ganho('Esse trabalho dá', Atividade.trabalho.pontosEm(e.atributo)),
        _EditorDeAgenda(
          agenda: e.agenda,
          aoMudar: (a) => setState(() => e.agenda = a),
        ),
      ],
    ];
  }

  // ------------------------------------------------------ treino e esporte

  List<Widget> _perguntaDoTreino() => [
    _titulo('Você treina?'),
    Column(
      spacing: 8,
      children: [
        for (final t in Treino.values)
          _Opcao(
            texto: t.nome,
            marcada: _treino == t,
            aoTocar: () => setState(() => _treino = t),
          ),
      ],
    ),
    if (_treino?.atividade case final atividade?) ...[
      _Ganho('Cada treino dá', atividade.pontos),
      _EditorDeAgenda(
        agenda: _agendaDoTreino,
        treino: true,
        aoMudar: (a) => setState(() => _agendaDoTreino = a),
      ),
    ],
  ];

  List<Widget> _perguntaDoEsporte() {
    final escolhidos = _esportes ?? const <_Rascunho>[];
    final faltam = [
      for (final nome in esportes.keys)
        if (!escolhidos.any((e) => e.nome == nome)) nome,
    ];
    return [
      _titulo('Pratica algum esporte?'),
      _CampoDeLista(
        rotulo: escolhidos.isEmpty ? 'Esporte' : 'Adicionar outro esporte',
        valor: null,
        grupos: {
          'Esportes': faltam,
          if (!escolhidos.any((e) => e.nome == null))
            'Não achei o meu': const [_outro],
        },
        aoEscolher: (valor) => setState(
          () => (_esportes ??= []).add(
            _Rascunho(
              nome: valor == _outro ? null : valor,
              atributo: esportes[valor] ?? Atributo.estamina,
              agenda: const Agenda({2, 4}),
            ),
          ),
        ),
      ),
      for (final e in escolhidos)
        Container(
          color: const Color(0xFF292340),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              if (e.nome case final nome?)
                Text(nome, style: _rotulo.copyWith(fontSize: 26))
              else
                _CampoDeTexto(
                  rotulo: 'Qual esporte?',
                  dica: 'Ex.: skate',
                  campo: e.campo,
                  aoMudar: () => setState(() {}),
                ),
              _Ganho('Cada vez dá', Atividade.esporte.pontosEm(e.atributo)),
              _EditorDeAgenda(
                agenda: e.agenda,
                treino: true,
                aoMudar: (a) => setState(() => e.agenda = a),
                aoRemover: () => setState(() {
                  _esportes!.remove(e);
                  if (_esportes!.isEmpty) _esportes = null;
                }),
              ),
            ],
          ),
        ),
      _Opcao(
        texto: 'Não pratico esporte',
        marcada: _esportes?.isEmpty ?? false,
        aoTocar: () => setState(() => _esportes = []),
      ),
    ];
  }

  // ------------------------------------------------------ estudo e hábitos

  List<Widget> _perguntaDoEstudo() => [
    _titulo('Você estuda?'),
    const Text(
      'Estudar rende 50% mais XP. Pode marcar mais de um.',
      style: _texto,
    ),
    for (final estudo in Estudo.values) ...[
      _Opcao(
        texto: estudo.nome,
        marcada: _estudos?.containsKey(estudo) ?? false,
        varias: true,
        aoTocar: () => setState(() {
          final estudos = _estudos ??= {};
          if (estudos.remove(estudo) == null) {
            estudos[estudo] = const Agenda(diasUteis);
          } else if (estudos.isEmpty) {
            _estudos = null;
          }
        }),
      ),
      if (_estudos?[estudo] case final agenda?)
        _EditorDeAgenda(
          agenda: agenda,
          aoMudar: (a) => setState(() => _estudos![estudo] = a),
        ),
    ],
    _Opcao(
      texto: 'Não estou estudando',
      marcada: _estudos?.isEmpty ?? false,
      aoTocar: () => setState(() => _estudos = {}),
    ),
  ];

  List<Widget> _perguntaDosHabitos() => [
    _titulo('O que mais você quer cultivar?'),
    Text(
      _podeSeguir
          ? 'Opcional. Cada hábito vale uma vez por dia.'
          : 'Marque pelo menos um, para o seu herói ter com o que lutar.',
      style: _texto,
    ),
    Column(
      spacing: 8,
      children: [
        for (final h in habitos)
          _Opcao(
            texto: h.nome,
            marcada: _habitos.contains(h),
            varias: true,
            aoTocar: () => setState(
              () => _habitos.contains(h) ? _habitos.remove(h) : _habitos.add(h),
            ),
          ),
      ],
    ),
  ];

  List<Widget> _resumoDaRotina() => [
    if (widget.inicio case final inicio?) ...[
      _titulo('Sua rotina nova'),
      Text(
        'Ela começa na ${_segunda(inicio)}. Até lá, nada muda na sua lista de '
        'lutas.',
        style: _texto,
      ),
    ] else ...[
      _titulo('Suas batalhas estão prontas'),
      const Text(
        'Cada atividade só abre nos dias marcados. Dia perdido não volta.',
        style: _texto,
      ),
    ],
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final t in _rotina.tarefas)
          Container(
            decoration: BoxDecoration(
              color: Cores.cartao,
              border: Border(
                left: BorderSide(
                  color: Cores.de(t.pontos.keys.first),
                  width: 4,
                ),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.nome, style: _rotulo.copyWith(fontSize: 25)),
                Text(
                  '${_quando(t.agenda)}\n'
                  '${descreverPontos(t.pontos)}, +${t.atividade.xp} XP',
                  style: _texto.copyWith(fontSize: 19),
                ),
              ],
            ),
          ),
      ],
    ),
  ];

  static String _quando(Agenda a) {
    final dias = a.dias.toList()..sort();
    if (a.vezes case final vezes?) {
      return vezes == 1 ? '1 vez por semana' : '$vezes vezes por semana';
    }
    if (dias.length == 7) return 'Todos os dias';
    if (dias.length == 1) return 'Só ${diasLongos[dias.first - 1]}';
    return [for (final d in dias) diasCurtos[d - 1]].join(', ');
  }
}

const _outro = 'Outro, quero escrever';

class _Andamento extends StatelessWidget {
  const _Andamento({required this.passo, required this.total});

  final int passo;
  final int total;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Pergunta $passo de $total',
    excludeSemantics: true,
    child: Row(
      spacing: 4,
      children: [
        for (var i = 1; i <= total; i++)
          Expanded(
            child: ColoredBox(
              color: i <= passo ? Cores.ouro : Cores.contorno,
              child: const SizedBox(height: 8),
            ),
          ),
        const SizedBox(width: 4),
        Text('$passo de $total', style: _texto.copyWith(fontSize: 19)),
      ],
    ),
  );
}

/// Exemplo: 'Cada treino dá +2 força', com o atributo na cor dele.
class _Ganho extends StatelessWidget {
  const _Ganho(this.comeco, this.pontos);

  final String comeco;
  final Map<Atributo, int> pontos;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      style: _texto,
      children: [
        TextSpan(text: comeco),
        for (final (i, MapEntry(:key, :value)) in pontos.entries.indexed) ...[
          TextSpan(text: i == 0 ? ' ' : ' e '),
          TextSpan(
            text: '+$value ${key.nome}',
            style: TextStyle(color: Cores.de(key)),
          ),
        ],
        const TextSpan(text: '.'),
      ],
    ),
  );
}

/// Linha de marcar. Com [varias], mais de uma pode ficar marcada.
class _Opcao extends StatelessWidget {
  const _Opcao({
    required this.texto,
    required this.marcada,
    required this.aoTocar,
    this.varias = false,
  });

  final String texto;
  final bool marcada;
  final bool varias;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    void tocar() {
      Som.jogo.tocar(Efeito.toque, volume: .5);
      aoTocar();
    }

    return Semantics(
      label: texto,
      checked: marcada,
      inMutuallyExclusiveGroup: !varias,
      onTap: tocar,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: tocar,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          decoration: BoxDecoration(
            color: Cores.cartao,
            border: Border.all(
              color: marcada ? Cores.ouro : Cores.cartao,
              width: 3,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: marcada ? Cores.ouroClaro : Cores.painel,
                  border: Border.all(
                    color: marcada ? Cores.ouro : Cores.apagado,
                    width: 3,
                  ),
                ),
                child: marcada
                    ? const Icone(
                        Desenhos.certo,
                        cor: Cores.tintaNoOuro,
                        pixel: 1.5,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(texto, style: _rotulo)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Campo que abre uma lista por cima da tela, dividida em grupos.
class _CampoDeLista extends StatelessWidget {
  const _CampoDeLista({
    required this.rotulo,
    required this.valor,
    required this.grupos,
    required this.aoEscolher,
  });

  final String rotulo;
  final String? valor;
  final Map<String, List<String>> grupos;
  final ValueChanged<String> aoEscolher;

  Future<void> _abrir(BuildContext context) async {
    Som.jogo.tocar(Efeito.abrir);
    FocusManager.instance.primaryFocus?.unfocus();
    final escolha = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Cores.painel,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: Cores.borda, width: 3),
      ),
      constraints: BoxConstraints(
        maxWidth: 480,
        maxHeight: MediaQuery.sizeOf(context).height * .75,
      ),
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          16 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          for (final MapEntry(key: grupo, value: nomes) in grupos.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 6),
              child: Semantics(
                header: true,
                child: Text(
                  grupo,
                  style: const TextStyle(
                    fontSize: 20,
                    height: 1.1,
                    color: Cores.ouroClaro,
                  ),
                ),
              ),
            ),
            for (final nome in nomes)
              Semantics(
                button: true,
                selected: nome == valor,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.pop(context, nome),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 46),
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    alignment: Alignment.centerLeft,
                    color: nome == valor ? Cores.ouro : Cores.cartao,
                    child: Text(
                      nome,
                      style: _rotulo.copyWith(
                        color: nome == valor ? Cores.tintaNoOuro : null,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
    if (escolha != null) aoEscolher(escolha);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$rotulo: ${valor ?? 'escolha na lista'}',
    onTap: () => _abrir(context),
    excludeSemantics: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(rotulo, style: _rotulo),
        GestureDetector(
          onTap: () => _abrir(context),
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            decoration: BoxDecoration(
              color: Cores.cartao,
              border: Border.all(color: Cores.apagado, width: 3),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    valor ?? 'Escolha na lista',
                    style: valor == null
                        ? _rotulo.copyWith(color: Cores.texto)
                        : _rotulo,
                  ),
                ),
                const SizedBox(width: 10),
                const Icone(Desenhos.seta, cor: Cores.ouroClaro, pixel: 1.5),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _CampoDeTexto extends StatelessWidget {
  const _CampoDeTexto({
    required this.rotulo,
    required this.dica,
    required this.campo,
    required this.aoMudar,
  });

  final String rotulo;
  final String dica;
  final TextEditingController campo;
  final VoidCallback aoMudar;

  @override
  Widget build(BuildContext context) => TextField(
    controller: campo,
    maxLength: 30,
    textCapitalization: TextCapitalization.sentences,
    onChanged: (_) => aoMudar(),
    cursorColor: Cores.ouro,
    style: const TextStyle(fontSize: 24, color: Cores.osso),
    decoration: InputDecoration(
      labelText: rotulo,
      labelStyle: const TextStyle(fontSize: 22, color: Cores.osso),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      hintText: dica,
      hintStyle: const TextStyle(color: Cores.apagado),
      counterText: '',
      filled: true,
      fillColor: Cores.cartao,
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Cores.apagado, width: 3),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Cores.ouro, width: 3),
      ),
    ),
  );
}

/// Escolha dos dias da semana ou, se eles variam, de quantas vezes.
class _EditorDeAgenda extends StatelessWidget {
  const _EditorDeAgenda({
    required this.agenda,
    required this.aoMudar,
    this.treino = false,
    this.aoRemover,
  });

  final Agenda agenda;
  final ValueChanged<Agenda> aoMudar;

  /// Treinos e esportes com dias que variam têm descanso entre os registros.
  final bool treino;
  final VoidCallback? aoRemover;

  void _alternar(int dia) {
    Som.jogo.tocar(Efeito.toque, volume: .5);
    final dias = {...agenda.dias};
    if (!dias.remove(dia)) dias.add(dia);
    // Sempre sobra pelo menos um dia.
    if (dias.isNotEmpty) aoMudar(Agenda(dias));
  }

  @override
  Widget build(BuildContext context) {
    final vezes = agenda.vezes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vezes == null) ...[
          const Text('Em quais dias?', style: _rotulo),
          const SizedBox(height: 8),
          Row(
            spacing: 4,
            children: [
              for (var dia = 1; dia <= 7; dia++) Expanded(child: _dia(dia)),
            ],
          ),
        ] else ...[
          Row(
            children: [
              const Expanded(
                child: Text('Quantas vezes por semana?', style: _rotulo),
              ),
              _passo(Desenhos.menos, 'Menos vezes', vezes - 1),
              SizedBox(
                width: 38,
                child: Text(
                  '$vezes',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 30, color: Cores.ouroClaro),
                ),
              ),
              _passo(Desenhos.mais, 'Mais vezes', vezes + 1),
            ],
          ),
          if (treino) ...[
            const SizedBox(height: 8),
            Text(switch (diasSeguidos(vezes)) {
              1 => 'Depois de cada registro vem um dia de descanso.',
              2 => 'Depois de dois dias seguidos vem um dia de descanso.',
              _ => 'Dá para registrar em dias seguidos.',
            }, style: _texto),
          ],
        ],
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            _link(
              vezes == null ? 'Meus dias variam' : 'Tenho dias fixos',
              () => aoMudar(
                Agenda(
                  agenda.dias,
                  vezes: vezes == null ? agenda.dias.length : null,
                ),
              ),
            ),
            if (aoRemover case final remover?) _link('Remover', remover),
          ],
        ),
      ],
    );
  }

  Widget _dia(int dia) {
    final marcado = agenda.dias.contains(dia);
    return Semantics(
      label: diasLongos[dia - 1],
      checked: marcado,
      onTap: () => _alternar(dia),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => _alternar(dia),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: marcado ? Cores.ouro : Cores.contorno,
            border: Border.all(
              color: marcado ? Cores.ouroClaro : Cores.contorno,
              width: 3,
            ),
          ),
          child: Text(
            diasCurtos[dia - 1],
            style: TextStyle(
              fontSize: 20,
              height: 1,
              color: marcado ? Cores.tintaNoOuro : Cores.texto,
            ),
          ),
        ),
      ),
    );
  }

  Widget _passo(List<String> desenho, String rotulo, int novo) {
    final ativo = novo >= 1 && novo <= 7;
    void tocar() {
      Som.jogo.tocar(Efeito.toque, volume: .5);
      aoMudar(Agenda(agenda.dias, vezes: novo));
    }

    return Semantics(
      button: true,
      enabled: ativo,
      label: rotulo,
      onTap: ativo ? tocar : null,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: ativo ? tocar : null,
        child: Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          color: ativo ? const Color(0xFF494263) : const Color(0xFF292340),
          child: Icone(desenho, cor: ativo ? Cores.osso : Cores.apagado),
        ),
      ),
    );
  }

  Widget _link(String texto, VoidCallback aoTocar) => TextButton(
    onPressed: aoTocar,
    style: TextButton.styleFrom(
      foregroundColor: Cores.texto,
      padding: EdgeInsets.zero,
      minimumSize: const Size(44, 44),
      textStyle: const TextStyle(
        fontFamily: 'Jersey',
        fontSize: 20,
        decoration: TextDecoration.underline,
      ),
    ),
    child: Text(texto),
  );
}
