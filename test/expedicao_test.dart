import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifebound/atividades.dart';
import 'package:lifebound/avatar.dart';
import 'package:lifebound/expedicao.dart';
import 'package:lifebound/ficha.dart';
import 'package:lifebound/luta.dart';
import 'package:lifebound/progresso.dart';
import 'package:lifebound/rotina.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'balanco_test.dart' as balanco;

final _hoje = DateTime(2027, 1, 4, 12);

Ficha heroi(Classe classe, [int nivel = 7]) =>
    balanco.ficha(nivel, balanco.rotinas.values.elementAt(1), classe);

/// Joga até o fim. [porta] escolhe qual, e as bênçãos são sorteadas. Com
/// [reabrindo], fecha e abre o jogo entre um passo e outro.
Expedicao jogar(
  Ficha f,
  int n,
  int Function(Expedicao e, Random r) porta, {
  bool reabrindo = false,
  DateTime? quando,
  int profundidade = 1,
}) {
  final sorte = Random(n);
  var e = Expedicao(
    f,
    quando: quando ?? _hoje,
    semente: n * 7,
    profundidade: profundidade,
  );
  void reabrir() {
    if (!reabrindo) return;
    final json = jsonDecode(jsonEncode(e.jornada.paraJson()));
    e = Expedicao.continuar(f, Jornada.deJson(json));
  }

  while (true) {
    reabrir();
    final aberta = e.portas[porta(e, sorte)];
    switch (aberta) {
      case final PortaDeMonstro p:
        e.lutar(p);
      case PortaDaFogueira():
        e.descansar();
      case PortaDeEvento(:final evento):
        final ferido = e.vida * 100 < e.vidaMaxima * 50;
        switch (evento) {
          case Evento.bau when !ferido:
            e.abrirBau();
          case Evento.altar when !ferido:
            e.oferecerVida();
          case Evento.mercador when ferido:
            e.comprarCura();
          default:
        }
    }
    expect(e.vida, inInclusiveRange(e.caiu ? 0 : 1, e.vidaMaxima));
    expect(e.moedas, greaterThanOrEqualTo(0));
    if (e.caiu || e.venceu) return e;
    reabrir();
    if (e.ofertas.isNotEmpty) {
      expect(e.ofertas.toSet().length, 3);
      expect(e.ofertas.any(e.bencaos.contains), isFalse);
      e.escolher(e.ofertas[sorte.nextInt(3)]);
    }
    e.avancar();
    // O chefe é a única porta da sala dele.
    expect(e.portas.length, e.noChefe ? 1 : 3);
    // Ninguém chega ao Carcereiro sem lutar.
    if (aberta is! PortaDeMonstro) {
      expect(e.portas, everyElement(isA<PortaDeMonstro>()));
    }
  }
}

/// A porta que alguém atento escolheria.
int atento(Expedicao e, Random _) {
  double nota(Porta p) => switch (p) {
    PortaDeMonstro() => 12 - p.risco.cair - p.risco.perda * .5 + p.premio * 1.5,
    PortaDaFogueira() => min(40, 100 - e.vida * 100 / e.vidaMaxima) * .7 - 4,
    PortaDeEvento() => e.vida * 2 > e.vidaMaxima ? 6 : -2,
  };
  final notas = [for (final p in e.portas) nota(p)];
  return notas.indexOf(notas.reduce(max));
}

