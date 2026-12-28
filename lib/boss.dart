/// O boss da semana: quando aparece, que força tem e o que rende. Só Dart, sem
/// Flutter.
///
/// O desafio fica todo aqui: é a única luta que o herói pode perder.
library;

import 'dart:math';

import 'atividades.dart';
import 'equipamento.dart' show TipoDeDano;
import 'ficha.dart';
import 'progresso.dart';
import 'rotina.dart';

/// Cada mês tem o seu, igual para todas as classes.
///
/// O `name` de cada valor é gravado no aparelho: não renomeie, mesmo que o boss
/// mude. Os daqui são dos bosses de antes.
enum Boss {
  preguica(
    'O Urso Ancestral',
    golpe: 'Queda do Gigante',
    dica: 'Bate devagar, mas cai com todo o peso.',
    fraqueza: TipoDeDano.magico,
    vida: 340,
    ataque: 68,
    velocidade: 80,
  ),
  hidra(
    'A Hidra Negra',
    golpe: 'Três Presas',
    dica: 'Morde fraco, mas não para nunca.',
    fraqueza: TipoDeDano.fisico,
    vida: 335,
    ataque: 48,
    velocidade: 110,
    feminino: true,
  ),
  dragao(
    'O Dragão das Cinzas',
    golpe: 'Sopro de Cinzas',
    dica: 'O fogo dele fica mais forte a cada vez.',
    fraqueza: TipoDeDano.magico,
    vida: 350,
    ataque: 72,
    velocidade: 72,
    golpesAtePesado: 2,
    pesado: 1.3,
    aumento: .4,
  ),
  relogio(
    'O Ceifador',
    golpe: 'Última Badalada',
    dica: 'Tem muita vida e cansa você aos poucos.',
    fraqueza: TipoDeDano.fisico,
    vida: 410,
    ataque: 53,
    velocidade: 80,
  );

  const Boss(
    this.nome, {
    required this.golpe,
    required this.dica,
    required this.fraqueza,
    required this.vida,
    required this.ataque,
    required this.velocidade,
    this.golpesAtePesado = 4,
    this.pesado = 1.8,
    this.aumento = 0,
    this.feminino = false,
  });

  /// Já com o artigo.
  final String nome;

  /// Sem o artigo: na letra gótica dos títulos, o "O" sozinho parece um "D".
  String get titulo => nome.substring(2);

  /// O golpe pesado, que sai a cada [golpesAtePesado].
  final String golpe;

  /// Como ele luta, para a pessoa se preparar durante a semana.
  final String dica;

  /// O tipo de dano que tira um pouco mais dele. O outro não perde nada, para
  /// nenhum jeito de jogar ser punido pelo boss do mês. A tela dele avisa antes.
  final TipoDeDano fraqueza;

  /// Em relação a um monstro comum do mesmo nível, em porcento.
  final int vida, ataque, velocidade;
  final int golpesAtePesado;

  /// Quanto o primeiro golpe pesado tira, em golpes comuns do boss, e quanto
  /// cada um dos seguintes tira a mais.
  final double pesado, aumento;
  final bool feminino;

  /// A do golpe pesado número [vez] da luta, a partir de 1.
  double forcaDoPesado(int vez) => pesado + aumento * (vez - 1);

  /// Moedas de cada vitória.
  static const premio = 50;

  String get arquivo => 'boss_$name.png';
  String get rosto => 'boss_${name}_rosto.png';
  String get trofeu => 'trofeu_$name.png';

  /// O do mês. Enquanto houver menos de doze, eles se repetem.
  static Boss doMes(DateTime dia) => values[(dia.month - 1) % values.length];
}

/// Uma luta contra o boss. Fica salva assim que começa: fechar o jogo no meio
/// não dá outra tentativa.
typedef Duelo = ({
  Boss boss,
  DateTime quando,

  /// A força que o boss tinha, em XP. Ver [forcaDoBoss].
  int forca,
  bool venceu,

  /// O que sobrou da vida do boss, em porcento.
  int sobra,
});

/// O [boss] com a [forca] desta semana.
///
/// O nível dele sai da mesma conta do herói e sobe aos poucos, sem degraus, para
/// uma semana de atividades sempre pesar na luta.
class FichaDoBoss {
  const FichaDoBoss(this.boss, this.forca);

  final Boss boss;
  final int forca;

  int get nivel => Progresso.nivelComXp(forca).$1;

  double get _porte {
    final (nivel, xp) = Progresso.nivelComXp(forca);
    final parte = xp / Progresso.xpDoNivel(nivel);
    final meio = nivel == 1 ? 1 + parte / 2 : nivel + parte - .5;
    return baseDoNivel(meio) * folegoDoInimigo(meio);
  }

  int get vida => (_porte * 18 * boss.vida / 100).round();

  /// De cada golpe comum, em média.
  int get dano => (_porte * 5 * boss.ataque / 100).round();
}

/// Os dias seguidos em que o boss espera, com o primeiro e o último.
class Visita {
  const Visita(this.inicio, this.fim, {this.certa = true});

