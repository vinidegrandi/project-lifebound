/// O dia a dia do registro: que monstro vem e a subida de nível.
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifebound/atividades.dart';
import 'package:lifebound/avatar.dart';
import 'package:lifebound/ficha.dart';
import 'package:lifebound/luta.dart';
import 'package:lifebound/painel_nivel.dart';
import 'package:lifebound/progresso.dart';
import 'package:lifebound/refugios.dart';
import 'package:lifebound/rotina.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Tarefa tarefa(Atividade a) =>
    Tarefa(atividade: a, agenda: const Agenda(todosOsDias));

final treino = tarefa(Atividade.academia);

DateTime em(int dia, [int hora = 12]) => DateTime(2027, 1, 4 + dia, hora);

Progresso treinos(int n) =>
    [for (var d = 0; d < n; d++) d]
        .fold(const Progresso([]), (p, d) => p.comRegistro(treino, em(d, 8)));

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final letra = FontLoader('Jersey')
      ..addFont(rootBundle.load('assets/fonts/Jersey10-Regular.ttf'));
    await letra.load();
  });

  group('os monstros de cada atividade', () {
    test('todo monstro de atividade tem um par, com arte própria', () {
      final primeiros = {
        for (final a in Atividade.values)
          if (a.monstro.par != null) a.monstro,
      };
      expect(primeiros.length, greaterThanOrEqualTo(8));
      final pares = [for (final m in Monstro.values) ?m.par];
      expect(pares.toSet(), hasLength(pares.length));
      for (final m in Monstro.values) {
        expect(File('assets/images/${m.name}.png').existsSync(), isTrue);
        // Quem é par não tem outro: a troca vai e volta entre dois.
        if (pares.contains(m)) expect(m.par, isNull);
      }
    });

    test('os dois se revezam, sem três iguais seguidos', () {
      for (final a in Atividade.values) {
        final t = tarefa(a);
        final vistos = [for (var n = 0; n < 200; n++) t.encontro(n).monstro];
        for (final m in {t.monstro, t.monstro.par ?? t.monstro}) {
          expect(
            vistos.where((v) => v == m).length,
            t.monstro.par == null ? 200 : 100,
          );
        }
        if (t.monstro.par == null) continue;
        for (var n = 2; n < 200; n++) {
          expect(
            vistos[n] == vistos[n - 1] && vistos[n] == vistos[n - 2],
            isFalse,
          );
        }
      }
    });

    test('perto de um em dez é raro, e o sorteio não muda', () {
      var raros = 0;
      for (final a in Atividade.values) {
        final t = tarefa(a);
        for (var n = 0; n < 500; n++) {
          final e = t.encontro(n);
          expect(t.encontro(n), e);
          if (n < 3) expect(e.raro, isFalse);
          if (e.raro) raros++;
        }
      }
      expect(raros / (500 * Atividade.values.length), closeTo(.1, .02));
    });

    test('o raro é mais forte, paga o dobro de moedas e ainda é vencido', () {
      final ficha = Ficha.de(const Progresso([]), const Avatar());
      for (final m in Monstro.comuns) {
        final comum = Luta.simular(ficha, m);
        final raro = Luta.simular(ficha, m, raro: true);
        expect(raro.vidaMonstro, greaterThan(comum.vidaMonstro));
        expect(raro.venceu, isTrue);
      }
      final p = const Progresso([]).comRegistro(treino, em(0), raro: true);
      expect(p.moedas, 20);
      expect(p.xp, treinos(1).xp);
    });
  });

  test('o raro fica salvo, e o progresso de antes dele ainda abre', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final p = treinos(1).comRegistro(treino, em(1), raro: true);
    await Salvo(progresso: p).salvar();
    final lido = (await Salvo.carregar()).progresso;
    expect([for (final r in lido.registros) r.raro], [false, true]);
    expect(lido.moedas, p.moedas);
  });

  for (final largura in [320.0, 390.0, 480.0]) {
    testWidgets('a subida de nível cabe em $largura pontos', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final toques = <String>[];
      Ficha ficha(int n) => Ficha.de(treinos(n), const Avatar());
      Future<void> abrir(int pontos, Refugio? refugio) => tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Jersey'),
          home: Material(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: largura - 40,
                height: PainelNivel.altura - 20,
                child: PainelNivel(
                  antes: ficha(3),
                  depois: ficha(4),
                  pontosLivres: pontos,
                  refugio: refugio,
                  aoDistribuir: () => toques.add('distribuir'),
                  aoContinuar: () => toques.add('continuar'),
                ),
              ),
            ),
          ),
        ),
      );

      for (final refugio in [null, ...Refugio.values]) {
        await abrir(125, refugio);
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Você chegou ao nível 2!'), findsOneWidget);
        expect(find.text('125 pontos para distribuir'), findsOneWidget);
        expect(
          find.textContaining('Novo refúgio'),
          refugio == null ? findsNothing : findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.bySemanticsLabel('Distribuir'));
      await tester.tap(find.bySemanticsLabel('Continuar'));
      expect(toques, ['distribuir', 'continuar']);
      await abrir(0, null);
      expect(find.text('Distribuir'), findsNothing);
    });
  }
}
