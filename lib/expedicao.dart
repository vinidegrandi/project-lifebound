/// A expedição do dia: dez salas, três portas em cada uma, e a vida que não
/// volta entre as lutas. Só Dart, sem Flutter.
///
/// Os `name` de [Bencao] e [Fim] são gravados no aparelho: não renomeie.
library;

import 'dart:math';

import 'atividades.dart';
import 'ficha.dart';
import 'luta.dart';
import 'progresso.dart';

/// Vale só até o fim da expedição, e cada uma aparece uma vez.
enum Bencao {
  fio('Fio Afiado', 'Mais 20% de dano'),
  passo('Passo Leve', 'Mais 25% de velocidade'),
  olho('Olho de Falcão', 'Mais 20% de chance de crítico'),
  pedra('Pele de Pedra', 'Os monstros tiram 20% menos vida'),
  urso('Coração de Urso', 'Mais 25% de vida, já cheia'),
  furia('Fúria', 'Com meia vida, mais 40% de dano'),
  emboscada('Emboscada', 'O primeiro golpe da luta é sempre crítico'),
  mestre('Golpe de Mestre', 'O golpe especial fica 50% mais forte'),
  folego('Fôlego', 'Cada vitória devolve 12% da vida'),
  ultima('Última Força', 'Uma vez, se fosse cair, você vence a luta'),
  casca('Casca Grossa', 'O primeiro golpe de cada monstro não fere'),
  cacador('Caçador', 'Mais 30% de dano em raros e guardas'),
  vigilia('Vigília', 'Cada sala nova devolve 5% da vida'),
  brasa('Brasa Viva', 'As fogueiras curam a vida toda'),
  bolsa('Bolsa Funda', 'Mais 50% de moedas nas próximas salas');

  const Bencao(this.nome, this.efeito);

  final String nome;
  final String efeito;
}

/// Quanto o monstro é forte e quanto ele paga.
///
/// O chefe é o do meio da masmorra, e os guardiões ficam no fim.
enum Porte { comum, raro, chefe, guardiao }

/// O que há atrás de uma porta.
sealed class Porta {
  const Porta();
}

class PortaDeMonstro extends Porta {
  const PortaDeMonstro(
    this.monstro,
    this.porte, {
    required this.forca,
    required this.premio,
    required this.risco,
  });

  final Monstro monstro;
  final Porte porte;

  /// Em porcento de um monstro comum do nível do herói.
  final int forca;
  final int premio;
  final Risco risco;

  String get nome => switch ((porte, monstro.feminino)) {
    (Porte.comum || Porte.chefe, _) => monstro.nome,
    (Porte.raro, _) => monstro.nomeRaro,
    (Porte.guardiao, false) => '${monstro.nome} guardião',
    (Porte.guardiao, true) => '${monstro.nome} guardiã',
  };
}

class PortaDaFogueira extends Porta {
  const PortaDaFogueira();
}

class PortaDeEvento extends Porta {
  const PortaDeEvento(this.evento);

  final Evento evento;
}

enum Evento {
  bau('Baú suspeito', 'Pode ter moedas ou uma armadilha.'),
  altar('Altar antigo', 'Troca um pouco da sua vida por uma bênção.'),
  mercador('Mercador', 'Vende cura e bênçãos por moedas que você achou.');

  const Evento(this.nome, this.descricao);

  final String nome;
  final String descricao;
}

/// O que esperar de uma luta, com a vida e as bênçãos de agora.
class Risco {
  const Risco({required this.cair, required this.perda});

  /// Chance de o herói cair, em porcento.
  final int cair;

  /// Quanto da vida cheia a luta costuma tirar, em porcento.
  final int perda;

  /// De 0 a 3.
  int get grau => switch (cair) {
    >= 45 => 3,
    >= 15 => 2,
    _ when cair >= 3 || perda >= 30 => 1,
    _ => 0,
  };

  String get nome =>
      const ['Risco baixo', 'Risco médio', 'Risco alto', 'Risco mortal'][grau];
}

/// Como uma expedição terminou.
enum Fim { voltou, caiu, venceu }

