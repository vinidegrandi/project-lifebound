import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifebound/luta.dart';
import 'package:lifebound/progresso.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  Progresso comTreinos(int n) =>
      Progresso([for (var i = 0; i < n; i++) DateTime(2026, 1, 1 + i, 7)]);

  test('só um treino por dia do calendário', () {
    final p = const Progresso([]).comTreino(DateTime(2026, 12, 24, 23, 50));
    expect(p.podeTreinar(DateTime(2026, 12, 24, 23, 59)), isFalse);
    expect(p.podeTreinar(DateTime(2026, 12, 25, 0, 1)), isTrue);
  });

  test('treinos viram XP, nível e força', () {
    expect(
      (comTreinos(0).nivel, comTreinos(0).xp, comTreinos(0).forca),
      (1, 0, 5),
    );
    expect(
      (comTreinos(1).nivel, comTreinos(1).xp, comTreinos(1).forca),
      (1, 40, 6),
    );
    // 80 XP: 50 para o nível 2, sobram 30.
    expect(
      (comTreinos(2).nivel, comTreinos(2).xp, comTreinos(2).forca),
      (2, 30, 8),
    );
  });

  test('o herói sempre vence, e vence mais rápido quando está mais forte', () {
    double mediaDeGolpes(int treinos) {
      final p = comTreinos(treinos);
      var total = 0;
      for (var i = 0; i < 500; i++) {
        final luta = Luta.simular(
          forca: p.forca,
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
    expect((await Salvo.carregar()).progresso.treinos, isEmpty);
    await Salvo(progresso: comTreinos(3), diasPulados: 2).salvar();
    final lido = await Salvo.carregar();
    expect(lido.progresso.treinos, comTreinos(3).treinos);
    expect(lido.diasPulados, 2);
  });
}
