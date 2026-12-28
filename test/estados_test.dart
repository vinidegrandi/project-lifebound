import 'dart:async';
import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifebound/arena.dart';
import 'package:lifebound/avatar.dart';
import 'package:lifebound/boss.dart';
import 'package:lifebound/equipamento.dart';
import 'package:lifebound/estados.dart';
import 'package:lifebound/ficha.dart';
import 'package:lifebound/luta.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a ferida fecha logo, até o golpe especial a deixar aberta', () {
    final estado = Estado()..mostrar(Condicao.sangramento, dura: 1.6);
    estado.update(1.5);
    expect(estado.qual, Condicao.sangramento);
    estado.update(.2);
    expect(estado.qual, isNull);

    estado
      ..mostrar(Condicao.sangramento)
      ..mostrar(Condicao.sangramento, dura: 1.6)
      ..update(60);
    expect(estado.qual, Condicao.sangramento);
  });

  test('o gelo sai quando o monstro perde a vez, e o veneno fica', () {
    final gelo = Estado()
      ..mostrar(Condicao.gelo)
      ..update(.1)
      ..descongelar()
      ..update(.5);
    // Dá tempo de ver, mesmo quando passa depressa.
    expect(gelo.qual, Condicao.gelo);
    gelo.update(1);
    expect(gelo.qual, isNull);

    final veneno = Estado()
      ..mostrar(Condicao.veneno)
      ..descongelar()
      ..update(60);
    expect(veneno.qual, Condicao.veneno);
  });

  test('o escudo e o alvo da expedição somem com a luta', () {
    final estado = Estado()
      ..contra = Ficha.resistido
      ..mostrar(Condicao.fogo)
      ..limpar();
    expect(estado.contra, 0);
    expect(estado.qual, isNull);
  });

  test('na luta, o ícone é o da condição da arma e some no fim', () async {
    const comIcone = {
      Condicao.veneno,
      Condicao.sangramento,
      Condicao.fogo,
      Condicao.gelo,
      Condicao.corrente,
    };
    for (final condicao in [null, ...Condicao.values]) {
      final arma = Arma.values.firstWhere((a) => a.condicao == condicao);
      final base = Avatar(classe: arma.classe);
      final avatar = base.vestindo(base.equipamento.com(arma));
      // Uma vitória e uma derrota.
      for (final forca in const [0, 9000]) {
        final arena = Arena(
          alturaPainel: 110,
          avatar: avatar,
          boss: Boss.preguica,
        )..onGameResize(Vector2(390, 844));
        // ignore: invalid_use_of_internal_member
        await arena.load();
        // ignore: invalid_use_of_internal_member
        arena.mount();
        final luta = Luta.contraBoss(
          Ficha(
            const {},
            nivel: 4,
            classe: arma.classe,
            equipamento: avatar.equipamento,
          ),
          FichaDoBoss(Boss.preguica, forca),
          sorte: Random(1),
        );
        final vistos = <Condicao>{};
        var fim = false;
        unawaited(arena.enfrentar(luta, 3).then((_) => fim = true));
        for (var q = 0; !fim && q < 30 * 90; q++) {
          await Future<void>.delayed(Duration.zero);
          arena.update(1 / 30);
          final qual = arena.monstro.estado.qual;
          if (qual != null) vistos.add(qual);
        }
        final motivo = '${arma.name}, força $forca';
        expect(fim, isTrue, reason: motivo);
        expect(arena.monstro.estado.qual, isNull, reason: motivo);
        final houve =
            comIcone.contains(condicao) &&
            luta.golpes.any(
              (g) => g.condicao == condicao || g.especial && g.doHeroi,
            );
        expect(vistos, houve ? {condicao} : isEmpty, reason: motivo);
      }
    }
  });
}
