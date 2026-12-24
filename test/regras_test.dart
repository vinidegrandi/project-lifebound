import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifebound/atividades.dart';
import 'package:lifebound/luta.dart';
import 'package:lifebound/momento.dart';
import 'package:lifebound/painel_atributos.dart';
import 'package:lifebound/progresso.dart';
import 'package:lifebound/refugios.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  Progresso comTreinos(int n) => Progresso([
    for (var i = 0; i < n; i++)
      (atividade: Atividade.academia, quando: DateTime(2026, 1, 1 + i, 7)),
  ]);

  test('cada atividade tem o seu limite por dia do calendário', () {
    final noite = DateTime(2026, 12, 24, 23, 50);
    var p = const Progresso([]).comRegistro(Atividade.academia, noite);
    expect(p.podeRegistrar(Atividade.academia, noite), isFalse);
    expect(p.podeRegistrar(Atividade.leitura, noite), isTrue);
    expect(
      p.podeRegistrar(Atividade.academia, DateTime(2026, 12, 25, 0, 1)),
      isTrue,
    );
    // Dois empregos no mesmo dia, mas não três.
    p = p.comRegistro(Atividade.trabalho, noite);
    expect(p.podeRegistrar(Atividade.trabalho, noite), isTrue);
    p = p.comRegistro(Atividade.trabalho, noite);
    expect(p.podeRegistrar(Atividade.trabalho, noite), isFalse);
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

  test('cada atividade fortalece o próprio atributo', () {
    final p = const Progresso([])
        .comRegistro(Atividade.leitura, DateTime(2026, 1, 1));
    expect(p.valor(Atributo.inteligencia), 6);
    expect(p.valor(Atributo.forca), 5);
    expect(p.xp, Atividade.leitura.xp);
  });

  test('os refúgios se abrem com o nível', () {
    expect(Refugio.doNivel(1), Refugio.ruinas);
    expect(Refugio.doNivel(4), Refugio.clareira);
    expect(Refugio.doNivel(99), Refugio.castelo);
    expect(Refugio.depoisDoNivel(4), Refugio.taverna);
    expect(Refugio.depoisDoNivel(13), isNull);
  });

  test('treinos viram XP, nível, força e pontos livres', () {
    (int, int, int, int) resumo(int treinos) {
      final p = comTreinos(treinos);
      return (p.nivel, p.xp, p.valor(Atributo.forca), p.pontosLivres);
    }

    expect(resumo(0), (1, 0, 5, 0));
    expect(resumo(1), (1, 40, 6, 0));
    // 80 XP: 50 para o nível 2, sobram 30.
    expect(resumo(2), (2, 30, 7, 3));
  });

  test('pontos livres vão para o atributo escolhido e continuam lá', () {
    final p = comTreinos(2).comPontos({Atributo.inteligencia: 2});
    expect(p.valor(Atributo.inteligencia), 7);
    expect(p.valor(Atributo.forca), 7);
    expect(p.pontosLivres, 1);
    // Não dá para gastar mais do que tem.
    expect(p.comPontos({Atributo.estamina: 2}).valor(Atributo.estamina), 5);
    expect(
      p
          .comRegistro(Atividade.academia, DateTime(2026, 2))
          .valor(Atributo.inteligencia),
      7,
    );
  });

  test('o herói sempre vence, e vence mais rápido quando está mais forte', () {
    double mediaDeGolpes(int treinos) {
      final p = comTreinos(treinos);
      var total = 0;
      for (var i = 0; i < 500; i++) {
        final luta = Luta.simular(
          forca: p.valor(Atributo.forca),
          inteligencia: p.valor(Atributo.inteligencia),
          estamina: p.valor(Atributo.estamina),
          nivel: p.nivel,
          sorte: Random(i),
        );
        expect(luta.golpes.last.doHeroi, isTrue);
        expect(luta.golpes.last.vidaRestante, 0);
        expect(
          luta.golpes.where((g) => !g.doHeroi).every((g) => g.vidaRestante > 0),
          isTrue,
        );
        total += luta.golpes.length;
      }
      return total / 500;
    }

    expect(mediaDeGolpes(20), lessThan(mediaDeGolpes(0)));
  });

  test('o que foi salvo volta igual', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    expect((await Salvo.carregar()).progresso.registros, isEmpty);
    await Salvo(
      progresso: comTreinos(3).comPontos({Atributo.estamina: 1}),
      diasPulados: 2,
      nome: 'Artur',
    ).salvar();
    final lido = await Salvo.carregar();
    expect(lido.progresso.registros, comTreinos(3).registros);
    expect(lido.progresso.valor(Atributo.estamina), 6);
    expect(lido.diasPulados, 2);
    expect(lido.nome, 'Artur');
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
    expect(lido.progresso.nivel, 2);
    expect(lido.progresso.pontosLivres, 3);
    expect(lido.diasPulados, 1);
    expect(lido.nome, isNull);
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
              progresso: comTreinos(2),
              aoConfirmar: (p) => confirmado = p,
              aoVoltar: () {},
            ),
          ),
        ),
      ),
    );
    final por = find.bySemanticsLabel('Pôr ponto em Inteligência');
    for (var i = 0; i < 5; i++) {
      await tester.tap(por);
      await tester.pump();
    }
    await tester.tap(find.bySemanticsLabel('Tirar ponto de Inteligência'));
    await tester.pump();
    expect(find.text('1 ponto livre'), findsOneWidget);
    expect(confirmado, isNull);
    await tester.tap(find.bySemanticsLabel('Confirmar'));
    expect(confirmado![Atributo.inteligencia], 2);
  });
}