  final DateTime inicio, fim;

  /// Falsa se o começo ainda depende de a pessoa fechar a semana antes.
  final bool certa;
}

typedef Colheita = ({int atividades, int xp, int pontos});

/// Soma no calendário, sem depender do horário de verão.
DateTime _mais(DateTime d, int dias) => DateTime(d.year, d.month, d.day + dias);

/// Dias do calendário de [de] a [ate], sem contar as horas.
int diasAte(DateTime de, DateTime ate) => DateTime.utc(
  ate.year,
  ate.month,
  ate.day,
).difference(DateTime.utc(de.year, de.month, de.day)).inDays;

/// Quando o boss vem, conforme a rotina de cada pessoa: ele aparece na folga,
/// depois do ciclo de trabalho e de estudo.
class AgendaDoBoss {
  AgendaDoBoss(this.salvo, DateTime agora) : hoje = _mais(agora, 0);

  final Salvo salvo;
  final DateTime hoje;

  /// Antes disso, a pessoa mal começou: o primeiro boss fica para a próxima
  /// folga. Também é o intervalo mínimo entre dois bosses, para mudar a rotina
  /// não render um a mais.
  static const intervalo = 3;

  /// Sobram pelo menos dois dias de semana entre uma visita e outra.
  static const maisLonga = 5;

  /// Sem os que têm data depois de hoje: a data do celular foi adiantada e
  /// voltou, e eles não podem fechar as visitas que ainda vêm.
  late final List<Duelo> _duelos = [
    for (final d in salvo.progresso.duelos)
      if (diasAte(d.quando, hoje) >= 0) d,
  ];

  /// Se o boss está esperando o herói agora.
  ///
  /// Na versão de teste, ele espera sempre, e dá para enfrentar de novo.
  Visita? get aberta => salvo.teste
      ? Visita(hoje, hoje)
      : switch (_visitaEm(hoje)) {
          final visita? when _duelosEm(visita).isEmpty => visita,
          _ => null,
        };

  /// A luta desta visita, se já aconteceu.
  Duelo? get feito => salvo.teste
      ? null
      : switch (_visitaEm(hoje)) {
          final visita? => _duelosEm(visita).lastOrNull,
          _ => null,
        };

  /// A primeira visita depois da de hoje. Nula só se a rotina não existir.
  Visita? get proxima {
    for (var i = 1; i <= 28; i++) {
      final visita = _visitaEm(_mais(hoje, i));
      if (visita != null && visita.inicio.isAfter(hoje)) return visita;
    }
    return null;
  }

  /// O que está aqui, o que acabou de ser enfrentado ou o próximo. Quem perdeu
  /// tem a revanche, mesmo que o mês já tenha virado.
  Boss get boss {
    if (salvo.teste) return salvo.bossDeTeste ?? Boss.doMes(hoje);
    final visita = _visitaEm(hoje) ?? proxima;
    if (visita == null) return Boss.doMes(hoje);
    if (_duelosEm(visita).lastOrNull case final feito?) return feito.boss;
    final ultimo = salvo.progresso.duelos.lastOrNull;
    return ultimo == null || ultimo.venceu
        ? Boss.doMes(visita.inicio)
        : ultimo.boss;
  }

  /// O que a pessoa fez desde o último boss ou, antes do primeiro, nos últimos
  /// sete dias.
  Colheita get colheita {
    final desde = _duelos.lastOrNull?.quando ?? _mais(hoje, -6);
    final novos = salvo.progresso.registros.where(
      (r) => !r.quando.isBefore(desde),
    );
    return (
      atividades: novos.length,
      xp: novos.fold(0, (soma, r) => soma + r.atividade.xp),
      pontos: novos.fold(
        0,
        (soma, r) =>
            soma +
            r.atividade.livresEm(r.atributo) +
            r.atividade.pontosEm(r.atributo).values.fold(0, (a, b) => a + b),
      ),
    );
  }

  /// Conta também um de amanhã: voltar a data no meio da visita não dá outra
  /// tentativa.
  Iterable<Duelo> _duelosEm(Visita v) => salvo.progresso.duelos.where(
    (d) => diasAte(v.inicio, d.quando) >= 0 && diasAte(d.quando, v.fim) >= 0,
  );

  Visita? _visitaEm(DateTime dia) {
    final rotina = salvo.rotinaEm(dia);
    if (rotina == null) return null;
    final principais = _principais(rotina);
    final visita = principais.any((t) => t.agenda.vezes != null)
        ? _depoisDaSemana(principais, dia)
        : _naFolga(principais, dia);
    if (visita == null || diasAte(rotina.desde, visita.inicio) < intervalo) {
      return null;
    }
    final perto = _duelos.any((d) {
      final antes = diasAte(d.quando, visita.inicio);
      return antes > 0 && antes < intervalo;
    });
    return perto ? null : visita;
  }

