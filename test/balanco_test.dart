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
    Equipamento.inicial(classe).arma.atributoDoDano,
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
    < 9 => Raridade.incomum,
    < 17 => Raridade.raro,
    < 32 => Raridade.epico,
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

/// Os mesmos [pontos], com os do dano no atributo que a [arma] usa: quem escolhe
/// uma arma mágica distribui os seus na inteligência, e não na força.
Map<Atributo, int> para(Arma arma, Map<Atributo, int> pontos, Classe classe) {
  final antes = Equipamento.inicial(classe).arma.atributoDoDano;
  final agora = arma.atributoDoDano;
  return {...pontos, agora: pontos[antes]!, antes: pontos[agora]!};
}

/// Cada classe começa com os mesmos números, seja qual for o caminho.
void _comecaIgual(Classe classe, int nivel, int pontos) {
  final inicial = Equipamento.inicial(classe);
  Ficha com(Atributo a) => Ficha(
    {a: Progresso.valorInicial + pontos},
    nivel: nivel,
    classe: classe,
    equipamento: inicial,
  );
  final forca = com(Atributo.forca), magia = com(Atributo.inteligencia);
  expect(magia.dano, forca.dano, reason: '${classe.name}, nível $nivel');
  expect(forca.causa, TipoDeDano.fisico);
  expect(magia.causa, TipoDeDano.magico);
  // Vale o maior, e o outro não soma.
  final dos2 = Ficha(
    {
      Atributo.forca: Progresso.valorInicial + pontos,
      Atributo.inteligencia: Progresso.valorInicial + pontos ~/ 2,
    },
    nivel: nivel,
    classe: classe,
    equipamento: inicial,
  );
  expect(dos2.dano, forca.dano);
  // Só a inicial aceita os dois.
  for (final arma in Arma.values.where((a) => !a.inicial)) {
    final f = Ficha(
      {Atributo.forca: 500, Atributo.inteligencia: 500},
      nivel: nivel,
      classe: classe,
      equipamento: inicial.com(arma),
    );
    expect(Atributo.values.where(f.daODano), [arma.atributoDoDano]);
    expect(f.causa, arma.causa);
  }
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
        for (final nivel in const [1, 3, 7, 17, 53]) {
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
    final mal = lutar(ficha(7, estudo, Classe.guerreiro, gasta: false));
    final gastou = lutar(ficha(7, estudo, Classe.guerreiro));
    final mago = lutar(ficha(7, estudo, Classe.feiticeiro));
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
    final f = {for (final c in Classe.values) c: ficha(7, igual, c)};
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
      final f = ficha(17, rotinas['escritório e treino misto']!, classe);
      // A força do boss que a arma vence metade das vezes.
      int alcance(Arma arma) {
        final armado = Ficha(
          para(arma, f.pontos, classe),
          nivel: 17,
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
      for (final nivel in const [3, 7, 32]) {
        final f = ficha(nivel, igual, classe);
        double vitorias(Arma arma, int forca) {
          final armado = Ficha(
            para(arma, f.pontos, classe),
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

  /// O herói do nível 5 com a [arma] e 50 pontos em [a].
  Ficha com(Classe classe, Arma arma, [Atributo? a]) => Ficha(
    {?a: 50},
    nivel: 5,
    classe: classe,
    equipamento: Equipamento.inicial(classe).com(arma),
  );

  test('o dano mágico sai da inteligência, e o físico, da força', () {
    // Em qualquer classe: quem decide é a arma. A inicial aceita os dois.
    for (final classe in Classe.values) {
      for (final arma in Arma.values.where((a) => !a.inicial)) {
        final antes = com(classe, arma);
        expect(antes.causa, arma.causa);
        for (final (atributo, conta) in [
          (Atributo.forca, !arma.magica),
          (Atributo.inteligencia, arma.magica),
          (Atributo.destreza, false),
          (Atributo.sorte, false),
        ]) {
          final depois = com(classe, arma, atributo);
          expect(
            depois.dano,
            conta ? greaterThan(antes.dano) : antes.dano,
            reason: '${classe.name}, ${arma.name}, ${atributo.name}',
          );
        }
      }
    }
  });

  test('são mágicos os cajados e as armas de fogo, gelo, raio e dreno', () {
    for (final arma in Arma.values) {
      final magica =
          arma.tipo == TipoDeArma.cajado ||
          const {
            Condicao.fogo,
            Condicao.gelo,
            Condicao.raio,
            Condicao.dreno,
          }.contains(arma.condicao);
      expect(arma.magica, magica, reason: arma.nome);
      expect(arma.causa, magica ? TipoDeDano.magico : TipoDeDano.fisico);
      final dano = magica ? Atributo.inteligencia : Atributo.forca;
      expect(arma.atributoDoDano, dano);
      // E pede só o que ela usa, ou a destreza das armas físicas leves.
      expect(arma.requisitoPara(arma.classe).atributo, switch (arma.tipo) {
        _ when magica => Atributo.inteligencia,
        TipoDeArma.adaga ||
        TipoDeArma.arco ||
        TipoDeArma.katana => Atributo.destreza,
        _ => Atributo.forca,
      });
    }
    // Toda classe tem com o que bater dos dois jeitos, até o fim da loja: em
    // cada nível a partir do raro, há uma arma física.
    for (final classe in Classe.values.where((c) => c != Classe.feiticeiro)) {
      final delas = itensDaLoja(classe, Vaga.arma).cast<Arma>();
      expect({for (final a in delas) a.causa}, TipoDeDano.values.toSet());
      for (final raridade in Raridade.values) {
        expect(
          delas.where((a) => a.raridade == raridade && !a.magica),
          isNotEmpty,
          reason: '${classe.name}, ${raridade.name}',
        );
      }
    }
  });

  test('com a arma inicial, força e inteligência valem o mesmo', () {
    for (final classe in Classe.values) {
      for (final (nivel, pontos) in [(1, 4), (3, 14), (8, 60)]) {
        _comecaIgual(classe, nivel, pontos);
      }
    }
  });

  test('o guerreiro mágico bate tanto quanto o comum', () {
    int dano(Classe classe, Arma arma, Map<Atributo, int> pontos) => Ficha(
      pontos,
      nivel: 17,
      classe: classe,
      equipamento: Equipamento.inicial(classe).com(arma),
    ).dano;
    for (final arma in Arma.values) {
      if (!arma.magica || arma.tipo.magia) continue;
      final fisica = Arma.values.firstWhere(
        (a) => a.classe == arma.classe && !a.magica && !a.inicial,
      );
      double vale(Arma a, Atributo onde) =>
          dano(arma.classe, a, {onde: 150}) / (100 + a.danoPara(arma.classe));
      // Só muda de onde vêm os pontos.
      expect(
        vale(arma, Atributo.inteligencia) / vale(fisica, Atributo.forca),
        closeTo(1, .02),
        reason: arma.nome,
      );
      // A força não ajuda a arma mágica em nada.
      expect(
        dano(arma.classe, arma, {Atributo.forca: 900}),
        dano(arma.classe, arma, const {}),
      );
    }
    // Com a de outra classe, vale o bônus de inteligência da pessoa.
    expect(
      dano(Classe.barbaro, Arma.muramasa, {Atributo.inteligencia: 150}),
      lessThan(
        dano(Classe.barbaro, Arma.marretaVulcanica, {
              Atributo.inteligencia: 150,
            }) *
            .7,
      ),
    );
  });

  test('a sorte aumenta o crítico, cada vez menos, até o máximo', () {
    int critico(int sorte, [Arma arma = Arma.machado]) => Ficha(
      {Atributo.sorte: sorte},
      nivel: 5,
      equipamento: Equipamento.inicial(Classe.barbaro).com(arma),
    ).critico;
    const comum = Progresso.valorInicial;
    expect(critico(comum), Ficha.criticoComum);
    expect(critico(comum, Arma.furiaDoTrovao), 15 + Ficha.criticoDoRaio);
    final passos = [
      for (var n = 0; n < 6; n++)
        critico(comum + 20 * (n + 1)) - critico(comum + 20 * n),
    ];
    expect(passos.first, greaterThan(20));
    for (var n = 1; n < passos.length; n++) {
      expect(passos[n], lessThanOrEqualTo(passos[n - 1]));
    }
    expect(critico(5000), Ficha.criticoComum + Ficha.criticoDaSorte);
    // E a inteligência não mexe mais nele.
    expect(
      com(Classe.guerreiro, Arma.espada, Atributo.inteligencia).critico,
      com(Classe.guerreiro, Arma.espada).critico,
    );
  });

  test('na expedição, a resistência pesa pouco e não decide a luta', () {
    // Cada monstro resiste a um tipo só, e a maioria a nenhum.
    final resistem = [
      for (final m in Monstro.comuns)
        if (m.resiste != null) m,
    ];
    for (final tipo in TipoDeDano.values) {
      expect(resistem.where((m) => m.resiste == tipo), hasLength(5));
    }
    expect(Monstro.carcereiro.resiste, isNull);
    for (final classe in Classe.values) {
      for (final arma in itensDaLoja(classe, Vaga.arma).cast<Arma>()) {
        final f = com(classe, arma);
        for (final m in Monstro.values) {
          expect(f.contra(m), switch (m.resiste) {
            null => 0,
            final r when r == arma.causa => Ficha.resistido,
            _ => Ficha.vantagem,
          });
          // Na luta de um registro, o monstro não resiste a nada.
          expect(Luta.simular(f, m, sorte: Random(1)).contra, 0);
        }
      }
    }
    // O golpe comum contra quem resiste, contra quem não liga e contra o fraco.
    double golpe(Monstro m) {
      final f = com(Classe.guerreiro, Arma.espada);
      var soma = 0;
      for (var i = 0; i < 600; i++) {
        final g = Luta.daExpedicao(
          f,
          m,
          forca: 3000,
          vida: f.vida,
          vidaMaxima: f.vida,
          sorte: Random(i),
        ).golpes.first;
        soma += g.critico ? g.dano ~/ 2 : g.dano;
      }
      return soma / 600;
    }

    final neutro = golpe(Monstro.ogro);
    expect(golpe(Monstro.alma) / neutro, closeTo(.7, .03));
    expect(golpe(Monstro.golem) / neutro, closeTo(1.15, .03));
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
      for (final nivel in [2, 3, 7, 17]) {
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
