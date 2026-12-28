import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'atividades.dart';
import 'painel_lutar.dart' show desenhoDaTarefa;
import 'pecas.dart';
import 'progresso.dart';
import 'rotina.dart';
import 'som.dart';
import 'visual.dart';

TextStyle get _texto => Letras.texto;
TextStyle get _rotulo => Letras.nome;

/// Um emprego, afazer ou esporte ainda sendo respondido.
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

  /// Guardados mesmo se a pessoa mudar a situação, para o caso de ela voltar.
  late final _afazeres = [
    for (final a in widget.atual?.afazeres ?? const <Pratica>[])
      _Rascunho.de(a, naLista: atributoDoAfazer(a.nome) != null),
  ];
  bool get _temAfazeres => (_ocupacao?.afazeres.quantos ?? 0) > 0;

  /// Os dias da semana que os afazeres ainda podem ocupar, sem contar os de [a].
  int _diasLivres([_Rascunho? a]) => _afazeres
      .where((outro) => outro != a)
      .fold(
        _ocupacao!.afazeres.dias,
        (sobram, outro) => sobram - outro.agenda.porSemana,
      );

  /// Ao mudar de situação, tira o que não cabe na nova.
  void _apararAfazeres() {
    if (!_temAfazeres) return;
    final (:quantos, :dias) = _ocupacao!.afazeres;
    if (_afazeres.length > quantos) {
      _afazeres.removeRange(quantos, _afazeres.length);
    }
    for (final a in _afazeres) {
      if (a.agenda.porSemana <= dias) continue;
      a.agenda = a.agenda.vezes == null
          ? Agenda({...a.agenda.dias.take(dias)})
          : Agenda({...a.agenda.dias.take(dias)}, vezes: dias);
    }
  }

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
    for (final r in [..._empregos, ..._afazeres, ...?_esportes]) {
      r.campo.dispose();
    }
    super.dispose();
  }

  Rotina get _rotina => Rotina(
    desde: widget.atual?.desde ?? widget.agora,
    ocupacao: _ocupacao!,
    empregos: [for (final e in _empregos) e.pratica],
    afazeres: [
      if (_temAfazeres)
        for (final a in _afazeres) a.pratica,
    ],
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
    1 =>
      _ocupacao != null &&
          _empregos.every((e) => e.pronto) &&
          (!_temAfazeres || _afazeres.every((a) => a.pronto)),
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
      if (_voltar case final voltar?) ...[
        Row(
          children: [
            BotaoDeIcone(
              rotulo: _passo == 1 && widget.atual != null
                  ? 'Cancelar'
                  : 'Voltar',
              desenho: Desenhos.voltar,
              aoTocar: voltar,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Andamento(
                passo: min(_passo, _perguntas),
                total: _perguntas,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
      ] else if (_passo >= 1) ...[
        _Andamento(passo: _passo, total: _perguntas),
        const SizedBox(height: 14),
      ],
      Expanded(
        child: Rolavel(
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
      Botao(
        rotulo: switch (_passo) {
          0 => 'Começar',
          _perguntas => 'Ver minhas batalhas',
          _resumo =>
            widget.inicio == null ? 'Entrar no refúgio' : 'Salvar mudanças',
          _ => 'Continuar',
        },
        principal: true,
        aoTocar: _podeSeguir ? _seguir : null,
      ),
      const SizedBox(height: 14),
    ],
  );

  Widget _titulo(String texto) =>
      Semantics(header: true, child: Text(texto, style: Letras.titulo));

  List<Widget> _abertura() => [
    _titulo('Antes da jornada, conte como é a sua vida'),
    Text(
      'São 5 perguntas rápidas. As respostas decidem quais atividades você '
      'pode registrar e em quais dias.',
      style: _texto,
    ),
    if (widget.jaJoga)
      Text(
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
      Text(
        'Cada emprego vira uma luta separada, com seu próprio atributo.',
        style: _texto,
      ),
    ],
    if (_ocupacao == Ocupacao.desempregado)
      Text(
        'Procurar emprego também é batalha. Na sua lista: '
        '$_diasQueSobram.',
        style: _texto,
      ),
    if (_ocupacao == Ocupacao.casa)
      Text(
        'Cuidar da casa também é batalha. Na sua lista: $_diasQueSobram.',
        style: _texto,
      ),
    if (_ocupacao == Ocupacao.estudante)
      Text('A atividade "Trabalhar" fica fora da sua lista.', style: _texto),
    if (_temAfazeres) ..._perguntaDosAfazeres(),
  ];

  String get _diasQueSobram =>
      _quando(diasQueSobram([for (final a in _afazeres) a.agenda]));

  List<Widget> _perguntaDosAfazeres() => [
    if (_ocupacao!.afazeres.quantos == 1) ...[
      _titulo('O que mais ocupa os seus dias?'),
      Text(
        'Opcional, um só, em até dois dias da semana. Nesses dias, ele entra '
        'no lugar ${_ocupacao == Ocupacao.casa ? 'da casa' : 'da procura'} e '
        'rende o mesmo.',
        style: _texto,
      ),
    ] else ...[
      _titulo('O que ocupa os seus dias?'),
      Text(
        'Opcional, até dois, que somam até cinco dias da semana. Cada um vira '
        'uma luta e rende o mesmo que um dia de trabalho.',
        style: _texto,
      ),
    ],
    if (_afazeres.length < _ocupacao!.afazeres.quantos && _diasLivres() > 0)
      _CampoDeLista(
        rotulo: _afazeres.isEmpty ? 'Afazer' : 'Adicionar outro afazer',
        valor: null,
        grupos: {
          for (final MapEntry(:key, value: (_, nomes)) in afazeres.entries)
            if (nomes.where((n) => !_afazeres.any((a) => a.nome == n)).toList()
                case final faltam when faltam.isNotEmpty)
              key: faltam,
          if (!_afazeres.any((a) => a.nome == null))
            'Não achei o meu': const [_outro],
        },
        aoEscolher: (valor) => setState(
          () => _afazeres.add(
            _Rascunho(
              nome: valor == _outro ? null : valor,
              atributo: atributoDoAfazer(valor),
              agenda: _agendaDoNovo(),
            ),
          ),
        ),
      ),
    for (final a in _afazeres)
      _pratica(
        a,
        pergunta: 'O que você faz?',
        dica: 'Ex.: cuidar dos cachorros',
        maximo: _diasLivres(a),
        atividade: Atividade.afazer,
        exigencias: const [
          (Atributo.forca, 'Força do corpo'),
          (Atributo.destreza, 'Habilidade das mãos'),
          (Atributo.estamina, 'Fôlego: em pé, na rua ou com gente'),
          (Atributo.inteligencia, 'A cabeça'),
        ],
        aoRemover: () => setState(() => _afazeres.remove(a)),
      ),
  ];

  /// Segunda, quarta e sexta para o primeiro e, para o segundo, os outros dias
  /// úteis: os dois juntos ocupam os mesmos dias que um emprego. Quem procura
  /// emprego ou cuida da casa começa pela terça e a quinta.
  Agenda _agendaDoNovo() {
    final livres = _diasLivres();
    if (_afazeres.isEmpty) {
      return livres < 3 ? const Agenda({2, 4}) : const Agenda({1, 3, 5});
    }
    final ocupados = _afazeres.first.agenda.dias;
    return Agenda({...todosOsDias.difference(ocupados).take(livres)});
  }

  /// Um afazer ou esporte escolhido, com o que ele dá e os dias dele. Se a
  /// pessoa escreveu o próprio, as [exigencias] perguntam o atributo.
  Widget _pratica(
    _Rascunho p, {
    required String pergunta,
    required String dica,
    required Atividade atividade,
    List<(Atributo, String)> exigencias = const [],
    bool treino = false,
    int maximo = 7,
    required VoidCallback aoRemover,
  }) => Padding(
    key: ObjectKey(p),
    padding: const EdgeInsets.only(top: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        const Separador(),
        if (p.nome case final nome?)
          Text(nome, style: _rotulo)
        else ...[
          _CampoDeTexto(
            rotulo: pergunta,
            dica: dica,
            campo: p.campo,
            aoMudar: () => setState(() {}),
          ),
          if (exigencias.isNotEmpty) _exigencia(p, exigencias),
        ],
        if (p.atributo != null) _Ganho('Cada vez dá', atividade, p.atributo),
        _EditorDeAgenda(
          agenda: p.agenda,
          treino: treino,
          maximo: maximo,
          aoMudar: (a) => setState(() => p.agenda = a),
          aoRemover: aoRemover,
        ),
      ],
    ),
  );

  Widget _exigencia(_Rascunho r, List<(Atributo, String)> opcoes) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Text('Ele exige mais de você...', style: _rotulo),
      for (final (atributo, texto) in opcoes)
        _Opcao(
          texto: texto,
          marcada: r.atributo == atributo,
          aoTocar: () => setState(() => r.atributo = atributo),
        ),
    ],
  );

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
            _apararAfazeres();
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
        _exigencia(e, const [
          (Atributo.forca, 'Força do corpo'),
          (Atributo.estamina, 'Fôlego: em pé, na rua ou com gente'),
          (Atributo.inteligencia, 'A cabeça'),
        ]),
      ],
      if (escolhido && e.atributo != null) ...[
        _Ganho('Esse trabalho dá', Atividade.trabalho, e.atributo),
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
      _Ganho('Cada treino dá', atividade),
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
        _pratica(
          e,
          pergunta: 'Qual esporte?',
          dica: 'Ex.: skate',
          atividade: Atividade.esporte,
          treino: true,
          aoRemover: () => setState(() {
            _esportes!.remove(e);
            if (_esportes!.isEmpty) _esportes = null;
          }),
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
    Text(
      'Estudar rende um pouco mais que trabalhar. Pode marcar mais de um, mas '
      'só o primeiro estudo do dia rende tudo. Os outros rendem metade.',
      style: _texto,
    ),
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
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
      ],
    ),
  ];

  List<Widget> _perguntaDosHabitos() => [
    _titulo('O que mais você quer cultivar?'),
    Text(
      _podeSeguir
          ? 'Opcional. Escolha um só, que vale uma vez por dia.'
          : 'Escolha um, para o seu herói ter com o que lutar.',
      style: _texto,
    ),
    Column(
      spacing: 8,
      children: [
        for (final h in habitos)
          _Opcao(
            texto: h.nome,
            marcada: _habitos.contains(h),
            aoTocar: () => setState(
              () => _habitos
                ..clear()
                ..add(h),
            ),
          ),
        _Opcao(
          texto: 'Nenhum por enquanto',
          marcada: _habitos.isEmpty,
          aoTocar: () => setState(_habitos.clear),
        ),
      ],
    ),
  ];

  List<Widget> _resumoDaRotina() => [
    _titulo(
      widget.inicio == null ? 'Suas batalhas estão prontas' : 'Sua rotina nova',
    ),
    if (widget.inicio case final inicio?) ...[
      Text(
        'Ela começa na ${_segunda(inicio)}. Até lá, nada muda na sua lista de '
        'lutas.',
        style: _texto,
      ),
    ] else ...[
      Text(switch (_rotina.tarefas.map((t) => t.agenda.vezes != null)) {
        final variam when !variam.contains(true) =>
          'Cada atividade só abre nos dias marcados.\nDia perdido não volta.',
        final variam when !variam.contains(false) =>
          'Cada atividade vale uma vez por dia, até completar a semana.',
        _ =>
          'Com dias fixos, a atividade só abre neles, e dia perdido não '
              'volta. As outras valem uma vez por dia, até completar a semana.',
      }, style: _texto),
    ],
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final t in _rotina.tarefas) ...[
          const Separador(),
          Row(
            children: [
              SizedBox(
                width: 38,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Icone(
                    desenhoDaTarefa(t),
                    cor: Cores.de(t.pontos.keys.first),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.nome, style: _rotulo),
                    Text(_quando(t.agenda), style: _texto),
                    Ganhos.da(t),
                  ],
                ),
              ),
            ],
          ),
        ],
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
              child: const SizedBox(height: 4 * umPixel),
            ),
          ),
        const SizedBox(width: 4),
        Text('$passo de $total', style: _texto),
      ],
    ),
  );
}