/// O que fica salvo de uma expedição. Com o jogo fechado no meio dela, a pessoa
/// continua daqui: nada se perde e nada é sorteado outra vez.
class Jornada {
  const Jornada({
    required this.quando,
    this.semente = 0,
    this.profundidade = 1,
    this.sala = 1,
    this.salas = Expedicao.salas,
    this.vida = 0,
    this.vidaMaxima = 1,
    this.moedas = 0,
    this.bencaos = const [],
    this.ofertas = const [],
    this.usouUltimaForca = false,
    this.semLuta = false,
    this.salaFeita = false,
    this.fim,
  });

  /// Quando a tocha foi acesa, no tempo do jogo.
  final DateTime quando;

  /// De onde saem todos os sorteios.
  final int semente;

  /// Veja [AgendaDaExpedicao.profundidade].
  final int profundidade;
  final int sala;

  /// Quantas a masmorra tinha. As primeiras expedições eram mais curtas.
  final int salas;
  final int vida;
  final int vidaMaxima;

  /// As que foram achadas, antes de perder metade na queda.
  final int moedas;
  final List<Bencao> bencaos;
  final List<Bencao> ofertas;
  final bool usouUltimaForca;
  final bool semLuta;

  /// O que havia na sala já aconteceu.
  final bool salaFeita;

  /// Nulo enquanto ela não acaba.
  final Fim? fim;

  /// O que entra na bolsa da pessoa.
  int get moedasLevadas => switch (fim) {
    null => 0,
    Fim.caiu => moedas ~/ 2,
    _ => moedas,
  };

  Jornada terminada(Fim fim) => Jornada(
    quando: quando,
    profundidade: profundidade,
    sala: sala,
    salas: salas,
    moedas: moedas,
    fim: fim,
  );

  Jornada em(DateTime quando) => Jornada(
    quando: quando,
    semente: semente,
    profundidade: profundidade,
    sala: sala,
    salas: salas,
    vida: vida,
    vidaMaxima: vidaMaxima,
    moedas: moedas,
    bencaos: bencaos,
    ofertas: ofertas,
    usouUltimaForca: usouUltimaForca,
    semLuta: semLuta,
    salaFeita: salaFeita,
    fim: fim,
  );

  Map<String, Object?> paraJson() => {
    'quando': quando.toIso8601String(),
    'profundidade': profundidade,
    'sala': sala,
    'salas': salas,
    'moedas': moedas,
    if (fim case final fim?)
      'fim': fim.name
    else ...{
      'semente': semente,
      'vida': vida,
      'vidaMaxima': vidaMaxima,
      'bencaos': [for (final b in bencaos) b.name],
      'ofertas': [for (final b in ofertas) b.name],
      'usouUltimaForca': usouUltimaForca,
      'semLuta': semLuta,
      'salaFeita': salaFeita,
    },
  };

  static Jornada deJson(Map<String, dynamic> json) {
    final nomes = Bencao.values.asNameMap();
    List<Bencao> bencaos(String chave) => [
      for (final n in json[chave] as List? ?? const []) ?nomes[n],
    ];
    return Jornada(
      quando: DateTime.parse(json['quando']),
      semente: json['semente'] as int? ?? 0,
      profundidade: json['profundidade'] as int? ?? 1,
      sala: json['sala'] as int,
      salas: json['salas'] as int? ?? 5,
      vida: json['vida'] as int? ?? 0,
      vidaMaxima: json['vidaMaxima'] as int? ?? 1,
      moedas: json['moedas'] as int,
      bencaos: bencaos('bencaos'),
      ofertas: bencaos('ofertas'),
      usouUltimaForca: json['usouUltimaForca'] as bool? ?? false,
      semLuta: json['semLuta'] as bool? ?? false,
      salaFeita: json['salaFeita'] as bool? ?? false,
      fim: Fim.values.asNameMap()[json['fim']],
    );
  }
}

/// Quando dá para entrar na masmorra.
///
/// Cada atividade registrada dá uma tocha, e cada entrada gasta uma. Só elas
/// limitam as expedições: dá para gastar todas no mesmo dia.
class AgendaDaExpedicao {
  AgendaDaExpedicao(this.progresso, this.agora);

  /// As que sobram ficam guardadas até este tanto, para os dias de folga.
  static const maximoDeTochas = 3;

  final Progresso progresso;
  final DateTime agora;

