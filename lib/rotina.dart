import 'dart:math';

import 'atividades.dart';
import 'progresso.dart';

/// Dias da semana, de segunda a domingo, na ordem de [DateTime.weekday].
const diasCurtos = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
const diasLongos = [
  'segunda', 'terça', 'quarta', 'quinta', 'sexta', 'sábado', 'domingo', //
];

const todosOsDias = {1, 2, 3, 4, 5, 6, 7};
const diasUteis = {1, 2, 3, 4, 5};

/// Hora em que um dia do jogo acaba e o outro começa. Quem treina à noite e
/// registra depois da meia-noite não perde o dia.
const viradaDoDia = 4;

/// O dia e a hora do jogo quando o [relogio] do celular marca isto: às 3h59 de
/// quarta ainda é terça. O botão de teste adianta os dias em [pulados].
///
/// Soma no calendário, e não em horas, por causa do horário de verão.
DateTime tempoDoJogo(DateTime relogio, {int pulados = 0}) => DateTime(
  relogio.year,
  relogio.month,
  relogio.day + pulados,
  relogio.hour - viradaDoDia,
  relogio.minute,
  relogio.second,
);

/// Quando a pessoa faz uma atividade: em dias fixos ou, se eles mudam de uma
/// semana para outra, só quantas [vezes] por semana.
class Agenda {
  const Agenda(this.dias, {this.vezes});

  /// De 1 (segunda) a 7 (domingo).
  final Set<int> dias;
  final int? vezes;

  int get porSemana => vezes ?? dias.length;

  Map<String, Object?> paraJson() => {
    'dias': dias.toList()..sort(),
    if (vezes != null) 'vezes': vezes,
  };

  static Agenda deJson(Object? json) {
    final mapa = json as Map<String, dynamic>;
    return Agenda({
      ...(mapa['dias'] as List).cast<int>(),
    }, vezes: mapa['vezes'] as int?);
  }
}

/// Os `name` destes enums também são gravados no aparelho.
enum Ocupacao {
  trabalho('Trabalho'),
  desempregado('Desempregado'),
  casa('Cuido da casa ou da família'),
  estudante('Só estudo'),
  aposentado('Aposentado'),
  livre('Não trabalho no momento');

  const Ocupacao(this.nome);

  final String nome;

  /// Quantos afazeres cabem, e em quantos dias da semana, somando todos.
  ///
  /// A semana de quem não trabalha rende no máximo o mesmo que cinco dias de
  /// trabalho. Senão, valeria a pena mentir no formulário. Por isso, os dias de
  /// quem procura emprego ou cuida da casa saem dos dias disso: ver
  /// [diasQueSobram].
  ({int quantos, int dias}) get afazeres => switch (this) {
    aposentado || livre => (quantos: 2, dias: 5),
    desempregado || casa => (quantos: 1, dias: 2),
    trabalho || estudante => (quantos: 0, dias: 0),
  };
}

/// Quando dá para registrar a busca de emprego ou o cuidado da casa: nos dias
/// úteis que os [afazeres] deixam, sem passar de cinco registros na semana com
/// eles.
Agenda diasQueSobram(List<Agenda> afazeres) {
  final sobram =
      diasUteis.length - afazeres.fold<int>(0, (soma, a) => soma + a.porSemana);
  if (afazeres.any((a) => a.vezes != null)) {
    return Agenda(diasUteis, vezes: sobram);
  }
  final ocupados = {for (final a in afazeres) ...a.dias};
  return Agenda({...diasUteis.difference(ocupados).take(sobram)});
}

enum Treino {
  nenhum('Não treino', null),
  musculacao('Musculação', Atividade.academia),
  cardio('Cardio: corrida, bike...', Atividade.corrida),
  misto('Misto: musculação e cardio', Atividade.misto);

  const Treino(this.nome, this.atividade);

  final String nome;
  final Atividade? atividade;
}

enum Estudo {
  escola('Escola', 'Estudar para a escola'),
  faculdade('Faculdade ou pós', 'Estudar para a faculdade'),
  lingua('Outra língua', 'Estudar outra língua'),
  curso('Curso ou concurso', 'Estudar para o curso');

  const Estudo(this.nome, this.tarefa);

  final String nome;
  final String tarefa;
}

