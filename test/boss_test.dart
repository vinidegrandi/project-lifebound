/// O boss da semana: quando vem, que força tem e o quanto é difícil.
library;

import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifebound/arte_bosses.dart';
import 'package:lifebound/atividades.dart';
import 'package:lifebound/avatar.dart';
import 'package:lifebound/boss.dart';
import 'package:lifebound/equipamento.dart';
import 'package:lifebound/expedicao.dart';
import 'package:lifebound/ficha.dart';
import 'package:lifebound/luta.dart';
import 'package:lifebound/painel_boss.dart';
import 'package:lifebound/progresso.dart';
import 'package:lifebound/rotina.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Dias a partir da segunda-feira 4/1/2027, ao meio-dia.
DateTime dia(int n) => DateTime(2027, 1, 4 + n, 12);

/// Uma rotina que começou na segunda-feira, dia 0, se não disser outro.
Rotina rotina({
  Agenda? trabalho = const Agenda(diasUteis),
  Agenda? treino,
  Treino tipo = Treino.musculacao,
  Agenda? estudo,
  List<Pratica> afazeres = const [],
  Set<Atividade> habitos = const {},
  int desde = 0,
}) => Rotina(
  desde: dia(desde),
  ocupacao: trabalho == null ? Ocupacao.aposentado : Ocupacao.trabalho,
  empregos: [
    if (trabalho != null)
      (nome: 'Tecnologia', atributo: Atributo.inteligencia, agenda: trabalho),
  ],
  afazeres: afazeres,
  treino: treino == null ? Treino.nenhum : tipo,
  agendaDoTreino: treino,
  estudos: {Estudo.lingua: ?estudo},
  habitos: habitos,
);

/// Em que dias o boss está aberto: B sim, . não.
String abertura(Salvo s, {int dias = 14}) => [
  for (var i = 0; i < dias; i++)
    '${i > 0 && i % 7 == 0 ? ' ' : ''}'
        '${AgendaDoBoss(s, dia(i)).aberta == null ? '.' : 'B'}',
].join();

String quando(Rotina r, {int dias = 14}) =>
    abertura(Salvo(rotina: r), dias: dias);

Salvo comRegistros(Salvo s, List<int> dias) {
  final t = s.rotina!.tarefas.first;
  return s.com(
    progresso: dias.fold<Progresso>(
      s.progresso,
      (p, d) => p.comRegistro(t, dia(d)),
    ),
  );
}

Salvo comDuelo(
  Salvo s,
  int d, {
  required bool venceu,
  int forca = 1000,
  Boss boss = Boss.preguica,
}) => s.com(
  progresso: s.progresso.comDuelo((
    boss: boss,
    quando: dia(d),
    forca: forca,
    venceu: venceu,
    sobra: venceu ? 0 : 30,
  )),
);

/// Uma conta rápida de quanto um herói vale na luta, para escolher compras.
/// A classe e o tipo de dano que a pessoa escolheu para ela.
typedef Jeito = (Classe, TipoDeDano);

double poder(Ficha f) =>
    f.dano * f.vida * f.ritmo * (100 + f.critico).toDouble();

