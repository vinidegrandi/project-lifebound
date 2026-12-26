/// Aparência e classe do herói. Só Dart, sem Flutter.
library;

import 'dart:math';

import 'equipamento.dart';
import 'progresso.dart';

enum Sexo {
  homem('Homem'),
  mulher('Mulher');

  const Sexo(this.nome);
  final String nome;
}

enum Altura {
  baixa('Baixa', .87),
  media('Média', 1),
  alta('Alta', 1.13);

  const Altura(this.nome, this.escala);
  final String nome;
  final double escala;
}

enum Largura {
  magra('Magra', .76),
  media('Média', 1),
  larga('Larga', 1.36);

  const Largura(this.nome, this.escala);
  final String nome;
  final double escala;
}

/// Cada cor é uma rampa, da sombra para a luz.
enum Pele {
  porcelana('Porcelana', [0xa8685c, 0xd99a83, 0xf3c7ab, 0xffe6d2]),
  clara('Clara', [0x935340, 0xc98763, 0xeab48a, 0xfad9b4]),
  morena('Morena', [0x7a4630, 0xb5754a, 0xdda271, 0xf4cfa0]),
  oliva('Oliva', [0x643c27, 0x966039, 0xbd8652, 0xdcae78]),
  parda('Parda', [0x4b2a20, 0x774630, 0xa06844, 0xc48f63]),
  negra('Negra', [0x331d1b, 0x55322a, 0x79493a, 0xa06c52]),
  retinta('Retinta', [0x231618, 0x3d2627, 0x5a3a35, 0x81584b]);

  const Pele(this.nome, this.rampa);
  final String nome;
  final List<int> rampa;
}

enum CorDoCabelo {
  preto('Preto', [0x14121c, 0x262431, 0x3d3b4c, 0x605e72]),
  castanhoEscuro('Castanho-escuro', [0x2a1712, 0x4a2a1c, 0x74452a, 0x9c6a3f]),
  castanho('Castanho', [0x4a2817, 0x7a4726, 0xa86d3a, 0xcf9a5c]),
  ruivo('Ruivo', [0x5c1d12, 0x96351a, 0xcb5a26, 0xec8f48]),
  loiro('Loiro', [0x80551f, 0xb98a35, 0xe2bd5c, 0xfbe79a]),
  grisalho('Grisalho', [0x45475a, 0x6f7387, 0xa0a5b5, 0xd2d6de]),
  branco('Branco', [0x8186a0, 0xb4bacb, 0xdfe3ea, 0xffffff]),
  azul('Azul', [0x1c2a63, 0x2c4f9c, 0x4683cf, 0x86bdf0]);

  const CorDoCabelo(this.nome, this.rampa);
  final String nome;
  final List<int> rampa;
}

enum Cabelo {
  careca('Careca'),
  raspado('Raspado'),
  curto('Curto'),
  cacheado('Cacheado'),
  topete('Topete'),
  medio('Médio'),
  longo('Longo'),
  rabo('Rabo de cavalo'),
  tranca('Trança');

  const Cabelo(this.nome);
  final String nome;
}

enum Classe {
  guerreiro(
    'Guerreiro',
    'Armadura de aço, espada e escudo. Luta de perto.',
    bonus: {
      Atributo.forca: 20,
      Atributo.estamina: 20,
      Atributo.destreza: -20,
      Atributo.inteligencia: -20,
    },
  ),
  rogue(
    'Rogue',
    'Roupa de tecido, capuz e adaga envenenada. Golpes fracos, mas muitos.',
    bonus: {Atributo.destreza: 80, Atributo.forca: -20, Atributo.estamina: -30},
    peso: {Atributo.destreza: 120, Atributo.forca: 50},
  ),
  feiticeiro(
    'Feiticeiro',
    'Manto, chapéu pontudo e cajado. Lança magia de longe.',
    atributoDoDano: Atributo.inteligencia,
    bonus: {
      Atributo.inteligencia: 30,
      Atributo.destreza: -10,
      Atributo.estamina: -20,
    },
    peso: {Atributo.inteligencia: 75},
  ),
  barbaro(
    'Bárbaro',
    'Peles, elmo de chifres e machado de duas mãos. Golpes pesados.',
    bonus: {Atributo.forca: 50, Atributo.destreza: -25},
  ),
  arqueiro(
    'Arqueiro',
    'Túnica, arco e aljava. Atira flechas de longe.',
    bonus: {
      Atributo.destreza: 40,
      Atributo.inteligencia: 20,
      Atributo.estamina: -30,
    },
  ),
  samurai(
    'Samurai',
    'Armadura de laca e katana. Saca a espada num corte só, mortal.',
    bonus: {
      Atributo.inteligencia: 40,
      Atributo.forca: 10,
      Atributo.destreza: 10,
      Atributo.estamina: -20,
    },
  );

  const Classe(
    this.nome,
    this.descricao, {
    required this.bonus,
    this.peso = const {},
    this.atributoDoDano = Atributo.forca,
  });
  final String nome;
  final String descricao;