  static bool _mesmoDia(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  late final int tochas = progresso.teste
      ? maximoDeTochas
      : _contar(progresso).$1;

  /// Quantas expedições de [p] começaram sem nenhuma tocha.
  static int semTocha(Progresso p) => _contar(p).$2;

  static (int tochas, int semTocha) _contar(Progresso p) {
    final fatos = [
      for (final r in p.registros) (r.quando, 1),
      for (final j in p.jornadas) (j.quando, -1),
    ];
    // Na mesma hora, o registro vem antes da entrada que ele permitiu.
    fatos.sort((a, b) {
      final ordem = a.$1.compareTo(b.$1);
      return ordem == 0 ? b.$2 - a.$2 : ordem;
    });
    var tochas = 0, semTocha = 0;
    for (final (_, quanto) in fatos) {
      if (tochas + quanto < 0) semTocha++;
      tochas = (tochas + quanto).clamp(0, maximoDeTochas);
    }
    return (tochas, semTocha);
  }

  /// Vencer deixa a masmorra um degrau mais funda, com monstros mais fortes, e
  /// cair a deixa um degrau mais rasa. Desistir na porta do guardião conta como
  /// vencer: senão, bastaria nunca lutar com ele para tudo continuar fácil.
  /// Assim ela acompanha o equipamento, a classe e o jeito de cada pessoa.
  late final int profundidade = progresso.jornadas.fold(
    1,
    (n, j) => switch (j.fim) {
      Fim.venceu => n + 1,
      Fim.caiu => max(1, n - 1),
      Fim.voltou when j.sala == j.salas => n + 1,
      _ => n,
    },
  );

  /// A que ficou pela metade, se for de hoje.
  late final Jornada? emAndamento = switch (progresso.jornadas.lastOrNull) {
    final j? when j.fim == null && _mesmoDia(j.quando, agora) => j,
    _ => null,
  };

  bool get podeEntrar => emAndamento != null || tochas > 0;
}

class Expedicao {
  /// Acende uma tocha e entra.
  Expedicao(
    this.ficha, {
    required this.quando,
    required this.semente,
    this.profundidade = 1,
  }) {
    vida = vidaMaxima;
  }

  /// Continua de onde a pessoa parou. Se ela trocou de equipamento, de classe ou
  /// de nível no caminho, a vida continua na mesma proporção.
  Expedicao.continuar(this.ficha, Jornada j)
    : quando = j.quando,
      semente = j.semente,
      profundidade = j.profundidade,
      sala = j.sala,
      moedas = j.moedas,
      ofertas = j.ofertas,
      salaFeita = j.salaFeita,
      _usouUltimaForca = j.usouUltimaForca,
      _semLuta = j.semLuta {
    bencaos.addAll(j.bencaos);
    vida = max(1, (j.vida * vidaMaxima / j.vidaMaxima).round());
  }

  Jornada get jornada => fim == null
      ? Jornada(
          quando: quando,
          semente: semente,
          profundidade: profundidade,
          sala: sala,
          vida: vida,
          vidaMaxima: vidaMaxima,
          moedas: moedas,
          bencaos: [...bencaos],
          ofertas: ofertas,
          usouUltimaForca: _usouUltimaForca,
          semLuta: _semLuta,
          salaFeita: salaFeita,
        )
      : Jornada(
          quando: quando,
          profundidade: profundidade,
          sala: sala,
          moedas: moedas,
          fim: fim,
        );

  static const salas = 10;

  /// Onde fica o chefe, que é a única porta da sala.
  static const salaDoChefe = 5;

  /// Quanto da vida cheia a fogueira devolve, em porcento.
  static const curaDaFogueira = 40;

  /// Quanto da vida cheia a armadilha e o altar tiram, em porcento.
  static const custoEmVida = 20;

  /// Chance de haver moedas no baú, em porcento.
  static const sorteNoBau = 65;
  static const moedasDoBau = 4;
  static const precoDaCura = 3;
  static const precoDaBencao = 3;

  /// O quanto os monstros ficam mais fortes a cada [profundidade], em porcento.
  static const porProfundidade = 5;

  /// Cada degrau de [profundidade] também dá uma moeda a mais no guardião, até
  /// este tanto.
  static const maximoDoFundo = 6;

  /// Em cada sala, a força dos monstros em porcento, na profundidade 1, e o que
  /// eles pagam.
  static const _comuns = [
    (60, 1), (68, 1), (77, 1), (86, 1), (0, 0), //
    (98, 1), (110, 1), (122, 2), (134, 2), (0, 0),
  ];
  static const _raros = [
    (81, 1), (91, 2), (101, 2), (112, 2), (0, 0), //
    (127, 2), (141, 3), (155, 3), (170, 3), (0, 0),
  ];
  static const _chefe = (98, 3);
  static const _guardiao = (178, 6);