/// As profissões da lista e o atributo que cada grupo fortalece.
const profissoes = {
  'Trabalho braçal': (
    Atributo.forca,
    [
      'Agricultura e jardinagem',
      'Construção civil',
      'Eletricista ou encanador',
      'Estoque e carga',
      'Indústria e produção',
      'Limpeza',
      'Mecânica',
    ],
  ),
  'Em pé, com gente ou na rua': (
    Atributo.estamina,
    [
      'Beleza e estética',
      'Cozinha',
      'Enfermagem e cuidados',
      'Entregas',
      'Garçom ou bar',
      'Motorista',
      'Segurança e polícia',
      'Vendas e atendimento',
    ],
  ),
  'Trabalho mental': (
    Atributo.inteligencia,
    [
      'Administrativo e escritório',
      'Arte, design e vídeo',
      'Contabilidade e finanças',
      'Direito',
      'Educação',
      'Empresa própria e gestão',
      'Engenharia e arquitetura',
      'Marketing e comunicação',
      'Medicina, odonto e psicologia',
      'Tecnologia',
    ],
  ),
};

/// Atributo da profissão, ou nulo se ela não está na lista.
Atributo? atributoDaProfissao(String nome) {
  for (final (atributo, nomes) in profissoes.values) {
    if (nomes.contains(nome)) return atributo;
  }
  return null;
}

/// O que ocupa os dias de quem não trabalha. Cada atributo tem os seus, para
/// ninguém ficar preso a um jeito de montar o herói.
const afazeres = {
  'Força do corpo': (Atributo.forca, ['Horta ou jardim', 'Consertos em casa']),
  'Habilidade das mãos': (
    Atributo.destreza,
    ['Artesanato ou costura', 'Tocar um instrumento'],
  ),
  'Fôlego: na rua ou com gente': (
    Atributo.estamina,
    ['Netos ou família', 'Trabalho voluntário'],
  ),
  'A cabeça': (
    Atributo.inteligencia,
    ['Escrever ou desenhar', 'Xadrez ou cartas'],
  ),
};

/// Atributo do afazer, ou nulo se ele não está na lista.
Atributo? atributoDoAfazer(String nome) {
  for (final (atributo, nomes) in afazeres.values) {
    if (nomes.contains(nome)) return atributo;
  }
  return null;
}

const esportes = {
  'Artes marciais': Atributo.forca,
  'Basquete': Atributo.destreza,
  'Boxe': Atributo.forca,
  'Ciclismo': Atributo.estamina,
  'Crossfit': Atributo.forca,
  'Dança': Atributo.destreza,
  'Escalada': Atributo.forca,
  'Futebol': Atributo.estamina,
  'Natação': Atributo.estamina,
  'Tênis ou beach tennis': Atributo.destreza,
  'Vôlei': Atributo.destreza,
};

/// Atributo do esporte, ou nulo se ele não está na lista.
Atributo? atributoDoEsporte(String nome) => esportes[nome];

const habitos = [Atividade.leitura, Atividade.alimentacao, Atividade.sono];

/// Um emprego, um afazer ou um esporte, com o atributo que ele fortalece.
typedef Pratica = ({String nome, Atributo atributo, Agenda agenda});

/// As respostas do formulário inicial, de onde sai o que dá para registrar.
class Rotina {
  const Rotina({
    required this.desde,
    required this.ocupacao,
    this.empregos = const [],
    this.afazeres = const [],
    this.treino = Treino.nenhum,
    this.agendaDoTreino,
    this.esportes = const [],
    this.estudos = const {},
    this.habitos = const {},
  });

  /// Dia em que a pessoa respondeu pela primeira vez. Antes dele, nenhum dia
  /// conta como perdido.
  final DateTime desde;
  final Ocupacao ocupacao;

  /// Vazio, um ou dois.
  final List<Pratica> empregos;

  /// Só de quem não trabalha, dentro do que diz [Ocupacao.afazeres].
  final List<Pratica> afazeres;
  final Treino treino;
  final Agenda? agendaDoTreino;
  final List<Pratica> esportes;
  final Map<Estudo, Agenda> estudos;

  /// Vazio ou só um. As rotinas de até 27/12/2026 podiam ter mais: ver
  /// [Salvo.comUmHabito].
  final Set<Atividade> habitos;

