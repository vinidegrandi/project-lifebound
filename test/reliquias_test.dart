import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifebound/avatar.dart';
import 'package:lifebound/avatar_arte.dart';
import 'package:lifebound/boss.dart';
import 'package:lifebound/equipamento.dart';
import 'package:lifebound/expedicao.dart';
import 'package:lifebound/ficha.dart';
import 'package:lifebound/luta.dart';
import 'package:lifebound/poses.dart';
import 'package:lifebound/progresso.dart';
import 'package:lifebound/tela.dart';

Progresso com({int chaves = 0}) {
  final dia = DateTime(2026, 12, 1, 12);
  return Progresso(
    const [],
    jornadas: [
      for (var i = 0; i < chaves; i++)
        Jornada(quando: dia, sala: 10, fim: Fim.venceu),
      Jornada(quando: dia, sala: 10, fim: Fim.caiu),
      Jornada(quando: dia, sala: 10, fim: Fim.voltou),
    ],
  );
}

void main() {
  test('as chaves da expedição se trocam pelas armas do Carcereiro', () {
    final arma = reliquias(Classe.rogue).first;
    expect(arma, Arma.gazua);
    var p = com(chaves: Arma.chaves - 1);
    expect(p.chaves, Arma.chaves - 1);
    expect(p.comCompra(arma).tem(arma), isFalse);
    p = com(chaves: Arma.chaves + 3).comCompra(arma);
    expect(p.tem(arma), isTrue);
    expect(p.chaves, 3);
    expect(p.moedas, com(chaves: Arma.chaves + 3).moedas);
    expect(p.comCompra(Arma.chaveMestra).tem(Arma.chaveMestra), isFalse);
  });

  test(
    'as relíquias aparecem na loja, sem se misturar com o que se compra',
    () {
      for (final classe in Classe.values) {
        for (final vaga in Vaga.values) {
          final secoes = secoesDaLoja(classe, vaga);
          final delas = secoes.where((s) => s.classe == null).toList();
          expect(secoes.first.classe, classe);
          expect(delas, hasLength(vaga == Vaga.arma ? 1 : 0));
          for (final s in delas) {
            expect(s.itens, hasLength(Classe.values.length));
            expect(s.itens.every((i) => i.reliquia), isTrue);
          }
          for (final s in secoes.where((s) => s.classe != null)) {
            expect(s.itens.any((i) => i.reliquia), isFalse);
          }
        }
      }
    },
  );

  /// Muitas lutas contra um boss que o herói às vezes vence.
  Iterable<Luta> lutas(Equipamento e) sync* {
    final pontos = {for (final a in Atributo.values) a: 60};
    final f = Ficha(
      pontos,
      nivel: 10,
      classe: Classe.guerreiro,
      equipamento: e,
    );
    for (var i = 0; i < 400; i++) {
      final boss = FichaDoBoss(Boss.values[i % 4], 2000 + 12 * i);
      yield Luta.contraBoss(f, boss, sorte: Random(i));
    }
  }

  test('a corrente deixa os golpes do monstro cada vez mais fracos', () {
    double media(Arma arma, int vez) {
      final danos = [
        for (final luta in lutas(
          Equipamento.inicial(Classe.guerreiro).com(arma),
        ))
          ?luta.golpes
              .where((g) => !g.doHeroi && !g.especial)
              .elementAtOrNull(vez)
              ?.dano,
      ];
      return danos.reduce((a, b) => a + b) / danos.length;
    }

    final (cedo, tarde) = (
      media(Arma.chaveMestra, 0) / media(Arma.laminaDoTrovao, 0),
      media(Arma.chaveMestra, 4) / media(Arma.laminaDoTrovao, 4),
    );
    expect(cedo, closeTo(1 - Luta.elo / 100, .06));
    expect(tarde, closeTo(1 - Luta.elosNoMaximo / 100, .06));
  });

  /// O boss mais forte que o herói vence metade das vezes, em XP.
  int alcance(Classe classe, Equipamento e) {
    final f = Ficha(
      {for (final a in Atributo.values) a: 170},
      nivel: 18,
      classe: classe,
      equipamento: e,
    );
    var (facil, dificil) = (0, 90000);
    while (dificil - facil > 60) {
      final meio = (facil + dificil) ~/ 2;
      var n = 0;
      for (var i = 0; i < 600; i++) {
        final boss = FichaDoBoss(Boss.values[i % 4], meio);
        if (Luta.contraBoss(f, boss, sorte: Random(i)).venceu) n++;
      }
      n > 300 ? facil = meio : dificil = meio;
    }
    return facil;
  }

  test('as armas do Carcereiro têm a força das lendárias', () {
    for (final classe in Classe.values) {
      final armas = itensDaLoja(classe, Vaga.arma).cast<Arma>();
      final roupa = Equipamento.inicial(classe);
      final lendaria = alcance(classe, roupa.com(armas.last));
      final delas = alcance(classe, roupa.com(reliquias(classe).first));
      expect(
        delas / lendaria,
        inInclusiveRange(.95, 1.12),
        reason: classe.name,
      );
    }
  });

  test('as armas do Carcereiro cabem no quadro, em toda classe', () {
    void conferir(Tela t, String onde) {
      bool cheio(int x, int y) => t.px[(y * t.largura + x) * 4 + 3] > 0;
      final corta = [
        for (var x = 0; x < t.largura; x++) cheio(x, 0),
        for (var y = 0; y < t.altura; y++) ...[
          cheio(0, y),
          cheio(t.largura - 1, y),
        ],
      ];
      expect(corta, everyElement(isFalse), reason: onde);
    }

    for (final classe in Classe.values) {
      for (final arma in reliquias(classe)) {
        final v = Avatar(
          classe: classe,
          altura: Altura.alta,
          largura: Largura.larga,
        ).vestindo(Equipamento.inicial(classe).com(arma));
        final onde = '${classe.name}, ${arma.name}';
        for (var i = 0; i < quadrosDaLuta; i++) {
          conferir(desenharLuta(v, i), '$onde, luta $i');
        }
        for (final g in arma.tipo.gestos) {
          for (var i = 0; i < g.quadros; i++) {
            conferir(desenharGesto(v, g, i), '$onde, ${g.name} $i');
          }
        }
      }
    }
  });
}