  /// O que decide a folga: o trabalho, a casa, o estudo e os afazeres ou, para
  /// quem não tem nenhum deles, os treinos.
  static List<Tarefa> _principais(Rotina rotina) {
    List<Tarefa> de(Set<Atividade> atividades) => [
      for (final t in rotina.tarefas)
        if (atividades.contains(t.atividade)) t,
    ];
    final obrigacoes = de({
      Atividade.trabalho,
      Atividade.procura,
      Atividade.casa,
      Atividade.afazer,
      Atividade.estudoInteiro,
    });
    return obrigacoes.isNotEmpty
        ? obrigacoes
        : de({
            Atividade.academia,
            Atividade.corrida,
            Atividade.misto,
            Atividade.esporte,
          });
  }

  static Visita? _naFolga(List<Tarefa> principais, DateTime dia) {
    final (primeiro, quantos) = folga({
      for (final t in principais) ...t.agenda.dias,
    });
    final passados = (dia.weekday - primeiro) % 7;
    if (passados >= quantos) return null;
    final inicio = _mais(dia, -passados);
    return Visita(inicio, _mais(inicio, quantos - 1));
  }

  /// A maior sequência de dias livres da semana: o primeiro dia e quantos são.
  /// No empate, a do domingo. Sem nenhum dia livre, só o domingo. Quem só marca
  /// hábitos tem o fim de semana.
  static (int primeiro, int quantos) folga(Set<int> ocupados) {
    if (ocupados.isEmpty) return (DateTime.saturday, 2);
    (int, int) melhor = (DateTime.sunday, 1);
    var nota = 0;
    for (var dia = 1; dia <= 7; dia++) {
      final vespera = (dia + 5) % 7 + 1;
      if (ocupados.contains(dia) || !ocupados.contains(vespera)) continue;
      var n = 1;
      while (!ocupados.contains((dia - 1 + n) % 7 + 1)) {
        n++;
      }
      bool tem(int outro) => (outro - dia) % 7 < n;
      final pontos =
          n * 100 +
          (tem(DateTime.sunday) ? 20 : 0) +
          (tem(DateTime.saturday) ? 10 : 0) +
          dia;
      if (pontos > nota) (melhor, nota) = ((dia, min(n, maisLonga)), pontos);
    }
    return melhor;
  }

  /// Com dias que variam, o boss vem no dia seguinte ao último registro da
  /// semana, de quinta em diante, ou no domingo, e fica até o domingo acabar.
  Visita? _depoisDaSemana(List<Tarefa> principais, DateTime dia) {
    final segunda = _mais(dia, 1 - dia.weekday);
    final domingo = _mais(segunda, 6);
    bool terminou(DateTime ate) => principais.every((t) {
      if (t.agenda.vezes case final vezes?) {
        final feitos = salvo.progresso.registros.where(
          (r) =>
              r.tarefa == t.id &&
              diasAte(segunda, r.quando) >= 0 &&
              diasAte(r.quando, ate) > 0,
        );
        return feitos.length >= vezes;
      }
      return t.agenda.dias.every((d) => d < ate.weekday);
    });
    for (var i = 3; i <= 6; i++) {
      final inicio = _mais(segunda, i);
      final pronto = terminou(inicio);
      if (inicio.isAfter(dia)) return null;
      if (pronto || i == 6) {
        return Visita(inicio, domingo, certa: pronto || !inicio.isAfter(hoje));
      }
    }
    return null;
  }
}

/// XP de uma semana inteira da [rotina], sem nenhuma falta.
int xpDaSemana(Rotina rotina) => rotina.xpDaSemana;

/// A força do boss da [visita], em XP: é quanto um herói do tamanho dele teria
/// acumulado.
///
/// O primeiro equivale ao herói depois de uma semana sem nenhuma falta. Cada
/// vitória traz outro com 0,9 semana a mais. É esse passo que decide quanto se
/// vence: quem faz mais que ele por semana deixa o boss para trás, e quem faz
/// menos perde até alcançá-lo. Com 1,2, nem a rotina toda bastava.
///
/// Quem perde encontra o mesmo, e a partir da terceira derrota seguida ele volta
/// mais fraco. Assim, o que a pessoa faz na semana decide a luta em qualquer
/// nível.
///
/// Na versão de teste, ele acompanha o nível escolhido.
int forcaDoBoss(Salvo salvo, Visita visita) {
  if (salvo.teste) return salvo.progresso.xpTotal;
  final rotina = salvo.rotinaEm(visita.inicio)!;
  final semana = xpDaSemana(rotina);
  final duelos = salvo.progresso.duelos;
  if (duelos.isEmpty) {
    final dias = min(7, diasAte(rotina.desde, visita.inicio));
    final antes = _mais(visita.inicio, -7);
    return semana * dias ~/ 7 +
        salvo.progresso.registros
            .where((r) => r.quando.isBefore(antes))
            .fold(0, (soma, r) => soma + r.atividade.xp);
  }
  final ultimo = duelos.last;
  if (ultimo.venceu) return ultimo.forca + semana * 9 ~/ 10;
  final derrotas = duelos.reversed.takeWhile((d) => !d.venceu).length;
  return derrotas < 3 ? ultimo.forca : max(0, ultimo.forca - semana);
}
