import 'avatar.dart';

/// A cor do fogo. As imagens saem de `CHAMAS`, em tool/gerar_arte.py.
enum Chama {
  comum('fogueira.png', 0xFF9A3C, [0xFFDF83, 0xF58A3C, 0xAD2C36]),
  azul('fogueira_azul.png', 0x3CA0FF, [0xE4FBFF, 0x6AC8F4, 0x2F7AC8]),
  roxa('fogueira_roxa.png', 0xA050FF, [0xFBE4FF, 0xC878F0, 0x8A3AC8]);

  const Chama(this.arquivo, this.luz, this.brasa);

  final String arquivo;

  /// Cor do clarão em volta dela.
  final int luz;

  /// Cores da brasa que sobe, da nova à que se apaga.
  final List<int> brasa;
}

/// Onde o fogo do refúgio queima.
enum Fogo {
  noChao(0),
  lareira(24),
  braseiro(24),
  braseiroAzul(24, Chama.azul),
  braseiroRoxo(24, Chama.roxa);

  const Fogo(this.altura, [this.chama = Chama.comum]);

  /// Pixels da base da chama acima da roda de pedras de uma fogueira. São os de
  /// NA_LAREIRA e NO_BRASEIRO, em tool/refugio_base.py.
  final double altura;
  final Chama chama;
}

/// Onde o herói se senta. Os desenhos estão em assentos.dart.
enum Assento {
  tronco,
  troncoComMusgo,
  troncoComPele,
  coluna,
  rocha,
  caixote,
  barril,
  banco,
  bancoComPele,
  banquinho,
  livros,
  cadeira,
  cadeiraDoRei,
  cadeiraDeBronze,
  poltrona,
  cristal,
  vertebra,
  tronoDePeles,
  toco,
  marmore,
  dobravel,
  almofada,
  almofadaDoXogum,
}

/// Cenários do hub. Cada classe tem os seus: um já vem aberto, e os outros se
/// abrem bem longe um do outro, nos níveis 25, 50 e 75. Para quem cumpre a rotina
/// toda, são perto de cinco meses, dez meses e um ano e quatro meses.
///
/// A arte sai de tool/refugio_*.py, com um arquivo por classe. O `name` de cada
/// valor é gravado no aparelho: não renomeie.
enum Refugio {
  ruinas('Santuário em Ruínas', Classe.guerreiro, 1, Assento.coluna),
  clareira('Clareira', Classe.guerreiro, 25, Assento.tronco),
  taverna('Taverna', Classe.guerreiro, 50, Assento.banco, Fogo.lareira),
  castelo(
    'Salão do Castelo',
    Classe.guerreiro,
    75,
    Assento.cadeiraDoRei,
    Fogo.lareira,
  ),

  gruta('Gruta do Mar', Classe.rogue, 1, Assento.rocha),
  telhados(
    'Telhados da Cidade',
    Classe.rogue,
    25,
    Assento.caixote,
    Fogo.braseiro,
  ),
  cais(
    'Cais dos Contrabandistas',
    Classe.rogue,
    50,
    Assento.barril,
    Fogo.braseiro,
  ),
  guilda('Salão da Guilda', Classe.rogue, 75, Assento.poltrona, Fogo.lareira),

  biblioteca(
    'Biblioteca Antiga',
    Classe.feiticeiro,
    1,
    Assento.livros,
    Fogo.lareira,
  ),
  laboratorio(
    'Laboratório de Alquimia',
    Classe.feiticeiro,
    25,
    Assento.banquinho,
  ),
  observatorio(
    'Observatório',
    Classe.feiticeiro,
    50,
    Assento.cadeiraDeBronze,
    Fogo.braseiroAzul,
  ),
  torre(
    'Torre Arcana',
    Classe.feiticeiro,
    75,
    Assento.cristal,
    Fogo.braseiroRoxo,
  ),

  neve('Acampamento na Neve', Classe.barbaro, 1, Assento.troncoComPele),
  ossada('Ossada do Gigante', Classe.barbaro, 25, Assento.vertebra),
  casaComunal('Casa do Clã', Classe.barbaro, 50, Assento.bancoComPele),
  tronoDoNorte(
    'Salão do Rei do Norte',
    Classe.barbaro,
    75,
    Assento.tronoDePeles,
    Fogo.braseiro,
  ),

  riacho('Beira do Riacho', Classe.arqueiro, 1, Assento.troncoComMusgo),
  casaNaArvore(
    'Casa na Árvore',
    Classe.arqueiro,
    25,
    Assento.toco,
    Fogo.braseiro,
  ),
  cabana(
    'Cabana da Patrulha',
    Classe.arqueiro,
    50,
    Assento.cadeira,
    Fogo.lareira,
  ),
  cidadela(
    'Cidadela Élfica',
    Classe.arqueiro,
    75,
    Assento.marmore,
    Fogo.braseiro,
  ),

  montanha('Portal da Montanha', Classe.samurai, 1, Assento.dobravel),
  bambuzal('Bambuzal', Classe.samurai, 25, Assento.rocha),
  dojo('Dojô', Classe.samurai, 50, Assento.almofada),
  xogum(
    'Castelo do Xogum',
    Classe.samurai,
    75,
    Assento.almofadaDoXogum,
    Fogo.braseiro,
  );

  const Refugio(
    this.nome,
    this.classe,
    this.nivel,
    this.assento, [
    this.fogo = Fogo.noChao,
  ]);

  final String nome;
  final Classe classe;

  /// Nível em que ele se abre.
  final int nivel;
  final Assento assento;
  final Fogo fogo;

  /// O arquivo tem o nome da função que o desenha, em Python.
  String get arquivo =>
      'refugio_${name.replaceAllMapped(RegExp('[A-Z]'), (l) => '_${l[0]!.toLowerCase()}')}.png';

  /// Os níveis em que eles se abrem, iguais em toda classe.
  static final niveis = [for (final r in da(Classe.guerreiro)) r.nivel];

  /// Quantos já estavam abertos com este [xp] até 28/12/2026, quando eles se
  /// abriam nos níveis 8, 16 e 25, e chegar a eles pedia isto de XP.
  static int abertosAntes(int xp) =>
      1 + const [4200, 18000, 45000].where((pedido) => xp >= pedido).length;

  static Iterable<Refugio> da(Classe classe) =>
      values.where((r) => r.classe == classe);

  static Refugio doNivel(Classe classe, int nivel) =>
      da(classe).lastWhere((r) => r.nivel <= nivel);

  /// O próximo a se abrir, ou nulo quando todos já se abriram.
  static Refugio? depoisDoNivel(Classe classe, int nivel) =>
      da(classe).where((r) => r.nivel > nivel).firstOrNull;
}