  final Ficha ficha;
  final DateTime quando;
  final int semente;
  final int profundidade;

  /// Cada coisa tem o seu sorteio, que sai sempre igual. Assim, fechar o jogo e
  /// abrir de novo não troca as portas nem o que há no baú.
  Random _sorteDe(int coisa) => Random(semente * 1000 + sala * 100 + coisa);
  static const _dasPortas = 0, _dasBencaos = 1, _doBau = 2, _daLuta = 10;

  int sala = 1;
  late int vida;

  /// As que foram achadas aqui. Se o herói cai, perde metade.
  int moedas = 0;
  final bencaos = <Bencao>[];
  bool _usouUltimaForca = false;
  bool _semLuta = false;
  bool salaFeita = false;
  Fim? fim;

  bool get caiu => fim == Fim.caiu;

  /// Derrotou o guardião da última sala.
  bool get venceu => fim == Fim.venceu;

  late List<Porta> portas = _sortearPortas();

  /// Três para escolher uma, quando há uma escolha pendente.
  List<Bencao> ofertas = const [];

  int get vidaMaxima =>
      ficha.vida * (bencaos.contains(Bencao.urso) ? 125 : 100) ~/ 100;

  bool get noFim => sala == salas;
  bool get noChefe => sala == salaDoChefe;

  /// Ainda na porta da primeira sala.
  bool get nadaFeito => sala == 1 && !salaFeita;

  int get moedasLevadas => jornada.moedasLevadas;

  Vantagens _vantagens(Porte porte) {
    int se(Bencao b, int n) => bencaos.contains(b) ? n : 0;
    return Vantagens(
      dano:
          se(Bencao.fio, 20) +
          (porte == Porte.comum ? 0 : se(Bencao.cacador, 30)),
      velocidade: se(Bencao.passo, 25),
      critico: se(Bencao.olho, 20),
      escudo: se(Bencao.pedra, 20),
      furia: se(Bencao.furia, 40),
      especial: se(Bencao.mestre, 50),
      emboscada: bencaos.contains(Bencao.emboscada),
      casca: bencaos.contains(Bencao.casca),
      ultimaForca: bencaos.contains(Bencao.ultima) && !_usouUltimaForca,
    );
  }

  /// Uma bênção que já foi gasta aparece apagada.
  bool gasta(Bencao b) => b == Bencao.ultima && _usouUltimaForca;

  Luta _luta(Monstro monstro, Porte porte, int forca, Random sorte) =>
      Luta.daExpedicao(
        ficha,
        monstro,
        forca: forca,
        vida: vida,
        vidaMaxima: vidaMaxima,
        vantagens: _vantagens(porte),
        sorte: sorte,
      );

  /// Joga a mesma luta muitas vezes para dizer o que esperar dela.
  Risco _medir(Monstro monstro, Porte porte, int forca, Random sorte) {
    const vezes = 80;
    var (quedas, perda) = (0, 0);
    for (var i = 0; i < vezes; i++) {
      final luta = _luta(monstro, porte, forca, sorte);
      if (!luta.venceu) quedas++;
      perda += vida - luta.vidaNoFim;
    }
    return Risco(
      cair: (quedas * 100 / vezes).round(),
      perda: (perda * 100 / vezes / vidaMaxima).round(),
    );
  }

