import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'atividades.dart';
import 'avatar.dart';
import 'boss.dart';
import 'equipamento.dart';
import 'expedicao.dart';
import 'refugios.dart';
import 'rotina.dart';

/// O `name` de cada valor é gravado no aparelho: não renomeie.
enum Atributo {
  forca('força'),
  destreza('destreza'),
  inteligencia('inteligência'),
  estamina('estamina'),
  sorte('sorte');

  const Atributo(this.nome);

  final String nome;
}

/// Um registro guarda a [Tarefa.id] e o atributo próprio dela, porque o emprego
/// e os esportes da pessoa podem mudar depois.
typedef Registro = ({
  Atividade atividade,
  DateTime quando,
  String tarefa,
  Atributo? atributo,

  /// O monstro era um raro, que paga mais.
  bool raro,
});

/// Guarda o preço pago, para uma mudança na tabela não mexer no saldo.
typedef Compra = ({String item, int preco});

/// O que a pessoa acumulou, sempre calculado a partir da lista de registros.
///
/// Guardar só os registros e as escolhas permite mudar as regras depois, sem
/// precisar corrigir o que já foi salvo.
class Progresso {
  const Progresso(
    this.registros, {
    this.distribuidos = const {},
    this.compras = const [],
    this.duelos = const [],
    this.jornadas = const [],
    this.xpDeTeste,
    this.pontosDeTeste = const {},
    this.livresDeTeste = 0,
  });

  static const valorInicial = 5;
  static const pontosPorNivel = 5;
  static const nivelMaximoDeTeste = 99;

  final List<Registro> registros;

  /// Pontos livres que a pessoa já aplicou em cada atributo.
  final Map<Atributo, int> distribuidos;
  final List<Compra> compras;

  /// As lutas contra o boss, da primeira à última.
  final List<Duelo> duelos;

  /// As expedições, da primeira à última. Só a última pode estar pela metade.
  final List<Jornada> jornadas;

  /// Só existe na versão de teste: o XP somado aos registros para chegar ao
  /// nível que a pessoa escolheu. Pode ser negativo, para descer.
  final int? xpDeTeste;

  /// Só na versão de teste: os pontos que as atividades de [xpDeTeste] teriam
  /// rendido. Não é salvo, porque sai da rotina.
  final Map<Atributo, int> pontosDeTeste;

  /// Os livres que as mesmas atividades teriam rendido.
  final int livresDeTeste;

  /// Na versão de teste, tudo da loja é da pessoa, e as tochas não acabam. Os
  /// pontos são os que ela teria naquele nível.
  bool get teste => xpDeTeste != null;

  /// O que muda. O resto continua igual.
  Progresso _com({
    List<Registro>? registros,
    Map<Atributo, int>? distribuidos,
    List<Compra>? compras,
    List<Duelo>? duelos,
    List<Jornada>? jornadas,
    int? xpDeTeste,
    Map<Atributo, int>? pontosDeTeste,
    int? livresDeTeste,
  }) => Progresso(
    registros ?? this.registros,
    distribuidos: distribuidos ?? this.distribuidos,
    compras: compras ?? this.compras,
    duelos: duelos ?? this.duelos,
    jornadas: jornadas ?? this.jornadas,
    xpDeTeste: xpDeTeste ?? this.xpDeTeste,
    pontosDeTeste: pontosDeTeste ?? this.pontosDeTeste,
    livresDeTeste: livresDeTeste ?? this.livresDeTeste,
  );

  int get xpTotal =>
      registros.fold(xpDeTeste ?? 0, (soma, r) => soma + r.atividade.xp);

  /// Uma cópia para a versão de teste.
  Progresso get paraTeste => _com(xpDeTeste: xpDeTeste ?? 0);

  /// Só na versão de teste: põe a pessoa no começo do [nivel], como se ela
  /// tivesse chegado lá com a [rotina].
  Progresso comNivel(int nivel, Rotina? rotina) {
    var xp = 0;
    for (var n = 1; n < nivel; n++) {
      xp += xpDoNivel(n);
    }
    return _com(xpDeTeste: xp - (xpTotal - (xpDeTeste ?? 0)))
        .comPontosDoNivel(rotina);
  }