void main() {
  test('escolher bem importa, e a profundidade acompanha quem joga', () {
    double vitorias(List<Expedicao> l) =>
        l.where((e) => e.venceu).length / l.length;
    int aoAcaso(Expedicao e, Random r) => r.nextInt(e.portas.length);
    for (final classe in Classe.values) {
      final f = heroi(classe);
      final (bem, mal) = (
        vitorias([for (var n = 0; n < 200; n++) jogar(f, n, atento)]),
        vitorias([for (var n = 0; n < 200; n++) jogar(f, n, aoAcaso)]),
      );
      expect(bem, greaterThan(.45), reason: classe.nome);
      expect(mal, inInclusiveRange(0, bem - .3), reason: classe.nome);

      // Dia após dia, ela desce até a pessoa vencer perto da metade.
      var p = const Progresso([]);
      final lista = <Expedicao>[];
      for (var d = 0; d < 240; d++) {
        final quando = DateTime(2027, 1, 4 + d, 12);
        final funda = AgendaDaExpedicao(p, quando).profundidade;
        final e = jogar(f, d, atento, quando: quando, profundidade: funda);
        p = p.comJornada(e.jornada);
        if (d >= 45) lista.add(e);
      }
      expect(
        vitorias(lista),
        inInclusiveRange(.3, .7),
        reason: '${classe.nome}, ${AgendaDaExpedicao(p, _hoje).profundidade}',
      );
      // Um registro rende de 5 a 12: a vida real continua sendo o principal.
      // A masmorra dura mais que a luta dele, e por isso paga um pouco mais.
      final porDia =
          lista.fold(0, (soma, e) => soma + e.moedasLevadas) / lista.length;
      expect(porDia, inInclusiveRange(8.5, 15), reason: classe.nome);
    }
  });

  test('fechar o jogo a cada passo não muda nada', () {
    final f = heroi(Classe.samurai);
    for (var n = 0; n < 20; n++) {
      final direto = jogar(f, n, atento);
      final aosPedacos = jogar(f, n, atento, reabrindo: true);
      expect(aosPedacos.jornada.paraJson(), direto.jornada.paraJson());
      expect(aosPedacos.bencaos, direto.bencaos);
    }
  });

  test('são dez salas, com um chefe na quinta e o Carcereiro na última', () {
    for (var n = 0; n < 60; n++) {
      final e = Expedicao(heroi(Classe.arqueiro), quando: _hoje, semente: n);
      final comum = <int>[];
      while (true) {
        final monstros = e.portas.whereType<PortaDeMonstro>();
        if (e.noChefe) {
          final p = e.portas.single as PortaDeMonstro;
          expect(p.porte, Porte.chefe);
          expect(p.monstro, e.noFim ? Monstro.carcereiro : Monstro.condenado);
        } else {
          expect(monstros.map((p) => p.monstro.grande), everyElement(isFalse));
          expect(monstros.length, greaterThan(0));
        }
        if (e.sala == Expedicao.salaDoMeio + 1) {
          expect(e.portas.whereType<PortaDaFogueira>(), hasLength(1));
        }
        if (e.noFim) break;
        // Luta em todas, com a vida sempre cheia.
        e
          ..vida = e.vidaMaxima
          ..lutar(
            PortaDeMonstro(
              monstros.first.monstro,
              monstros.first.porte,
              forca: 1,
              premio: 1,
              risco: monstros.first.risco,
            ),
          );
        for (final p in monstros.where((p) => p.porte == Porte.comum).take(1)) {
          comum.add(p.forca);
        }
        // Mesmo lutando em todas, há sempre três bênçãos para escolher.
        expect(e.ofertas.toSet(), hasLength(3));
        e
          ..escolher(e.ofertas.first)
          ..avancar();
      }
      expect(e.sala, 10);
      // Os monstros são mais fortes a cada sala.
      expect(comum, hasLength(8));
      expect(comum, [...comum]..sort());
    }
  });

  test('as bênçãos novas fazem o que dizem', () {
    final f = heroi(Classe.guerreiro);
    Luta luta(Vantagens v) => Luta.daExpedicao(
      f,
      Monstro.ogro,
      forca: 100,
      vida: f.vida,
      vidaMaxima: f.vida,
      vantagens: v,
      sorte: Random(4),
    );
    final revides = [
      for (final g in luta(const Vantagens(casca: true)).golpes)
        if (!g.doHeroi) g.dano,
    ];
    expect(revides.first, 0);
    expect(revides.skip(1), everyElement(greaterThan(0)));

    final e = Expedicao(f, quando: _hoje, semente: 1);
    int danos(Porte porte) {
      e
        ..vida = e.vidaMaxima
        ..fim = null;
      final p = PortaDeMonstro(
        Monstro.ogro,
        porte,
        forca: 100,
        premio: 0,
        risco: const Risco(cair: 0, perda: 0),
      );
      return e.lutar(p).golpes.first.dano;
    }

    final (antes, raro) = (danos(Porte.comum), danos(Porte.raro));
    e.escolher(Bencao.cacador);
    expect(danos(Porte.comum), antes);
    expect(danos(Porte.raro), greaterThan(raro));

    e
      ..escolher(Bencao.vigilia)
      ..vida = 10
      ..avancar();
    expect(e.vida, 10 + e.vidaMaxima * 5 ~/ 100);
  });

  test('trocar de equipamento no caminho mantém a proporção da vida', () {
    final e = Expedicao(heroi(Classe.guerreiro, 6), quando: _hoje, semente: 2);
    e.vida = e.vidaMaxima ~/ 2;
    final forte = Expedicao.continuar(heroi(Classe.guerreiro, 12), e.jornada);
    expect(forte.vidaMaxima, greaterThan(e.vidaMaxima));
    expect(forte.vida / forte.vidaMaxima, closeTo(.5, .01));
  });

  group('as tochas', () {
    final treino = Tarefa(
      atividade: Atividade.academia,
      agenda: const Agenda(todosOsDias),
    );
    DateTime em(int dia, [int hora = 12]) => DateTime(2027, 1, 4 + dia, hora);
    Progresso treinos(int n) => [for (var d = 0; d < n; d++) d]
        .fold(const Progresso([]), (p, d) => p.comRegistro(treino, em(d, 8)));
    Jornada fim(Fim f, DateTime quando, {int moedas = 9}) =>
        Jornada(quando: quando, moedas: moedas, fim: f);
    AgendaDaExpedicao agenda(Progresso p, DateTime agora) =>
        AgendaDaExpedicao(p, agora);

    test('cada registro dá uma, e sobram até três', () {
      expect(agenda(treinos(0), em(0)).podeEntrar, isFalse);
      expect(agenda(treinos(1), em(0)).tochas, 1);
      expect(agenda(treinos(1), em(0)).podeEntrar, isTrue);
      expect(agenda(treinos(9), em(8)).tochas, 3);
      final p = treinos(9).comJornada(fim(Fim.caiu, em(8)));
      expect(agenda(p, em(8)).tochas, 2);
      // As que passaram de três se perderam antes, e não voltam depois.
      expect(agenda(p.comRegistro(treino, em(9)), em(9)).tochas, 3);
    });

    test('dá para gastar todas no mesmo dia, e só elas limitam', () {
      for (final f in Fim.values) {
        var p = treinos(3);
        for (var n = 0; n < 3; n++) {
          expect(agenda(p, em(2, 13 + n)).tochas, 3 - n);
          expect(agenda(p, em(2, 13 + n)).podeEntrar, isTrue);
          p = p.comJornada(fim(f, em(2, 13 + n)));
        }
        expect(p.jornadas, hasLength(3));
        expect(agenda(p, em(2, 20)).podeEntrar, isFalse);
        expect(agenda(p, em(3)).podeEntrar, isFalse);
        // Outro registro acende mais uma.
        p = p.comRegistro(treino, em(3, 8));
        expect(agenda(p, em(3)).tochas, 1);
      }
    });

    test('na versão de teste, elas não acabam', () {
      var p = const Progresso([]).paraTeste;
      for (var n = 0; n < 9; n++) {
        expect(agenda(p, em(0, 8 + n)).tochas, 3);
        p = p.comJornada(fim(Fim.caiu, em(0, 8 + n)));
      }
      expect(agenda(p, em(0, 20)).podeEntrar, isTrue);
    });

    test('a que ficou pela metade continua hoje e acaba amanhã', () {
      final e = Expedicao(heroi(Classe.rogue), quando: em(0, 13), semente: 5)
        ..moedas = 7;
      final p = treinos(1).comJornada(e.jornada);
      final hoje = agenda(p, em(0, 20));
      expect(hoje.emAndamento, isNotNull);
      expect(hoje.podeEntrar, isTrue);
      expect(hoje.tochas, 0);
      expect(p.moedas, 10);
      expect(p.semJornadaAntiga(em(0, 20)).moedas, 10);
      // No outro dia, o herói já voltou com o que achou.
      expect(agenda(p, em(1)).podeEntrar, isFalse);
      final depois = p.semJornadaAntiga(em(1));
      expect(depois.moedas, 17);
      expect(depois.semJornadaAntiga(em(2)).moedas, 17);
    });

    test('cada passo troca o anterior, sem pagar duas vezes', () {
      final e = Expedicao(heroi(Classe.rogue), quando: em(0, 13), semente: 5);
      var p = treinos(1).comJornada(e.jornada);
      e.moedas = 4;
      p = p.comJornada(e.jornada);
      e.irParaCasa();
      p = p.comJornada(e.jornada).comJornada(e.jornada);
      expect(p.jornadas, hasLength(1));
      expect(p.moedas, 14);
      // Mesmo que o dia tenha virado com a tela aberta.
      p = p.semJornadaAntiga(em(1)).comJornada(e.jornada);
      expect(p.moedas, 14);
    });

    test('vencer deixa a masmorra mais funda, e cair, mais rasa', () {
      var p = treinos(9);
      int funda() => agenda(p, em(20)).profundidade;
      expect(funda(), 1);
      for (final (d, f, esperado) in [
        (0, Fim.caiu, 1),
        (1, Fim.venceu, 2),
        (2, Fim.venceu, 3),
        (3, Fim.voltou, 3),
        (4, Fim.caiu, 2),
      ]) {
        p = p.comJornada(fim(f, em(d)));
        expect(funda(), esperado);
      }
      // Fugir sempre do Carcereiro não a deixa fácil para sempre.
      p = p.comJornada(
        Jornada(quando: em(5), sala: Expedicao.salas, fim: Fim.voltou),
      );
      expect(funda(), 3);
      // Ir para casa na porta do Condenado é só voltar.
      p = p.comJornada(Jornada(quando: em(6), sala: 5, fim: Fim.voltou));
      expect(funda(), 3);
    });

    test('as expedições de quando eram cinco salas ainda abrem', () {
      Map<String, Object?> antiga(DateTime quando, Map<String, Object?> mais) =>
          {
            'quando': quando.toIso8601String(),
            'profundidade': 1,
            'moedas': 6,
            ...mais,
          };
      Jornada ler(Map<String, Object?> j) =>
          Jornada.deJson(jsonDecode(jsonEncode(j)));
      // Desistir na porta do guardião, que era a da quinta sala, conta.
      final velha = ler(antiga(em(0), {'sala': 5, 'fim': 'voltou'}));
      var p = treinos(9).comJornada(velha);
      expect(agenda(p, em(9)).profundidade, 2);
      expect(Jornada.deJson(velha.paraJson()).salas, 5);

      // As que ficaram pela metade seguem daqui na masmorra maior.
      for (var sala = 1; sala <= 5; sala++) {
        final meio = ler(
          antiga(em(8, 13), {
            'sala': sala,
            'semente': 77,
            'vida': 50,
            'vidaMaxima': 100,
            'bencaos': ['fio'],
            'ofertas': <String>[],
            'semLuta': false,
            'salaFeita': false,
          }),
        );
        p = treinos(9).comJornada(meio);
        expect(agenda(p, em(8, 20)).emAndamento, isNotNull);
        final e = Expedicao.continuar(heroi(Classe.rogue), meio);
        expect((e.sala, e.moedas, e.noFim), (sala, 6, false));
        expect(e.portas, hasLength(sala == 5 ? 1 : 3));
        expect(e.jornada.salas, Expedicao.salas);
        // Se o dia virar, o herói volta para casa com o que achou.
        expect(p.semJornadaAntiga(em(9)).moedas, p.moedas + 6);
      }
    });

    test('ficam salvas, e o progresso de antes delas ainda abre', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      final e = Expedicao(
        heroi(Classe.arqueiro),
        quando: em(1, 13),
        semente: 8,
        profundidade: 4,
      )..oferecerVida();
      final p = treinos(2)
          .comJornada(fim(Fim.venceu, em(0, 13)))
          .comJornada(e.jornada);
      await Salvo(progresso: p).salvar();
      final lido = (await Salvo.carregar()).progresso;
      expect(
        [for (final j in lido.jornadas) j.paraJson()],
        [for (final j in p.jornadas) j.paraJson()],
      );
      expect(lido.moedas, 29);
      final volta = Expedicao.continuar(e.ficha, lido.jornadas.last);
      expect(volta.ofertas, e.ofertas);
      expect(volta.profundidade, 4);

      final guardado = SharedPreferencesAsync();
      final json = jsonDecode((await guardado.getString('lifebound.v1'))!)
        ..remove('expedicoes');
      await guardado.setString('lifebound.v1', jsonEncode(json));
      final antigo = (await Salvo.carregar()).progresso;
      expect(antigo.jornadas, isEmpty);
      expect(antigo.moedas, 20);
      expect(agenda(antigo, em(1)).tochas, 2);
    });

    test('voltar para hoje não rende outra expedição paga', () {
      final hoje = em(2);
      final p = treinos(5).comJornada(fim(Fim.venceu, em(4, 13)));
      final s = Salvo(progresso: p, diasPulados: 2).semDiasPulados(hoje);
      expect(s.progresso.moedas, p.moedas);
      expect(s.progresso.jornadas.single.quando.isBefore(hoje), isTrue);
      expect(agenda(s.progresso, hoje).tochas, inInclusiveRange(0, 3));
    });
  });

  test('a porta mais difícil para a arma do herói paga mais', () {
    var (resistem, fracos) = (0, 0);
    for (final classe in [Classe.rogue, Classe.feiticeiro]) {
      final f = heroi(classe);
      for (var n = 0; n < 300; n++) {
        final e = Expedicao(f, quando: _hoje, semente: n);
        for (final p in e.portas.cast<PortaDeMonstro>()) {
          expect(p.contra, f.contra(p.monstro));
          // Na primeira sala, qualquer porta paga 1 moeda.
          expect(p.premio, p.contra < 0 ? 2 : 1, reason: p.nome);
          if (p.contra < 0) resistem++;
          if (p.contra > 0) fracos++;
        }
      }
    }
    // A maioria das portas não muda nada.
    expect(resistem / 1800, inInclusiveRange(.1, .25));
    expect(fracos / 1800, inInclusiveRange(.1, .25));
    // Nas salas dos chefes não há outra porta, e eles não resistem a nada.
    for (final m in Monstro.values.where((m) => m.grande)) {
      expect(m.resiste, isNull);
    }
  });

  test('quem cai perde só metade do que achou', () {
    final e = Expedicao(heroi(Classe.guerreiro), quando: _hoje, semente: 1)
      ..moedas = 13;
    // Só entram na bolsa quando a expedição acaba.
    expect(e.moedasLevadas, 0);
    e.fim = Fim.voltou;
    expect(e.moedasLevadas, 13);
    e.fim = Fim.caiu;
    expect(e.moedasLevadas, 6);
  });

  test('a vida entra na luta como estava, e a última força vale uma vez', () {
    final e = Expedicao(heroi(Classe.rogue), quando: _hoje, semente: 3)
      ..escolher(Bencao.ultima)
      ..vida = 5;
    const porta = PortaDeMonstro(
      Monstro.ogro,
      Porte.raro,
      forca: 200,
      premio: 7,
      risco: Risco(cair: 100, perda: 100),
    );
    final luta = e.lutar(porta);
    expect(luta.vidaNoComeco, 5);
    expect(luta.virou, isTrue);
    expect(e.vida, 1);
    expect(e.moedas, 7);
    expect(e.gasta(Bencao.ultima), isTrue);
    e.lutar(porta);
    expect(e.caiu, isTrue);
    expect(e.vida, 0);
  });

  test('a luta do registro continua sempre vencida', () {
    final f = heroi(Classe.arqueiro);
    for (var n = 0; n < 300; n++) {
      final luta = Luta.simular(f, Monstro.ogro, sorte: Random(n));
      expect(luta.venceu, isTrue);
      expect(luta.vidaNoComeco, luta.vidaHeroi);
    }
  });
}
