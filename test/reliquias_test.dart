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

Conjunto armaduraDe(Boss boss) => Peca.doBoss(boss).first.conjunto;

/// Com as quatro peças do [conjunto].
Equipamento vestido(Conjunto conjunto, Arma arma) => Equipamento(
  arma: arma,
  cabeca: conjunto,
  torso: conjunto,
  pernas: conjunto,
  pes: conjunto,
);

Progresso com({Map<Boss, int> vitorias = const {}, int chaves = 0}) {
  final dia = DateTime(2026, 12, 1, 12);
  return Progresso(
    const [],
    duelos: [
      for (final MapEntry(key: boss, value: n) in vitorias.entries)
        for (var i = 0; i < n; i++)
          (
            boss: boss,
            quando: dia,
            forca: 0,
            venceu: true,
            sobra: 0,
            peca: null,
          ),
      (
        boss: Boss.hidra,
        quando: dia,
        forca: 0,
        venceu: false,
        sobra: 40,
        peca: null,
      ),
    ],
    jornadas: [
      for (var i = 0; i < chaves; i++)
        Jornada(quando: dia, sala: 10, fim: Fim.venceu),
      Jornada(quando: dia, sala: 10, fim: Fim.caiu),
      Jornada(quando: dia, sala: 10, fim: Fim.voltou),
    ],
  );
}