  /// Só na versão de teste: deixa os pontos como os de quem joga de verdade e
  /// está neste nível. As atividades que faltam para chegar nele rendem o que a
  /// [rotina] rende, e os pontos livres já aplicados não passam do que os níveis
  /// deram.
  Progresso comPontosDoNivel(Rotina? rotina) {
    final extra = xpDeTeste ?? 0;
    // Para descer, tira um pouco de cada registro.
    double porXp(int feitos, double? daRotina) =>
        extra < 0 ? feitos / (xpTotal - extra) : daRotina ?? 0;
    final daRotina = rotina?.pontosPorXp;
    final novo = _com(
      pontosDeTeste: {
        for (final a in Atributo.values)
          a: (extra * porXp(_dosRegistros(a), daRotina?[a])).round(),
      },
      livresDeTeste: (extra * porXp(_livresDosRegistros, rotina?.livresPorXp))
          .round(),
    );
    final limite = max(0, novo._livresGanhos);
    final aplicados = _aplicados;
    return aplicados <= limite
        ? novo
        : novo._com(
            distribuidos: {
              for (final MapEntry(:key, :value) in distribuidos.entries)
                key: value * limite ~/ aplicados,
            },
          );
  }

  /// O nível em que o custo para de crescer.
  static const nivelDoTeto = 3;

  /// XP para sair do [nivel] e chegar ao próximo. Uma semana comum rende perto
  /// de 480 e leva ao nível 3. Dali em diante, todos custam o mesmo: quem mantém
  /// a rotina sobe perto de um por semana, sempre.
  static int xpDoNivel(int nivel) => 150 * min(nivel, nivelDoTeto);

  /// O nível de quem juntou [xp] ao todo e o que sobra dentro dele.
  static (int nivel, int xp) nivelComXp(int xp) {
    var nivel = 1;
    while (xp >= xpDoNivel(nivel)) {
      xp -= xpDoNivel(nivel);
      nivel++;
    }
    return (nivel, xp);
  }

  int get nivel => nivelComXp(xpTotal).$1;

  /// XP já ganho dentro do nível atual.
  int get xp => nivelComXp(xpTotal).$2;

  /// Cada registro fortalece um pouco o atributo da atividade.
  int valor(Atributo a) =>
      valorInicial +
      (distribuidos[a] ?? 0) +
      (pontosDeTeste[a] ?? 0) +
      _dosRegistros(a);

  int _dosRegistros(Atributo a) => registros.fold(
    0,
    (soma, r) => soma + (r.atividade.pontosEm(r.atributo)[a] ?? 0),
  );

  /// Os que as atividades deixam para a pessoa pôr onde quiser.
  int get _livresDosRegistros =>
      registros.fold(0, (soma, r) => soma + r.atividade.livresEm(r.atributo));

  /// Todos os pontos livres até hoje, dos níveis e das atividades.
  int get _livresGanhos =>
      pontosPorNivel * (nivel - 1) + _livresDosRegistros + livresDeTeste;

  int get _aplicados => distribuidos.values.fold(0, (soma, n) => soma + n);

  /// Os que ainda não foram aplicados. Se a pessoa já aplicou mais do que tem
  /// hoje, só volta a ter depois de passar dessa conta.
  int get pontosLivres => max(0, _livresGanhos - _aplicados);

  /// Se o herói da [classe] tem o que o [item] pede.
  bool podeUsar(Item item, Classe classe) => faltaPara(item, classe) == 0;

  /// Quantos pontos faltam para usar o [item].
  int faltaPara(Item item, Classe classe) {
    final (:atributo, valor: pedido) = item.requisitoPara(classe);
    return max(0, pedido - valor(atributo));
  }

  /// Moedas de todos os registros, também os de antes de a loja existir, dos
  /// bosses vencidos e das expedições, menos o que já foi gasto.
  int get moedas => max(
    0,
    registros.fold(0, (soma, r) => soma + r.atividade.moedasDe(raro: r.raro)) +
        duelos.where((d) => d.venceu).length * Boss.premio +
        jornadas.fold<int>(0, (soma, j) => soma + j.moedasLevadas) -
        compras.fold(0, (soma, c) => soma + c.preco),
  );

  bool tem(Item item) =>
      teste || item.inicial || compras.any((c) => c.item == item.id);

