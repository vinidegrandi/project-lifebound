import 'package:flame/flame.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifebound/boss.dart';
import 'package:lifebound/progresso.dart';
import 'package:lifebound/tela_trofeus.dart';
import 'package:material_ui/material_ui.dart';

Duelo _duelo(Boss b, DateTime quando, {bool venceu = true}) =>
    (boss: b, quando: quando, forca: 100, venceu: venceu, sobra: 0, peca: null);

void main() {
  test('cada boss diz os meses em que aparece', () {
    expect(mesesDoBoss(Boss.preguica), 'janeiro, maio e setembro');
    expect(mesesDoBoss(Boss.relogio), 'abril, agosto e dezembro');
  });

  testWidgets('a sala mostra o que foi ganho e o que falta', (tester) async {
    final letra = FontLoader('Jersey')
      ..addFont(rootBundle.load('assets/fonts/Jersey10-Regular.ttf'));
    await tester.runAsync(letra.load);
    addTearDown(tester.view.reset);
    var voltas = 0;
    Future<void> abrir(Size tela, List<Duelo> duelos) async {
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = tela * 2;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Jersey'),
          home: Material(
            child: TelaTrofeus(
              key: UniqueKey(),
              progresso: Progresso(const [], duelos: duelos),
              aoVoltar: () => voltas++,
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future.wait([
          for (final b in Boss.values) Flame.images.load(b.trofeu),
        ]),
      );
      await tester.pump();
    }

    for (final tela in const [Size(320, 568), Size(393, 852), Size(480, 900)]) {
      await abrir(tela, const []);
      expect(find.text('0 de 4'), findsOneWidget);
      expect(find.textContaining('Vença a luta'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('^Troféu que falta')),
        findsNWidgets(4),
      );

      await abrir(tela, [
        _duelo(Boss.hidra, DateTime(2027, 2, 6)),
        _duelo(Boss.dragao, DateTime(2027, 3, 6), venceu: false),
        _duelo(Boss.preguica, DateTime(2027, 5, 1)),
        _duelo(Boss.hidra, DateTime(2027, 6, 5)),
        _duelo(Boss.relogio, DateTime(2027, 8, 7), venceu: false),
      ]);
      expect(find.text('2 de 4'), findsOneWidget);
      // Abre na última vitória.
      expect(find.text(Boss.hidra.nome), findsOneWidget);
      expect(find.textContaining('ganho em 06/02/2027'), findsOneWidget);
      expect(find.textContaining('2 vitórias'), findsOneWidget);
      // Os nichos ficam inteiros na tela, fora do painel.
      for (final b in Boss.values) {
        final nicho = tester.getRect(
          find.bySemanticsLabel(RegExp('^Troféu.*${b.nome}')),
        );
        expect(nicho.top, greaterThan(0));
        expect(nicho.left, greaterThan(0));
        expect(nicho.right, lessThan(tela.width));
        expect(
          nicho.bottom,
          lessThan(tela.height - TelaTrofeus.alturaDoPainel),
        );
      }
      await tester.tap(find.bySemanticsLabel(RegExp('falta: O Dragão')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(Boss.dragao.nome), findsOneWidget);
      expect(
        find.textContaining('Ele aparece em março, julho e novembro'),
        findsOneWidget,
      );
      await tester.tap(find.bySemanticsLabel('Voltar ao refúgio'));
    }
    expect(voltas, 3);
  });
}