  List<Porta> _sortearPortas() {
    final sorte = _sorteDe(_dasPortas);
    final monstros = [...Monstro.comuns]..shuffle(sorte);
    PortaDeMonstro monstro(Porte porte) {
      final quem = porte == Porte.chefe
          ? Monstro.carcereiro
          : monstros.removeLast();
      final (base, premio) = switch (porte) {
        Porte.comum => _comuns[sala - 1],
        Porte.raro => _raros[sala - 1],
        Porte.chefe => _chefe,
        Porte.guardiao => _guardiao,
      };
      // A masmorra mais funda paga mais no fim: jogar bem precisa valer a pena.
      final fundo = porte == Porte.guardiao
          ? min(profundidade, maximoDoFundo)
          : 0;
      final forca = base * (100 + porProfundidade * (profundidade - 1)) ~/ 100;
      return PortaDeMonstro(
        quem,
        porte,
        forca: forca,
        premio: bencaos.contains(Bencao.bolsa)
            ? (premio + fundo) * 3 ~/ 2
            : premio + fundo,
        risco: _medir(quem, porte, forca, Random(semente)),
      );
    }

    PortaDeEvento evento() {
      final possiveis = [
        Evento.bau,
        Evento.altar,
        // Sem moedas, a visita não serviria para nada.
        if (moedas >= precoDaCura) Evento.mercador,
      ];
      return PortaDeEvento(possiveis[sorte.nextInt(possiveis.length)]);
    }

    // Por ele, todo mundo passa.
    if (noChefe) return [monstro(Porte.chefe)];
    return [
      if (noFim) ...[
        monstro(Porte.guardiao),
        monstro(Porte.guardiao),
        monstro(Porte.guardiao),
      ] else ...[
        monstro(Porte.comum),
        // Depois de uma sala sem luta, só há monstros. Senão, daria para chegar
        // ao guardião quase sem lutar, e esse seria sempre o melhor caminho.
        if (sala == 1 || _semLuta)
          monstro(Porte.comum)
        else if (sala == 2 || sala == 7)
          evento()
        else
          const PortaDaFogueira(),
        // Antes do chefe e dos guardiões, às vezes não há raro.
        if ((sala == 4 || sala == 9) && !_semLuta && sorte.nextBool())
          evento()
        else
          monstro(Porte.raro),
      ],
    ]..shuffle(sorte);
  }

  /// O resultado sai na hora; a cena só mostra os golpes.
  Luta lutar(PortaDeMonstro porta) {
    final sorte = _sorteDe(_daLuta + porta.monstro.index);
    final luta = _luta(porta.monstro, porta.porte, porta.forca, sorte);
    salaFeita = true;
    _semLuta = false;
    if (luta.virou) _usouUltimaForca = true;
    vida = luta.vidaNoFim;
    if (luta.venceu) {
      moedas += porta.premio;
      if (bencaos.contains(Bencao.folego)) _curar(12);
      if (noFim) {
        fim = Fim.venceu;
      } else {
        _oferecer();
      }
    } else {
      fim = Fim.caiu;
    }
    return luta;
  }

  void _oferecer() {
    final livres = [
      for (final b in Bencao.values)
        if (!bencaos.contains(b) &&
            // Na última sala não há fogueira.
            !(b == Bencao.brasa && sala >= salas - 1))
          b,
    ]..shuffle(_sorteDe(_dasBencaos));
    ofertas = livres.take(3).toList();
  }

  void escolher(Bencao b) {
    final antes = vidaMaxima;
    bencaos.add(b);
    vida += vidaMaxima - antes;
    ofertas = const [];
  }

  /// Devolve o quanto curou.
  int _curar(int porcento) {
    final antes = vida;
    vida = min(vidaMaxima, vida + vidaMaxima * porcento ~/ 100);
    return vida - antes;
  }

  int descansar() {
    salaFeita = _semLuta = true;
    return _curar(bencaos.contains(Bencao.brasa) ? 100 : curaDaFogueira);
  }

  int get _custo => vidaMaxima * custoEmVida ~/ 100;

  /// As moedas que havia no baú ou, se era uma armadilha, nenhuma.
  int abrirBau() {
    salaFeita = _semLuta = true;
    if (_sorteDe(_doBau).nextInt(100) < sorteNoBau) {
      final achou = bencaos.contains(Bencao.bolsa)
          ? moedasDoBau * 3 ~/ 2
          : moedasDoBau;
      moedas += achou;
      return achou;
    }
    // A armadilha fere, mas não derruba.
    vida = max(1, vida - _custo);
    return 0;
  }

  bool get podeOferecerVida => vida > _custo;

  void oferecerVida() {
    salaFeita = _semLuta = true;
    vida -= _custo;
    _oferecer();
  }

  void comprarCura() {
    salaFeita = _semLuta = true;
    moedas -= precoDaCura;
    _curar(curaDaFogueira);
  }

  void comprarBencao() {
    salaFeita = _semLuta = true;
    moedas -= precoDaBencao;
    _oferecer();
  }

  void avancar() {
    // Quem só passou pela sala também não lutou nela.
    if (!salaFeita) _semLuta = true;
    sala++;
    salaFeita = false;
    if (bencaos.contains(Bencao.vigilia)) _curar(5);
    portas = _sortearPortas();
  }

  void irParaCasa() => fim = Fim.voltou;
}