  /// Cada vez que o Carcereiro cai, na última sala da expedição, deixa uma, e
  /// elas se trocam pelas armas dele. As expedições vencidas quando a última sala
  /// tinha outros guardiões também contam.
  int get chaves =>
      jornadas.where((j) => j.fim == Fim.venceu).length -
      Arma.chaves *
          compras
              .where(
                (c) => Arma.values.any((a) => a.reliquia && a.id == c.item),
              )
              .length;

  /// Se o que a pessoa tem paga o [item].
  bool podeComprar(Item item) =>
      item.reliquia ? chaves >= Arma.chaves : item.preco <= moedas;

  /// Compra o [item], ou não muda nada se já for da pessoa ou se faltar moeda
  /// ou chave.
  Progresso comCompra(Item item) => tem(item) || !podeComprar(item)
      ? this
      : _com(compras: [...compras, (item: item.id, preco: item.preco)]);

  /// Os bosses já vencidos, cada um com o seu troféu na sala.
  Set<Boss> get trofeus => {
    for (final d in duelos)
      if (d.venceu) d.boss,
  };

  Progresso comDuelo(Duelo d) => _com(duelos: [...duelos, d]);

  /// Guarda como a expedição está: uma nova ou mais um passo da última.
  Progresso comJornada(Jornada j) => _com(
    jornadas: [
      for (final antiga in jornadas)
        if (antiga.quando != j.quando) antiga,
      j,
    ],
  );

  /// A que ficou pela metade em outro dia termina com a volta para casa.
  Progresso semJornadaAntiga(DateTime agora) => _com(
    jornadas: [
      for (final j in jornadas)
        j.fim == null &&
                !identical(AgendaDaExpedicao(this, agora).emAndamento, j)
            ? j.terminada(Fim.voltou)
            : j,
    ],
  );

  /// Troca a data de cada registro, de cada duelo e de cada expedição. O
  /// que eles renderam não muda.
  Progresso comDatas(DateTime Function(DateTime) data) => _com(
    registros: [
      for (final r in registros)
        (
          atividade: r.atividade,
          quando: data(r.quando),
          tarefa: r.tarefa,
          atributo: r.atributo,
          raro: r.raro,
        ),
    ],
    duelos: [
      for (final d in duelos)
        (
          boss: d.boss,
          quando: data(d.quando),
          forca: d.forca,
          venceu: d.venceu,
          sobra: d.sobra,
        ),
    ],
    jornadas: [for (final j in jornadas) j.em(data(j.quando))],
  );

  /// Aplica [pontos], ou não muda nada se passarem dos pontos livres. Só na
  /// versão de teste eles podem ser negativos, para tirar o que já foi posto.
  Progresso comPontos(Map<Atributo, int> pontos) {
    final total = pontos.values.fold(0, (soma, n) => soma + n);
    if (total > pontosLivres) return this;
    return _com(
      distribuidos: {
        for (final a in Atributo.values)
          a: (distribuidos[a] ?? 0) + (pontos[a] ?? 0),
      },
    );
  }

  /// A tarefa [t] com o que ela rende [agora]: só o primeiro estudo do dia rende
  /// tudo.
  Tarefa comoRende(Tarefa t, DateTime agora) {
    final outroEstudo =
        t.atividade == Atividade.estudoInteiro &&
        registros.any(
          (r) =>
              r.atividade.deEstudo &&
              r.tarefa != t.id &&
              diasAte(r.quando, agora) == 0,
        );
    return outroEstudo ? t.naMetade : t;
  }

  Progresso comRegistro(Tarefa t, DateTime agora, {bool raro = false}) => _com(
    registros: [
      ...registros,
      (
        atividade: comoRende(t, agora).atividade,
        quando: agora,
        tarefa: t.id,
        atributo: t.atributo,
        raro: raro,
      ),
    ],
  );
}

/// Respostas novas do formulário, que só valem a partir do [inicio].
typedef Troca = ({Rotina rotina, DateTime inicio});

/// Nem o que foi salvo nem a cópia dele abrem.
class ProgressoDanificado implements Exception {
  const ProgressoDanificado();
}

/// O que fica salvo no aparelho.
class Salvo {
  const Salvo({
    this.progresso = const Progresso([]),
    this.diasPulados = 0,
    this.nome,
    this.rotina,
    this.troca,
    this.som = true,
    this.rapido = false,
    this.avatar,
    this.recuperado = false,
    this.devolvidos = 0,
    this.moedasDevolvidas = 0,
    this.bossDeTeste,
    this.refugios = const {},
    this.refugiosDeAntes = 1,
  });