  /// As mesmas respostas, como se a pessoa as tivesse dado em [dia].
  Rotina comecandoEm(DateTime dia) => _com(desde: dia);

  /// As mesmas respostas, com um hábito só.
  Rotina comHabito(Atividade habito) => _com(habitos: {habito});

  Rotina _com({DateTime? desde, Set<Atividade>? habitos}) => Rotina(
    desde: desde ?? this.desde,
    ocupacao: ocupacao,
    empregos: empregos,
    afazeres: afazeres,
    treino: treino,
    agendaDoTreino: agendaDoTreino,
    esportes: esportes,
    estudos: estudos,
    habitos: habitos ?? this.habitos,
  );

  /// Cada tarefa e quantas vezes ela é feita numa semana sem faltas. Um estudo
  /// que não é o primeiro do dia conta como [Tarefa.naMetade].
  List<(Tarefa, int)> get semana {
    final todas = tarefas;
    final estudos = todas.where((t) => t.atividade.deEstudo);
    final fixos = {
      for (final t in estudos)
        if (t.agenda.vezes == null) ...t.agenda.dias,
    };
    // Os que têm dias que variam ficam nos dias ainda sem estudo.
    var inteiros = estudos.fold(
      fixos.length,
      (soma, t) => soma + (t.agenda.vezes ?? 0),
    );
    inteiros = min(7, inteiros);
    return [
      for (final t in todas)
        if (!t.atividade.deEstudo) (t, t.agenda.porSemana),
      for (final t in estudos)
        ...() {
          final cheios = min(inteiros, t.agenda.porSemana);
          inteiros -= cheios;
          return [(t, cheios), (t.naMetade, t.agenda.porSemana - cheios)];
        }(),
    ];
  }

  /// XP de uma semana sem faltas.
  int get xpDaSemana =>
      semana.fold(0, (soma, item) => soma + item.$1.atividade.xp * item.$2);

  /// Quantos pontos de cada atributo cada XP traz, numa semana sem faltas.
  Map<Atributo, double> get pontosPorXp => {
    for (final a in Atributo.values) a: _porXp((t) => t.pontos[a] ?? 0),
  };

  /// E quantos pontos livres.
  double get livresPorXp => _porXp((t) => t.livres);

  double _porXp(int Function(Tarefa) quanto) {
    final xp = xpDaSemana;
    return xp == 0
        ? 0
        : semana.fold(0, (soma, item) => soma + quanto(item.$1) * item.$2) / xp;
  }

  List<Tarefa> get tarefas {
    final sobram = diasQueSobram([for (final a in afazeres) a.agenda]);
    final iguais =
        empregos.length == 2 &&
        empregos[0].nome.toLowerCase() == empregos[1].nome.toLowerCase();
    return [
      for (final (i, e) in empregos.indexed)
        Tarefa(
          id: i == 0 ? Atividade.trabalho.name : '${Atividade.trabalho.name}2',
          atividade: Atividade.trabalho,
          nome: empregos.length == 1
              ? null
              : 'Trabalho: ${e.nome}${iguais ? ' (${i + 1})' : ''}',
          atributo: e.atributo,
          agenda: e.agenda,
        ),
      if (ocupacao == Ocupacao.desempregado)
        Tarefa(atividade: Atividade.procura, agenda: sobram),
      if (ocupacao == Ocupacao.casa)
        Tarefa(atividade: Atividade.casa, agenda: sobram),
      for (final a in afazeres)
        Tarefa(
          id: '${Atividade.afazer.name}:${a.nome}',
          atividade: Atividade.afazer,
          nome: a.nome,
          atributo: a.atributo,
          agenda: a.agenda,
        ),
      if (treino.atividade case final atividade?)
        Tarefa(atividade: atividade, agenda: agendaDoTreino!),
      for (final e in esportes)
        Tarefa(
          id: '${Atividade.esporte.name}:${e.nome}',
          atividade: Atividade.esporte,
          nome: e.nome,
          atributo: e.atributo,
          agenda: e.agenda,
        ),
      for (final MapEntry(key: estudo, value: agenda) in estudos.entries)
        Tarefa(
          id: '${Atividade.estudo.name}:${estudo.name}',
          atividade: Atividade.estudoInteiro,
          nome: estudo.tarefa,
          agenda: agenda,
        ),
      for (final h in habitos)
        Tarefa(atividade: h, agenda: const Agenda(todosOsDias)),
    ];
  }

