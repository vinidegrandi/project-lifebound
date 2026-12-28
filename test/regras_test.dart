import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifebound/arte_itens.dart';
import 'package:lifebound/atividades.dart';
import 'package:lifebound/avatar.dart';
import 'package:lifebound/avatar_arte.dart';
import 'package:lifebound/boss.dart';
import 'package:lifebound/equipamento.dart';
import 'package:lifebound/expedicao.dart';
import 'package:lifebound/ficha.dart';
import 'package:lifebound/formulario.dart';
import 'package:lifebound/luta.dart';
import 'package:lifebound/main.dart';
import 'package:lifebound/momento.dart';
import 'package:lifebound/orientacao.dart';
import 'package:lifebound/painel_ajustes.dart';
import 'package:lifebound/painel_atributos.dart';
import 'package:lifebound/painel_heroi.dart';
import 'package:lifebound/painel_loja.dart';
import 'package:lifebound/painel_menu.dart';
import 'package:lifebound/painel_refugios.dart';
import 'package:lifebound/painel_santuario.dart';
import 'package:lifebound/progresso.dart';
import 'package:lifebound/refugios.dart';
import 'package:lifebound/rotina.dart';
import 'package:lifebound/tela.dart';
import 'package:lifebound/tela_inicial.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Com a letra do jogo, para saber se o texto cabe mesmo na tela.
final _comALetraDoJogo = ThemeData(fontFamily: 'Jersey');

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final letra = FontLoader('Jersey')
      ..addFont(rootBundle.load('assets/fonts/Jersey10-Regular.ttf'));
    await letra.load();
  });

  Tarefa tarefa(
    Atividade a, {
    Agenda agenda = const Agenda(todosOsDias),
    Atributo? atributo,
    String? id,
  }) => Tarefa(atividade: a, agenda: agenda, atributo: atributo, id: id);

  Progresso comTreinos(int n) {
    var p = const Progresso([]);
    for (var i = 0; i < n; i++) {
      p = p.comRegistro(
        tarefa(Atividade.academia),
        DateTime(2026, 1, 1 + i, 7),
      );
    }
    return p;
  }

  /// Dias a partir da segunda-feira 21/12/2026, sempre ao meio-dia.
  DateTime dia(int n) => DateTime(2026, 12, 21 + n, 12);

  /// Registra tudo o que a tarefa deixar em cada dia, menos nos que a pessoa
  /// [falta]. X registrou, - faltou e . estava fechada.
  String simular(
    Tarefa t,
    int dias, {
    Set<int> falta = const {},
    int desde = 0,
  }) {
    var p = const Progresso([]);
    final resultado = StringBuffer();
    for (var i = desde; i < dias; i++) {
      if (i > desde && i % 7 == 0) resultado.write(' ');
      final semana = Semana(t, p.registros, dia(desde), dia(i));
      if (semana.situacao != Situacao.aberta) {
        resultado.write('.');
      } else if (falta.contains(i)) {
        resultado.write('-');
      } else {
        resultado.write('X');
        p = p.comRegistro(t, dia(i));
      }
    }
    return resultado.toString();
  }

  test('com dias fixos, a atividade só abre neles', () {
    final treino = tarefa(Atividade.academia, agenda: const Agenda({1, 3, 5}));
    expect(simular(treino, 14), 'X.X.X.. X.X.X..');
  });

  test('um dia perdido não volta', () {
    final treino = tarefa(Atividade.academia, agenda: const Agenda({1, 3, 5}));
    expect(simular(treino, 14, falta: {0}), '-.X.X.. X.X.X..');
    expect(simular(treino, 14, falta: {4}), 'X.X.-.. X.X.X..');
    // Quem responde na quinta não perdeu a segunda e a quarta.
    expect(
      Semana(treino, const [], dia(3), dia(3)).casas,
      isNot(contains(Casa.perdida)),
    );
  });

  test('mudar as respostas só vale na segunda e não rende registros', () {
    Rotina com(Treino treino, Set<int> dias) => Rotina(
      desde: dia(1),
      ocupacao: Ocupacao.estudante,
      treino: treino,
      agendaDoTreino: Agenda(dias),
    );
    Salvo registrar(Salvo s, DateTime quando) => s.com(
      progresso: s.progresso.comRegistro(
        s.rotinaEm(quando)!.tarefas.single,
        quando,
      ),
    );
    Situacao treino(Salvo s, int n) => Semana(
      s.rotinaEm(dia(n))!.tarefas.single,
      s.progresso.registros,
      dia(1),
      dia(n),
    ).situacao;

    // Antes do primeiro registro, dá para corrigir na hora.
    var s = const Salvo(
      nome: 'Artur',
      diasPulados: 1,
    ).comRotina(com(Treino.cardio, {2, 4}), dia(1));
    expect(s.inicioDaTroca(dia(1)), isNull);
    s = s.comRotina(com(Treino.musculacao, {2, 4}), dia(1));
    expect(s.rotinaEm(dia(1))!.treino, Treino.musculacao);

    s = registrar(s, dia(1));
    s = s.comRotina(com(Treino.cardio, {2, 3, 6}), dia(1));
    expect(s.troca!.inicio, DateTime(2026, 12, 28));
    // Na mesma semana, continua a musculação já feita, nos mesmos dias.
    expect(treino(s, 1), Situacao.feita);
    expect(treino(s, 2), Situacao.folga);
    expect(
      s.rotinaEm(DateTime(2026, 12, 27, 23, 59))!.treino.name,
      'musculacao',
    );
    expect(s.rotinaEm(DateTime(2026, 12, 28))!.treino, Treino.cardio);
    expect(treino(s, 8), Situacao.aberta);
    // O que já foi ganho fica, e o resto do que estava salvo também.
    expect(s.progresso.valor(Atributo.forca), 6);
    expect((s.nome, s.diasPulados), ('Artur', 1));

    // Depois que a mudança vale, a próxima também espera a segunda.
    final outra = s.comRotina(com(Treino.misto, {1}), dia(8));
    expect(outra.rotinaEm(dia(8))!.treino, Treino.cardio);
    expect(outra.troca!.inicio, DateTime(2027, 1, 4));
    // Voltar às respostas de antes desfaz a mudança.
    expect(s.comRotina(s.rotina!, dia(2)).troca, isNull);
  });

  test('com dias que variam, os treinos têm descanso', () {
    String vezes(Atividade a, int n) =>
        simular(tarefa(a, agenda: Agenda(const {1}, vezes: n)), 14);
    expect(vezes(Atividade.academia, 3), 'X.X.X.. X.X.X..');
    expect(vezes(Atividade.esporte, 4), 'XX.XX.. XX.XX..');
    expect(vezes(Atividade.corrida, 5), 'XXXXX.. XXXXX..');
    expect(vezes(Atividade.trabalho, 3), 'XXX.... XXX....');
  });

  test('a semana mostra os dias e quando a atividade volta', () {
    final treino = tarefa(Atividade.academia, agenda: const Agenda({1, 3, 5}));
    final p = const Progresso([]).comRegistro(treino, dia(2));
    Semana em(int n) => Semana(treino, p.registros, dia(0), dia(n));
    expect(em(2).situacao, Situacao.feita);
    expect(em(2).feitas, 1);
    // A segunda perdida não abre a quinta.
    expect(em(2).volta, 'sex');
    expect(em(4).volta, 'seg');
    // Na segunda, já vale outra rotina.
    expect(
      Semana(treino, p.registros, dia(0), dia(4), ate: dia(7)).volta,
      isNull,
    );
    expect(em(2).casas, [
      Casa.perdida, Casa.vazia, Casa.feita, Casa.vazia, //
      Casa.marcada, Casa.vazia, Casa.vazia,
    ]);
    // Virou meia-noite, virou o dia.
    Semana as(DateTime quando) => Semana(
      tarefa(Atividade.leitura),
      const Progresso([])
          .comRegistro(
            tarefa(Atividade.leitura),
            DateTime(2026, 12, 24, 23, 50),
          )
          .registros,
      dia(0),
      quando,
    );
    expect(as(DateTime(2026, 12, 24, 23, 59)).situacao, Situacao.feita);
    expect(as(DateTime(2026, 12, 25, 0, 1)).situacao, Situacao.aberta);
  });

  test('quem não trabalha tem afazeres, que rendem como um emprego', () {
    Rotina de(
      Ocupacao o, {
      List<Pratica> trabalho = const [],
      List<Pratica> afazeres = const [],
    }) => Rotina(
      desde: dia(0),
      ocupacao: o,
      empregos: trabalho,
      afazeres: afazeres,
    );
    int naSemana(Rotina r, int Function(Atividade) rende) => r.tarefas.fold(
      0,
      (soma, t) => soma + rende(t.atividade) * t.agenda.porSemana,
    );
    final escritorio = de(
      Ocupacao.trabalho,
      trabalho: const [
        (
          nome: 'Tecnologia',
          atributo: Atributo.inteligencia,
          agenda: Agenda(diasUteis),
        ),
      ],
    );
    final aposentado = de(
      Ocupacao.aposentado,
      afazeres: const [
        (
          nome: 'Tocar um instrumento',
          atributo: Atributo.destreza,
          agenda: Agenda({1, 3, 5}),
        ),
        (
          nome: 'Trabalho voluntário',
          atributo: Atributo.estamina,
          agenda: Agenda({2, 4}),
        ),
      ],
    );
    expect(
      naSemana(aposentado, (a) => a.xp),
      naSemana(escritorio, (a) => a.xp),
    );
    expect(
      naSemana(aposentado, (a) => a.moedas),
      naSemana(escritorio, (a) => a.moedas),
    );
    // Um não fecha o dia do outro.
    final [musica, voluntario] = aposentado.tarefas;
    final p = const Progresso([]).comRegistro(musica, dia(0));
    expect(
      Semana(musica, p.registros, dia(0), dia(0)).situacao,
      Situacao.feita,
    );
    expect(
      Semana(voluntario, p.registros, dia(0), dia(1)).situacao,
      Situacao.aberta,
    );
    expect(p.valor(Atributo.destreza), Progresso.valorInicial + 1);
    expect(p.valor(Atributo.inteligencia), Progresso.valorInicial + 1);
    // Cada atributo tem o seu monstro, e nenhum deles é o de um trabalho.
    // Nenhum dá sorte, que só vem do sono, da calça e dos pontos livres.
    final deles = Atributo.values.toSet()..remove(Atributo.sorte);
    final monstros = {
      for (final a in deles)
        Tarefa(
          atividade: Atividade.afazer,
          atributo: a,
          agenda: const Agenda({1}),
        ).monstro,
    };
    expect(monstros, {
      Monstro.mandragora,
      Monstro.aranha,
      Monstro.rei,
      Monstro.troll,
    });
    expect({for (final (a, _) in afazeres.values) a}, deles);
    // A rotina é salva com eles, e a de antes deles ainda abre.
    final json = aposentado.paraJson();
    Rotina ler() =>
        Rotina.deJson(jsonDecode(jsonEncode(json)) as Map<String, dynamic>);
    expect(ler().tarefas.map((t) => t.id), aposentado.tarefas.map((t) => t.id));
    json.remove('afazeres');
    expect(ler().tarefas, isEmpty);
  });

  test('procurar emprego e cuidar da casa não rendem mais que trabalhar', () {
    Rotina de(Ocupacao ocupacao, List<Agenda> agendas) => Rotina(
      desde: dia(0),
      ocupacao: ocupacao,
      afazeres: [
        for (final a in agendas)
          (nome: 'Horta ou jardim', atributo: Atributo.forca, agenda: a),
      ],
    );
    const tercaEQuinta = Agenda({2, 4});
    for (final (ocupacao, atividade) in [
      (Ocupacao.desempregado, Atividade.procura),
      (Ocupacao.casa, Atividade.casa),
    ]) {
      for (final agendas in const [
        <Agenda>[],
        [tercaEQuinta],
        [
          Agenda({6, 7}),
        ],
        [
          Agenda({3}),
        ],
        [
          Agenda({2, 4}, vezes: 2),
        ],
      ]) {
        final tarefas = de(ocupacao, agendas).tarefas;
        expect(tarefas.first.atividade, atividade);
        expect(tarefas.fold(0, (soma, t) => soma + t.agenda.porSemana), 5);
        // O afazer rende o mesmo, então a semana não muda.
        expect(
          tarefas.map((t) => (t.atividade.xp, t.atividade.moedas)).toSet(),
          {(Atividade.trabalho.xp, Atividade.trabalho.moedas)},
        );
      }
      // Um dia é de um ou do outro, nunca dos dois.
      expect(de(ocupacao, [tercaEQuinta]).tarefas.map((t) => t.agenda.dias), [
        {1, 3, 5},
        {2, 4},
      ]);
    }
  });

  test('dois empregos são lutas separadas, cada uma com o seu atributo', () {
    final rotina = Rotina(
      desde: dia(0),
      ocupacao: Ocupacao.trabalho,
      empregos: const [
        (
          nome: 'Construção civil',
          atributo: Atributo.forca,
          agenda: Agenda(diasUteis),
        ),
        (
          nome: 'Motorista',
          atributo: Atributo.estamina,
          agenda: Agenda({1, 6}),
        ),
      ],
    );
    final [obra, volante] = rotina.tarefas;
    expect(obra.nome, 'Trabalho: Construção civil');
    expect(obra.monstro, isNot(volante.monstro));
    final p = const Progresso([]).comRegistro(obra, dia(0));
    Situacao depois(Tarefa t) =>
        Semana(t, p.registros, dia(0), dia(0)).situacao;
    expect(depois(obra), Situacao.feita);
    expect(depois(volante), Situacao.aberta);
    expect(p.valor(Atributo.forca), 6);
    expect(p.valor(Atributo.estamina), 5);
    expect(p.pontosLivres, 1);
  });

  test('o treino misto dá um ponto inteiro em cada atributo', () {
    final p = const Progresso([]).comRegistro(tarefa(Atividade.misto), dia(0));
    expect(p.valor(Atributo.forca), 6);
    expect(p.valor(Atributo.estamina), 6);
    expect(p.pontosLivres, 0);
    expect(p.xp, 40);
  });

  test('o cenário segue a hora do relógio', () {
    Momento as(int hora, [int minuto = 0]) =>
        Momento.de(DateTime(2026, 12, 24, hora, minuto));
    expect(as(0, 6), Momento.noite);
    expect(as(4, 59), Momento.noite);
    expect(as(5), Momento.amanhecer);
    expect(as(7, 59), Momento.amanhecer);
    expect(as(12), Momento.dia);
    expect(as(15, 59), Momento.dia);
    expect(as(16), Momento.entardecer);
    expect(as(17, 59), Momento.entardecer);
    expect(as(18), Momento.noite);
    expect(as(23, 59), Momento.noite);
  });

  test('cada atividade fortalece o próprio atributo e deixa um livre', () {
    final p = const Progresso([])
        .comRegistro(tarefa(Atividade.leitura), DateTime(2026, 1, 1));
    expect(p.valor(Atributo.inteligencia), 6);
    expect(p.valor(Atributo.forca), 5);
    expect(p.pontosLivres, 1);
    expect(p.xp, Atividade.leitura.xp);
    // Nenhuma rende mais nem menos do que diz a tabela.
    for (final a in Atividade.values) {
      for (final atributo in [null, ...Atributo.values]) {
        final fixos = a.pontosEm(atributo).values;
        expect(fixos, everyElement(1), reason: a.name);
        expect(
          fixos.length + a.livresEm(atributo),
          a.pontos.values.reduce((x, y) => x + y),
          reason: a.name,
        );
      }
    }
  });

  test('os refúgios se abrem com o nível', () {
    const guerreiro = Classe.guerreiro;
    expect(Refugio.doNivel(guerreiro, 1), Refugio.ruinas);
    expect(Refugio.doNivel(guerreiro, 24), Refugio.ruinas);
    expect(Refugio.doNivel(guerreiro, 25), Refugio.clareira);
    expect(Refugio.doNivel(guerreiro, 99), Refugio.castelo);
    expect(Refugio.depoisDoNivel(guerreiro, 25), Refugio.taverna);
    expect(Refugio.depoisDoNivel(guerreiro, 75), isNull);
  });

  test('cada classe tem quatro refúgios, nos mesmos níveis e com arte', () {
    for (final c in Classe.values) {
      expect([for (final r in Refugio.da(c)) r.nivel], [1, 25, 50, 75]);
    }
    expect(Refugio.doNivel(Classe.rogue, 1), Refugio.gruta);
    expect(Refugio.doNivel(Classe.feiticeiro, 1), Refugio.biblioteca);
    for (final r in Refugio.values) {
      expect(File('assets/images/${r.arquivo}').existsSync(), isTrue);
      expect(
        File('assets/images/${r.fogo.chama.arquivo}').existsSync(),
        isTrue,
      );
    }
  });

  test('a pessoa alterna entre os refúgios que já abriu', () async {
    Salvo no(int nivel, [Salvo antes = const Salvo()]) =>
        antes.comProgresso(antes.progresso.paraTeste.comNivel(nivel, null));
    // Sem escolha, vale o mais novo. O que ainda não se abriu não muda nada.
    var s = no(50);
    expect(s.refugio, Refugio.taverna);
    expect(s.comRefugio(Refugio.castelo).refugio, Refugio.taverna);

    s = s.comRefugio(Refugio.ruinas);
    expect(s.refugio, Refugio.ruinas);
    expect(no(51, s).refugio, Refugio.ruinas);
    expect(s.comRefugio(Refugio.clareira).refugios, {Refugio.clareira});
    expect(s.comRefugio(Refugio.taverna).refugios, isEmpty);

    // Um refúgio novo leva o herói para lá, e dá para voltar.
    final subiu = no(75, s);
    expect(subiu.refugio, Refugio.castelo);
    expect(subiu.comRefugio(Refugio.ruinas).refugio, Refugio.ruinas);
    // Na versão de teste dá para descer: o que se fechou deixa de valer.
    expect(no(25, s.comRefugio(Refugio.clareira)).refugio, Refugio.clareira);
    expect(no(1, s.comRefugio(Refugio.clareira)).refugio, Refugio.ruinas);

    // Cada classe guarda a sua escolha.
    final rogue = s.com(avatar: const Avatar(classe: Classe.rogue));
    expect(rogue.refugio, Refugio.cais);
    final dois = rogue.comRefugio(Refugio.gruta);
    expect(dois.refugios, {Refugio.ruinas, Refugio.gruta});

    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await dois.salvar();
    expect((await Salvo.carregarTeste())!.refugios, dois.refugios);
  });

  test('ninguém fica meses sem subir de nível', () {
    // O XP de cada semana, de quem só treina três vezes a quem cumpre tudo.
    for (final (semana, maisLonga) in [(120, 28), (336, 10), (480, 7)]) {
      var (nivel, subiu) = (1, 0);
      for (var d = 1; d <= 3 * 365; d++) {
        final agora = Progresso.nivelComXp(semana * d ~/ 7).$1;
        if (agora == nivel) continue;
        expect(d - subiu, lessThanOrEqualTo(maisLonga), reason: '$semana, $d');
        (nivel, subiu) = (agora, d);
      }
    }
  });

  test(
    'os refúgios abertos com os níveis de antes continuam abertos',
    () async {
      // 105 treinos dão 4200 de XP: era o nível 8, e a Clareira se abria nele.
      final antes = Salvo(progresso: comTreinos(105));
      expect(antes.progresso.nivel, lessThan(25));
      expect(antes.refugio, Refugio.ruinas);
      for (final (treinos, refugio) in [
        (104, Refugio.ruinas),
        (105, Refugio.clareira),
        (450, Refugio.taverna),
      ]) {
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.empty();
        final guardado = SharedPreferencesAsync();
        await Salvo(progresso: comTreinos(treinos)).salvar();
        final json = jsonDecode((await guardado.getString('lifebound.v1'))!);
        (json as Map).remove('refugiosDeAntes');
        await guardado.setString('lifebound.v1', jsonEncode(json));
        final lido = await Salvo.carregar();
        expect(lido.refugio, refugio);
        expect(lido.comRefugio(Refugio.ruinas).refugio, Refugio.ruinas);
        // Continua assim depois de salvar no formato novo, e em outra classe.
        await lido.salvar();
        final outro = (await Salvo.carregar()).com(
          avatar: const Avatar(classe: Classe.rogue),
        );
        expect(outro.nivelDosRefugios, lido.nivelDosRefugios);
        expect(lido.abreCom(comTreinos(treinos + 12)), isNull);
      }
      // Quem começou depois abre pelo nível novo.
      await antes.salvar();
      expect((await Salvo.carregar()).refugio, Refugio.ruinas);
    },
  );

  test('o nível de teste de antes não passa do máximo', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    // O nível 99 custava isto.
    const p = Progresso([], xpDeTeste: 727650);
    await const Salvo(progresso: p).salvar();
    final lido = (await Salvo.carregarTeste())!.progresso;
    expect((lido.nivel, lido.xp), (Progresso.nivelMaximoDeTeste, 0));
  });

  testWidgets('o painel dos refúgios só leva aos que já se abriram', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    for (final largura in [320.0, 390.0, 480.0]) {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(largura, 667);
      for (final classe in Classe.values) {
        final [primeiro, segundo, terceiro, _] = Refugio.da(classe).toList();
        final escolhas = <Refugio>[];
        await tester.pumpWidget(
          MaterialApp(
            theme: _comALetraDoJogo,
            home: Material(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  width: largura - 40,
                  height: PainelRefugios.altura - 20,
                  child: PainelRefugios(
                    classe: classe,
                    nivel: 25,
                    atual: segundo,
                    aoEscolher: escolhas.add,
                    aoVoltar: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.bySemanticsLabel(primeiro.nome));
        await tester.tap(
          find.bySemanticsLabel('${terceiro.nome}, abre no nível 50'),
        );
        await tester.pump();
        expect(escolhas, [primeiro]);
        expect(find.text('Nível 50'), findsOneWidget);
        expect(find.text('Nível 75'), findsOneWidget);
      }
    }
  });

  test('no refúgio, cada classe se ocupa do seu jeito', () {
    for (final c in Classe.values) {
      final ocupacoes = descansosDe(Avatar(classe: c));
      expect(ocupacoes.first, Descanso.descansar);
      expect(ocupacoes.toSet(), hasLength(ocupacoes.length));
      expect(ocupacoes.length, greaterThan(4));
    }
    expect(
      descansosDe(const Avatar(classe: Classe.feiticeiro)),
      isNot(contains(Descanso.cuidarDaArma)),
    );
    // Com a arma de outra classe, some só o que não combina com ela.
    List<Descanso> com(Classe c, Arma arma) => descansosDe(
      Avatar(classe: c).vestindo(Equipamento.inicial(c).com(arma)),
    );
    expect(
      com(Classe.rogue, Arma.machado),
      isNot(contains(Descanso.envenenar)),
    );
    expect(com(Classe.rogue, Arma.machado), contains(Descanso.jogarMoeda));
    expect(
      com(Classe.arqueiro, Arma.katana),
      isNot(contains(Descanso.emplumarFlecha)),
    );
  });

  test('treinos viram XP, nível, força e pontos livres', () {
    (int, int, int, int) resumo(int treinos) {
      final p = comTreinos(treinos);
      return (p.nivel, p.xp, p.valor(Atributo.forca), p.pontosLivres);
    }

    expect(resumo(0), (1, 0, 5, 0));
    expect(resumo(1), (1, 40, 6, 1));
    // 160 XP: 150 para o nível 2, sobram 10.
    expect(resumo(4), (2, 10, 9, 9));
  });

  test('pontos livres vão para o atributo escolhido e continuam lá', () {
    final p = comTreinos(4).comPontos({Atributo.inteligencia: 4});
    expect(p.valor(Atributo.inteligencia), 9);
    expect(p.valor(Atributo.forca), 9);
    expect(p.pontosLivres, 5);
    // Não dá para gastar mais do que tem.
    expect(p.comPontos({Atributo.estamina: 6}).valor(Atributo.estamina), 5);
    expect(
      p
          .comRegistro(tarefa(Atividade.academia), DateTime(2026, 2))
          .valor(Atributo.inteligencia),
      9,
    );
  });

  test('só o primeiro estudo do dia rende tudo', () {
    const util = Agenda(diasUteis);
    Rotina de(Map<Estudo, Agenda> estudos) =>
        Rotina(desde: dia(0), ocupacao: Ocupacao.estudante, estudos: estudos);
    final rotina = de(const {
      Estudo.faculdade: util,
      Estudo.lingua: util,
      Estudo.curso: util,
    });
    final [faculdade, lingua, curso] = rotina.tarefas;
    var p = const Progresso([]).comRegistro(lingua, dia(0));
    expect((p.xpTotal, p.moedas), (35, 9));
    // Um ponto vai para a inteligência, e o outro é livre.
    expect(p.valor(Atributo.inteligencia), Progresso.valorInicial + 1);
    expect(p.pontosLivres, 1);
    // Os outros já aparecem valendo metade, com a mesma tarefa e o mesmo monstro.
    final segundo = p.comoRende(faculdade, dia(0));
    expect((segundo.id, segundo.nome), (faculdade.id, faculdade.nome));
    expect(segundo.monstro, Monstro.necromante);
    expect(segundo.atividade.xp, 17);
    p = p.comRegistro(segundo, dia(0)).comRegistro(curso, dia(0));
    expect((p.xpTotal, p.moedas), (69, 17));
    // Os que valem metade não têm ponto livre.
    expect(p.valor(Atributo.inteligencia), Progresso.valorInicial + 3);
    expect(p.pontosLivres, 1);
    expect(
      Semana(faculdade, p.registros, dia(0), dia(0)).situacao,
      Situacao.feita,
    );
    // No dia seguinte, o primeiro volta a render tudo.
    p = p.comRegistro(faculdade, dia(1));
    expect(p.xpTotal, 104);
    // A força do boss conta a mesma semana.
    expect(rotina.xpDaSemana, 5 * 69);
    expect(de(const {Estudo.curso: util}).xpDaSemana, 5 * 35);
    expect(
      de(const {
        Estudo.curso: Agenda({1, 2}),
        Estudo.lingua: Agenda({2, 3}),
      }).xpDaSemana,
      3 * 35 + 17,
    );
    expect(
      de(const {
        Estudo.curso: util,
        Estudo.lingua: Agenda({1}, vezes: 4),
      }).xpDaSemana,
      7 * 35 + 2 * 17,
    );
  });

  test('o estudo de antes continua rendendo o que rendeu', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    Future<Progresso> lido() async => (await Salvo.carregar()).progresso;
    // Como o jogo gravava até 27/12/2026.
    await SharedPreferencesAsync().setString(
      'lifebound.v1',
      jsonEncode({
        'registros': [
          for (final t in ['lingua', 'curso'])
            {
              'atividade': 'estudo',
              'quando': dia(0).toIso8601String(),
              'tarefa': 'estudo:$t',
            },
        ],
        'diasPulados': 0,
      }),
    );
    var p = await lido();
    expect((p.xpTotal, p.moedas), (90, 24));
    expect(p.valor(Atributo.inteligencia), Progresso.valorInicial + 2);
    expect(p.pontosLivres, 2);
    // Um novo, no mesmo dia, já não é o primeiro.
    final faculdade = Rotina(
      desde: dia(0),
      ocupacao: Ocupacao.estudante,
      estudos: const {Estudo.faculdade: Agenda(diasUteis)},
    ).tarefas.single;
    p = p.comRegistro(faculdade, dia(0)).comRegistro(faculdade, dia(1));
    await Salvo(progresso: p).salvar();
    expect((await lido()).xpTotal, 90 + 17 + 35);
  });

  test('quem tinha vários hábitos fica com um na segunda-feira', () {
    // A quinta-feira de uma semana que já começou.
    final hoje = dia(3);
    Rotina de(Set<Atividade> habitos) => Rotina(
      desde: dia(0),
      ocupacao: Ocupacao.trabalho,
      empregos: const [
        (nome: 'Luthier', atributo: Atributo.forca, agenda: Agenda(diasUteis)),
      ],
      habitos: habitos,
    );
    Tarefa habito(Atividade a) => tarefa(a);
    final tres = de(habitos.toSet());
    final p = const Progresso([])
        .comRegistro(habito(Atividade.leitura), dia(0))
        .comRegistro(habito(Atividade.sono), dia(0))
        .comRegistro(habito(Atividade.sono), dia(1));
    final antes = Salvo(progresso: p, rotina: tres);
    final s = antes.comUmHabito(hoje);
    // Nesta semana nada muda, e o que já foi ganho continua.
    expect(s.rotinaEm(hoje)!.habitos, habitos.toSet());
    expect(s.progresso.xpTotal, p.xpTotal);
    final segunda = proximaSegunda(hoje);
    expect(s.troca!.inicio, segunda);
    // Fica o que a pessoa mais registrou, com o resto da rotina igual.
    expect(s.rotinaEm(segunda)!.habitos, {Atividade.sono});
    expect(s.rotinaEm(segunda)!.empregos, tres.empregos);
    // Abrir o jogo de novo não adia nem repete a troca.
    expect(s.comUmHabito(dia(4)).troca, s.troca);
    expect(s.comUmHabito(segunda).troca, s.troca);
    // Ela pode escolher outro antes disso.
    final outra = s.comRotina(de({Atividade.leitura}), hoje);
    expect(outra.comUmHabito(segunda).rotinaEm(segunda)!.habitos, {
      Atividade.leitura,
    });
    // Uma troca marcada antes, com vários, também fica com um, na mesma data.
    final marcada = Salvo(
      progresso: p,
      rotina: de(const {}),
      troca: (rotina: tres, inicio: segunda),
    ).comUmHabito(hoje);
    expect(marcada.rotinaEm(hoje)!.habitos, isEmpty);
    expect(marcada.troca!.inicio, segunda);
    expect(marcada.troca!.rotina.habitos, {Atividade.sono});
    // Quem só tem um, ou ainda não respondeu, não ganha troca nenhuma.
    expect(Salvo(rotina: de({Atividade.sono})).comUmHabito(hoje).troca, isNull);
    expect(const Salvo().comUmHabito(hoje).rotina, isNull);
  });

  test('o que foi salvo volta igual', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    expect((await Salvo.carregar()).progresso.registros, isEmpty);
    final rotina = Rotina(
      desde: dia(0),
      ocupacao: Ocupacao.trabalho,
      empregos: const [
        (nome: 'Luthier', atributo: Atributo.forca, agenda: Agenda(diasUteis)),
      ],
      treino: Treino.misto,
      agendaDoTreino: const Agenda({2, 4}, vezes: 3),
      esportes: const [
        (nome: 'Boxe', atributo: Atributo.forca, agenda: Agenda({6})),
      ],
      estudos: const {
        Estudo.lingua: Agenda({1, 2}),
      },
      habitos: const {Atividade.sono},
    );
    final outra = Rotina(
      desde: dia(0),
      ocupacao: Ocupacao.aposentado,
      habitos: const {Atividade.leitura},
    );
    final progresso = comTreinos(4)
        .comPontos({Atributo.estamina: 1})
        .comRegistro(rotina.tarefas.first, dia(0))
        .comCompra(const Peca(Conjunto.bosque, Vaga.pes))
        .comCompra(const Peca(Conjunto.cacador, Vaga.pes));
    await Salvo(
      progresso: progresso,
      diasPulados: 2,
      nome: 'Artur',
      rotina: rotina,
      avatar: const Avatar(
        sexo: Sexo.mulher,
        cabelo: Cabelo.tranca,
        classe: Classe.arqueiro,
      ),
      troca: (rotina: outra, inicio: dia(7)),
    ).salvar();
    final lido = await Salvo.carregar();
    expect(lido.progresso.registros, progresso.registros);
    expect(lido.progresso.valor(Atributo.estamina), 6);
    expect(lido.progresso.valor(Atributo.forca), 10);
    expect(lido.progresso.compras, [(item: 'pes.cacador', preco: 20)]);
    expect(lido.progresso.moedas, 28);
    expect(lido.diasPulados, 2);
    expect(lido.nome, 'Artur');
    expect(lido.avatar!.classe, Classe.arqueiro);
    expect(lido.avatar!.cabelo, Cabelo.tranca);
    expect(lido.avatar!.sexo, Sexo.mulher);
    expect(lido.rotina!.paraJson(), rotina.paraJson());
    expect(lido.troca!.rotina.paraJson(), outra.paraJson());
    expect(lido.troca!.inicio, dia(7));
    // Mudar a rotina não mexe no herói.
    expect(lido.comRotina(rotina, dia(0)).avatar, lido.avatar);
    expect(lido.rotina!.tarefas.map((t) => t.id), [
      'trabalho', 'misto', 'esporte:Boxe', 'estudo:lingua', 'sono', //
    ]);
  });

  test('os pontos postos na inteligência antes da sorte voltam', () async {
    String salvo(String pontos) =>
        '{"registros":[${[for (var i = 10; i < 30; i++) '{"atividade":"academia","quando":"2026-12-${i}T07:00:00.000"}'].join(',')}],"diasPulados":0,"pontos":{$pontos}}';
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
          'lifebound.v1': salvo('"forca":3,"inteligencia":7,"estamina":2'),
        });
    final lido = await Salvo.carregar();
    final p = lido.progresso;
    expect(lido.devolvidos, 7);
    expect(p.distribuidos[Atributo.inteligencia], 0);
    expect(p.distribuidos[Atributo.forca], 3);
    expect(p.distribuidos[Atributo.estamina], 2);
    // Nenhum ponto se perde, e dá para pôr de volta no mesmo lugar.
    final total = p.pontosLivres;
    expect(total, greaterThanOrEqualTo(7));
    final deNovo = p.comPontos({Atributo.inteligencia: 4});
    expect(deNovo.pontosLivres, total - 4);
    await lido.com(progresso: deNovo).salvar();
    // Depois de salvo, não volta nem avisa outra vez.
    final depois = await Salvo.carregar();
    expect(depois.devolvidos, 0);
    expect(depois.progresso.distribuidos[Atributo.inteligencia], 4);
    expect(depois.progresso.pontosLivres, total - 4);

    // Quem tem uma arma mágica também recebe de volta os da força, que ela não
    // usa mais, e o que pagou por ela. O cajado já era de inteligência.
    for (final (arma, volta) in [
      (Arma.espadaFlamejante, 10),
      (Arma.cimitarra, 7),
      (Arma.cajadoDeFogo, 7),
    ]) {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData({
            'lifebound.v1': salvo('"forca":3,"inteligencia":7,"estamina":2')
                .replaceFirst(
                  '"pontos"',
                  '"compras":[{"item":"${arma.id}","preco":60}],"pontos"',
                ),
          });
      final dela = await Salvo.carregar();
      expect(dela.devolvidos, volta, reason: arma.nome);
      final magica = arma == Arma.espadaFlamejante;
      expect(dela.moedasDevolvidas, magica ? 60 : 0);
      expect(dela.progresso.tem(arma), isTrue);
      expect(dela.progresso.moedas, p.moedas - (magica ? 0 : 60));
      expect(dela.progresso.distribuidos[Atributo.forca], 10 - volta);
      expect(dela.progresso.distribuidos[Atributo.estamina], 2);
    }

    // Quem não tinha nada lá não recebe aviso.
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
          'lifebound.v1': salvo('"forca":3'),
        });
    expect((await Salvo.carregar()).devolvidos, 0);
  });

  test('o progresso da primeira versão continua valendo', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await SharedPreferencesAsync().setString(
      'lifebound.v1',
      '{"registros":[{"atividade":"academia","quando":"2026-12-24T07:00:00.000"},'
          '{"atividade":"academia","quando":"2026-12-25T07:00:00.000"}],'
          '"diasPulados":1}',
    );
    final lido = await Salvo.carregar();
    expect(lido.progresso.nivel, 1);
    // Os treinos de antes da loja também rendem moedas.
    expect(lido.progresso.moedas, 20);
    // Cada treino de antes também deixa um ponto livre.
    expect(lido.progresso.pontosLivres, 2);
    expect(lido.progresso.valor(Atributo.destreza), 5);
    expect(lido.diasPulados, 1);
    expect(lido.nome, isNull);
    expect(lido.avatar, isNull);
    // Os níveis ficaram mais caros, mas os pontos já aplicados não voltam.
    await SharedPreferencesAsync().setString(
      'lifebound.v1',
      '{"registros":[{"atividade":"academia","quando":"2026-12-24T07:00:00.000"},'
          '{"atividade":"academia","quando":"2026-12-25T07:00:00.000"}],'
          '"diasPulados":1,'
          '"pontos":{"forca":1,"inteligencia":0,"estamina":2}}',
    );
    final gasto = (await Salvo.carregar()).progresso;
    expect(gasto.valor(Atributo.estamina), 7);
    expect(gasto.valor(Atributo.forca), 8);
    expect(gasto.pontosLivres, 0);
    // Falta responder o formulário, e os treinos antigos contam na semana.
    expect(lido.rotina, isNull);
    final treino = tarefa(Atividade.academia);
    final semana = Semana(treino, lido.progresso.registros, dia(3), dia(4));
    expect(semana.feitas, 2);
    expect(semana.situacao, Situacao.feita);
  });

  test('um avatar salvo com opções que não existem mais ainda abre', () {
    final v = Avatar.deJson({'classe': 'pistoleiro', 'pele': 'negra'});
    expect(v, const Avatar(pele: Pele.negra));
    final outro = Avatar.sortear(Random(7));
    expect(Avatar.deJson(outro.paraJson()), outro);
  });

  test('o herói cabe no quadro e pisa no chão em todas as poses', () {
    void conferir(Tela t, double chao, String onde) {
      bool cheio(int x, int y) => t.px[(y * t.largura + x) * 4 + 3] > 0;
      for (var x = 0; x < t.largura; x++) {
        expect(cheio(x, 0), isFalse, reason: 'topo, $onde');
      }
      for (var y = 0; y < t.altura; y++) {
        expect(cheio(0, y), isFalse, reason: 'esquerda, $onde');
        expect(cheio(t.largura - 1, y), isFalse, reason: 'direita, $onde');
      }
      expect(
        [for (var x = 0; x < t.largura; x++) cheio(x, chao.toInt() - 2)],
        contains(isTrue),
        reason: 'chão, $onde',
      );
    }

    for (final classe in Classe.values) {
      // Os quatro refúgios se revezam, para todo assento passar por aqui.
      final refugios = Refugio.da(classe).toList();
      Refugio em(int n) => refugios[n % refugios.length];
      for (final altura in [Altura.baixa, Altura.alta]) {
        for (final cabelo in [Cabelo.cacheado, Cabelo.longo, Cabelo.rabo]) {
          final v = Avatar(
            classe: classe,
            altura: altura,
            largura: Largura.larga,
            cabelo: cabelo,
          );
          for (var i = 0; i < quadrosDaLuta; i++) {
            conferir(
              desenharLuta(v, i),
              peNaLuta.$2,
              '${classe.name} ${altura.name} ${cabelo.name} luta $i',
            );
          }
          for (final d in descansosDe(v)) {
            for (var i = 0; i < quadrosDoDescanso; i++) {
              conferir(
                desenharDescanso(v, em(d.index + cabelo.index), d, i),
                origemDoDescanso.$2,
                '${classe.name} ${altura.name} ${cabelo.name} ${d.name} $i',
              );
            }
          }
        }
      }
      // Cada arma e cada peça da loja, nos dois extremos de tamanho.
      final itens = [for (final vaga in Vaga.values) itensDaLoja(classe, vaga)];
      for (final (altura, largura) in [
        (Altura.baixa, Largura.magra),
        (Altura.alta, Largura.larga),
      ]) {
        for (var n = 0; n < itens.first.length; n++) {
          final v = Avatar(classe: classe, altura: altura, largura: largura)
              .vestindo(
                itens.fold(
                  Equipamento.inicial(classe),
                  (e, opcoes) => e.com(opcoes[n % opcoes.length]),
                ),
              );
          for (var i = 0; i < quadrosDaLuta; i++) {
            conferir(
              desenharLuta(v, i),
              peNaLuta.$2,
              '${v.equipamento.paraJson()} luta $i',
            );
          }
          for (final d in descansosDe(v)) {
            for (var i = 0; i < quadrosDoDescanso; i++) {
              conferir(
                desenharDescanso(v, em(d.index + n), d, i),
                origemDoDescanso.$2,
                '${v.equipamento.paraJson()} ${d.name} $i',
              );
            }
          }
        }
      }
    }
  });

  test('as armas e as roupas das outras classes também cabem no quadro', () {
    for (final classe in Classe.values) {
      for (final outra in Classe.values.where((c) => c != classe)) {
        final itens = [
          for (final vaga in Vaga.values) itensDaLoja(outra, vaga),
        ];
        for (var n = 0; n < itens.first.length; n++) {
          final v =
              Avatar(
                classe: classe,
                altura: n.isEven ? Altura.alta : Altura.baixa,
                largura: n.isEven ? Largura.larga : Largura.magra,
              ).vestindo(
                itens.fold(
                  Equipamento.inicial(classe),
                  (e, opcoes) => e.com(opcoes[n % opcoes.length]),
                ),
              );
          final onde = '${classe.name}, ${v.equipamento.paraJson()}';
          void conferir(Tela t, String quadro) {
            bool cheio(int x, int y) => t.px[(y * t.largura + x) * 4 + 3] > 0;
            final corta =
                [for (var x = 0; x < t.largura; x++) cheio(x, 0)]
                    .any((c) => c) ||
                [
                  for (var y = 0; y < t.altura; y++)
                    cheio(0, y) || cheio(t.largura - 1, y),
                ].any((c) => c);
            expect(corta, isFalse, reason: '$onde, $quadro');
          }

          for (final i in [0, quadrosDaLuta ~/ 2, quadrosDaLuta - 1]) {
            conferir(desenharLuta(v, i), 'luta $i');
          }
          final ocupacoes = descansosDe(v);
          expect(ocupacoes.length, greaterThan(3));
          final refugios = Refugio.da(classe).toList();
          for (final d in ocupacoes) {
            for (var i = 0; i < quadrosDoDescanso; i += 2) {
              final refugio = refugios[(d.index + n) % refugios.length];
              conferir(desenharDescanso(v, refugio, d, i), '${d.name} $i');
            }
          }
        }
      }
    }
  });

  test('cada arma cabe no quadro da loja', () {
    for (final a in Arma.values) {
      final t = desenharIcone(a);
      for (var i = 0; i < ladoDoIcone; i++) {
        for (final (x, y) in [
          (i, 0),
          (0, i),
          (i, ladoDoIcone - 1),
          (ladoDoIcone - 1, i),
        ]) {
          expect(t.px[(y * ladoDoIcone + x) * 4 + 3], 0, reason: a.name);
        }
      }
    }
  });

  test('cada classe tem um arsenal completo, do mais fraco ao mais forte', () {
    final ids = <String>{};
    for (final classe in Classe.values) {
      for (final vaga in Vaga.values) {
        final itens = itensDaLoja(classe, vaga);
        // Dez armas físicas a mais, onde só havia mágicas.
        expect(itens.length, switch ((vaga, classe)) {
          (Vaga.arma, Classe.feiticeiro) => 8,
          (Vaga.arma, Classe.rogue) => 9,
          (Vaga.arma, Classe.guerreiro) => 11,
          (Vaga.arma, _) => 10,
          _ => 6,
        });
        expect(itens.where((i) => i.inicial).single, itens.first);
        expect(itens.first.preco, 0);
        for (var i = 1; i < itens.length; i++) {
          expect(itens[i].preco, greaterThan(0));
          expect(
            itens[i].raridade.index,
            greaterThanOrEqualTo(itens[i - 1].raridade.index),
          );
        }
        ids.addAll(itens.map((i) => i.id));
      }
    }
    expect(ids.length, Classe.values.length * (8 + 4 * 6) + 10);
  });

  test('os registros rendem moedas, que compram itens uma vez só', () {
    var p = comTreinos(5);
    expect(p.moedas, 50);
    // Falta dinheiro.
    expect(p.comCompra(Arma.maca).tem(Arma.maca), isFalse);
    p = comTreinos(7).comCompra(Arma.maca);
    expect(p.tem(Arma.maca), isTrue);
    expect(p.moedas, 10);
    expect(p.comCompra(Arma.maca).moedas, 10);
    // O que se começa usando já é da pessoa.
    expect(p.tem(Arma.espada), isTrue);
    expect(p.tem(const Peca(Conjunto.aco, Vaga.torso)), isTrue);
    expect(p.tem(const Peca(Conjunto.leao, Vaga.torso)), isFalse);
    // Pontos e registros novos não apagam as compras.
    p = p
        .comPontos({Atributo.forca: 1})
        .comRegistro(tarefa(Atividade.sono), dia(0));
    expect(p.tem(Arma.maca), isTrue);
    expect(p.moedas, 18);
  });

  test('armas e roupas fortalecem o herói na luta', () {
    Ficha com(Item item) => Ficha(
      const {Atributo.forca: 9},
      nivel: 2,
      equipamento: Equipamento.inicial(item.classe).com(item),
    );
    for (final arma in Arma.values) {
      final efeitos = <Golpe>[];
      for (var i = 0; i < 200; i++) {
        final luta = Luta.simular(com(arma), Monstro.ogro, sorte: Random(i));
        efeitos.addAll(luta.golpes.where((g) => g.condicao != null));
      }
      // O raio só aumenta a chance de crítico.
      final aparece = arma.condicao != null && arma.condicao != Condicao.raio;
      expect(efeitos.isNotEmpty, aparece, reason: arma.name);
      expect(efeitos.every((g) => g.condicao == arma.condicao), isTrue);
    }
    // 30% a mais de dano, e 18% a mais de vida, mais um décimo disso porque a
    // couraça é pesada.
    expect(com(Arma.espada).dano, 25);
    expect(com(Arma.montante).dano, 33);
    expect(com(Arma.espada).vida, 210);
    expect(com(const Peca(Conjunto.dragao, Vaga.torso)).vida, 252);
  });

  test('a roupa mais cara é sempre melhor que a do nível abaixo', () {
    for (final arma in TipoDeArma.values) {
      for (final vaga in Vaga.values) {
        if (vaga == Vaga.arma) continue;
        final todas = [
          for (final c in Classe.values)
            for (final p in itensDaLoja(c, vaga).cast<Peca>())
              if (!p.inicial) p,
        ];
        for (final cara in todas) {
          for (final barata in todas) {
            if (cara.raridade.index != barata.raridade.index + 1) continue;
            // Entre classes, o peso pode igualar duas peças, mas não inverter.
            final daMesma = cara.conjunto.classe == barata.conjunto.classe;
            if (cara.atributo != barata.atributo) continue;
            expect(
              cara.valor,
              daMesma
                  ? greaterThan(barata.valor)
                  : greaterThanOrEqualTo(barata.valor),
              reason: '${cara.nome} e ${barata.nome}, com ${arma.name}',
            );
          }
        }
      }
    }
  });

  test('cada lugar do corpo fortalece sempre o mesmo atributo', () {
    for (final classe in Classe.values) {
      Ficha com(Equipamento e) =>
          Ficha(const {}, nivel: 10, classe: classe, equipamento: e);
      final inicial = Equipamento.inicial(classe);
      final antes = com(inicial);
      for (final vaga in Vaga.values) {
        if (vaga == Vaga.arma) continue;
        for (final item in itensDaLoja(classe, vaga).cast<Peca>()) {
          final atributo = switch (vaga) {
            // A força não muda a magia.
            Vaga.cabeca when classe == Classe.feiticeiro =>
              Atributo.inteligencia,
            Vaga.cabeca => Atributo.forca,
            Vaga.pernas => Atributo.sorte,
            Vaga.pes => Atributo.destreza,
            _ => Atributo.estamina,
          };
          expect(item.atributo, atributo, reason: item.nome);
          final valor = item.valor;
          expect(valor, item.inicial ? 0 : greaterThan(0));
          if (item.inicial) continue;
          // E muda na luta só o que é dele.
          final f = com(inicial.com(item));
          final muda = {
            if (f.dano > antes.dano) 'dano',
            if (f.critico > antes.critico) 'crítico',
            if (f.velocidade > antes.velocidade) 'velocidade',
            if (f.vida > antes.vida) 'vida',
          };
          expect(muda, switch (atributo) {
            Atributo.forca => {'dano'},
            Atributo.inteligencia => {'dano'},
            Atributo.sorte => {'crítico'},
            Atributo.destreza => {'velocidade'},
            Atributo.estamina => {'vida'},
          }, reason: item.nome);
        }
      }
    }
  });

  test('o rogue ganha pela quantidade de golpes, e não pela força deles', () {
    Ficha com(Classe classe, [Atributo? a]) => Ficha(
      {for (final x in Atributo.values) x: x == a ? 65 : 25},
      nivel: 8,
      classe: classe,
      equipamento: Equipamento.inicial(classe),
    );
    int porMinuto(Ficha f) => f.dano * f.ritmo;
    final antes = porMinuto(com(Classe.rogue));
    final forca = porMinuto(com(Classe.rogue, Atributo.forca)) - antes;
    final destreza = porMinuto(com(Classe.rogue, Atributo.destreza)) - antes;
    expect(destreza, greaterThan(2 * forca));
    for (final outra in Classe.values) {
      if (outra == Classe.rogue) continue;
      expect(com(outra).velocidade, lessThan(com(Classe.rogue).velocidade));
      expect(com(outra).dano, greaterThan(com(Classe.rogue).dano));
    }
  });

  test('os esportes de agilidade passam a dar destreza', () {
    final antiga = Rotina(
      desde: dia(0),
      ocupacao: Ocupacao.estudante,
      esportes: const [
        (nome: 'Vôlei', atributo: Atributo.estamina, agenda: Agenda({2})),
        (nome: 'Skate', atributo: Atributo.estamina, agenda: Agenda({4})),
      ],
    );
    final lida = Rotina.deJson(antiga.paraJson());
    expect(lida.tarefas.map((t) => t.atributo), [
      Atributo.destreza,
      Atributo.estamina,
    ]);
  });

  test('a roupa de cada classe volta com ela', () {
    var v = const Avatar();
    v = v.vestindo(
      v.equipamento
          .com(Arma.devoradora)
          .com(const Peca(Conjunto.leao, Vaga.pes)),
    );
    final outra = v.com(classe: Classe.arqueiro);
    expect(outra.equipamento, Equipamento.inicial(Classe.arqueiro));
    final lido = Avatar.deJson(outra.paraJson()).com(classe: Classe.guerreiro);
    expect(lido, v);
    expect(lido.equipamento.arma, Arma.devoradora);
    expect(lido.equipamento.pes, Conjunto.leao);
    expect(lido.equipamento.torso, Conjunto.aco);
    // Uma peça que não existe mais volta à inicial. As de outra classe ficam.
    final torto = Equipamento.deJson({
      'arma': 'arco',
      'torso': 'papelao',
      'pes': 'leao',
    }, Classe.guerreiro);
    expect(torto.arma, Arma.arco);
    final sumiu = Equipamento.deJson({'arma': 'colher'}, Classe.guerreiro);
    expect(sumiu.arma, Arma.espada);
    expect(torto.torso, Conjunto.aco);
    expect(torto.pes, Conjunto.leao);
  });

  testWidgets('a loja deixa provar tudo e só vende com pontos e moedas', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 560)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var avatar = const Avatar();
    var progresso = comTreinos(7);
    expect(progresso.valor(Atributo.forca), 12);
    Avatar? provado, mostrado;
    late StateSetter mudar;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, muda) {
              mudar = muda;
              return PainelLoja(
                avatar: avatar,
                progresso: progresso,
                aoProvar: (v, {required atacar}) => provado = v,
                aoVerEspecial: (v) => mostrado = v,
                aoComprar: (item) => mudar(() {
                  progresso = progresso.comCompra(item);
                  avatar = avatar.vestindo(avatar.equipamento.com(item));
                }),
                aoUsar: (item) => mudar(
                  () => avatar = avatar.vestindo(avatar.equipamento.com(item)),
                ),
                aoVoltar: () {},
              );
            },
          ),
        ),
      ),
    );
    Future<void> tocar(Pattern rotulo) async {
      await tester.ensureVisible(find.bySemanticsLabel(rotulo));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(rotulo));
      await tester.pump();
    }

    expect(find.text('Em uso'), findsNWidgets(2));
    // As das outras classes estão mais embaixo, e as iniciais são de graça.
    Future<void> rolarAte(Pattern rotulo) => tester.scrollUntilVisible(
      find.bySemanticsLabel(rotulo),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await rolarAte(RegExp('Machado Duplo'));
    await tocar(RegExp('Machado Duplo'));
    expect(provado!.equipamento.arma, Arma.machado);
    expect(find.text('Usar'), findsOneWidget);
    await tocar(RegExp('Marreta de Pedra, .*pede 40 de força'));
    expect(find.text('Faltam 28 de força'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, 5000));
    await tester.pumpAndSettle();
    await tocar(RegExp('Cimitarra'));
    expect(provado!.equipamento.arma, Arma.cimitarra);
    // Pede 20 de força, e o herói tem 12.
    expect(find.text('Faltam 8 de força'), findsOneWidget);
    expect(find.textContaining('você tem 12 e 12 pontos'), findsOneWidget);
    mudar(() => progresso = progresso.comPontos({Atributo.forca: 8}));
    await tester.pump();
    await tocar(RegExp('Maça de Ferro'));
    expect(find.text('Comprar por 60'), findsOneWidget);
    await tocar(RegExp('Cimitarra'));
    expect(find.text('Faltam 110 moedas'), findsOneWidget);
    await tocar('Ver Dança do Deserto');
    expect(mostrado, provado);
    await tocar('Cabeça');
    await tocar(RegExp('Chapéu de Ferro'));
    // Provar não troca o que está em uso.
    expect(provado!.equipamento.arma, Arma.cimitarra);
    expect(provado!.equipamento.cabeca, Conjunto.recruta);
    expect(avatar, const Avatar());
    await tocar('Comprar por 28');
    expect(progresso.moedas, 42);
    expect(avatar.equipamento.cabeca, Conjunto.recruta);
    expect(avatar.equipamento.arma, Arma.espada);
    await tocar(RegExp('Elmo de Aço'));
    await tocar('Usar');
    expect(avatar.equipamento.cabeca, Conjunto.aco);
    expect(progresso.moedas, 42);
  });

  testWidgets('a criação mostra cada escolha e só salva no Pronto', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final vistos = <Avatar>[];
    Avatar? pronto;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PainelHeroi(
            atual: null,
            progresso: const Progresso([]),
            aoMudar: (v, {required atacar}) => vistos.add(v),
            aoTerminar: (v) => pronto = v,
            aoCancelar: () {},
          ),
        ),
      ),
    );
    Future<void> tocar(String rotulo) async {
      final alvo = find.bySemanticsLabel(rotulo);
      await tester.ensureVisible(alvo);
      await tester.pump();
      await tester.tap(alvo);
      await tester.pump();
    }

    await tocar('Feiticeiro');
    expect(vistos.last.cobreCabeca, isTrue);
    await tocar('Mulher');
    expect(find.text('Barba'), findsNothing);
    await tocar('Trança');
    await tocar('Cor do cabelo: Ruivo');
    expect(pronto, isNull);
    await tocar('Pronto');
    expect(
      pronto,
      const Avatar(
        classe: Classe.feiticeiro,
        sexo: Sexo.mulher,
        cabelo: Cabelo.tranca,
        corDoCabelo: CorDoCabelo.ruivo,
      ),
    );
    await tocar('Homem');
    await tocar('Sem barba');
    await tocar('Com barba');
    // Mexer no rosto não tira o chapéu: só a pessoa o esconde.
    expect(vistos.every((v) => v.cobreCabeca), isTrue);
    await tocar('Esconder');
    await tocar('Sem barba');
    await tocar('Sortear');
    expect(vistos.last.cobreCabeca, isFalse);
  });

  test('o fio das armas de um lado só fica virado para o monstro', () {
    for (final arma in [
      ...[Arma.machadoBarbado, Arma.machadoDoInverno, Arma.kukri],
      Arma.foiceRubra,
    ]) {
      // Deitada para a direita, no fim do golpe, a arma desce sobre o monstro.
      final t = Tela(80, 80, 40, 40);
      desenharArma(t, arma, (0, 0), 90);
      var (acima, abaixo) = (0, 0);
      for (var i = 0; i < 80 * 80; i++) {
        if (t.px[i * 4 + 3] == 0) continue;
        if (i ~/ 80 < 38) acima++;
        if (i ~/ 80 > 42) abaixo++;
      }
      expect(abaixo, greaterThan(acima), reason: arma.nome);
    }
  });

  testWidgets('cada botão do refúgio abre o seu lugar', (tester) async {
    final toques = <String>[];
    var pontos = 0;
    Future<void> abrir(double largura) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(largura, 667);
      await tester.pumpWidget(
        MaterialApp(
          theme: _comALetraDoJogo,
          home: Material(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: largura - 40,
                height: PainelSantuario.altura - 20,
                child: PainelSantuario(
                  pontosLivres: pontos,
                  recado:
                      'O que você fez hoje? Registre e veja seu herói lutar. '
                      'Novo refúgio no nível 25.',
                  temLuta: true,
                  expedicao: AgendaDaExpedicao(comTreinos(pontos), dia(0)),
                  aoLutar: () => toques.add('lutar'),
                  aoAbrirExpedicao: () => toques.add('expedição'),
                  aoAbrirLoja: () => toques.add('loja'),
                  aoAbrirMenu: () => toques.add('menu'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    addTearDown(tester.view.reset);
    for (final largura in [320.0, 390.0, 480.0]) {
      toques.clear();
      pontos = largura == 390 ? 3 : 0;
      await abrir(largura);
      for (final rotulo in [
        'Lutar',
        pontos == 0 ? 'Expedição' : 'Expedição, 3 tochas',
        'Loja',
        pontos == 0 ? 'Menu' : 'Menu, 3 pontos para distribuir',
      ]) {
        await tester.tap(find.bySemanticsLabel(rotulo));
        await tester.pump();
      }
      expect(toques, ['lutar', 'expedição', 'loja', 'menu']);
    }
  });

  testWidgets('cada botão do menu abre o seu lugar', (tester) async {
    addTearDown(tester.view.reset);
    final salvo = Salvo(
      rotina: Rotina(
        desde: dia(0),
        ocupacao: Ocupacao.trabalho,
        empregos: const [
          (
            nome: 'Escritório',
            atributo: Atributo.inteligencia,
            agenda: Agenda({1, 2, 3, 4, 5}),
          ),
        ],
      ),
    );
    for (final largura in [320.0, 390.0, 480.0]) {
      for (final (pontos, ajustes) in [(0, false), (3, true)]) {
        final toques = <String>[];
        VoidCallback abre(String nome) =>
            () => toques.add(nome);
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = Size(largura, 667);
        await tester.pumpWidget(
          MaterialApp(
            theme: _comALetraDoJogo,
            home: Material(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  width: largura - 40,
                  height: PainelMenu.altura - 20,
                  child: PainelMenu(
                    avatar: const Avatar(),
                    pontosLivres: pontos,
                    boss: AgendaDoBoss(salvo, dia(0)),
                    aoAbrirHeroi: abre('Meu herói'),
                    aoAbrirAtributos: abre('Atributos'),
                    aoAbrirRotina: abre('Minha rotina'),
                    aoAbrirCenario: abre('Cenário'),
                    aoAbrirTrofeus: abre('Troféus'),
                    aoAbrirBoss: abre('Boss'),
                    aoAbrirAjustes: ajustes ? abre('Ajustes') : null,
                    aoVoltar: abre('Voltar'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        final nomes = [
          'Meu herói',
          'Atributos',
          'Minha rotina',
          'Cenário',
          'Troféus',
          'Boss',
          if (ajustes) 'Ajustes',
          'Voltar',
        ];
        for (final nome in nomes) {
          await tester.tap(find.bySemanticsLabel(RegExp('^$nome')));
          await tester.pump();
        }
        expect(toques, nomes);
        expect(
          find.bySemanticsLabel('Atributos, 3 para distribuir'),
          pontos == 3 ? findsOneWidget : findsNothing,
        );
      }
    }
  });

  testWidgets('os ajustes trocam de versão, e os atalhos são só da de teste', (
    tester,
  ) async {
    final toques = <Object>[];
    Future<void> abrir({
      required bool teste,
      bool temRegistros = false,
      int diasPulados = 0,
      int nivel = 7,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: _comALetraDoJogo,
        home: Material(
          child: Center(
            child: SizedBox(
              width: 280,
              height:
                  PainelAjustes.altura(
                    2000,
                    teste: teste,
                    diasPulados: diasPulados,
                  ) -
                  20,
              child: PainelAjustes(
                teste: teste,
                aoTrocarDeVersao: toques.add,
                nivel: nivel,
                aoMudarDeNivel: toques.add,
                boss: Boss.hidra,
                aoEscolherBoss: toques.add,
                agora: DateTime(2026, 12, 30),
                aoPularDia: () => toques.add('pular'),
                diasPulados: diasPulados,
                aoVoltarParaHoje: () => toques.add('voltar'),
                aoRecomecar: temRegistros ? () => toques.add('apagar') : null,
                aoVoltar: () {},
              ),
            ),
          ),
        ),
      ),
    );
    Future<void> tocar(String rotulo) async {
      final botao = find.bySemanticsLabel(rotulo).last;
      await tester.ensureVisible(botao);
      await tester.pump();
      await tester.tap(botao);
    }

    await abrir(teste: false);
    for (final so in ['Nível', 'Boss', 'Pular um dia', 'Recomeçar']) {
      expect(find.text(so), findsNothing);
    }
    await tocar('Versão de teste');

    await abrir(teste: true);
    expect(find.textContaining('quarta, 30/12'), findsOneWidget);
    await tocar('Versão final');
    await tocar('Subir um nível');
    await tocar('Descer um nível');
    await tocar(Boss.dragao.nome);
    await tocar('Pular');
    await tocar('Apagar');
    expect(toques, [true, false, 8, 6, Boss.dragao, 'pular']);
    expect(find.text('Voltar para hoje'), findsNothing);

    toques.clear();
    await abrir(teste: true, nivel: 1);
    await tocar('Descer um nível');
    await abrir(teste: true, nivel: Progresso.nivelMaximoDeTeste);
    await tocar('Subir um nível');
    for (final (dias, texto) in [(1, '1 dia à'), (120, '120 dias à')]) {
      await abrir(teste: true, temRegistros: true, diasPulados: dias);
      expect(find.textContaining(texto), findsOneWidget);
    }
    await tocar('Voltar');
    await tocar('Apagar');
    expect(toques, ['voltar', 'apagar']);
  });

  test('na versão de teste, nada falta e o nível é à escolha', () {
    final p = comTreinos(10).paraTeste;
    expect(p.nivel, comTreinos(10).nivel);
    for (final n in [30, 1, 8, Progresso.nivelMaximoDeTeste]) {
      expect((p.comNivel(n, null).nivel, p.comNivel(n, null).xp), (n, 0));
      expect(p.comNivel(n, null).comNivel(2, null).nivel, 2);
    }
    // Continua subindo com os registros.
    var sobe = p.comNivel(2, null);
    for (final r in comTreinos(8).registros) {
      sobe = sobe.comRegistro(
        Tarefa(atividade: r.atividade, agenda: const Agenda(todosOsDias)),
        r.quando,
      );
    }
    expect(sobe.nivel, 3);
    for (final c in Classe.values) {
      for (final v in Vaga.values) {
        expect(itensDaLoja(c, v).every(p.tem), isTrue);
      }
    }
  });

  test('na versão de teste, os pontos são os de quem chegou àquele nível', () {
    int soma(Map<Atributo, int> m) => m.values.fold(0, (x, n) => x + n);
    // Por semana, 10 pontos do trabalho e 6 da academia, com 270 de XP.
    final r = Rotina(
      desde: dia(0),
      ocupacao: Ocupacao.trabalho,
      empregos: const [
        (
          nome: 'Tecnologia',
          atributo: Atributo.inteligencia,
          agenda: Agenda(diasUteis),
        ),
      ],
      treino: Treino.musculacao,
      agendaDoTreino: const Agenda({1, 3, 5}),
    );
    final jogo = comTreinos(10);
    final p = jogo.paraTeste.comPontosDoNivel(r);
    for (final a in Atributo.values) {
      expect(p.valor(a), jogo.valor(a), reason: 'ao entrar, nada muda');
    }
    expect(p.pontosLivres, jogo.pontosLivres);
    for (final n in const [1, 2, 6, 20, Progresso.nivelMaximoDeTeste]) {
      final t = p.comNivel(n, r);
      // Os dos níveis e metade dos que as atividades renderiam.
      final livres = t.pontosLivres;
      final dosNiveis = Progresso.pontosPorNivel * (n - 1);
      expect(livres - dosNiveis, closeTo(t.xpTotal * 8 / 270, 4));
      // Mais que isso não entra, e dá para tirar e pôr em outro lugar.
      expect(t.comPontos({Atributo.forca: livres + 1}).distribuidos, isEmpty);
      final cheio = t.comPontos({Atributo.forca: livres});
      expect(cheio.pontosLivres, 0);
      expect(
        cheio.comPontos({
          Atributo.forca: -livres,
          Atributo.destreza: livres,
        }).distribuidos[Atributo.destreza],
        livres,
      );
      // As atividades rendem o que renderiam até ali, com a mesma rotina.
      final deAtividades = soma({
        for (final a in Atributo.values)
          a: t.valor(a) - Progresso.valorInicial, //
      });
      expect(deAtividades, closeTo(t.xpTotal * 8 / 270, t.xpTotal * .001 + 4));
      // Descer de nível leva embora os pontos que passam da conta.
      final desceu = cheio.comNivel(1, r);
      expect((soma(desceu.distribuidos), desceu.pontosLivres), (0, 0));
      for (final a in Atributo.values) {
        expect(desceu.valor(a), Progresso.valorInicial, reason: '$n: $a');
      }
    }
    // Quem deixou pontos infinitos salvos volta para o limite.
    final antigo = Progresso(
      const [],
      distribuidos: const {Atributo.forca: 900, Atributo.estamina: 100},
      xpDeTeste: const Progresso([]).paraTeste.comNivel(5, r).xpDeTeste,
    ).comPontosDoNivel(r);
    final certo = const Progresso([]).paraTeste.comNivel(5, r).pontosLivres;
    expect(antigo.distribuidos[Atributo.forca], certo * 9 ~/ 10);
    expect(antigo.distribuidos[Atributo.estamina], certo ~/ 10);
    expect(antigo.valor(Atributo.inteligencia), greaterThan(20));
  });

  test('a versão de teste fica salva à parte, sem mexer na final', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final jogo = Salvo(progresso: comTreinos(5), nome: 'Ana');
    await jogo.salvar();
    expect(await Salvo.carregarTeste(), isNull);
    expect(await Salvo.estavaEmTeste(), isFalse);

    await Salvo.lembrarDoTeste(true);
    await jogo
        .com(
          progresso: jogo.progresso.paraTeste.comNivel(20, null),
          nome: 'Teste',
          bossDeTeste: Boss.dragao,
        )
        .salvar();
    expect(await Salvo.estavaEmTeste(), isTrue);
    final teste = (await Salvo.carregarTeste())!;
    expect((teste.teste, teste.progresso.nivel), (true, 20));
    expect((teste.nome, teste.bossDeTeste), ('Teste', Boss.dragao));

    final volta = await Salvo.carregar();
    expect((volta.teste, volta.nome), (false, 'Ana'));
    expect(volta.progresso.nivel, jogo.progresso.nivel);
    expect(volta.progresso.moedas, jogo.progresso.moedas);

    // Estragada, ela recomeça da cópia, sem perguntar nada.
    await SharedPreferencesAsync().setString('lifebound.v1.teste', '{');
    expect(await Salvo.carregarTeste(), isNull);
  });

  test('o refúgio diz o que falta registrar hoje', () {
    final treino = tarefa(Atividade.academia, agenda: const Agenda({1}));
    final leitura = tarefa(Atividade.leitura, agenda: const Agenda({1, 2}));
    String em(int d, [Progresso p = const Progresso([])]) => recadoDoDia([
      for (final t in [treino, leitura]) Semana(t, p.registros, dia(0), dia(d)),
    ]);
    expect(em(0), contains('2 lutas'));
    final umaFeita = const Progresso([]).comRegistro(treino, dia(0));
    expect(em(0, umaFeita), contains('uma luta: ${leitura.nome}'));
    expect(
      em(0, umaFeita.comRegistro(leitura, dia(0))),
      contains('Tudo feito'),
    );
    expect(em(2), contains('folga'));
    expect(
      recadoDoDia([Semana(treino, const [], dia(0), dia(2))], masmorra: true),
      'Hoje é folga. A masmorra espera seu herói.',
    );
  });

  group('quando os dados salvos se estragam', () {
    const chave = 'lifebound.v1';
    late SharedPreferencesAsync guardado;
    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      guardado = SharedPreferencesAsync();
    });

    test('o jogo volta para a cópia da última vez que abriu', () async {
      await Salvo(nome: 'Aldo', progresso: comTreinos(3)).salvar();
      expect((await Salvo.carregar()).recuperado, isFalse);
      await guardado.setString(chave, '{"registros": [');
      final salvo = await Salvo.carregar();
      expect((salvo.nome, salvo.recuperado), ('Aldo', true));
      expect(salvo.progresso.registros, hasLength(3));
      expect(salvo.com(som: false).recuperado, isFalse);
      // Da próxima vez, ele abre sem aviso, e o que estragou continua à parte.
      expect((await Salvo.carregar()).recuperado, isFalse);
      expect(await guardado.getString('$chave.danificado'), '{"registros": [');

      // O navegador lê como vazio o que nem texto é mais.
      await guardado.remove(chave);
      expect((await Salvo.carregar()).nome, 'Aldo');
    });

    test('sem cópia, avisa em vez de começar do zero', () async {
      await guardado.setString(chave, '[]');
      await expectLater(Salvo.carregar(), throwsA(isA<ProgressoDanificado>()));
      expect(await guardado.getString(chave), '[]');
    });
  });

  testWidgets('com o celular virado, o jogo continua em pé', (tester) async {
    final angulo = ValueNotifier(0);
    late MediaQueryData visto;
    final chave = GlobalKey();
    Future<void> abrir(Size tela, FakeViewPadding margem) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = tela
        ..padding = margem
        ..viewPadding = margem;
      await tester.pumpWidget(
        MaterialApp(
          builder: (_, filho) => SempreEmPe(angulo: angulo, child: filho!),
          home: Builder(
            builder: (context) {
              visto = MediaQuery.of(context);
              return Align(
                alignment: Alignment.topCenter,
                child: SizedBox(key: chave, width: 10, height: 10),
              );
            },
          ),
        ),
      );
      await tester.pump();
    }

    addTearDown(tester.view.reset);
    Offset alto() => tester.getCenter(find.byKey(chave));

    await abrir(const Size(390, 844), const FakeViewPadding(top: 47));
    expect(alto(), offsetMoreOrLessEquals(const Offset(195, 5)));

    // O recorte fica do lado para onde foi o alto do celular.
    angulo.value = 90;
    await abrir(const Size(844, 390), const FakeViewPadding(left: 47));
    expect(alto(), offsetMoreOrLessEquals(const Offset(5, 195)));
    expect(visto.size, const Size(390, 844));
    expect(visto.padding, const EdgeInsets.only(top: 47));

    angulo.value = 270;
    await abrir(const Size(844, 390), const FakeViewPadding(right: 47));
    expect(alto(), offsetMoreOrLessEquals(const Offset(839, 195)));
    expect(visto.padding, const EdgeInsets.only(top: 47));

    // Em um tablet deitado cabe a coluna em pé: nada gira.
    await abrir(const Size(1180, 820), FakeViewPadding.zero);
    expect(alto(), offsetMoreOrLessEquals(const Offset(590, 5)));
  });

  test('o dia do jogo vira às 4h, e não à meia-noite', () {
    final t = tarefa(Atividade.academia, agenda: const Agenda({2}));
    Situacao as(int d, int hora, int minuto) => Semana(
      t,
      const [],
      dia(0),
      tempoDoJogo(DateTime(2026, 12, 21 + d, hora, minuto)),
    ).situacao;
    // O treino de terça, dia 22.
    expect(as(1, 3, 59), Situacao.folga);
    expect(as(1, 4, 0), Situacao.aberta);
    expect(as(1, 23, 59), Situacao.aberta);
    expect(as(2, 0, 30), Situacao.aberta);
    expect(as(2, 3, 59), Situacao.aberta);
    expect(as(2, 4, 0), Situacao.folga);
    // Na virada do ano e com dias pulados.
    expect(tempoDoJogo(DateTime(2027, 1, 1, 2)), DateTime(2026, 12, 31, 22));
    expect(
      tempoDoJogo(DateTime(2026, 12, 31, 12), pulados: 2),
      DateTime(2027, 1, 2, 8),
    );
  });

  test('voltar para hoje desfaz os dias pulados sem tirar nada', () {
    final rotina = Rotina(
      desde: dia(0),
      ocupacao: Ocupacao.aposentado,
      habitos: const {Atividade.leitura},
    );
    final t = rotina.tarefas.single;
    // Quinta-feira. Registrou de segunda a quarta e pulou dez dias, com um
    // registro em cada um e dois bosses.
    final relogio = dia(3);
    var p = const Progresso([]);
    for (var d = 0; d < 14; d++) {
      if (d != 3) p = p.comRegistro(t, dia(d));
    }
    for (final d in [5, 12]) {
      p = p.comDuelo((
        boss: Boss.relogio,
        quando: dia(d),
        forca: 500 + d,
        venceu: true,
        sobra: 0,
      ));
    }
    final antes = Salvo(progresso: p, diasPulados: 10, rotina: rotina);
    final s = antes.semDiasPulados(relogio);
    expect(s.diasPulados, 0);
    expect(s.progresso.registros, hasLength(13));
    expect(
      (s.progresso.nivel, s.progresso.xp, s.progresso.moedas),
      (p.nivel, p.xp, p.moedas),
    );
    expect(s.progresso.trofeus, p.trofeus);
    expect(s.progresso.duelos.last.forca, 512);
    // Os dias de verdade ficam, e hoje e os próximos abrem.
    final registros = s.progresso.registros;
    Semana em(int d) => Semana(t, registros, rotina.desde, dia(d));
    expect(em(3).casas, [
      Casa.feita,
      Casa.feita,
      Casa.feita,
      Casa.marcada,
      Casa.marcada,
      Casa.marcada,
      Casa.marcada,
    ]);
    expect(em(3).situacao, Situacao.aberta);
    // E o boss volta a abrir já na folga desta semana.
    expect(AgendaDoBoss(antes.com(diasPulados: 0), dia(5)).aberta, isNull);
    expect(AgendaDoBoss(s, dia(5)).aberta, isNotNull);
  });

  test('voltar para hoje também traz a rotina de volta', () {
    Rotina de(int d) => Rotina(
      desde: dia(d),
      ocupacao: Ocupacao.aposentado,
      habitos: const {Atividade.leitura},
    );
    // Hoje é quinta. As respostas foram dadas num dia pulado.
    final nova = Salvo(diasPulados: 20, rotina: de(20));
    expect(nova.semDiasPulados(dia(3)).rotina!.desde, tempoDoJogo(dia(3)));
    // Uma troca que já valia continua, e uma que esperava ainda espera.
    Troca troca(int inicio) => (rotina: de(0), inicio: dia(inicio));
    final valia = Salvo(diasPulados: 10, rotina: de(0), troca: troca(7));
    expect(valia.semDiasPulados(dia(3)).troca!.inicio, DateTime(2026, 12, 24));
    final espera = Salvo(diasPulados: 10, rotina: de(0), troca: troca(14));
    expect(espera.semDiasPulados(dia(3)).troca!.inicio, DateTime(2026, 12, 28));
    // Antes da virada, à 1h de quinta, hoje ainda é quarta.
    expect(
      valia.semDiasPulados(DateTime(2026, 12, 24, 1)).troca!.inicio,
      DateTime(2026, 12, 23),
    );
  });

  testWidgets('só gasta os pontos depois de confirmar', (tester) async {
    Map<Atributo, int>? confirmado;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 390,
            height: PainelAtributos.altura,
            child: PainelAtributos(
              progresso: comTreinos(4),
              avatar: const Avatar(classe: Classe.feiticeiro),
              aoConfirmar: (p) => confirmado = p,
              aoVoltar: () {},
            ),
          ),
        ),
      ),
    );
    final por = find.bySemanticsLabel('Pôr ponto em Inteligência');
    expect(find.textContaining('Dano Mágico 34'), findsOneWidget);
    // A arma inicial usa o maior dos dois, e os treinos deram força.
    expect(find.textContaining('Dano Físico 41'), findsOneWidget);
    expect(find.textContaining('o maior dos dois danos'), findsOneWidget);
    for (var i = 0; i < 7; i++) {
      await tester.tap(por);
      await tester.pump();
    }
    await tester.tap(find.bySemanticsLabel('Tirar ponto de Inteligência'));
    await tester.pump();
    // 21 de base, mais os 6 pontos, com 30% da classe e 25% do cajado.
    expect(find.textContaining('Dano Mágico 44'), findsOneWidget);
    expect(find.text('3 pontos livres'), findsOneWidget);
    expect(confirmado, isNull);
    await tester.tap(find.bySemanticsLabel('Confirmar'));
    expect(confirmado![Atributo.inteligencia], 6);
  });

  testWidgets('na versão de teste, os pontos voltam, e nada passa do limite', (
    tester,
  ) async {
    Map<Atributo, int>? confirmado;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 390,
            height: PainelAtributos.altura,
            child: PainelAtributos(
              progresso: const Progresso([]).paraTeste
                  .comNivel(31, null)
                  .comPontos({Atributo.forca: 143, Atributo.estamina: 5}),
              avatar: const Avatar(),
              aoConfirmar: (p) => confirmado = p,
              aoVoltar: () {},
            ),
          ),
        ),
      ),
    );
    // Sobram 2 dos 150, e o segundo toque não faz nada. Só há 5 para tirar da
    // estamina, e com eles sobram 5 de novo.
    expect(find.text('2 pontos livres'), findsOneWidget);
    for (final rotulo in [
      for (var i = 0; i < 2; i++) 'Pôr ponto em Destreza',
      for (var i = 0; i < 2; i++) 'Tirar ponto de Estamina',
    ]) {
      await tester.tap(find.bySemanticsLabel(rotulo));
      await tester.pump();
    }
    expect(find.text('5 pontos livres'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Confirmar'));
    expect(confirmado![Atributo.destreza], 2);
    expect(confirmado![Atributo.estamina], -5);
  });

  testWidgets('segurar o botão põe vários pontos, até acabarem', (
    tester,
  ) async {
    Map<Atributo, int>? confirmado;
    final progresso = comTreinos(40);
    final livres = progresso.pontosLivres;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 390,
            height: PainelAtributos.altura,
            child: PainelAtributos(
              progresso: progresso,
              avatar: const Avatar(),
              aoConfirmar: (p) => confirmado = p,
              aoVoltar: () {},
            ),
          ),
        ),
      ),
    );
    final por = find.bySemanticsLabel('Pôr ponto em Força');
    Future<void> segurar(int repeticoes) async {
      final dedo = await tester.startGesture(tester.getCenter(por));
      await tester.pump(const Duration(milliseconds: 510));
      for (var i = 0; i < repeticoes; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      await dedo.up();
      await tester.pump();
    }

    await segurar(4);
    expect(find.text('${livres - 5} pontos livres'), findsOneWidget);
    // Soltou: não anda mais.
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('${livres - 5} pontos livres'), findsOneWidget);
    await segurar(livres + 5);
    expect(find.text('0 pontos livres'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Confirmar'));
    expect(confirmado![Atributo.forca], livres);
  });

  testWidgets('o formulário só avança com resposta e monta a rotina', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Rotina? pronta;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Formulario(
            atual: null,
            jaJoga: false,
            agora: dia(0),
            aoTerminar: (r) => pronta = r,
            aoCancelar: () {},
            aoMudarDePasso: (_) {},
          ),
        ),
      ),
    );
    Future<void> tocar(String rotulo) async {
      final alvo = find.bySemanticsLabel(rotulo).last;
      await tester.ensureVisible(alvo);
      await tester.pumpAndSettle();
      await tester.tap(alvo);
      await tester.pumpAndSettle();
    }

    Future<void> escolher(String campo, String opcao) async {
      await tocar(campo);
      await tester.scrollUntilVisible(
        find.text(opcao),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(opcao).last);
      await tester.pumpAndSettle();
    }

    await tocar('Começar');
    await tocar('Continuar');
    expect(find.text('Com o que você trabalha?'), findsOneWidget);
    await escolher('Trabalho principal: escolha na lista', 'Construção civil');
    await tocar('sexta');
    await tocar('Tenho dois empregos');
    await tocar('Continuar');
    // Falta dizer qual é o segundo emprego.
    expect(find.text('Com o que você trabalha?'), findsOneWidget);
    await escolher(
      'Segundo emprego: escolha na lista',
      'Outro, quero escrever',
    );
    await tester.enterText(find.byType(TextField), 'DJ');
    await tester.pumpAndSettle();
    await tocar('Continuar');
    expect(find.text('Com o que você trabalha?'), findsOneWidget);
    await tocar('A cabeça');
    await tocar('Continuar');
    await tocar('Não treino');
    await tocar('Continuar');
    await escolher('Esporte: escolha na lista', 'Boxe');
    await tocar('Meus dias variam');
    await tocar('Mais vezes');
    await tocar('Continuar');
    await tocar('Outra língua');
    await tocar('Continuar');
    // Só cabe um hábito: vale o último tocado.
    await tocar('Ler um livro');
    await tocar('Dormir bem');
    await tocar('Ver minhas batalhas');
    expect(pronta, isNull);
    await tocar('Entrar no refúgio');

    final tarefas = pronta!.tarefas;
    expect(tarefas.map((t) => t.nome), [
      'Trabalho: Construção civil',
      'Trabalho: DJ',
      'Boxe',
      'Estudar outra língua',
      'Dormir bem',
    ]);
    expect(tarefas[0].agenda.dias, {1, 2, 3, 4});
    expect(tarefas[1].atributo, Atributo.inteligencia);
    expect(tarefas[2].agenda.vezes, 3);
  });

  testWidgets('quem se aposentou escolhe até dois afazeres', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Rotina? pronta;
    Widget formulario(Rotina? atual) => MaterialApp(
      home: Scaffold(
        body: Formulario(
          key: ValueKey(atual),
          atual: atual,
          jaJoga: false,
          agora: dia(0),
          aoTerminar: (r) => pronta = r,
          aoCancelar: () {},
          aoMudarDePasso: (_) {},
        ),
      ),
    );
    await tester.pumpWidget(formulario(null));
    Future<void> tocar(String rotulo) async {
      final alvo = find.bySemanticsLabel(rotulo).last;
      await tester.ensureVisible(alvo);
      await tester.pumpAndSettle();
      await tester.tap(alvo);
      await tester.pumpAndSettle();
    }

    Future<void> escolher(String campo, String opcao) async {
      await tocar(campo);
      await tester.scrollUntilVisible(
        find.text(opcao),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(opcao).last);
      await tester.pumpAndSettle();
    }

    await tocar('Começar');
    await escolher('Trabalho principal: escolha na lista', 'Aposentado');
    await escolher('Afazer: escolha na lista', 'Tocar um instrumento');
    await escolher(
      'Adicionar outro afazer: escolha na lista',
      'Outro, quero escrever',
    );
    // Com dois, não cabe mais nenhum.
    expect(find.text('Adicionar outro afazer'), findsNothing);
    await tocar('Continuar');
    // Falta escrever e dizer o que ele exige.
    expect(find.text('O que ocupa os seus dias?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Passear com os cães');
    await tester.pumpAndSettle();
    await tocar('Fôlego: em pé, na rua ou com gente');
    await tocar('Continuar');
    await tocar('Não treino');
    await tocar('Continuar');
    await tocar('Não pratico esporte');
    await tocar('Continuar');
    await tocar('Não estou estudando');
    await tocar('Continuar');
    await tocar('Ver minhas batalhas');
    await tocar('Entrar no refúgio');
    expect(pronta!.tarefas.map((t) => (t.nome, t.atributo, t.monstro)), [
      ('Tocar um instrumento', Atributo.destreza, Monstro.aranha),
      ('Passear com os cães', Atributo.estamina, Monstro.troll),
    ]);
    expect(pronta!.tarefas.map((t) => t.agenda.dias), [
      {1, 3, 5},
      {2, 4},
    ]);

    // Ao rever, as respostas voltam. Quem passa a trabalhar deixa os afazeres.
    final antes = pronta!;
    await tester.pumpWidget(formulario(antes));
    expect(find.text('Tocar um instrumento'), findsOneWidget);
    expect(find.text('Passear com os cães'), findsOneWidget);
    await escolher('Trabalho principal: Aposentado', 'Construção civil');
    expect(find.text('O que ocupa os seus dias?'), findsNothing);
    for (var i = 0; i < 4; i++) {
      await tocar('Continuar');
    }
    await tocar('Ver minhas batalhas');
    await tocar('Entrar no refúgio');
    expect(pronta!.tarefas.map((t) => t.nome), ['Trabalhar']);
  });

  testWidgets('o afazer entra no lugar da procura de emprego', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Rotina? pronta;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Formulario(
            // Alguém que tinha dois afazeres, um deles três vezes por semana.
            atual: Rotina(
              desde: dia(0),
              ocupacao: Ocupacao.aposentado,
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
            ),
            jaJoga: true,
            agora: dia(0),
            aoTerminar: (r) => pronta = r,
            aoCancelar: () {},
            aoMudarDePasso: (_) {},
          ),
        ),
      ),
    );
    Future<void> tocar(String rotulo) async {
      final alvo = find.bySemanticsLabel(rotulo).last;
      await tester.ensureVisible(alvo);
      await tester.pumpAndSettle();
      await tester.tap(alvo);
      await tester.pumpAndSettle();
    }

    // Com cinco dias ocupados, um dia novo toma o lugar de outro.
    await tocar('sábado');
    await tocar('Trabalho principal: Aposentado');
    await tester.tap(find.text('Desempregado').last);
    await tester.pumpAndSettle();
    // Só cabe um afazer, em dois dias.
    expect(find.text('Horta ou jardim'), findsOneWidget);
    expect(find.text('Xadrez ou cartas'), findsNothing);
    expect(find.text('Adicionar outro afazer'), findsNothing);
    await tocar('terça');
    await tocar('quinta');
    expect(find.textContaining('Seg, Qua, Sex.'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await tocar('Continuar');
    }
    await tocar('Ver minhas batalhas');
    await tocar('Entrar no refúgio');
    expect(pronta!.tarefas.map((t) => t.atividade), [
      Atividade.procura,
      Atividade.afazer,
    ]);
    expect(pronta!.tarefas.map((t) => t.agenda.dias), [
      {1, 3, 5},
      {2, 4},
    ]);
  });

  testWidgets('a tela inicial cabe em qualquer celular e começa com um toque', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    var toques = 0;
    final cena = Abertura();
    for (final (tamanho, densidade) in [
      (const Size(320, 480), 2.0),
      (const Size(390, 844), 3.0),
      (const Size(480, 720), 1.0),
    ]) {
      tester.view
        ..devicePixelRatio = densidade
        ..physicalSize = tamanho * densidade;
      await tester.pumpWidget(
        MaterialApp(
          theme: _comALetraDoJogo,
          home: Material(
            child: TelaInicial(cena: cena, aoComecar: () => toques++),
          ),
        ),
      );
      final logo = tester.getRect(find.byType(Logo));
      final convite = tester.getRect(find.text('Toque para começar'));
      final tela = Offset.zero & tamanho;
      expect(tela.contains(logo.topLeft), isTrue);
      expect(tela.contains(logo.bottomRight), isTrue);
      expect(tela.contains(convite.bottomRight), isTrue);
      expect(logo.bottom, lessThan(convite.top));
      // Um pixel da arte ocupa pixels inteiros do celular.
      expect(logo.width * densidade % Logo.largura, closeTo(0, .001));
      toques = 0;
      await tester.tapAt(tela.bottomCenter - const Offset(0, 4));
      await tester.tapAt(const Offset(4, 4));
      expect(toques, 2);
    }
  });

  testWidgets('atrás da tela inicial, nada se toca antes do começo', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await tester.pumpWidget(
      LifeboundApp(
        salvo: Salvo(
          nome: 'Herói',
          avatar: const Avatar(),
          rotina: Rotina(
            desde: DateTime(2026, 12, 21),
            ocupacao: Ocupacao.trabalho,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TelaInicial), findsOneWidget);
    expect(find.bySemanticsLabel('Lutar'), findsNothing);
    await tester.tapAt(const Offset(400, 300));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TelaInicial), findsNothing);
    expect(find.bySemanticsLabel('Lutar'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