  final Progresso progresso;
  final bool som;

  /// Se as lutas das atividades e a expedição passam duas vezes mais rápido.
  final bool rapido;

  /// Dias adiantados pelo botão de teste do protótipo.
  final int diasPulados;

  /// Nome do herói. Nulo enquanto a pessoa não escolher um.
  final String? nome;

  /// Nula enquanto a pessoa não preencher o formulário. Para saber a que vale
  /// num dia, use [rotinaEm].
  final Rotina? rotina;

  /// Nulo enquanto a pessoa não criar o herói.
  final Avatar? avatar;

  /// Mudança mais recente nas respostas, mesmo depois de já estar valendo.
  final Troca? troca;

  /// Se o progresso não abriu e este é a cópia da última vez que ele abriu. Só
  /// serve para avisar a pessoa e não é gravado.
  final bool recuperado;

  /// Os pontos que a pessoa tinha posto na inteligência, quando ela dava golpe
  /// crítico, e que voltaram a ser livres. Os da força também voltam para quem
  /// tem uma arma mágica, que antes a usava. Só serve para avisar, e não é
  /// gravado.
  final int devolvidos;

  /// O que a pessoa tinha pagado pelas armas que eram de força e viraram
  /// mágicas. Só serve para avisar, e não é gravado.
  final int moedasDevolvidas;

  /// Só na versão de teste: o boss que espera o herói. Nulo é o de sempre.
  final Boss? bossDeTeste;

  /// Os refúgios que a pessoa escolheu no lugar do mais novo, um por classe no
  /// máximo.
  final Set<Refugio> refugios;

  /// Quantos refúgios de cada classe a pessoa já tinha aberto quando eles se
  /// abriam nos níveis 8, 16 e 25. Eles continuam abertos.
  final int refugiosDeAntes;

  /// A versão de teste é outro jogo, salvo à parte: nada do que se faz nela mexe
  /// no de verdade.
  bool get teste => progresso.teste;

  static const _chaveDoTeste = '$_chave.teste';
  static const _emTeste = '$_chave.emTeste';
  static const _chave = 'lifebound.v1';
  static const _copia = '$_chave.copia';
  static const _danificado = '$_chave.danificado';

  /// A [troca] vem numa função porque nulo também é uma resposta: a apaga.
  Salvo com({
    Progresso? progresso,
    int? diasPulados,
    String? nome,
    Rotina? rotina,
    Troca? Function()? troca,
    bool? som,
    bool? rapido,
    Avatar? avatar,
    Boss? bossDeTeste,
    Set<Refugio>? refugios,
  }) => Salvo(
    progresso: progresso ?? this.progresso,
    diasPulados: diasPulados ?? this.diasPulados,
    nome: nome ?? this.nome,
    rotina: rotina ?? this.rotina,
    troca: troca == null ? this.troca : troca(),
    som: som ?? this.som,
    rapido: rapido ?? this.rapido,
    avatar: avatar ?? this.avatar,
    bossDeTeste: bossDeTeste ?? this.bossDeTeste,
    refugios: refugios ?? this.refugios,
    refugiosDeAntes: refugiosDeAntes,
  );

  Classe get _classe => (avatar ?? const Avatar()).classe;

  /// O nível que diz quais refúgios estão abertos.
  int get nivelDosRefugios => _nivelDosRefugios(progresso);

  int _nivelDosRefugios(Progresso p) =>
      teste ? p.nivel : max(p.nivel, Refugio.niveis[refugiosDeAntes - 1]);

  /// O refúgio que se abre se o progresso passar a ser o [novo], ou nulo.
  Refugio? abreCom(Progresso novo) {
    final depois = Refugio.doNivel(_classe, _nivelDosRefugios(novo));
    final antes = Refugio.doNivel(_classe, nivelDosRefugios);
    return depois.nivel > antes.nivel ? depois : null;
  }

  /// Onde o herói descansa: o que a pessoa escolheu ou, sem escolha, o mais novo
  /// que ela abriu.
  Refugio get refugio {
    final novo = Refugio.doNivel(_classe, nivelDosRefugios);
    return refugios
            .where((r) => r.classe == _classe && r.nivel <= novo.nivel)
            .firstOrNull ??
        novo;
  }