  /// O que decide a força dos golpes.
  final Atributo atributoDoDano;
  bool get usaMagia => atributoDoDano == Atributo.inteligencia;

  /// Quanto a classe muda o que cada atributo dá, em porcento. É assim, e não em
  /// pontos, para não perder a importância quando os atributos crescem.
  final Map<Atributo, int> bonus;

  /// Quanto vale cada ponto da pessoa, em porcento, onde não for 100. O rogue
  /// ganha a luta pela quantidade de golpes, e não pela força deles.
  final Map<Atributo, int> peso;
}

class Avatar {
  const Avatar({
    this.sexo = Sexo.homem,
    this.altura = Altura.media,
    this.largura = Largura.media,
    this.pele = Pele.morena,
    this.cabelo = Cabelo.curto,
    this.corDoCabelo = CorDoCabelo.castanhoEscuro,
    this.barba = true,
    this.classe = Classe.guerreiro,
    this.cobreCabeca = true,
    this.armario = const {},
  });

  final Sexo sexo;
  final Altura altura;
  final Largura largura;
  final Pele pele;
  final Cabelo cabelo;
  final CorDoCabelo corDoCabelo;
  final bool barba;
  final Classe classe;

  /// Mostra o elmo, o capuz ou o chapéu na luta. É só aparência: escondido, ele
  /// continua equipado e valendo. No refúgio, o rosto fica sempre à mostra.
  final bool cobreCabeca;

  /// O que o herói veste em cada classe. Falta a que nunca foi mudada.
  final Map<Classe, Equipamento> armario;

  Equipamento get equipamento => _equipamentoDe(classe);

  Equipamento _equipamentoDe(Classe c) => armario[c] ?? Equipamento.inicial(c);

  Avatar vestindo(Equipamento e) => com(armario: {...armario, classe: e});

  Avatar com({
    Sexo? sexo,
    Altura? altura,
    Largura? largura,
    Pele? pele,
    Cabelo? cabelo,
    CorDoCabelo? corDoCabelo,
    bool? barba,
    Classe? classe,
    bool? cobreCabeca,
    Map<Classe, Equipamento>? armario,
  }) => Avatar(
    sexo: sexo ?? this.sexo,
    altura: altura ?? this.altura,
    largura: largura ?? this.largura,
    pele: pele ?? this.pele,
    cabelo: cabelo ?? this.cabelo,
    corDoCabelo: corDoCabelo ?? this.corDoCabelo,
    barba: barba ?? this.barba,
    classe: classe ?? this.classe,
    cobreCabeca: cobreCabeca ?? this.cobreCabeca,
    armario: armario ?? this.armario,
  );

  @override
  bool operator ==(Object other) => other is Avatar && other._campos == _campos;

  @override
  int get hashCode => _campos.hashCode;

  Object get _campos => (
    sexo,
    altura,
    largura,
    pele,
    cabelo,
    corDoCabelo,
    barba,
    classe,
    cobreCabeca,
    // Uma lista só é igual a si mesma; o texto compara o conteúdo.
    Classe.values.map((c) => _equipamentoDe(c).paraJson()).join(),
  );

  static Avatar sortear(Random sorte) {
    T um<T>(List<T> opcoes) => opcoes[sorte.nextInt(opcoes.length)];
    return Avatar(
      sexo: um(Sexo.values),
      altura: um(Altura.values),
      largura: um(Largura.values),
      pele: um(Pele.values),
      cabelo: um(Cabelo.values),
      corDoCabelo: um(CorDoCabelo.values),
      barba: sorte.nextBool(),
      classe: um(Classe.values),
    );
  }

  Map<String, Object> paraJson() => {
    'sexo': sexo.name,
    'altura': altura.name,
    'largura': largura.name,
    'pele': pele.name,
    'cabelo': cabelo.name,
    'corDoCabelo': corDoCabelo.name,
    'barba': barba,
    'classe': classe.name,
    'cobreCabeca': cobreCabeca,
    'armario': {
      for (final MapEntry(:key, :value) in armario.entries)
        key.name: value.paraJson(),
    },
  };

  /// O que faltar, ou não existir mais, fica como no herói padrão.
  static Avatar deJson(Map<String, dynamic> json) => const Avatar().com(
    sexo: Sexo.values.asNameMap()[json['sexo']],
    altura: Altura.values.asNameMap()[json['altura']],
    largura: Largura.values.asNameMap()[json['largura']],
    pele: Pele.values.asNameMap()[json['pele']],
    cabelo: Cabelo.values.asNameMap()[json['cabelo']],
    corDoCabelo: CorDoCabelo.values.asNameMap()[json['corDoCabelo']],
    barba: json['barba'] as bool?,
    classe: Classe.values.asNameMap()[json['classe']],
    cobreCabeca: json['cobreCabeca'] as bool?,
    armario: {
      if (json['armario'] case final Map<String, dynamic> armario)
        for (final c in Classe.values)
          if (armario[c.name] case final Map<String, dynamic> e)
            c: Equipamento.deJson(e, c),
    },
  );
}