/// Exemplo: 'Cada treino dá +2 força', com o atributo na cor dele.
class _Ganho extends StatelessWidget {
  const _Ganho(this.comeco, this.atividade, [this.atributo]);

  final String comeco;
  final Atividade atividade;

  /// Só quando depende da pessoa.
  final Atributo? atributo;

  @override
  Widget build(BuildContext context) {
    final pontos = atividade.pontosEm(atributo);
    final livres = atividade.livresEm(atributo);
    return Text.rich(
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
          TextSpan(
            text: livres > 0 ? ' e +$livres para pôr onde quiser.' : '.',
          ),
        ],
      ),
    );
  }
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
  Widget build(BuildContext context) => Ladrilho(
    rotulo: texto,
    marcado: marcada,
    exclusivo: !varias,
    aoTocar: aoTocar,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 34),
      child: Row(
        children: [
          // Quadrado aceita várias respostas, e losango, uma só.
          SizedBox.square(
            dimension: 11 * umPixel,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icone(
                  varias ? Desenhos.caixa : Desenhos.losango,
                  cor: marcada ? Cores.osso : Cores.apagado,
                ),
                if (marcada)
                  Icone(
                    varias ? Desenhos.certinho : Desenhos.gema,
                    cor: Cores.ouroClaro,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(texto, style: _rotulo)),
        ],
      ),
    ),
  );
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
    FocusManager.instance.primaryFocus?.unfocus();
    final escolha = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Cores.painel,
      shape: const RoundedRectangleBorder(),
      sheetAnimationStyle: AnimationStyle(duration: duracao(context, 220)),
      constraints: BoxConstraints(
        maxWidth: 480,
        maxHeight: MediaQuery.sizeOf(context).height * .75,
      ),
      builder: (context) => Moldura(
        padding: EdgeInsets.zero,
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(
            20,
            6,
            20,
            16 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            for (final MapEntry(key: grupo, value: nomes)
                in grupos.entries) ...[
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 8),
                child: Semantics(
                  header: true,
                  child: Text(grupo, style: _texto),
                ),
              ),
              for (final nome in nomes)
                Padding(
                  padding: const EdgeInsets.only(bottom: umPixel),
                  child: Ladrilho(
                    rotulo: nome,
                    marcado: nome == valor,
                    aoTocar: () => Navigator.pop(context, nome),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 34),
                      alignment: Alignment.centerLeft,
                      child: Text(nome, style: _rotulo),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
    if (escolha != null) aoEscolher(escolha);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      ExcludeSemantics(child: Text(rotulo, style: _rotulo)),
      Apertavel(
        rotulo: '$rotulo: ${valor ?? 'escolha na lista'}',
        som: Efeito.abrir,
        volume: 1,
        aoTocar: () => _abrir(context),
        construir: (apertado) => Container(
          constraints: const BoxConstraints(minHeight: 52),
          decoration: BoxDecoration(
            color: apertado ? Cores.contorno : Cores.noite,
            border: Border.all(color: Cores.apagado, width: umPixel),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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
              const Icone(Desenhos.seta, cor: Cores.texto),
            ],
          ),
        ),
      ),
    ],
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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      ExcludeSemantics(child: Text(rotulo, style: _rotulo)),
      Semantics(
        label: rotulo,
        child: TextField(
          controller: campo,
          maxLength: 30,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => aoMudar(),
          cursorColor: Cores.bronze,
          style: _rotulo,
          decoration: campoDeTexto(dica: dica),
        ),
      ),
    ],
  );
}