  Map<String, Object?> paraJson() {
    List<Object?> lista(List<Pratica> praticas) => [
      for (final p in praticas)
        {
          'nome': p.nome,
          'atributo': p.atributo.name,
          'agenda': p.agenda.paraJson(),
        },
    ];
    return {
      'desde': desde.toIso8601String(),
      'ocupacao': ocupacao.name,
      'empregos': lista(empregos),
      'afazeres': lista(afazeres),
      'treino': treino.name,
      'agendaDoTreino': agendaDoTreino?.paraJson(),
      'esportes': lista(esportes),
      'estudos': {
        for (final MapEntry(:key, :value) in estudos.entries)
          key.name: value.paraJson(),
      },
      'habitos': [for (final h in habitos) h.name],
    };
  }

  static Rotina deJson(Map<String, dynamic> json) {
    List<Pratica> lista(String chave) => [
      // Os afazeres não existem nas rotinas mais antigas.
      for (final p in json[chave] as List? ?? const [])
        (
          nome: p['nome'] as String,
          atributo: Atributo.values.byName(p['atributo'] as String),
          agenda: Agenda.deJson(p['agenda']),
        ),
    ];
    final agenda = json['agendaDoTreino'];
    return Rotina(
      desde: DateTime.parse(json['desde'] as String),
      ocupacao: Ocupacao.values.byName(json['ocupacao'] as String),
      empregos: lista('empregos'),
      afazeres: lista('afazeres'),
      treino: Treino.values.byName(json['treino'] as String),
      agendaDoTreino: agenda == null ? null : Agenda.deJson(agenda),
      esportes: [
        // Os da lista seguem a tabela de hoje, mesmo se ela mudou depois.
        for (final e in lista('esportes'))
          (
            nome: e.nome,
            atributo: atributoDoEsporte(e.nome) ?? e.atributo,
            agenda: e.agenda,
          ),
      ],
      estudos: {
        for (final MapEntry(:key, :value)
            in (json['estudos'] as Map<String, dynamic>).entries)
          Estudo.values.byName(key): Agenda.deJson(value),
      },
      habitos: {
        for (final h in json['habitos'] as List)
          Atividade.values.byName(h as String),
      },
    );
  }
}

/// Uma atividade da rotina da pessoa, que ela registra e vira luta.
class Tarefa {
  Tarefa({
    required this.atividade,
    required this.agenda,
    this.atributo,
    String? id,
    String? nome,
  }) : id = id ?? atividade.name,
       nome = nome ?? atividade.nome;

  /// Gravado em cada registro, para separar um emprego ou esporte do outro.
  final String id;
  final String nome;
  final Atividade atividade;
  final Agenda agenda;

  /// Só quando depende da pessoa, como no trabalho, no afazer e no esporte.
  final Atributo? atributo;

  Map<Atributo, int> get pontos => atividade.pontosEm(atributo);
  int get livres => atividade.livresEm(atributo);

  /// O mesmo estudo, quando não é o primeiro do dia.
  Tarefa get naMetade => Tarefa(
    atividade: Atividade.estudoMetade,
    agenda: agenda,
    atributo: atributo,
    id: id,
    nome: nome,
  );

  Monstro get monstro => switch ((atividade, atributo)) {
    (Atividade.trabalho, Atributo.forca) => Monstro.golem,
    (Atividade.trabalho, Atributo.estamina) => Monstro.andarilho,
    (Atividade.afazer, Atributo.forca) => Monstro.mandragora,
    (Atividade.afazer, Atributo.destreza) => Monstro.aranha,
    (Atividade.afazer, Atributo.inteligencia) => Monstro.rei,
    _ => atividade.monstro,
  };

  /// Quem aparece quando a tarefa já foi registrada [vezes] vezes.
  ///
  /// Os dois monstros dela se revezam, no máximo dois iguais seguidos, e um em
  /// cada dez é raro.
  ({Monstro monstro, bool raro}) encontro(int vezes) {
    final semente = id.codeUnits.fold(7, (n, c) => (n * 31 + c) % 1000003);
    final primeiro = Random(semente + vezes ~/ 2).nextBool();
    return (
      monstro: primeiro == vezes.isEven ? monstro : monstro.par ?? monstro,
      raro: vezes > 2 && Random(semente * 3 + vezes).nextInt(10) == 0,
    );
  }

