/// O equilíbrio das lutas, conferido com muitas lutas de cada tipo.
library;

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifebound/atividades.dart';
import 'package:lifebound/avatar.dart';
import 'package:lifebound/boss.dart';
import 'package:lifebound/equipamento.dart';
import 'package:lifebound/ficha.dart';
import 'package:lifebound/luta.dart';
import 'package:lifebound/progresso.dart';

typedef Rotina = Map<Atributo, double>;

/// Que parte dos pontos de cada rotina vai para cada atributo.
const rotinas = <String, Rotina>{
  'escritório e musculação': {
    Atributo.forca: .35, Atributo.inteligencia: .65, //
  },
  'escritório e treino misto': {
    Atributo.forca: .2, Atributo.inteligencia: .65, Atributo.estamina: .15, //
  },
  'obra e futebol': {
    Atributo.forca: .6, Atributo.inteligencia: .1, Atributo.estamina: .3, //
  },
  'vendas e corrida': {
    Atributo.forca: .15, Atributo.inteligencia: .25, Atributo.estamina: .6, //
  },
  'jardim, cardio e leitura': {
    Atributo.forca: .35, Atributo.estamina: .3, Atributo.inteligencia: .35, //
  },
  'netos e xadrez': {
    Atributo.estamina: .5, Atributo.inteligencia: .5, //
  },
  'estudo e vôlei': {
    Atributo.forca: .15, Atributo.inteligencia: .6, Atributo.destreza: .25, //
  },
};

/// No meio do [nivel], com os pontos livres nos atributos mais fracos entre os
/// que a classe usa, ou guardados se [gasta] for falso.
Ficha ficha(int nivel, Rotina rotina, Classe classe, {bool gasta = true}) {
  var xp = Progresso.xpDoNivel(nivel) / 2;
  for (var n = 1; n < nivel; n++) {
    xp += Progresso.xpDoNivel(n);
  }
  // A média das atividades: um ponto a cada 17,5 de XP, e metade deles livre.
  final pontos = {
    for (final a in Atributo.values)
      a: Progresso.valorInicial + (xp / 35 * (rotina[a] ?? 0)).round(),
  };
  final livres = xp ~/ 35 + Progresso.pontosPorNivel * (nivel - 1);
  final usados = [
    Equipamento.inicial(classe).arma.tipo.atributoDoDano,
    Atributo.destreza,
    Atributo.estamina, //
  ];
  if (gasta) {
    for (var n = 0; n < livres; n++) {
      final fraco = usados.reduce((a, b) => pontos[a]! <= pontos[b]! ? a : b);
      pontos[fraco] = pontos[fraco]! + 1;
    }
  }
  // O que as moedas de uma rotina comum e das expedições compram até ali.
  final raridade = switch (nivel) {
    < 3 => null,
    < 5 => Raridade.comum,
    < 7 => Raridade.incomum,
    < 10 => Raridade.raro,
    < 14 => Raridade.epico,
    _ => Raridade.lendario,
  };
  var equipamento = Equipamento.inicial(classe);
  for (final vaga in Vaga.values) {
    for (final item in itensDaLoja(classe, vaga)) {
      if (!item.inicial && item.raridade == raridade) {
        equipamento = equipamento.com(item);
        break;
      }
    }
  }
  return Ficha(pontos, nivel: nivel, classe: classe, equipamento: equipamento);
}

typedef Resumo = ({
  double ataques,
  double revides,

  /// Vida que sobra ao herói, de 0 a 1.
  double sobra,

  /// Lutas que só acabaram na última força.
  double viradas,
});

Resumo lutar(Ficha f, [List<Monstro>? quais]) {
  final monstros = quais ?? Monstro.comuns;
  const vezes = 150;
  var (ataques, revides, sobra, viradas) = (0, 0, 0.0, 0);
  for (final m in monstros) {
    for (var i = 0; i < vezes; i++) {
      final luta = Luta.simular(f, m, sorte: Random(i * 31 + m.index));
      final doMonstro = luta.golpes.where((g) => !g.doHeroi);
      // Quem fez a atividade sempre vence.
      expect(luta.golpes.last.doHeroi, isTrue);
      expect(luta.golpes.last.vidaRestante, 0);
      expect(doMonstro.every((g) => g.vidaRestante > 0), isTrue);
      ataques += luta.golpes
          .where((g) => g.doHeroi && g.condicao == null)
          .length;
      revides += doMonstro.length;
      sobra += doMonstro.isEmpty
          ? 1
          : doMonstro.last.vidaRestante / luta.vidaHeroi;
      if (luta.golpes.any((g) => g.virada)) viradas++;
    }
  }
  final n = vezes * monstros.length;
  return (
    ataques: ataques / n,
    revides: revides / n,
    sobra: sobra / n,
    viradas: viradas / n,
  );
}