void main() {
  group('o boss vem na folga de cada pessoa', () {
    test('o fim de semana, para quem trabalha de segunda a sexta', () {
      expect(quando(rotina()), '.....BB .....BB');
    });

    test('o meio da semana, para quem trabalha no fim de semana', () {
      final r = rotina(trabalho: const Agenda({4, 5, 6, 7, 1}));
      // A primeira folga chega cedo demais: a pessoa mal começou.
      expect(quando(r, dias: 21), '....... .BB.... .BB....');
    });

    test('o estudo também ocupa o dia', () {
      final r = rotina(estudo: const Agenda({6}));
      expect(quando(r), '......B ......B');
    });

    test('sem folga nenhuma, no domingo', () {
      expect(
        quando(rotina(trabalho: const Agenda(todosOsDias))),
        '......B ......B',
      );
    });

    test('os afazeres de quem não trabalha contam como trabalho', () {
      final r = rotina(
        trabalho: null,
        afazeres: const [
          (
            nome: 'Trabalho voluntário',
            atributo: Atributo.estamina,
            agenda: Agenda({5, 6, 7, 1}),
          ),
        ],
        treino: const Agenda({3}),
      );
      expect(quando(r, dias: 21), '....... .BBB... .BBB...');
    });

    test('cuidar da casa também conta como trabalho', () {
      final r = Rotina(
        desde: dia(0),
        ocupacao: Ocupacao.casa,
        treino: Treino.cardio,
        agendaDoTreino: const Agenda({1, 6, 7}),
      );
      expect(quando(r), '.....BB .....BB');
    });

    test('sem trabalho nem estudo, valem os treinos', () {
      final r = rotina(trabalho: null, treino: const Agenda({1, 3, 5}));
      expect(quando(r), '.....BB .....BB');
    });

    test('só com hábitos, no fim de semana', () {
      final r = rotina(trabalho: null, habitos: {Atividade.leitura});
      expect(quando(r), '.....BB .....BB');
    });

    test('a folga pode atravessar a segunda-feira', () {
      final r = rotina(trabalho: const Agenda({3, 4, 5, 6}));
      expect(quando(r), '......B BB....B');
    });

    test('sobram dois dias entre uma visita e outra', () {
      final r = rotina(trabalho: const Agenda({1}));
      expect(quando(r, dias: 21), '....... .BBBBB. .BBBBB.');
    });
  });

  test('quem começa na véspera da folga espera a próxima', () {
    expect(quando(rotina(desde: 2)), '.....BB .....BB');
    expect(quando(rotina(desde: 3)), '....... .....BB');
  });

  group('com dias que variam', () {
    final varia = Salvo(rotina: rotina(trabalho: const Agenda({}, vezes: 4)));

    test('vem no domingo se a semana não fechar', () {
      expect(abertura(varia), '......B ......B');
      expect(abertura(comRegistros(varia, [0, 1, 2])), '......B ......B');
    });

    test('vem no dia seguinte ao último registro, de quinta em diante', () {
      expect(abertura(comRegistros(varia, [0, 1, 2, 4])), '.....BB ......B');
      expect(abertura(comRegistros(varia, [0, 1, 2, 3])), '....BBB ......B');
      final tres = Salvo(rotina: rotina(trabalho: const Agenda({}, vezes: 2)));
      expect(abertura(comRegistros(tres, [0, 1])), '...BBBB ......B');
    });

    test('avisa quando o dia já é certo', () {
      Visita? proxima(Salvo s, int d) => AgendaDoBoss(s, dia(d)).proxima;
      expect(proxima(varia, 0)!.certa, isFalse);
      expect(proxima(varia, 0)!.inicio, DateTime(2027, 1, 10));
      final feita = comRegistros(varia, [0, 1, 2, 4]);
      expect(proxima(feita, 4)!.certa, isTrue);
      expect(proxima(feita, 4)!.inicio, DateTime(2027, 1, 9));
      expect(proxima(Salvo(rotina: rotina()), 0)!.certa, isTrue);
    });
  });

  test('todo boss tem desenho, rosto e troféu', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(artesDosBosses.keys, unorderedEquals(Boss.values));
    for (final boss in Boss.values) {
      for (final arquivo in [boss.arquivo, boss.rosto, boss.trofeu]) {
        await rootBundle.load('assets/images/$arquivo');
      }
      final folha = await decodeImageFromList(
        (await rootBundle.load('assets/images/${boss.arquivo}')).buffer
            .asUint8List(),
      );
      final quadros =
          folha.width ~/ quadroDoBoss.x * (folha.height ~/ quadroDoBoss.y);
      expect(folha.width, quadroDoBoss.x * colunasDoBoss);
      expect(artesDosBosses[boss]!.ultimoQuadro, lessThan(quadros));
    }
  });

  test('é uma tentativa por visita', () {
    final s = Salvo(rotina: rotina());
    for (final venceu in [true, false]) {
      final depois = comDuelo(s, 5, venceu: venceu);
      expect(abertura(depois), '....... .....BB');
      final agenda = AgendaDoBoss(depois, dia(6));
      expect(agenda.feito!.venceu, venceu);
      expect(agenda.proxima!.inicio, DateTime(2027, 1, 16));
      expect(AgendaDoBoss(depois, dia(7)).feito, isNull);
    }
  });

  test('uma luta com data no futuro não fecha as visitas de antes', () {
    final s = comDuelo(Salvo(rotina: rotina()), 19, venceu: true);
    // A data do celular foi adiantada duas semanas e voltou.
    expect(abertura(s), '.....BB .....BB');
    // Voltar um dia dentro da mesma visita não dá outra tentativa.
    expect(AgendaDoBoss(s, dia(19)).aberta, isNull);
    final domingo = comDuelo(Salvo(rotina: rotina()), 6, venceu: false);
    expect(AgendaDoBoss(domingo, dia(5)).aberta, isNull);
  });

  test('cada mês tem o seu boss, e quem perde tem a revanche', () {
    Boss bossEm(Salvo s, int d) => AgendaDoBoss(s, dia(d)).boss;
    final s = Salvo(rotina: rotina());
    const mes = {5: Boss.preguica, 33: Boss.hidra, 61: Boss.dragao};
    for (final MapEntry(key: d, value: boss) in mes.entries) {
      expect(bossEm(s, d), boss);
    }
    // Em maio, a lista recomeça.
    expect(bossEm(s, 96), Boss.relogio);
    expect(bossEm(s, 118), Boss.preguica);
    // O sábado 30/1 é o último de janeiro.
    final ganhou = comDuelo(s, 26, venceu: true);
    expect(bossEm(ganhou, 27), Boss.preguica);
    expect(bossEm(ganhou, 28), Boss.hidra);
    final perdeu = comDuelo(s, 26, venceu: false);
    expect(bossEm(perdeu, 28), Boss.preguica);
    expect(bossEm(comDuelo(perdeu, 33, venceu: true), 35), Boss.hidra);
  });

  test('mudar a rotina não rende um boss a mais', () {
    // Trabalhava de segunda a sexta e passa a folgar na segunda e na terça.
    final s = comDuelo(
      Salvo(
        rotina: rotina(),
        troca: (
          rotina: rotina(trabalho: const Agenda({3, 4, 5, 6, 7})),
          inicio: DateTime(2027, 1, 11),
        ),
      ),
      6,
      venceu: true,
    );
    expect(abertura(s, dias: 21), '....... ....... BB.....');
  });

  group('a força do boss', () {
    final r = rotina(treino: const Agenda({1, 3, 5}));
    final semana = xpDaSemana(r);
    Visita sabado(int n) =>
        Visita(DateTime(2027, 1, 9 + 7 * n), DateTime(2027, 1, 10 + 7 * n));

    test('a primeira é a de uma semana inteira sem faltas', () {
      expect(semana, 5 * 30 + 3 * 40);
      final s = Salvo(rotina: r);
      // De segunda a sábado passaram cinco dias.
      expect(forcaDoBoss(s, sabado(0)), semana * 5 ~/ 7);
      // O que a pessoa faz na semana não muda o boss dela.
      expect(
        forcaDoBoss(comRegistros(s, [0, 1, 2, 3, 4]), sabado(0)),
        semana * 5 ~/ 7,
      );
      // O que veio antes conta, para quem já jogava.
      expect(
        forcaDoBoss(comRegistros(s, [0, 1, 2, 3, 4]), sabado(1)),
        semana + 150,
      );
    });

    test('sobe com a vitória, fica na derrota e cai na terceira seguida', () {
      var s = comDuelo(Salvo(rotina: r), 5, venceu: true);
      expect(forcaDoBoss(s, sabado(1)), 1000 + semana * 9 ~/ 10);
      s = comDuelo(s, 12, venceu: false);
      expect(forcaDoBoss(s, sabado(2)), 1000);
      s = comDuelo(s, 19, venceu: false);
      expect(forcaDoBoss(s, sabado(3)), 1000);
      s = comDuelo(s, 26, venceu: false);
      expect(forcaDoBoss(s, sabado(4)), 1000 - semana);
      s = comDuelo(s, 33, venceu: false, forca: 1000 - semana);
      expect(forcaDoBoss(s, sabado(5)), 1000 - 2 * semana);
      s = comDuelo(s, 40, venceu: false, forca: 100);
      expect(forcaDoBoss(s, sabado(6)), 0);
    });

    test('cresce sem degraus', () {
      for (final boss in Boss.values) {
        for (var xp = 0; xp < 30000; xp += 10) {
          final a = FichaDoBoss(boss, xp);
          final b = FichaDoBoss(boss, xp + 10);
          expect(b.vida, greaterThanOrEqualTo(a.vida));
          expect(b.vida, lessThan(a.vida * 1.05));
          expect(b.dano, greaterThanOrEqualTo(a.dano));
        }
      }
    });
  });

  test('a vitória rende moedas e um troféu, e a derrota não custa nada', () {
    const p = Progresso([]);
    Progresso com(bool venceu) =>
        comDuelo(const Salvo(progresso: p), 0, venceu: venceu).progresso;
    expect(com(true).moedas, Boss.premio);
    expect(com(true).trofeus, {Boss.preguica});
    expect(com(true).nivel, p.nivel);
    expect(com(false).moedas, 0);
    expect(com(false).trofeus, isEmpty);
    expect(com(false).xp, p.xp);
  });

  test('as lutas contra o boss ficam salvas', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    var s = Salvo(rotina: rotina());
    s = comDuelo(s, 5, venceu: false, forca: 270);
    s = comDuelo(s, 12, venceu: true, forca: 270);
    await s.salvar();
    final lido = (await Salvo.carregar()).progresso;
    expect(lido.duelos, s.progresso.duelos);
    // Nenhuma outra mudança apaga as lutas.
    final t = s.rotina!.tarefas.first;
    final arma = itensDaLoja(Classe.guerreiro, Vaga.arma)[1];
    final depois = lido
        .comRegistro(t, dia(13))
        .comPontos(const {})
        .comCompra(arma);
    expect(depois.duelos, s.progresso.duelos);
  });

  test('o progresso de antes do boss continua sendo lido', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
          'lifebound.v1':
              '{"registros":[{"atividade":"academia",'
              '"quando":"2026-12-24T07:00:00.000"}],"diasPulados":0}',
        });
    final lido = (await Salvo.carregar()).progresso;
    expect(lido.registros, hasLength(1));
    expect(lido.duelos, isEmpty);
  });

  group('a luta', () {
    Ficha heroi(Classe c, {int nivel = 5}) => Ficha(
      {for (final a in Atributo.values) a: 5 + 5 * nivel},
      nivel: nivel,
      classe: c,
      equipamento: Equipamento.inicial(c),
    );

    test('é longa, tem dois especiais e o herói pode cair', () {
      var vitorias = 0;
      for (final c in Classe.values) {
        for (var i = 0; i < 200; i++) {
          final boss = FichaDoBoss(Boss.values[i % Boss.values.length], 1200);
          final luta = Luta.contraBoss(heroi(c), boss, sorte: Random(i));
          final golpes = luta.golpes;
          final doBoss = golpes.where((g) => !g.doHeroi).toList();
          final especiais = golpes.where((g) => g.doHeroi && g.especial);
          expect(luta.vidaMonstro, boss.vida);
          expect(golpes.any((g) => g.virada), isFalse);
          expect(golpes.last.vidaRestante, 0);
          expect(golpes.where((g) => g.vidaRestante == 0), hasLength(1));
          for (final (n, g) in doBoss.indexed) {
            expect(g.especial, (n + 1) % boss.boss.golpesAtePesado == 0);
          }
          if (luta.venceu) {
            vitorias++;
            expect(luta.sobra, 0);
            expect(especiais, hasLength(2));
          } else {
            expect(luta.sobra, inInclusiveRange(1, 99));
          }
        }
      }
      // Nem impossível nem de graça, com 200 lutas de cada classe.
      final lutas = 200 * Classe.values.length;
      expect(vitorias / lutas, inInclusiveRange(0.2, 0.95));
    });
  });

  test('o golpe pesado do Dragão cresce a cada vez', () {
    double media(Boss boss, int vez) {
      final danos = <int>[];
      for (var i = 0; i < 400; i++) {
        final luta = Luta.contraBoss(
          // Aguenta muito e bate pouco, para a luta render vários golpes.
          const Ficha({Atributo.estamina: 500}, nivel: 5),
          FichaDoBoss(boss, 1900),
          sorte: Random(i),
        );
        final pesados = luta.golpes.where((g) => !g.doHeroi && g.especial);
        danos.add(pesados.elementAt(vez - 1).dano);
      }
      return danos.reduce((a, b) => a + b) / danos.length;
    }

    for (final boss in Boss.values) {
      final comum = FichaDoBoss(boss, 1900).dano;
      for (final vez in [1, 2]) {
        expect(
          media(boss, vez) / comum,
          closeTo(boss.pesado + boss.aumento * (vez - 1), .05),
          reason: '${boss.name}, golpe pesado $vez',
        );
      }
    }
    expect(Boss.values.where((b) => b.aumento > 0), [Boss.dragao]);
  });

  test('cada boss é um pouco fraco a um tipo de dano e não pune o outro', () {
    for (final tipo in TipoDeDano.values) {
      expect(Boss.values.where((b) => b.fraqueza == tipo), hasLength(2));
    }
    // A mesma pessoa, com uma arma física e uma mágica de força igual.
    Ficha com(Arma arma) => Ficha(
      const {Atributo.forca: 60, Atributo.inteligencia: 60},
      nivel: 5,
      classe: Classe.feiticeiro,
      equipamento: Equipamento.inicial(Classe.feiticeiro).com(arma),
    );
    for (final boss in Boss.values) {
      for (final arma in [Arma.montante, Arma.cajadoDoVazio]) {
        final f = com(arma);
        final muda = arma.causa == boss.fraqueza ? Ficha.vantagemNoBoss : 0;
        expect(f.contraBoss(boss), muda);
        var (soma, n) = (0, 0);
        for (var i = 0; i < 300; i++) {
          final luta = Luta.contraBoss(
            f,
            FichaDoBoss(boss, 60000),
            sorte: Random(i),
          );
          expect(luta.contra, muda);
          final g = luta.golpes.first;
          soma += g.critico ? g.dano ~/ 2 : g.dano;
          n++;
        }
        expect(soma / n / f.dano, closeTo(1 + muda / 100, .03));
      }
    }
  });

  test('a semana da pessoa decide a luta, em toda classe', () {
    const util = Agenda(diasUteis);
    final rotinas = [
      rotina(treino: const Agenda({1, 3, 5}), habitos: {Atividade.leitura}),
      rotina(treino: const Agenda({1, 2, 4, 5}), tipo: Treino.misto),
      rotina(
        trabalho: null,
        estudo: util,
        treino: const Agenda({2, 4, 6}),
        habitos: {Atividade.sono},
      ),
      rotina(
        trabalho: null,
        afazeres: const [
          (
            nome: 'Horta ou jardim',
            atributo: Atributo.forca,
            agenda: Agenda({1, 3, 5}),
          ),
          (
            nome: 'Xadrez ou cartas',
            atributo: Atributo.inteligencia,
            agenda: Agenda({2, 4}),
          ),
        ],
        treino: const Agenda({1, 3, 5}),
        tipo: Treino.cardio,
        habitos: {Atividade.leitura},
      ),
    ];
    const semanas = 26;
    final contra = {
      for (final parte in const [.5, 1.0])
        parte: {for (final b in Boss.values) b: <bool>[]},
    };

    /// Uma pessoa que cumpre a [parte] da rotina, gasta os pontos no que o seu
    /// jeito de lutar usa, compra o que mais ajuda e enfrenta todos os bosses.
    List<bool> jogar(Rotina r, Jeito jeito, double parte, int semente) {
      final (classe, causa) = jeito;
      final sorte = Random(semente);
      var s = Salvo(
        rotina: r,
        avatar: Avatar(classe: classe),
      );
      final usados = [
        causa == TipoDeDano.magico ? Atributo.inteligencia : Atributo.forca,
        Atributo.destreza,
        Atributo.estamina, //
      ];
      final resultado = <bool>[];
      for (var d = 0; d < semanas * 7; d++) {
        for (final t in r.tarefas) {
          final semana = Semana(t, s.progresso.registros, r.desde, dia(d));
          if (semana.situacao == Situacao.aberta &&
              sorte.nextDouble() < parte) {
            s = s.com(progresso: s.progresso.comRegistro(t, dia(d)));
            // Com a tocha, quase sempre vem uma expedição.
            if (sorte.nextDouble() < .7) {
              s = s.com(
                progresso: s.progresso.comJornada(
                  Jornada(quando: dia(d), moedas: 13, fim: Fim.voltou),
                ),
              );
            }
          }
        }
        final visita = AgendaDoBoss(s, dia(d)).aberta;
        if (visita == null || dia(d).weekday != DateTime.sunday) continue;
        var p = s.progresso;
        while (p.pontosLivres > 0) {
          final fraco = usados.reduce(
            (a, b) => p.valor(a) <= p.valor(b) ? a : b,
          );
          p = p.comPontos({fraco: 1});
        }
        var veste = s.avatar!.equipamento;
        while (true) {
          (double, Item)? melhor;
          for (final vaga in Vaga.values) {
            for (final item in [
              ...itensDaLoja(classe, vaga),
              // O chapéu do feiticeiro serve a qualquer classe.
              if (vaga == Vaga.cabeca && causa == TipoDeDano.magico)
                ...itensDaLoja(Classe.feiticeiro, vaga),
            ]) {
              if (p.tem(item) ||
                  (item is Arma && item.causa != causa) ||
                  item.preco > p.moedas ||
                  !p.podeUsar(item, classe)) {
                continue;
              }
              final ganho =
                  poder(Ficha.de(p, s.avatar!.vestindo(veste.com(item)))) /
                      poder(Ficha.de(p, s.avatar!.vestindo(veste))) -
                  1;
              final nota = ganho / item.preco;
              if (nota > (melhor?.$1 ?? 0)) melhor = (nota, item);
            }
          }
          if (melhor == null) break;
          p = p.comCompra(melhor.$2);
          veste = veste.com(melhor.$2);
        }
        s = s.com(progresso: p, avatar: s.avatar!.vestindo(veste));
        final forca = forcaDoBoss(s, visita);
        final boss = AgendaDoBoss(s, dia(d)).boss;
        final heroi = Ficha.de(p, s.avatar!);
        final luta = Luta.contraBoss(
          heroi,
          FichaDoBoss(boss, forca),
          sorte: sorte,
        );
        resultado.add(luta.venceu);
        // E se, neste mesmo dia, fosse outro?
        for (final outro in Boss.values) {
          contra[parte]![outro]!.addAll([
            for (var i = 0; i < 3; i++)
              Luta.contraBoss(
                heroi,
                FichaDoBoss(outro, forca),
                sorte: sorte,
              ).venceu,
          ]);
        }
        s = s.com(
          progresso: p.comDuelo((
            boss: boss,
            quando: dia(d),
            forca: forca,
            venceu: luta.venceu,
            sobra: luta.sobra,
          )),
        );
      }
      expect(resultado, hasLength(semanas));
      return resultado;
    }

    double media(Iterable<bool> l) => l.where((v) => v).length / l.length;
    // Toda classe pode lutar com força ou com magia, menos o feiticeiro.
    final jeitos = <Jeito>[
      for (final causa in TipoDeDano.values)
        for (final classe in Classe.values)
          if (classe != Classe.feiticeiro || causa == TipoDeDano.magico)
            (classe, causa),
    ];
    final vitorias = <double, Map<Jeito, double>>{
      for (final parte in const [.5, 1.0])
        parte: {
          for (final jeito in jeitos)
            jeito: media([
              for (final (i, r) in rotinas.indexed)
                for (var n = 0; n < 8; n++)
                  ...jogar(r, jeito, parte, n * 100 + i),
            ]),
        },
    };
    final motivo = '$vitorias';
    for (final v in vitorias[1.0]!.values) {
      // Quem cumpre a rotina quase nunca perde, seja qual for a build.
      expect(v, greaterThan(.8), reason: motivo);
    }
    for (final v in vitorias[.5]!.values) {
      expect(v, inInclusiveRange(.4, .75), reason: motivo);
    }
    // Nenhum boss é muito mais fácil que os outros.
    for (final MapEntry(key: parte, value: bosses) in contra.entries) {
      final chances = {
        for (final MapEntry(:key, :value) in bosses.entries) key: media(value),
      };
      final (menor, maior) = (
        chances.values.reduce(min),
        chances.values.reduce(max),
      );
      expect(maior - menor, lessThan(.1), reason: '$parte: $chances');
    }
  });

  testWidgets('a tela do boss mostra a espera, a luta e o resultado', (
    tester,
  ) async {
    final letra = FontLoader('Jersey')
      ..addFont(rootBundle.load('assets/fonts/Jersey10-Regular.ttf'));
    await tester.runAsync(letra.load);
    final toques = <String>[];
    Future<void> abrir(
      Salvo s,
      int d, {
      double largura = 390,
      bool lutando = false,
      int parados = 0,
    }) async {
      final agenda = AgendaDoBoss(s, dia(d));
      toques.clear();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Jersey'),
          home: Material(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: largura - 40,
                height: PainelBoss.altura - 20,
                child: PainelBoss(
                  agenda: agenda,
                  boss: FichaDoBoss(agenda.boss, 1200),
                  heroi: Ficha.de(s.progresso, const Avatar()),
                  pontosLivres: parados,
                  lutando: lutando,
                  resultado: agenda.feito,
                  aoDistribuir: () => toques.add('distribuir'),
                  aoEnfrentar: () => toques.add('enfrentar'),
                  aoVoltar: () => toques.add('voltar'),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final s = comRegistros(Salvo(rotina: rotina()), [0, 1, 2]);
    for (final largura in [320.0, 390.0, 480.0]) {
      await abrir(s, 3, largura: largura);
      expect(find.textContaining('Chega no sábado.'), findsOneWidget);
      expect(
        find.textContaining('3 atividades, +90\u00A0XP e +6\u00A0pontos'),
        findsOneWidget,
      );
      expect(find.text('Enfrentar'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Voltar ao refúgio'));

      await abrir(s, 5, largura: largura);
      expect(find.textContaining('Fica até domingo.'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Enfrentar'));
      expect(toques, ['enfrentar']);
      // Com pontos parados, ele avisa antes da única tentativa.
      for (final n in [1, 125]) {
        await abrir(s, 5, largura: largura, parados: n);
        expect(find.textContaining('Você tem $n ponto'), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Distribuir'));
        await tester.tap(find.bySemanticsLabel('Enfrentar'));
        expect(toques, ['distribuir', 'enfrentar']);
      }
      await abrir(s, 3, largura: largura, parados: 5);
      expect(find.text('Distribuir'), findsNothing);
      await abrir(s, 6, largura: largura);
      expect(find.textContaining('Só até hoje.'), findsOneWidget);
      await abrir(s, 6, largura: largura, lutando: true);
      expect(find.text('Enfrentar'), findsNothing);

      await abrir(comDuelo(s, 5, venceu: true), 5, largura: largura);
      expect(find.textContaining('O troféu já está'), findsOneWidget);
      expect(find.textContaining('sábado, 16/01, mais forte'), findsOneWidget);
      var derrotas = comDuelo(s, 5, venceu: false);
      await abrir(derrotas, 5, largura: largura);
      expect(find.textContaining('30% da vida'), findsOneWidget);
      expect(find.textContaining('com a mesma força'), findsOneWidget);
      derrotas = comDuelo(derrotas, 12, venceu: false);
      derrotas = comDuelo(derrotas, 19, venceu: false);
      await abrir(derrotas, 20, largura: largura);
      expect(find.textContaining('mais fraco'), findsOneWidget);

      for (final boss in Boss.values) {
        // Perdeu na semana anterior: agora é a revanche.
        final volta = comDuelo(s, -2, venceu: false, boss: boss);
        await abrir(volta, 3, largura: largura);
        expect(find.text(boss.titulo), findsOneWidget);
        expect(find.textContaining(boss.dica), findsOneWidget);
        await abrir(
          comDuelo(volta, 5, venceu: true, boss: boss),
          5,
          largura: largura,
        );
        expect(find.textContaining('${boss.nome} caiu!'), findsOneWidget);
      }
    }
  });

  testWidgets('o rosto do boss só aparece no refúgio quando ele está lá', (
    tester,
  ) async {
    Future<void> abrir(Salvo s, int d) => tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: BotaoDoBoss(agenda: AgendaDoBoss(s, dia(d)), aoTocar: () {}),
        ),
      ),
    );
    final s = Salvo(rotina: rotina());
    for (var d = 0; d < 14; d++) {
      await abrir(s, d);
      final aqui = d % 7 >= 5;
      expect(find.text('Boss!'), aqui ? findsOneWidget : findsNothing);
      expect(find.byType(Image), aqui ? findsOneWidget : findsNothing);
    }
    // Depois da luta, vencida ou perdida, ele vai embora.
    for (final venceu in [true, false]) {
      await abrir(comDuelo(s, 5, venceu: venceu), 5);
      expect(find.byType(Image), findsNothing);
    }
  });

  test('o menu diz quando o boss chega', () {
    String prazo(Salvo s, int d) => prazoDoBoss(AgendaDoBoss(s, dia(d))).$1;
    final s = Salvo(rotina: rotina());
    expect(prazo(s, 0), '5 dias');
    expect(prazo(s, 4), 'amanhã');
    expect(prazo(s, 5), 'Boss!');
    expect(prazo(comDuelo(s, 5, venceu: true), 5), '7 dias');
    final variam = Salvo(rotina: rotina(trabalho: const Agenda({}, vezes: 5)));
    expect(prazo(variam, 1), 'até dom');
  });

  test('na versão de teste, o boss escolhido espera sempre, no nível dela', () {
    final s = Salvo(
      rotina: rotina(),
      progresso: const Progresso([]).paraTeste.comNivel(12, rotina()),
      bossDeTeste: Boss.hidra,
    );
    for (var d = 0; d < 7; d++) {
      final agenda = AgendaDoBoss(s, dia(d));
      final visita = agenda.aberta!;
      final forca = forcaDoBoss(s, visita);
      expect(
        (agenda.boss, FichaDoBoss(agenda.boss, forca).nivel),
        (Boss.hidra, 12),
      );
      final depois = AgendaDoBoss(
        s.com(
          progresso: s.progresso.comDuelo((
            boss: Boss.hidra,
            quando: dia(d),
            forca: forca,
            venceu: false,
            sobra: 10,
          )),
        ),
        dia(d),
      );
      expect((depois.aberta != null, depois.feito), (true, null));
    }
  });
}