  /// Com dias que variam, quantos dias seguidos dá para registrar antes de um
  /// descanso. Assim ninguém gasta os treinos da semana logo no começo.
  int get _seguidos => switch (atividade) {
    Atividade.academia ||
    Atividade.corrida ||
    Atividade.misto ||
    Atividade.esporte => diasSeguidos(agenda.porSemana),
    _ => 7,
  };
}

/// Quantos treinos seguidos cabem para quem treina [vezes] por semana.
int diasSeguidos(int vezes) => vezes <= 3
    ? 1
    : vezes == 4
    ? 2
    : 7;

enum Situacao {
  aberta('Lutar'),
  feita('Feito hoje'),
  completa('Semana completa'),
  folga('Folga'),
  descanso('Descanso');

  const Situacao(this.rotulo);

  final String rotulo;
}

enum Casa { vazia, marcada, feita, perdida }

/// A segunda-feira da semana seguinte à de [agora], à meia-noite.
DateTime proximaSegunda(DateTime agora) =>
    DateTime(agora.year, agora.month, agora.day + 8 - agora.weekday);

/// A semana de uma [tarefa], de segunda a domingo, vista no dia [agora].
class Semana {
  Semana(
    this.tarefa,
    List<Registro> registros,
    DateTime desde,
    DateTime agora, {
    DateTime? ate,
  }) : _desde = _numero(desde),
       _hoje = _numero(agora),
       _ate = ate == null ? null : _numero(ate),
       _feitos = {
         for (final r in registros)
           if (r.tarefa == tarefa.id) _numero(r.quando),
       };

  final Tarefa tarefa;
  final int _desde;
  final int _hoje;

  /// Dia em que outra rotina começa a valer, se houver.
  final int? _ate;
  final Set<int> _feitos;

  /// Conta os dias do calendário, sem depender do horário de verão.
  static int _numero(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  /// O dia 0 dessa conta, 1/1/1970, foi uma quinta-feira.
  static int _diaDaSemana(int dia) => (dia + 3) % 7 + 1;
  static int _segunda(int dia) => dia - _diaDaSemana(dia) + 1;

  int _registrosNaSemana(int dia) {
    final inicio = _segunda(dia);
    return _feitos.where((d) => d >= inicio && d < inicio + 7).length;
  }

  bool _marcado(int dia) =>
      tarefa.agenda.vezes == null &&
      tarefa.agenda.dias.contains(_diaDaSemana(dia));

  Situacao _em(int dia) {
    if (_feitos.contains(dia)) return Situacao.feita;
    if (_registrosNaSemana(dia) >= tarefa.agenda.porSemana) {
      return Situacao.completa;
    }
    if (tarefa.agenda.vezes == null) {
      return _marcado(dia) ? Situacao.aberta : Situacao.folga;
    }
    var seguidos = 0;
    while (seguidos < 7 && _feitos.contains(dia - 1 - seguidos)) {
      seguidos++;
    }
    return tarefa._seguidos < 7 && seguidos >= tarefa._seguidos
        ? Situacao.descanso
        : Situacao.aberta;
  }

  Situacao get situacao => _em(_hoje);

  int get feitas => _registrosNaSemana(_hoje);

  /// Quando a tarefa abre de novo: 'amanhã' ou o dia da semana. Nulo se até lá
  /// a rotina já for outra.
  String? get volta {
    var dia = _hoje + 1;
    while (_em(dia) != Situacao.aberta) {
      dia++;
    }
    if (_ate case final ate? when dia >= ate) return null;
    return dia == _hoje + 1
        ? 'amanhã'
        : diasCurtos[_diaDaSemana(dia) - 1].toLowerCase();
  }

  List<Casa> get casas {
    final segunda = _segunda(_hoje);
    return [
      for (var d = segunda; d < segunda + 7; d++)
        _feitos.contains(d)
            ? Casa.feita
            : !_marcado(d)
            ? Casa.vazia
            : d >= _hoje
            ? Casa.marcada
            : d >= _desde
            ? Casa.perdida
            : Casa.vazia,
    ];
  }
}