void main() {
  test('em toda rotina e classe, a luta aperta sem virar sufoco', () {
    for (final MapEntry(key: nome, value: rotina) in rotinas.entries) {
      for (final classe in Classe.values) {
        for (final nivel in const [1, 3, 6, 10, 18]) {
          final r = lutar(ficha(nivel, rotina, classe));
          final motivo = '$nome, ${classe.name}, nível $nivel: $r';
          expect(r.sobra, inInclusiveRange(.35, .88), reason: motivo);
          expect(r.viradas, lessThan(.06), reason: motivo);
          expect(r.ataques, inInclusiveRange(2.4, 7.5), reason: motivo);
        }
      }
    }
  });

  test('pontos mal distribuídos fazem o herói apanhar muito mais', () {
    // Só estuda, luta de guerreiro e nunca gastou os pontos livres.
    const estudo = {Atributo.inteligencia: .9, Atributo.forca: .1};
    final mal = lutar(ficha(6, estudo, Classe.guerreiro, gasta: false));
    final gastou = lutar(ficha(6, estudo, Classe.guerreiro));
    final mago = lutar(ficha(6, estudo, Classe.feiticeiro));
    expect(mal.viradas, greaterThan(.3));
    expect(gastou.sobra, greaterThan(mal.sobra + .1));
    expect(mago.sobra, greaterThan(gastou.sobra + .1));
  });

  test('cada classe luta do seu jeito', () {
    const igual = {
      Atributo.forca: .25,
      Atributo.destreza: .25,
      Atributo.inteligencia: .25,
      Atributo.estamina: .25,
    };
    final f = {for (final c in Classe.values) c: ficha(6, igual, c)};
    final r = {for (final c in Classe.values) c: lutar(f[c]!)};
    // Do mais resistente ao mais frágil, como o autor pediu.
    int vida(Classe c) => f[c]!.vida;
    expect(vida(Classe.guerreiro), greaterThan(vida(Classe.barbaro)));
    expect(vida(Classe.barbaro), greaterThan(vida(Classe.feiticeiro)));
    expect(vida(Classe.feiticeiro), greaterThan(vida(Classe.rogue)));
    // Os dois mais frágeis só diferem pelo peso da roupa.
    expect(
      vida(Classe.arqueiro) / vida(Classe.rogue),
      inInclusiveRange(1, 1.03),
    );
    // O rogue bate mais vezes e mais fraco; o bárbaro, o contrário.
    for (final c in Classe.values) {
      if (c != Classe.rogue) {
        expect(f[Classe.rogue]!.velocidade, greaterThan(f[c]!.velocidade));
        expect(f[Classe.rogue]!.dano, lessThan(f[c]!.dano));
        expect(r[Classe.rogue]!.ataques, greaterThan(r[c]!.ataques));
      }
      if (c != Classe.barbaro) {
        expect(f[Classe.barbaro]!.dano, greaterThan(f[c]!.dano));
        expect(r[Classe.barbaro]!.ataques, lessThan(r[c]!.ataques));
      }
    }
    // Com os mesmos pontos, o samurai é quem mais acerta o golpe crítico.
    int critico(Classe c) => Ficha(const {}, nivel: 1, classe: c).critico;
    for (final c in Classe.values.where((c) => c != Classe.samurai)) {
      expect(critico(Classe.samurai), greaterThan(critico(c)));
    }
    // Nenhuma é muito melhor que as outras.
    final sobras = [for (final c in Classe.values) r[c]!.sobra];
    expect(sobras.reduce(max) - sobras.reduce(min), lessThan(.12));
  });

  test('a arma de um nível é melhor que todas as do nível abaixo', () {
    for (final classe in Classe.values) {
      final f = ficha(10, rotinas['escritório e treino misto']!, classe);
      // A força do boss que a arma vence metade das vezes.
      int alcance(Arma arma) {
        final armado = Ficha(
          f.pontos,
          nivel: 10,
          classe: classe,
          equipamento: Equipamento.inicial(classe).com(arma),
        );
        var (facil, dificil) = (0, 60000);
        while (dificil - facil > 60) {
          final meio = (facil + dificil) ~/ 2;
          var n = 0;
          for (var i = 0; i < 600; i++) {
            final boss = FichaDoBoss(Boss.values[i % 4], meio);
            if (Luta.contraBoss(armado, boss, sorte: Random(i)).venceu) n++;
          }
          n > 300 ? facil = meio : dificil = meio;
        }
        return facil;
      }

      var melhorDeBaixo = 0;
      for (final raridade in Raridade.values) {
        final deste = [
          for (final arma in Arma.values)
            if (arma.classe == classe &&
                arma.raridade == raridade &&
                !arma.inicial)
              alcance(arma),
        ];
        if (deste.isEmpty) continue;
        final motivo = '${classe.name}, ${raridade.name}';
        expect(deste.reduce(min), greaterThan(melhorDeBaixo), reason: motivo);
        melhorDeBaixo = deste.reduce(max);
      }
    }
  });

  test('nenhuma arma da loja é pior que a inicial, nem contra o boss', () {
    const igual = {
      Atributo.forca: .25,
      Atributo.destreza: .25,
      Atributo.inteligencia: .25,
      Atributo.estamina: .25,
    };
    for (final classe in Classe.values) {
      for (final nivel in const [3, 6, 14]) {
        final f = ficha(nivel, igual, classe);
        double vitorias(Arma arma, int forca) {
          final armado = Ficha(
            f.pontos,
            nivel: nivel,
            classe: classe,
            equipamento: Equipamento.inicial(classe).com(arma),
          );
          var n = 0;
          for (var i = 0; i < 800; i++) {
            final boss = FichaDoBoss(Boss.values[i % 4], forca);
            if (Luta.contraBoss(armado, boss, sorte: Random(i)).venceu) n++;
          }
          return n / 800;
        }

        final inicial = Equipamento.inicial(classe).arma;
        // Um boss que a arma inicial vence metade das vezes.
        var (facil, dificil) = (0, 100000);
        while (dificil - facil > 20) {
          final meio = (facil + dificil) ~/ 2;
          vitorias(inicial, meio) > .5 ? facil = meio : dificil = meio;
        }
        final antes = vitorias(inicial, facil);
        for (final arma in Arma.values) {
          if (arma.classe != classe || arma.inicial) continue;
          expect(
            vitorias(arma, facil),
            greaterThan(antes + .04),
            reason: '${arma.nome}, nível $nivel',
          );
        }
      }
    }
  });

  test('a magia sai da inteligência, e as armas, da força', () {
    // Em qualquer classe: quem decide é a arma.
    for (final classe in Classe.values) {
      for (final arma in Arma.values) {
        int dano([Atributo? a]) => Ficha(
          {?a: 50},
          nivel: 5,
          classe: classe,
          equipamento: Equipamento.inicial(classe).com(arma),
        ).dano;
        final magia = arma.tipo == TipoDeArma.cajado;
        for (final (atributo, conta) in [
          (Atributo.forca, !magia),
          (Atributo.inteligencia, magia),
        ]) {
          expect(
            dano(atributo),
            conta ? greaterThan(dano()) : dano(),
            reason: '${classe.name}, ${arma.name}, ${atributo.name}',
          );
        }
      }
    }
  });

  test('os monstros crescem com o nível e têm força própria', () {
    for (final m in Monstro.values) {
      for (var n = 1; n < 30; n++) {
        final (a, b) = (FichaDoMonstro(m, n), FichaDoMonstro(m, n + 1));
        expect(b.vida, greaterThan(a.vida));
        expect(b.dano, greaterThan(a.dano));
      }
    }
    final f = ficha(5, rotinas.values.first, Classe.guerreiro);
    double sobra(Monstro m) => lutar(f, [m]).sobra;
    // O que rende mais XP é mais duro.
    expect(sobra(Monstro.carnical), greaterThan(sobra(Monstro.serpente)));
    expect(sobra(Monstro.serpente), greaterThan(sobra(Monstro.ogro)));
    expect(sobra(Monstro.ogro), greaterThan(sobra(Monstro.necromante)));
  });

  test('a destreza faz o herói atacar mais vezes que o monstro', () {
    // Ataques do herói para cada vez do monstro, enquanto ele revida.
    double ritmo(int destreza) {
      final f = Ficha({
        Atributo.destreza: destreza,
        Atributo.estamina: 900,
      }, nivel: 5);
      var (heroi, monstro) = (0, 0);
      for (var i = 0; i < 1000; i++) {
        final golpes = Luta.simular(f, Monstro.mimico, sorte: Random(i)).golpes;
        final ultimo = golpes.lastIndexWhere((g) => !g.doHeroi);
        for (final (n, g) in golpes.indexed.take(ultimo + 1)) {
          g.doHeroi ? heroi++ : monstro++;
          expect(g.extra, g.doHeroi && n > 0 && golpes[n - 1].doHeroi);
        }
      }
      return heroi / monstro;
    }

    expect(ritmo(0), lessThan(1.05));
    expect(ritmo(60), greaterThan(ritmo(20) + .3));
    expect(ritmo(120), greaterThan(ritmo(60) + .3));
  });

  test('pontos livres em destreza aceleram qualquer classe', () {
    for (final c in Classe.values) {
      for (final nivel in [2, 3, 6, 10]) {
        Resumo com(int livres) => lutar(
          Ficha(
            {Atributo.destreza: Progresso.valorInicial + livres},
            nivel: nivel,
            classe: c,
          ),
        );
        double ritmo(Resumo r) => r.ataques / r.revides;
        expect(
          ritmo(com(Progresso.pontosPorNivel * (nivel - 1))),
          greaterThan(ritmo(com(0)) * 1.08),
          reason: '${c.name}, nível $nivel',
        );
      }
    }
  });
}