  /// Quem escolhe o mais novo continua recebendo os que se abrirem depois. Não
  /// muda nada se o nível ainda não abriu [escolhido].
  Salvo comRefugio(Refugio escolhido) => escolhido.nivel > nivelDosRefugios
      ? this
      : com(
          refugios: {
            for (final r in refugios)
              if (r.classe != escolhido.classe) r,
            if (escolhido !=
                Refugio.doNivel(escolhido.classe, nivelDosRefugios))
              escolhido,
          },
        );

  /// Com um [novo] progresso. Se ele abre um refúgio, o herói vai para lá.
  Salvo comProgresso(Progresso novo) =>
      com(progresso: novo, refugios: abreCom(novo) == null ? null : const {});

  Rotina? rotinaEm(DateTime agora) => switch (troca) {
    (:final rotina, :final inicio) when !agora.isBefore(inicio) => rotina,
    _ => rotina,
  };

  /// Quando respostas dadas [agora] começam a valer. Nulo se for na hora.
  ///
  /// Depois do primeiro registro, só na segunda-feira seguinte. Senão, bastaria
  /// trocar de treino, de esporte ou de dias para registrar de novo na mesma
  /// semana, ou para escapar de um dia perdido.
  DateTime? inicioDaTroca(DateTime agora) {
    final atual = rotinaEm(agora);
    final jaRegistrou =
        atual != null &&
        progresso.registros.any((r) => !r.quando.isBefore(atual.desde));
    return jaRegistrou ? proximaSegunda(agora) : null;
  }

  Salvo comRotina(Rotina nova, DateTime agora) {
    final atual = rotinaEm(agora);
    final inicio = inicioDaTroca(agora);
    final mudou = jsonEncode(nova.paraJson()) != jsonEncode(atual?.paraJson());
    return com(
      rotina: inicio == null ? nova : atual,
      troca: () =>
          inicio == null || !mudou ? null : (rotina: nova, inicio: inicio),
    );
  }

  /// Quem respondeu o formulário quando cabiam vários hábitos fica com um só a
  /// partir da próxima segunda-feira: o que mais registrou. Até lá, nada muda, e
  /// dá para escolher outro em "Minha rotina". O que já foi ganho continua.
  Salvo comUmHabito(DateTime agora) {
    final atual = rotinaEm(agora);
    if (atual == null) return this;
    final (rotina: ultima, :inicio) = switch (troca) {
      final troca? when agora.isBefore(troca.inicio) => troca,
      _ => (rotina: atual, inicio: proximaSegunda(agora)),
    };
    if (ultima.habitos.length <= 1) return this;
    int vezes(Atividade h) =>
        progresso.registros.where((r) => r.atividade == h).length;
    final preferido = ultima.habitos.reduce(
      (a, b) => vezes(b) > vezes(a) ? b : a,
    );
    return com(
      rotina: atual,
      troca: () => (rotina: ultima.comHabito(preferido), inicio: inicio),
    );
  }

  /// Desfaz os dias pulados pelo botão de teste e volta ao dia do [relogio].
  ///
  /// Ninguém perde o que ganhou, mas nada pode ficar com data no futuro: os
  /// registros fechariam os dias que ainda vêm, e um duelo, as visitas do boss.
  /// Eles vão para antes da semana passada, longe de qualquer boss de agora.
  Salvo semDiasPulados(DateTime relogio) {
    final agora = tempoDoJogo(relogio);
    final hoje = DateTime(agora.year, agora.month, agora.day);
    final amanha = DateTime(hoje.year, hoje.month, hoje.day + 1);
    final antes = DateTime(
      hoje.year,
      hoje.month,
      hoje.day - hoje.weekday - 7,
      12,
    );
    DateTime data(DateTime d) => d.isBefore(amanha) ? d : antes;
    Rotina? desdeHoje(Rotina? r) =>
        r == null || r.desde.isBefore(amanha) ? r : r.comecandoEm(agora);
    final adiantado = tempoDoJogo(relogio, pulados: diasPulados);
    final segunda = proximaSegunda(hoje);
    return com(
      diasPulados: 0,
      rotina: desdeHoje(rotina),
      troca: () => switch (troca) {
        (rotina: final nova, :final inicio) => (
          rotina: desdeHoje(nova)!,
          // A que já valia continua valendo, e a que esperava a segunda-feira
          // espera a primeira que vier.
          inicio: !adiantado.isBefore(inicio)
              ? (inicio.isAfter(hoje) ? hoje : inicio)
              : (inicio.isAfter(segunda) ? segunda : inicio),
        ),
        null => null,
      },
      progresso: progresso.comDatas(data),
    );
  }

