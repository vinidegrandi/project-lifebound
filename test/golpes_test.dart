import 'dart:async';
import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifebound/arena.dart';
import 'package:lifebound/atividades.dart';
import 'package:lifebound/avatar.dart';
import 'package:lifebound/avatar_arte.dart';
import 'package:lifebound/boss.dart';
import 'package:lifebound/equipamento.dart';
import 'package:lifebound/ficha.dart';
import 'package:lifebound/golpes.dart';
import 'package:lifebound/luta.dart';
import 'package:lifebound/poses.dart';
import 'package:lifebound/progresso.dart';

Avatar armado(Arma arma) {
  final v = Avatar(classe: arma.classe);
  return v.vestindo(v.equipamento.com(arma));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('o especial sai uma vez por luta e segue a condição da arma', () {
    for (final arma in Arma.values) {
      for (var i = 0; i < 100; i++) {
        final golpes = Luta.simular(
          Ficha(
            {Atributo.forca: 5 + i},
            nivel: 3,
            equipamento: Equipamento.inicial(arma.classe).com(arma),
          ),
          Monstro.ogro,
          sorte: Random(i),
        ).golpes;
        final n = golpes.indexWhere((g) => g.especial);
        expect(golpes.where((g) => g.especial), hasLength(1));
        final especial = golpes[n];
        // Nunca sai mais fraco que um golpe comum.
        for (final g in golpes.where((g) => g.doHeroi && !g.critico)) {
          expect(especial.dano, greaterThanOrEqualTo(g.dano));
        }
        final depois = golpes.sublist(n + 1);
        final motivo = '${arma.name}, luta $i';
        if (arma.condicao == Condicao.raio) {
          expect(especial.critico, isTrue, reason: motivo);
        }
        // Envenena garantido: o monstro sempre sobra para o veneno.
        if (arma.condicao == Condicao.veneno) {
          expect(depois.first.condicao, Condicao.veneno, reason: motivo);
        }
        if (especial.vidaRestante == 0) continue;
        switch (arma.condicao) {
          case Condicao.sangramento || Condicao.fogo || Condicao.dreno:
            expect(depois.first.condicao, arma.condicao, reason: motivo);
          case Condicao.gelo:
            // O monstro sempre perde a vez.
            expect(depois.first.condicao, Condicao.gelo, reason: motivo);
            expect(depois.take(2).every((g) => g.doHeroi), isTrue);
          case _:
            break;
        }
      }
    }
  });

  test('quanto mais rara a arma, mais forte é o especial', () {
    final nomes = {for (final a in Arma.values) nomeDoEspecial(a)};
    expect(nomes, hasLength(Arma.values.length));
    for (final a in Arma.values) {
      for (final b in Arma.values) {
        if (a.raridade.index < b.raridade.index) {
          expect(forcaDoEspecial(a), lessThanOrEqualTo(forcaDoEspecial(b)));
        }
      }
    }
  });

  test('o herói cabe no quadro em todos os golpes', () {
    for (final arma in Arma.values) {
      for (final altura in [Altura.baixa, Altura.alta]) {
        final v = armado(arma).com(altura: altura, largura: Largura.larga);
        for (final g in arma.tipo.gestos) {
          for (var i = 0; i < g.quadros; i++) {
            final t = desenharGesto(v, g, i);
            bool cheio(int x, int y) => t.px[(y * t.largura + x) * 4 + 3] > 0;
            final corta = [
              for (var x = 0; x < t.largura; x++) cheio(x, 0),
              for (var y = 0; y < t.altura; y++) ...[
                cheio(0, y),
                cheio(t.largura - 1, y),
              ],
            ];
            expect(
              corta,
              everyElement(isFalse),
              reason: '${arma.name} ${altura.name} ${g.name} $i',
            );
          }
        }
      }
    }
  });

  test('toda arma serve nas mãos de toda classe', () async {
    for (final arma in Arma.values) {
      // Uma classe para cada arma, sempre diferente da dela. As seis passam por
      // todos os tipos.
      final outras = [
        for (final c in Classe.values)
          if (c != arma.classe) c,
      ];
      final classe = outras[arma.index % outras.length];
      // Com a roupa mais larga de cada uma.
      for (final conjunto in Conjunto.values.where((c) => c.classe == classe)) {
        final v =
            Avatar(
              classe: classe,
              altura: Altura.alta,
              largura: Largura.larga,
            ).vestindo(
              Equipamento(
                arma: arma,
                cabeca: conjunto,
                torso: conjunto,
                pernas: conjunto,
                pes: conjunto,
              ),
            );
        for (final g in arma.tipo.gestos) {
          for (var i = 0; i < g.quadros; i += 2) {
            final t = desenharGesto(v, g, i);
            bool cheio(int x, int y) => t.px[(y * t.largura + x) * 4 + 3] > 0;
            final corta = [
              for (var x = 0; x < t.largura; x++) cheio(x, 0),
              for (var y = 0; y < t.altura; y++) ...[
                cheio(0, y),
                cheio(t.largura - 1, y),
              ],
            ];
            expect(
              corta,
              everyElement(isFalse),
              reason:
                  '${classe.name} ${arma.name} ${conjunto.name} ${g.name} $i',
            );
          }
        }
      }
      final avatar = Avatar(classe: classe)
          .vestindo(Equipamento.inicial(classe).com(arma));
      final arena = Arena(alturaPainel: 420, avatar: avatar)
        ..onGameResize(Vector2(390, 844));
      // ignore: invalid_use_of_internal_member
      await arena.load();
      // ignore: invalid_use_of_internal_member
      arena.mount();
      var fim = false;
      final luta = Luta.amostra(avatar.equipamento);
      unawaited(arena.lutar(luta, Monstro.ogro).then((_) => fim = true));
      for (var i = 0; !fim && i < 30 * 20; i++) {
        await Future<void>.delayed(Duration.zero);
        arena.update(1 / 30);
      }
      expect(fim, isTrue, reason: '${classe.name}, ${arma.name}');
      expect(arena.heroi.position.y, arena.chaoY);
    }
  });

  for (final classe in Classe.values) {
    test(
      '${classe.name}: todo especial termina e devolve tudo ao lugar',
      () async {
        for (final arma in Arma.values.where((a) => a.classe == classe)) {
          final avatar = armado(arma);
          final arena = Arena(alturaPainel: 420, avatar: avatar)
            ..onGameResize(Vector2(390, 844));
          // ignore: invalid_use_of_internal_member
          await arena.load();
          // ignore: invalid_use_of_internal_member
          arena.mount();
          final luta = Luta.amostra(avatar.equipamento);
          var fim = false;
          unawaited(arena.lutar(luta, Monstro.ogro).then((_) => fim = true));
          var quadros = 0;
          while (!fim && quadros < 60 * 20) {
            await Future<void>.delayed(Duration.zero);
            arena.update(1 / 60);
            quadros++;
          }
          expect(fim, isTrue, reason: arma.name);
          expect(quadros / 60, lessThan(14), reason: arma.name);
          final heroi = arena.heroi;
          expect(
            Offset(heroi.position.x, heroi.position.y),
            Offset(arena.casaDoHeroi, arena.chaoY),
            reason: arma.name,
          );
          expect(heroi.visivel && !heroi.deCostas && heroi.comBarra, isTrue);
          expect(arena.zoom, 1);
          expect(arena.ritmo, 1);
        }
      },
    );
  }

  test('na masmorra, a luta contra os chefes chega ao fim', () async {
    for (final classe in Classe.values) {
      final avatar = Avatar(classe: classe);
      final arena = Arena(alturaPainel: 110, avatar: avatar, masmorra: true)
        ..onGameResize(Vector2(390, 844));
      // ignore: invalid_use_of_internal_member
      await arena.load();
      // ignore: invalid_use_of_internal_member
      arena.mount();
      Future<void> ate(Future<void> cena, String motivo) async {
        var fim = false;
        unawaited(cena.then((_) => fim = true));
        for (var q = 0; !fim && q < 30 * 90; q++) {
          await Future<void>.delayed(Duration.zero);
          arena.update(1 / 30);
        }
        expect(fim, isTrue, reason: motivo);
      }

      for (final (chefe, forca) in const [
        (Monstro.condenado, 40),
        (Monstro.condenado, 900),
        (Monstro.carcereiro, 40),
        (Monstro.carcereiro, 900),
      ]) {
        final motivo = '${classe.name}, ${chefe.nome}, força $forca';
        final ficha = Ficha(
          const {},
          nivel: 6,
          classe: classe,
          equipamento: avatar.equipamento,
        );
        final luta = Luta.daExpedicao(
          ficha,
          chefe,
          forca: forca,
          vida: ficha.vida,
          vidaMaxima: ficha.vida,
          vantagens: const Vantagens(casca: true),
          sorte: Random(2),
        );
        expect(luta.venceu, forca == 40, reason: motivo);
        // Entra no salão de baixo e volta, para trocar o cenário nos dois.
        await ate(arena.passarPelaPorta(1, funda: forca == 900), motivo);
        await ate(arena.lutar(luta, chefe), motivo);
        expect(arena.heroi.position.y, arena.chaoY, reason: motivo);
        expect((arena.zoom, arena.ritmo), (1, 1), reason: motivo);
        if (!luta.venceu) {
          expect(arena.monstro.visivel, isTrue, reason: motivo);
        }
      }
    }
  });

  for (final classe in Classe.values) {
    test('${classe.name}: a luta contra o boss chega ao fim', () async {
      final armas = Arma.values.where((a) => a.classe == classe);
      for (final (i, arma) in armas.indexed) {
        // Uma vitória e uma derrota, cada uma contra um boss.
        for (final (j, forca) in const [0, 9000].indexed) {
          final avatar = armado(arma);
          final boss = Boss.values[(i + i ~/ 4 + j) % Boss.values.length];
          final arena = Arena(alturaPainel: 110, avatar: avatar, boss: boss)
            ..onGameResize(Vector2(390, 844));
          // ignore: invalid_use_of_internal_member
          await arena.load();
          // ignore: invalid_use_of_internal_member
          arena.mount();
          final luta = Luta.contraBoss(
            Ficha(
              const {},
              nivel: 4,
              classe: classe,
              equipamento: avatar.equipamento,
            ),
            FichaDoBoss(boss, forca),
            sorte: Random(1),
          );
          final motivo = '${arma.name}, ${boss.name}, força $forca';
          expect(luta.venceu, forca == 0, reason: motivo);
          var fim = false;
          unawaited(arena.enfrentar(luta, 3).then((_) => fim = true));
          var quadros = 0;
          while (!fim && quadros < 30 * 90) {
            await Future<void>.delayed(Duration.zero);
            arena.update(1 / 30);
            quadros++;
          }
          expect(fim, isTrue, reason: motivo);
          expect(arena.heroi.visivel, isTrue, reason: motivo);
          expect(arena.heroi.position.y, arena.chaoY, reason: motivo);
          expect((arena.zoom, arena.ritmo), (1, 1), reason: motivo);
          if (!luta.venceu) {
            expect(arena.monstro.position.y, arena.chaoY, reason: motivo);
            expect(arena.monstro.visivel, isTrue, reason: motivo);
          }
        }
      }
    });
  }
}