void main() {
  test('as peças dos bosses são raras e nunca se repetem', () {
    final sorte = Random(3);
    var quedas = 0;
    for (final boss in Boss.values) {
      const p = Progresso([]);
      expect(p.pecasDo(boss), isEmpty);
      for (final peca in Peca.doBoss(boss)) {
        expect(p.tem(peca), isFalse);
        expect(p.podeComprar(peca), isFalse);
        expect(p.comCompra(peca).compras, isEmpty);
      }
      for (var i = 0; i < 5000; i++) {
        if (p.pecaQueCai(boss, sorte) != null) quedas++;
      }

      // Uma pessoa que nunca para de vencer completa a armadura, sem repetir.
      var dela = p;
      for (var i = 0; i < 2000; i++) {
        final peca = dela.pecaQueCai(boss, sorte);
        if (peca == null) continue;
        expect(dela.pecasDo(boss).map((p) => p.vaga), isNot(contains(peca)));
        dela = dela.comDuelo((
          boss: boss,
          quando: DateTime(2027),
          forca: 0,
          venceu: true,
          sobra: 0,
          peca: peca,
        ));
      }
      expect(dela.pecasDo(boss), Peca.doBoss(boss));
      expect(dela.pecaQueCai(boss, sorte), isNull);
      for (final outro in Boss.values.where((b) => b != boss)) {
        expect(dela.pecasDo(outro), isEmpty);
      }
    }
    expect(quedas / 20000, closeTo(Progresso.chanceDaPeca / 100, .004));
    // Na versão de teste, todas já são da pessoa.
    final teste = const Progresso([]).paraTeste;
    expect(teste.pecaQueCai(Boss.hidra, sorte), isNull);
  });

  test('uma vitória de antes do sorteio não dá peça', () {
    final p = com(vitorias: {Boss.hidra: 6});
    expect(p.pecasDo(Boss.hidra), isEmpty);
  });

  test('as chaves da expedição se trocam pelas armas do Carcereiro', () {
    final arma = reliquias(Classe.rogue, Vaga.arma).first;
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
          final delas = secoes.where((s) => s.classe == null).single;
          expect(secoes.first.classe, classe);
          expect(delas.itens, hasLength(vaga == Vaga.arma ? 6 : 4));
          expect(delas.itens.every((i) => i.reliquia), isTrue);
          for (final s in secoes.where((s) => s.classe != null)) {
            expect(s.itens.any((i) => i.reliquia), isFalse);
          }
        }
        // Ninguém paga o dobro por elas não serem da sua classe.
        for (final boss in Boss.values) {
          for (final peca in Peca.doBoss(boss)) {
            final pedido = peca.requisitoPara(classe).valor;
            expect(
              pedido,
              inInclusiveRange(1, Raridade.lendario.requisito / 2),
            );
          }
        }
      }
    },
  );

  test('o dom só vale com as quatro peças', () {
    for (final boss in Boss.values) {
      final inteiro = vestido(armaduraDe(boss), Arma.espada);
      expect(inteiro.dom, isNotNull);
      for (final vaga in Vaga.values.where((v) => v != Vaga.arma)) {
        expect(inteiro.com(Peca(Conjunto.aco, vaga)).dom, isNull);
      }
      expect(inteiro.com(Arma.maca).dom, inteiro.dom);
    }
    expect(vestido(Conjunto.dragao, Arma.espada).dom, isNull);
  });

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

  test('cada dom faz na luta o que promete', () {
    for (final boss in Boss.values) {
      final e = vestido(armaduraDe(boss), Arma.espada);
      var vezes = 0;
      for (final luta in lutas(e)) {
        final dele = luta.golpes.where((g) => g.dom != null).toList();
        vezes += dele.length;
        expect(dele.every((g) => g.dom == e.dom && g.doHeroi), isTrue);
        // A barra de vida nunca passa do que ela tem.
        var (heroi, inimigo) = (luta.vidaNoComeco, luta.vidaMonstro);
        for (final g in luta.golpes) {
          if (g.doHeroi) {
            expect(g.vidaRestante, inInclusiveRange(0, inimigo));
            inimigo = g.vidaRestante;
            heroi += g.cura;
          } else {
            heroi = g.vidaRestante;
          }
          expect(heroi, inInclusiveRange(0, luta.vidaHeroi));
        }
        switch (e.dom!) {
          case Dom.hibernacao:
            expect(dele.length, lessThan(2));
            expect(dele.every((g) => g.cura > 0 && g.dano == 0), isTrue);
          case Dom.tresCabecas:
            expect(dele.every((g) => g.dano > 0), isTrue);
          case Dom.badalada:
            expect(dele.every((g) => g.vidaRestante == 0), isTrue);
          case Dom.cinzas:
            expect(dele, isEmpty);
        }
      }
      if (e.dom != Dom.cinzas) expect(vezes, greaterThan(50));
    }
  });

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

  test('as armaduras dos bosses são as melhores, mas sem exagero', () {
    for (final classe in Classe.values) {
      final arma = itensDaLoja(classe, Vaga.arma).last as Arma;
      final comum = alcance(
        classe,
        vestido(
          Conjunto.values.lastWhere(
            (c) => c.classe == classe && c.raridade == Raridade.lendario,
          ),
          arma,
        ),
      );
      final forca = {
        for (final boss in Boss.values)
          boss: alcance(classe, vestido(armaduraDe(boss), arma)) / comum,
      };
      for (final v in forca.values) {
        expect(v, inInclusiveRange(1, 1.2), reason: '${classe.name}: $forca');
      }
    }
  });

  test('as armas do Carcereiro têm a força das lendárias', () {
    for (final classe in Classe.values) {
      final armas = itensDaLoja(classe, Vaga.arma).cast<Arma>();
      final roupa = Equipamento.inicial(classe);
      final lendaria = alcance(classe, roupa.com(armas.last));
      final delas = alcance(
        classe,
        roupa.com(reliquias(classe, Vaga.arma).first),
      );
      expect(
        delas / lendaria,
        inInclusiveRange(.95, 1.12),
        reason: classe.name,
      );
    }
  });

  test('as armaduras dos bosses cabem no quadro, em toda classe', () {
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
      for (final boss in Boss.values) {
        final v =
            Avatar(
              classe: classe,
              altura: Altura.alta,
              largura: Largura.larga,
            ).vestindo(
              vestido(
                armaduraDe(boss),
                reliquias(classe, Vaga.arma).first as Arma,
              ),
            );
        final onde = '${classe.name}, ${boss.name}';
        for (var i = 0; i < quadrosDaLuta; i++) {
          conferir(desenharLuta(v, i), '$onde, luta $i');
        }
        for (final g in v.equipamento.arma.tipo.gestos) {
          for (var i = 0; i < g.quadros; i++) {
            conferir(desenharGesto(v, g, i), '$onde, ${g.name} $i');
          }
        }
      }
    }
  });
}