  /// Se a pessoa deixou o jogo na versão de teste.
  static Future<bool> estavaEmTeste() async {
    try {
      return await SharedPreferencesAsync().getBool(_emTeste) ?? false;
    } on Object {
      return false;
    }
  }

  static Future<void> lembrarDoTeste(bool teste) =>
      SharedPreferencesAsync().setBool(_emTeste, teste);

  /// O jogo da versão de teste. Nulo se ele ainda não existe ou não abre: aí ele
  /// recomeça como uma cópia do de verdade.
  static Future<Salvo?> carregarTeste() async {
    try {
      final texto = await SharedPreferencesAsync().getString(_chaveDoTeste);
      if (texto == null) return null;
      final salvo = _ler(texto);
      final p = salvo.progresso.paraTeste;
      return salvo.com(
        // Com os níveis mais baratos, um nível alto de antes passa do máximo.
        progresso: p.nivel > Progresso.nivelMaximoDeTeste
            ? p.comNivel(Progresso.nivelMaximoDeTeste, salvo.rotina)
            : p.comPontosDoNivel(salvo.rotina),
      );
    } on Object {
      return null;
    }
  }

  /// Abre o que foi salvo ou, se ele estiver danificado, a cópia da última vez
  /// que ele abriu. Lança [ProgressoDanificado] se nenhum dos dois servir.
  static Future<Salvo> carregar() async {
    final guardado = SharedPreferencesAsync();
    String? texto;
    try {
      texto = await guardado.getString(_chave);
      if (texto != null) {
        final salvo = _ler(texto);
        await guardado.setString(_copia, texto);
        return salvo;
      }
    } on Object {
      // O que não abriu fica à parte, para não se perder ao salvar por cima.
      if (texto != null) await guardado.setString(_danificado, texto);
    }
    try {
      final copia = await guardado.getString(_copia);
      if (copia != null) {
        final salvo = _ler(copia, recuperado: true);
        await guardado.setString(_chave, copia);
        return salvo;
      }
    } on Object {
      throw const ProgressoDanificado();
    }
    // Sem nada salvo e sem cópia, é a primeira vez que o jogo abre.
    if (texto == null) return const Salvo();
    throw const ProgressoDanificado();
  }

  /// As armas que eram de força e passaram a usar a inteligência.
  static final _magicas = {
    for (final a in Arma.values)
      if (a.magica && !a.tipo.magia) a.id,
  };