/// Escolha dos dias da semana ou, se eles variam, de quantas vezes.
class _EditorDeAgenda extends StatelessWidget {
  const _EditorDeAgenda({
    required this.agenda,
    required this.aoMudar,
    this.treino = false,
    this.maximo = 7,
    this.aoRemover,
  });

  final Agenda agenda;
  final ValueChanged<Agenda> aoMudar;

  /// Treinos e esportes com dias que variam têm descanso entre os registros.
  final bool treino;

  /// Quantos dias da semana cabem.
  final int maximo;
  final VoidCallback? aoRemover;

  void _alternar(int dia) {
    final dias = {...agenda.dias};
    if (!dias.remove(dia)) {
      // Com todos os dias já escolhidos, o novo entra no lugar do mais antigo.
      if (dias.length >= maximo) dias.remove(dias.first);
      dias.add(dia);
    }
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
          Text('Em quais dias?', style: _rotulo),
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
              Expanded(
                child: Text('Quantas vezes por semana?', style: _rotulo),
              ),
              _passo(Desenhos.menos, 'Menos vezes', vezes - 1),
              SizedBox(
                width: 38,
                child: Text(
                  '$vezes',
                  textAlign: TextAlign.center,
                  style: Letras.titulo.copyWith(height: 1),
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
                vezes == null
                    ? Agenda(agenda.dias, vezes: agenda.dias.length)
                    : Agenda({...agenda.dias.take(maximo)}),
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
    return Ladrilho(
      rotulo: diasLongos[dia - 1],
      marcado: marcado,
      exclusivo: false,
      aoTocar: () => _alternar(dia),
      child: SizedBox(
        height: 46,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              diasCurtos[dia - 1],
              style: _texto.copyWith(
                height: 1,
                color: marcado ? Cores.osso : Cores.apagado,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _passo(List<String> desenho, String rotulo, int novo) => BotaoDeIcone(
    rotulo: rotulo,
    desenho: desenho,
    aoTocar: novo >= 1 && novo <= maximo
        ? () => aoMudar(Agenda(agenda.dias, vezes: novo))
        : null,
  );

  Widget _link(String texto, VoidCallback aoTocar) => Apertavel(
    rotulo: texto,
    aoTocar: aoTocar,
    construir: (apertado) => SizedBox(
      height: 44,
      child: Align(
        widthFactor: 1,
        child: Text(
          texto,
          style: _texto.copyWith(
            color: apertado ? Cores.osso : null,
            decoration: TextDecoration.underline,
            decorationColor: Cores.apagado,
          ),
        ),
      ),
    ),
  );
}