  static Salvo _ler(String texto, {bool recuperado = false}) {
    final json = jsonDecode(texto) as Map<String, dynamic>;
    // 'pontos', 'nome', 'som', 'rapido', 'rotina', 'troca', 'avatar',
    // 'compras', 'duelos', 'expedicoes', 'refugios' e 'refugiosDeAntes' não
    // existem no que as primeiras versões salvaram, nem 'tarefa' e 'atributo'
    // nos registros delas. A destreza veio depois dos outros atributos e pode
    // faltar em 'pontos'. A sorte também, e a falta dela diz que a inteligência
    // ainda era o golpe crítico: o que a pessoa pôs lá volta a ser livre. O que
    // pôs na força também, se ela tem uma arma que agora usa a inteligência.
    final atividades = Atividade.values.asNameMap();
    final atributos = Atributo.values.asNameMap();
    final bosses = Boss.values.asNameMap();
    final refugios = Refugio.values.asNameMap();
    final pontos = json['pontos'] as Map<String, dynamic>? ?? const {};
    final deAntes = !pontos.containsKey(Atributo.sorte.name);
    // As armas de força que viraram mágicas continuam com a pessoa, mas o que ela
    // pagou volta, para poder comprar outra que use a força.
    final reembolsos = {
      if (deAntes)
        for (final c in json['compras'] as List? ?? const [])
          if (_magicas.contains(c['item'])) c['item']: c['preco'] as int,
    };
    final devolve = {
      if (deAntes) Atributo.inteligencia,
      if (reembolsos.isNotEmpty) Atributo.forca,
    };
    final devolvidos = devolve.fold(
      0,
      (soma, a) => soma + (pontos[a.name] as int? ?? 0),
    );
    final progresso = Progresso(
      [
        for (final r in json['registros'] as List)
          if (atividades[r['atividade']] case final atividade?)
            (
              atividade: atividade,
              quando: DateTime.parse(r['quando']),
              tarefa: r['tarefa'] as String? ?? atividade.name,
              atributo: atributos[r['atributo']],
              raro: r['raro'] as bool? ?? false,
            ),
      ],
      distribuidos: {
        for (final a in Atributo.values)
          a: devolve.contains(a) ? 0 : pontos[a.name] as int? ?? 0,
      },
      compras: [
        for (final c in json['compras'] as List? ?? const [])
          (
            item: c['item'] as String,
            preco: reembolsos.containsKey(c['item']) ? 0 : c['preco'] as int,
          ),
      ],
      duelos: [
        for (final d in json['duelos'] as List? ?? const [])
          if (bosses[d['boss']] case final boss?)
            (
              boss: boss,
              quando: DateTime.parse(d['quando']),
              forca: d['forca'] as int,
              venceu: d['venceu'] as bool,
              sobra: d['sobra'] as int,
            ),
      ],
      jornadas: [
        for (final j in json['expedicoes'] as List? ?? const [])
          Jornada.deJson(j as Map<String, dynamic>),
      ],
      xpDeTeste: json['xpDeTeste'] as int?,
    );
    return Salvo(
      progresso: progresso,
      refugiosDeAntes:
          json['refugiosDeAntes'] as int? ??
          Refugio.abertosAntes(progresso.xpTotal),
      bossDeTeste: bosses[json['bossDeTeste']],
      refugios: {
        for (final r in json['refugios'] as List? ?? const []) ?refugios[r],
      },
      recuperado: recuperado,
      devolvidos: devolvidos,
      moedasDevolvidas: reembolsos.values.fold(0, (a, b) => a + b),
      diasPulados: json['diasPulados'] as int,
      nome: json['nome'] as String?,
      rotina: switch (json['rotina']) {
        final Map<String, dynamic> rotina => Rotina.deJson(rotina),
        _ => null,
      },
      troca: switch (json['troca']) {
        {
          'rotina': final Map<String, dynamic> rotina,
          'inicio': final String inicio,
        } =>
          (rotina: Rotina.deJson(rotina), inicio: DateTime.parse(inicio)),
        _ => null,
      },
      som: json['som'] as bool? ?? true,
      rapido: json['rapido'] as bool? ?? false,
      avatar: switch (json['avatar']) {
        final Map<String, dynamic> avatar => Avatar.deJson(avatar),
        _ => null,
      },
    );
  }

  Future<void> salvar() => SharedPreferencesAsync().setString(
    teste ? _chaveDoTeste : _chave,
    jsonEncode({
      'registros': [
        for (final r in progresso.registros)
          {
            'atividade': r.atividade.name,
            'quando': r.quando.toIso8601String(),
            'tarefa': r.tarefa,
            if (r.atributo != null) 'atributo': r.atributo!.name,
            if (r.raro) 'raro': true,
          },
      ],
      'pontos': {
        for (final MapEntry(:key, :value) in progresso.distribuidos.entries)
          key.name: value,
      },
      'compras': [
        for (final c in progresso.compras) {'item': c.item, 'preco': c.preco},
      ],
      'duelos': [
        for (final d in progresso.duelos)
          {
            'boss': d.boss.name,
            'quando': d.quando.toIso8601String(),
            'forca': d.forca,
            'venceu': d.venceu,
            'sobra': d.sobra,
          },
      ],
      'expedicoes': [for (final j in progresso.jornadas) j.paraJson()],
      'diasPulados': diasPulados,
      'nome': nome,
      'rotina': rotina?.paraJson(),
      if (troca case (:final rotina, :final inicio))
        'troca': {
          'rotina': rotina.paraJson(),
          'inicio': inicio.toIso8601String(),
        },
      'som': som,
      'rapido': rapido,
      'avatar': avatar?.paraJson(),
      'refugios': [for (final r in refugios) r.name],
      'refugiosDeAntes': refugiosDeAntes,
      if (teste) ...{
        'xpDeTeste': progresso.xpDeTeste,
        'bossDeTeste': bossDeTeste?.name,
      },
    }),
  );
}
