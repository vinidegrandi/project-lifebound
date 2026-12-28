/// Desenho das armas, dos chapéus e as cores das roupas. Só Dart, sem Flutter.
library;

import 'dart:math';

import 'equipamento.dart';
import 'tela.dart';

/// Rampas de cor, da sombra para a luz.
abstract final class Tintas {
  static const aco = [0x2b3145, 0x4b566f, 0x7f8ea6, 0xc3d0dc];
  static const acoEscuro = [0x1d2133, 0x343c54, 0x566179, 0x8593a8];
  static const vermelho = [0x4a1026, 0x7a1a2f, 0xad2c36, 0xd6503f];
  static const couro = [0x2e1a1c, 0x4e2e26, 0x764a33, 0xa06f45];
  static const ouro = [0x6b3d1c, 0xa8692a, 0xdca03f, 0xffdf83];
  static const lamina = [0x5b6b88, 0x9fb2c8, 0xdbe8ee, 0xffffff];
  static const veneno = [0x1f6b3a, 0x3aa84a, 0x86dc55, 0xdcff9a];
  static const petroleo = [0x15262f, 0x234350, 0x356671, 0x5c949a];
  static const petroleoEscuro = [0x101c25, 0x1a313c, 0x284b57, 0x406c75];
  static const mostarda = [0x6b3f14, 0xa56a1e, 0xd29a35, 0xf0c968];
  static const cinza = [0x3b3f5c, 0x5c6483, 0x8790ab, 0xb9c1d2];
  static const cinzaEscuro = [0x2c2f48, 0x464c69, 0x687089, 0x929bb0];
  static const cristal = [0x1b6f8f, 0x35b6cf, 0x8ff0f0, 0xffffff];
  static const madeira = [0x33201a, 0x5a3a26, 0x855a36, 0xb5854f];
  static const pelo = [0x46404e, 0x6f6774, 0xa1989f, 0xd8d0cc];
  static const verde = [0x1f3a24, 0x335c30, 0x528a3e, 0x82b856];
  static const verdeEscuro = [0x182c20, 0x274629, 0x3d6833, 0x5e8b46];
  static const vinho = [0x2a1b2e, 0x46293f, 0x693c4c, 0x8f5757];
  static const osso = [0x77604e, 0xb39a73, 0xe2d0a0, 0xfff4d0];
  static const pedra = [0x3b4048, 0x5a626c, 0x838d97, 0xaeb7bd];

  static const ferro = [0x24262e, 0x41444f, 0x676b78, 0x989da8];
  static const breu = [0x100e18, 0x1f1b2c, 0x353047, 0x575069];
  static const fogo = [0x9c2a14, 0xe0601e, 0xffae3c, 0xfff2a8];
  static const gelo = [0x2f69a8, 0x5cade3, 0xb0e8ff, 0xffffff];
  static const raio = [0xa8741a, 0xf0c02c, 0xfff27a, 0xffffff];
  static const sangue = [0x560a1c, 0x961428, 0xe04048, 0xff8272];
  static const vazio = [0x36186a, 0x6a33b8, 0xae6cf0, 0xecc8ff];
  static const azul = [0x18244f, 0x284285, 0x3f6abb, 0x7ba6e2];
  static const marinho = [0x10162f, 0x1c274e, 0x2f4075, 0x5168a4];
  static const branco = [0x7a7c96, 0xb0b4c8, 0xe2e4ec, 0xffffff];
  static const areia = [0x7a5a36, 0xb08a56, 0xdcbc84, 0xf6e2b4];
  static const marrom = [0x2c1c18, 0x4a3022, 0x6e4a30, 0x976c46];
  static const oliva = [0x24281a, 0x3d4428, 0x5f683a, 0x8b9452];
  static const purpura = [0x26123c, 0x43206a, 0x693798, 0x9a66c6];
  static const prata = [0x4c6a78, 0x86aab4, 0xc2dcdf, 0xf4ffff];
  static const lava = [0x2a1a1e, 0x47282a, 0x6e3a34, 0xf07a2c];
  static const laca = [0x4e1014, 0x8e1f1c, 0xc93a28, 0xf07a4e];
  static const flor = [0x8a2f56, 0xd46a92, 0xffb3cc, 0xfff0f5];

  /// O fogo azul das tochas do Carcereiro.
  static const elo = [0x1f4a6e, 0x3f86a8, 0x8fd0dc, 0xecffff];
}

typedef Rampa = List<int>;

/// Cor da magia, da flecha, do rastro e das faíscas de cada condição.
Rampa rampaDaCondicao(Condicao c) => switch (c) {
  Condicao.veneno => Tintas.veneno,
  Condicao.sangramento => Tintas.sangue,
  Condicao.fogo => Tintas.fogo,
  Condicao.gelo => Tintas.gelo,
  Condicao.raio => Tintas.raio,
  Condicao.dreno => Tintas.vazio,
  Condicao.corrente => Tintas.elo,
};

/// Da mão à ponta da arma.
double comprimentoDaArma(Arma a) => switch (a) {
  Arma.varinha => 13,
  Arma.chaveMestra => 23,
  Arma.gazua => 17,
  Arma.montante => 27,
  Arma.mataGigantes || Arma.juramento || Arma.bastarda => 22,
  Arma.viuvaNegra => 16,
  Arma.nodachiDoDragao => 27,
  Arma.odachiDoCorvo => 26,
  Arma.naginata => 28,
  Arma.cerejeira => 25,
  Arma.bokken => 21,
  Arma(tipo: TipoDeArma.katana) => 23,
  Arma.florete || Arma.cajadoDeGelo || Arma.cajadoDeFogo => 20,
  Arma.krisDaVibora || Arma.presaDeGelo || Arma.sussurro => 15,
  Arma(tipo: TipoDeArma.adaga) => 12,
  _ => 20,
};

/// O brilho da arma: o da condição ou, sem ela, o da magia ou do metal.
Rampa brilhoDaArma(Arma a) => switch (a) {
  Arma.cerejeira => Tintas.flor,
  Arma.primeiroRei || Arma.olhoDaAguia => Tintas.ouro,
  Arma.tachi => Tintas.prata,
  Arma(:final condicao?) => rampaDaCondicao(condicao),
  Arma.varinha => Tintas.veneno,
  Arma(tipo: TipoDeArma.cajado) => Tintas.cristal,
  _ => Tintas.lamina,
};

/// Cor da bainha, que fica na cintura do samurai. Nula em quem não tem.
Rampa? bainhaDaArma(Arma a) => switch (a) {
  Arma.katana => Tintas.breu,
  Arma.uchigatana => Tintas.vinho,
  Arma.tachi => Tintas.verdeEscuro,
  Arma.katanaDaGeada => Tintas.azul,
  Arma.nodachiDoDragao => Tintas.lava,
  Arma.odachiDoCorvo => Tintas.ferro,
  Arma.muramasa => Tintas.purpura,
  Arma.cerejeira => Tintas.branco,
  Arma.rompeGrades => Tintas.ferro,
  _ => null,
};

// --------------------------------------------------------------------- roupas

enum Ombreira {
  placa,
  pelo,
  espinhos,
  penas,

  /// Placa comprida de lâminas amarradas, da armadura do samurai.
  lamelas,
}

/// Desenho pequeno no peito.
enum Marca {
  cruz,
  sol,
  escamas,
  botoes,
  malha,
  estrelas,
  costelas,
  laco,
  folhas,

  /// Fileiras de lâminas amarradas, da armadura do samurai.
  lamelas,

  /// As duas abas do quimono, cruzadas.
  transpasse,
}

/// Cores do tronco e dos braços. O que é nulo fica à mostra.
class VisualDoTorso {
  const VisualDoTorso({
    this.tronco,
    this.manga,
    this.mangaDeTras,
    this.punho,
    this.luva,
    this.capa,
    this.capaCurta = false,
    this.capaRasgada = false,
    this.ombreira,
    this.tipoDeOmbreira = Ombreira.placa,
    this.saia,
    this.tira,
    this.tiraParaTras = false,
    this.cinto = Tintas.couro,
    this.pulsoLargo = false,
    this.gola,
    this.peito,
    this.marca,
    this.corDaMarca = Tintas.ouro,
    this.brasao = Tintas.vermelho,
  });

  final Rampa? tronco, manga, mangaDeTras, punho, luva, capa, ombreira;
  final bool capaCurta, capaRasgada;
  final Ombreira tipoDeOmbreira;

  /// Barra da roupa, até o meio da coxa.
  final Rampa? saia;

  /// Correia que cruza o peito.
  final Rampa? tira;
  final bool tiraParaTras;
  final Rampa cinto;
  final bool pulsoLargo;
  final Rampa? gola;

  /// Cobre o peito da mulher quando o [tronco] fica à mostra.
  final Rampa? peito;
  final Marca? marca;
  final Rampa corDaMarca;

  /// Cor do escudo, para combinar com a armadura.
  final Rampa brasao;
}

class VisualDasPernas {
  const VisualDasPernas(
    this.cor, {
    this.tras,
    this.joelheira,
    this.longa,
    this.larga = false,
  });

  final Rampa cor;
  final Rampa? tras, joelheira;

  /// Saia até os pés, que cobre as pernas.
  final Rampa? longa;

  /// Calça que abre para baixo, como a hakama.
  final bool larga;
}

class VisualDosPes {
  const VisualDosPes(
    this.cor, {
    this.tras,
    this.cano,
    this.garras = false,
    this.sola,
  });

  final Rampa cor;
  final Rampa? tras;

  /// Faixa no alto da bota.
  final Rampa? cano;
  final bool garras;

  /// Sandália ou tamanco, que aparece debaixo do pé.
  final Rampa? sola;
}

typedef VisualDoConjunto = ({
  VisualDoTorso torso,
  VisualDasPernas pernas,
  VisualDosPes pes,
});

VisualDoConjunto visualDo(Conjunto c) => _visuais[c]!;

const Map<Conjunto, VisualDoConjunto> _visuais = {
  // Guerreiro
  Conjunto.aco: (
    torso: VisualDoTorso(
      tronco: Tintas.aco,
      manga: Tintas.aco,
      mangaDeTras: Tintas.acoEscuro,
      luva: Tintas.aco,
      capa: Tintas.vermelho,
      ombreira: Tintas.aco,
    ),
    pernas: VisualDasPernas(Tintas.aco, tras: Tintas.acoEscuro),
    pes: VisualDosPes(Tintas.aco, tras: Tintas.acoEscuro),
  ),
  Conjunto.recruta: (
    torso: VisualDoTorso(
      tronco: Tintas.ferro,
      manga: Tintas.ferro,
      punho: Tintas.couro,
      saia: Tintas.azul,
      tira: Tintas.azul,
      marca: Marca.malha,
      corDaMarca: Tintas.aco,
      brasao: Tintas.azul,
    ),
    pernas: VisualDasPernas(Tintas.areia),
    pes: VisualDosPes(Tintas.couro),
  ),
  Conjunto.templario: (
    torso: VisualDoTorso(
      tronco: Tintas.branco,
      manga: Tintas.aco,
      mangaDeTras: Tintas.acoEscuro,
      luva: Tintas.couro,
      capa: Tintas.branco,
      saia: Tintas.branco,
      marca: Marca.cruz,
      corDaMarca: Tintas.vermelho,
      brasao: Tintas.branco,
    ),
    pernas: VisualDasPernas(Tintas.ferro, joelheira: Tintas.aco),
    pes: VisualDosPes(Tintas.marrom, cano: Tintas.areia),
  ),
  Conjunto.leao: (
    torso: VisualDoTorso(
      tronco: Tintas.ouro,
      manga: Tintas.aco,
      mangaDeTras: Tintas.acoEscuro,
      luva: Tintas.ouro,
      capa: Tintas.azul,
      ombreira: Tintas.ouro,
      saia: Tintas.azul,
      marca: Marca.sol,
      corDaMarca: Tintas.vermelho,
      brasao: Tintas.azul,
    ),
    pernas: VisualDasPernas(
      Tintas.aco,
      tras: Tintas.acoEscuro,
      joelheira: Tintas.ouro,
    ),
    pes: VisualDosPes(Tintas.ouro),
  ),
  Conjunto.obsidiana: (
    torso: VisualDoTorso(
      tronco: Tintas.breu,
      manga: Tintas.breu,
      luva: Tintas.ferro,
      capa: Tintas.purpura,
      capaRasgada: true,
      ombreira: Tintas.breu,
      tipoDeOmbreira: Ombreira.espinhos,
      cinto: Tintas.purpura,
      marca: Marca.estrelas,
      corDaMarca: Tintas.vazio,
      brasao: Tintas.purpura,
    ),
    pernas: VisualDasPernas(Tintas.breu, joelheira: Tintas.purpura),
    pes: VisualDosPes(Tintas.breu, cano: Tintas.purpura),
  ),
  Conjunto.dragao: (
    torso: VisualDoTorso(
      tronco: Tintas.sangue,
      manga: Tintas.sangue,
      luva: Tintas.ouro,
      capa: Tintas.fogo,
      capaRasgada: true,
      ombreira: Tintas.ouro,
      tipoDeOmbreira: Ombreira.espinhos,
      cinto: Tintas.ouro,
      marca: Marca.escamas,
      brasao: Tintas.fogo,
    ),
    pernas: VisualDasPernas(Tintas.sangue, joelheira: Tintas.ouro),
    pes: VisualDosPes(Tintas.sangue, cano: Tintas.ouro, garras: true),
  ),

  // Rogue
  Conjunto.sombra: (
    torso: VisualDoTorso(
      tronco: Tintas.petroleo,
      manga: Tintas.petroleo,
      mangaDeTras: Tintas.petroleoEscuro,
      punho: Tintas.couro,
      capa: Tintas.petroleoEscuro,
      capaCurta: true,
      saia: Tintas.petroleo,
      tira: Tintas.couro,
      tiraParaTras: true,
      gola: Tintas.mostarda,
    ),
    pernas: VisualDasPernas(Tintas.vinho, tras: Tintas.vinho),
    pes: VisualDosPes(Tintas.couro, tras: Tintas.couro),
  ),
  Conjunto.andarilho: (
    torso: VisualDoTorso(
      tronco: Tintas.marrom,
      manga: Tintas.areia,
      punho: Tintas.marrom,
      saia: Tintas.marrom,
      cinto: Tintas.vermelho,
      marca: Marca.laco,
      corDaMarca: Tintas.areia,
    ),
    pernas: VisualDasPernas(Tintas.oliva, joelheira: Tintas.couro),
    pes: VisualDosPes(Tintas.marrom),
  ),
  Conjunto.corsario: (
    torso: VisualDoTorso(
      tronco: Tintas.marinho,
      manga: Tintas.marinho,
      punho: Tintas.ouro,
      capa: Tintas.marinho,
      capaCurta: true,
      saia: Tintas.marinho,
      cinto: Tintas.vermelho,
      gola: Tintas.branco,
      marca: Marca.botoes,
    ),
    pernas: VisualDasPernas(Tintas.branco),
    pes: VisualDosPes(Tintas.breu, cano: Tintas.couro),
  ),
  Conjunto.peste: (
    torso: VisualDoTorso(
      tronco: Tintas.breu,
      manga: Tintas.breu,
      luva: Tintas.couro,
      capa: Tintas.breu,
      saia: Tintas.breu,
      tira: Tintas.couro,
      gola: Tintas.breu,
      marca: Marca.botoes,
      corDaMarca: Tintas.osso,
    ),
    pernas: VisualDasPernas(Tintas.marrom),
    pes: VisualDosPes(Tintas.breu, cano: Tintas.marrom),
  ),
  Conjunto.assassino: (
    torso: VisualDoTorso(
      tronco: Tintas.branco,
      manga: Tintas.branco,
      punho: Tintas.marrom,
      luva: Tintas.marrom,
      capa: Tintas.sangue,
      saia: Tintas.branco,
      tira: Tintas.marrom,
      tiraParaTras: true,
      cinto: Tintas.sangue,
      gola: Tintas.sangue,
    ),
    pernas: VisualDasPernas(Tintas.cinzaEscuro, joelheira: Tintas.marrom),
    pes: VisualDosPes(Tintas.marrom, cano: Tintas.sangue),
  ),
  Conjunto.fantasma: (
    torso: VisualDoTorso(
      tronco: Tintas.purpura,
      manga: Tintas.breu,
      punho: Tintas.vazio,
      luva: Tintas.breu,
      capa: Tintas.purpura,
      capaRasgada: true,
      saia: Tintas.breu,
      cinto: Tintas.vazio,
      gola: Tintas.breu,
      marca: Marca.estrelas,
      corDaMarca: Tintas.vazio,
    ),
    pernas: VisualDasPernas(Tintas.breu, joelheira: Tintas.purpura),
    pes: VisualDosPes(Tintas.purpura, cano: Tintas.vazio),
  ),

  // Feiticeiro
  Conjunto.cinzento: (
    torso: VisualDoTorso(
      tronco: Tintas.cinza,
      manga: Tintas.cinza,
      mangaDeTras: Tintas.cinzaEscuro,
      tira: Tintas.cinzaEscuro,
      cinto: Tintas.mostarda,
      pulsoLargo: true,
    ),
    pernas: VisualDasPernas(
      Tintas.cinza,
      tras: Tintas.cinzaEscuro,
      longa: Tintas.cinza,
    ),
    pes: VisualDosPes(Tintas.couro, tras: Tintas.couro),
  ),
  Conjunto.aprendiz: (
    torso: VisualDoTorso(
      tronco: Tintas.marrom,
      manga: Tintas.areia,
      cinto: Tintas.areia,
      marca: Marca.laco,
      corDaMarca: Tintas.areia,
    ),
    pernas: VisualDasPernas(Tintas.marrom, longa: Tintas.marrom),
    pes: VisualDosPes(Tintas.areia),
  ),
  Conjunto.piromante: (
    torso: VisualDoTorso(
      tronco: Tintas.vermelho,
      manga: Tintas.vermelho,
      ombreira: Tintas.lava,
      cinto: Tintas.fogo,
      pulsoLargo: true,
      marca: Marca.sol,
      corDaMarca: Tintas.fogo,
    ),
    pernas: VisualDasPernas(Tintas.lava, longa: Tintas.lava),
    pes: VisualDosPes(Tintas.breu, cano: Tintas.fogo),
  ),
  Conjunto.astrologo: (
    torso: VisualDoTorso(
      tronco: Tintas.azul,
      manga: Tintas.azul,
      capa: Tintas.marinho,
      capaCurta: true,
      cinto: Tintas.ouro,
      pulsoLargo: true,
      gola: Tintas.ouro,
      marca: Marca.estrelas,
    ),
    pernas: VisualDasPernas(Tintas.marinho, longa: Tintas.marinho),
    pes: VisualDosPes(Tintas.ouro),
  ),
  Conjunto.necromante: (
    torso: VisualDoTorso(
      tronco: Tintas.breu,
      manga: Tintas.breu,
      capa: Tintas.verdeEscuro,
      capaRasgada: true,
      ombreira: Tintas.osso,
      tipoDeOmbreira: Ombreira.espinhos,
      cinto: Tintas.osso,
      pulsoLargo: true,
      marca: Marca.costelas,
      corDaMarca: Tintas.osso,
    ),
    pernas: VisualDasPernas(Tintas.verdeEscuro, longa: Tintas.verdeEscuro),
    pes: VisualDosPes(Tintas.breu, cano: Tintas.osso),
  ),
  Conjunto.arquimago: (
    torso: VisualDoTorso(
      tronco: Tintas.branco,
      manga: Tintas.branco,
      capa: Tintas.purpura,
      ombreira: Tintas.ouro,
      cinto: Tintas.ouro,
      pulsoLargo: true,
      gola: Tintas.ouro,
      marca: Marca.sol,
      corDaMarca: Tintas.cristal,
    ),
    pernas: VisualDasPernas(Tintas.branco, longa: Tintas.branco),
    pes: VisualDosPes(Tintas.ouro),
  ),

  // Bárbaro
  Conjunto.peles: (
    torso: VisualDoTorso(
      punho: Tintas.couro,
      ombreira: Tintas.pelo,
      tipoDeOmbreira: Ombreira.pelo,
      saia: Tintas.pelo,
      tira: Tintas.couro,
      tiraParaTras: true,
      peito: Tintas.couro,
    ),
    pernas: VisualDasPernas(Tintas.couro, tras: Tintas.couro),
    pes: VisualDosPes(Tintas.pelo, tras: Tintas.pelo),
  ),
  Conjunto.guerra: (
    torso: VisualDoTorso(
      punho: Tintas.vermelho,
      saia: Tintas.vermelho,
      tira: Tintas.vermelho,
      cinto: Tintas.ouro,
      peito: Tintas.vermelho,
    ),
    pernas: VisualDasPernas(Tintas.marrom, joelheira: Tintas.vermelho),
    pes: VisualDosPes(Tintas.areia, cano: Tintas.vermelho),
  ),
  Conjunto.lobo: (
    torso: VisualDoTorso(
      tronco: Tintas.ferro,
      punho: Tintas.cinzaEscuro,
      capa: Tintas.cinzaEscuro,
      ombreira: Tintas.cinza,
      tipoDeOmbreira: Ombreira.pelo,
      saia: Tintas.cinza,
      tira: Tintas.couro,
    ),
    pernas: VisualDasPernas(Tintas.breu, joelheira: Tintas.cinza),
    pes: VisualDosPes(Tintas.cinza, cano: Tintas.branco, garras: true),
  ),
  Conjunto.urso: (
    torso: VisualDoTorso(
      tronco: Tintas.couro,
      manga: Tintas.marrom,
      punho: Tintas.ferro,
      capa: Tintas.marrom,
      ombreira: Tintas.marrom,
      tipoDeOmbreira: Ombreira.pelo,
      saia: Tintas.marrom,
      cinto: Tintas.ferro,
      marca: Marca.malha,
      corDaMarca: Tintas.ferro,
    ),
    pernas: VisualDasPernas(Tintas.couro, joelheira: Tintas.ferro),
    pes: VisualDosPes(Tintas.marrom, cano: Tintas.areia, garras: true),
  ),
  Conjunto.xama: (
    torso: VisualDoTorso(
      punho: Tintas.osso,
      capa: Tintas.oliva,
      capaRasgada: true,
      ombreira: Tintas.osso,
      tipoDeOmbreira: Ombreira.espinhos,
      saia: Tintas.oliva,
      cinto: Tintas.osso,
      peito: Tintas.oliva,
      marca: Marca.costelas,
      corDaMarca: Tintas.osso,
    ),
    pernas: VisualDasPernas(Tintas.oliva, joelheira: Tintas.osso),
    pes: VisualDosPes(Tintas.oliva, cano: Tintas.osso),
  ),
  Conjunto.rei: (
    torso: VisualDoTorso(
      tronco: Tintas.marinho,
      manga: Tintas.aco,
      mangaDeTras: Tintas.acoEscuro,
      punho: Tintas.ouro,
      luva: Tintas.ouro,
      capa: Tintas.azul,
      ombreira: Tintas.branco,
      tipoDeOmbreira: Ombreira.pelo,
      saia: Tintas.marinho,
      cinto: Tintas.ouro,
      marca: Marca.escamas,
    ),
    pernas: VisualDasPernas(Tintas.marinho, joelheira: Tintas.ouro),
    pes: VisualDosPes(Tintas.aco, tras: Tintas.acoEscuro, cano: Tintas.branco),
  ),

  // Arqueiro
  Conjunto.bosque: (
    torso: VisualDoTorso(
      tronco: Tintas.verde,
      manga: Tintas.verde,
      mangaDeTras: Tintas.verdeEscuro,
      punho: Tintas.couro,
      saia: Tintas.verde,
      tira: Tintas.couro,
    ),
    pernas: VisualDasPernas(Tintas.couro, tras: Tintas.couro),
    pes: VisualDosPes(Tintas.madeira, tras: Tintas.madeira),
  ),
  Conjunto.cacador: (
    torso: VisualDoTorso(
      tronco: Tintas.couro,
      manga: Tintas.branco,
      punho: Tintas.marrom,
      saia: Tintas.couro,
      tira: Tintas.breu,
      marca: Marca.laco,
      corDaMarca: Tintas.areia,
    ),
    pernas: VisualDasPernas(Tintas.verdeEscuro),
    pes: VisualDosPes(Tintas.marrom, cano: Tintas.areia),
  ),
  Conjunto.patrulheiro: (
    torso: VisualDoTorso(
      tronco: Tintas.marrom,
      manga: Tintas.oliva,
      punho: Tintas.couro,
      luva: Tintas.couro,
      capa: Tintas.oliva,
      saia: Tintas.oliva,
      tira: Tintas.couro,
      gola: Tintas.oliva,
    ),
    pernas: VisualDasPernas(Tintas.marrom, joelheira: Tintas.oliva),
    pes: VisualDosPes(Tintas.couro, cano: Tintas.oliva),
  ),
  Conjunto.deserto: (
    torso: VisualDoTorso(
      tronco: Tintas.areia,
      manga: Tintas.areia,
      punho: Tintas.ouro,
      capa: Tintas.vermelho,
      capaCurta: true,
      saia: Tintas.areia,
      tira: Tintas.vermelho,
      cinto: Tintas.vermelho,
      gola: Tintas.vermelho,
    ),
    pernas: VisualDasPernas(Tintas.branco),
    pes: VisualDosPes(Tintas.vermelho, cano: Tintas.ouro),
  ),
  Conjunto.elfico: (
    torso: VisualDoTorso(
      tronco: Tintas.prata,
      manga: Tintas.verdeEscuro,
      punho: Tintas.prata,
      capa: Tintas.verde,
      ombreira: Tintas.prata,
      saia: Tintas.verdeEscuro,
      cinto: Tintas.ouro,
      marca: Marca.folhas,
      corDaMarca: Tintas.verde,
    ),
    pernas: VisualDasPernas(Tintas.verdeEscuro, joelheira: Tintas.prata),
    pes: VisualDosPes(Tintas.prata),
  ),
  Conjunto.falcao: (
    torso: VisualDoTorso(
      tronco: Tintas.ouro,
      manga: Tintas.marrom,
      punho: Tintas.ouro,
      luva: Tintas.ouro,
      capa: Tintas.branco,
      capaRasgada: true,
      ombreira: Tintas.branco,
      tipoDeOmbreira: Ombreira.penas,
      saia: Tintas.marrom,
      cinto: Tintas.vermelho,
      marca: Marca.escamas,
      corDaMarca: Tintas.branco,
    ),
    pernas: VisualDasPernas(Tintas.marrom, joelheira: Tintas.ouro),
    pes: VisualDosPes(Tintas.ouro, cano: Tintas.branco, garras: true),
  ),

  // Samurai
  Conjunto.laca: (
    torso: VisualDoTorso(
      tronco: Tintas.laca,
      manga: Tintas.marinho,
      punho: Tintas.laca,
      luva: Tintas.breu,
      ombreira: Tintas.laca,
      tipoDeOmbreira: Ombreira.lamelas,
      saia: Tintas.laca,
      cinto: Tintas.branco,
      marca: Marca.lamelas,
    ),
    pernas: VisualDasPernas(Tintas.marinho, larga: true),
    pes: VisualDosPes(Tintas.branco, sola: Tintas.areia),
  ),
  Conjunto.ronin: (
    torso: VisualDoTorso(
      tronco: Tintas.azul,
      manga: Tintas.azul,
      cinto: Tintas.areia,
      pulsoLargo: true,
      marca: Marca.transpasse,
      corDaMarca: Tintas.branco,
    ),
    pernas: VisualDasPernas(Tintas.cinza, larga: true),
    pes: VisualDosPes(Tintas.areia, sola: Tintas.couro),
  ),
  Conjunto.monge: (
    torso: VisualDoTorso(
      tronco: Tintas.branco,
      manga: Tintas.branco,
      tira: Tintas.mostarda,
      cinto: Tintas.mostarda,
      pulsoLargo: true,
      marca: Marca.transpasse,
      corDaMarca: Tintas.cinza,
    ),
    pernas: VisualDasPernas(Tintas.marrom, larga: true),
    pes: VisualDosPes(Tintas.branco, sola: Tintas.madeira),
  ),
  Conjunto.raposa: (
    torso: VisualDoTorso(
      tronco: Tintas.branco,
      manga: Tintas.branco,
      capa: Tintas.fogo,
      capaCurta: true,
      cinto: Tintas.ouro,
      pulsoLargo: true,
      gola: Tintas.fogo,
      marca: Marca.transpasse,
      corDaMarca: Tintas.laca,
    ),
    pernas: VisualDasPernas(Tintas.laca, larga: true),
    pes: VisualDosPes(Tintas.fogo, sola: Tintas.breu, garras: true),
  ),
  Conjunto.oni: (
    torso: VisualDoTorso(
      tronco: Tintas.breu,
      manga: Tintas.sangue,
      punho: Tintas.ferro,
      luva: Tintas.ferro,
      ombreira: Tintas.breu,
      tipoDeOmbreira: Ombreira.lamelas,
      saia: Tintas.breu,
      cinto: Tintas.areia,
      marca: Marca.lamelas,
      corDaMarca: Tintas.sangue,
    ),
    pernas: VisualDasPernas(Tintas.vinho, larga: true),
    pes: VisualDosPes(Tintas.breu, sola: Tintas.sangue, garras: true),
  ),
  Conjunto.xogum: (
    torso: VisualDoTorso(
      tronco: Tintas.breu,
      manga: Tintas.purpura,
      punho: Tintas.ouro,
      luva: Tintas.breu,
      capa: Tintas.laca,
      ombreira: Tintas.ouro,
      tipoDeOmbreira: Ombreira.lamelas,
      saia: Tintas.ouro,
      cinto: Tintas.laca,
      marca: Marca.lamelas,
    ),
    pernas: VisualDasPernas(Tintas.purpura, larga: true),
    pes: VisualDosPes(Tintas.breu, cano: Tintas.ouro, sola: Tintas.ouro),
  ),
};

// -------------------------------------------------------------------- chapéus

/// Elmos que escondem o rosto e o cabelo.
bool elmoFechado(Conjunto c) => const {
  Conjunto.aco,
  Conjunto.templario,
  Conjunto.leao,
  Conjunto.obsidiana,
  Conjunto.dragao,
  Conjunto.falcao,
  Conjunto.monge,
  Conjunto.oni,
  Conjunto.xogum,
}.contains(c);

/// Chapéu, capuz ou elmo do [conjunto] na cabeça de centro [h].
///
/// [d] é para onde ela olha: 1 é a direita. [noChao] deixa de fora o que só
/// faz sentido no rosto, como lenço e pintura.
void desenharChapeu(
  Tela t,
  Conjunto conjunto,
  Ponto h,
  int d,
  double k, {
  double vento = 0,
  bool noChao = false,
}) {
  Ponto em(double x, double y) => (h.$1 + d * x * k, h.$2 + y * k);
  void m(
    double x0,
    double y0,
    double x1,
    double y1,
    double ra,
    double rb,
    Rampa cor,
  ) => t.membro(em(x0, y0), em(x1, y1), ra * k, rb * k, cor);
  void bola(double x, double y, double rx, double ry, Rampa cor) =>
      t.elipse(em(x, y), rx * k, ry * k, cor);
  void p(double x, double y, int cor) {
    final (a, b) = em(x, y);
    t.ponto(a, b, cor);
  }

  void forma(List<Ponto> pontos, Rampa cor, double luz) =>
      t.poligono([for (final (x, y) in pontos) em(x, y)], cor, luz);
  // Fenda dos olhos dos elmos fechados.
  void fenda(int brilho) {
    for (var x = 1.0; x < 6; x++) {
      p(x, -1, contorno);
    }
    p(4, -1, brilho);
  }

  void capuz(Rampa cor) {
    m(-3.6, -2.4, -5, 6, 4.8, 3.2, cor);
    m(-3, -5.6, 3.6, -6, 3, 2, cor);
  }

  // Casco do samurai, com a aba da frente e as da nuca.
  void kabuto(Rampa cor, Rampa borda, {bool abas = true}) {
    if (abas) {
      forma(
        [(-6.4, -4.4), (-1.4, -3.4), (-2.4, 4.4), (-11, 6.4), (-9.4, 1)],
        cor,
        .1,
      );
      m(-7.6, -.6, -1.8, .4, .4, .4, borda);
      m(-11, 6, -2.4, 4.2, .6, .6, borda);
    }
    m(-3, -5.6, 2.4, -6, 4, 3.6, cor);
    for (final x in const [-3.6, -.4, 2.8]) {
      m(-.4 + x * .3, -9.4, x, -4, .3, .3, borda);
    }
    m(-6.6, -3, 7.8, -4.2, 1.2, .9, borda);
  }

  void rostoDeBicho(Rampa cor, {required bool redondo}) {
    m(-5, -4, -6.6 - vento * .4, 8, 3.6, 2.8, cor);
    if (redondo) {
      bola(-4.4, -11, 2.4, 2.4, cor);
      bola(1.4, -11.4, 2.2, 2.2, cor);
      p(1.4, -11, cor[0]);
    } else {
      forma([(-6, -8), (-6.4, -15), (-1.6, -10)], cor, 0);
      forma([(-1.4, -9), (.4, -15.6), (3, -9)], cor, .5);
    }
    bola(-1, -7, 6.2, 4.4, cor);
    m(3, -6.8, 8, -5.6, redondo ? 2.9 : 2.5, redondo ? 2.2 : 1.5, cor);
    p(9.4, -6.6, contorno);
    p(8.6, -6.6, contorno);
    p(3.4, -8.4, Tintas.ouro[3]);
    p(2.4, -8.4, contorno);
    for (final x in const [4.0, 6.0, 8.0]) {
      p(x, -3.2, Tintas.osso[3]);
    }
  }

  switch (conjunto) {
    // Guerreiro
    case Conjunto.aco:
      final (hx, hy) = h;
      double x(double a) => hx + d * a;
      t.membro(
        (x(-1), hy - 6),
        (x(-8 - vento), hy - 4),
        1.9,
        1,
        Tintas.vermelho,
      );
      t.elipse(h, 5.2, 6, Tintas.aco);
      t.poligono(
        [(x(1), hy - 1), (x(6), hy - 1), (x(5.5), hy + 5), (x(1), hy + 6)],
        Tintas.aco,
        .5,
      );
      for (var i = 1; i < 6; i++) {
        t.ponto(x(i.toDouble()), hy - 1, contorno);
      }
      t.ponto(x(4), hy - 1, Tintas.ouro[3]);
      for (var i = 0; i < 3; i++) {
        t.ponto(x(3), hy + 1 + i, Tintas.aco[0]);
      }
    case Conjunto.recruta:
      m(-2.6, -6, 2, -6.4, 3.8, 3.4, Tintas.ferro);
      m(-8.6, -3.4, 8.6, -4, 1.3, 1.1, Tintas.ferro);
      p(-.4, -10, Tintas.ferro[3]);
      if (!noChao) m(-1.6, -2, 1.6, 6, .6, .6, Tintas.couro);
    case Conjunto.templario:
      forma(
        [(-5.6, -6), (-3, -8), (3.4, -8), (6, -6), (6.6, 4), (4, 7), (-5, 6)],
        Tintas.cinza,
        .4,
      );
      forma([(-5.6, -6), (-3, -8), (-2, 6), (-5, 6)], Tintas.cinza, -.1);
      for (var y = -7.0; y < 6; y++) {
        p(3, y, Tintas.ouro[2]);
      }
      fenda(Tintas.ouro[3]);
      for (final y in const [2.0, 4.0]) {
        p(5, y, Tintas.cinza[0]);
        p(1, y, Tintas.cinza[0]);
      }
    case Conjunto.leao:
      for (final (x, y) in const [
        (-5.0, 5.0),
        (-7.0, 1.0),
        (-6.6, -3.6),
        (-3.6, -7.4),
        (.6, -8.6),
      ]) {
        bola(x - vento * .3, y, 3.4, 3.4, Tintas.fogo);
      }
      bola(0, 0, 5.4, 6, Tintas.ouro);
      forma([(1, -1), (6.4, -1), (5.6, 5), (1, 6)], Tintas.ouro, .5);
      fenda(Tintas.gelo[3]);
      p(3, 2, Tintas.ouro[0]);
      p(3, 4, Tintas.ouro[0]);
    case Conjunto.obsidiana:
      m(-3, -5, -8, -9, 2, 1.4, Tintas.ferro);
      m(-8, -9, -7.4, -15, 1.4, .4, Tintas.ferro);
      m(2.6, -6, 6.4, -9.6, 1.7, 1.2, Tintas.ferro);
      m(6.4, -9.6, 5.4, -15, 1.2, .4, Tintas.ferro);
      bola(0, 0, 5.4, 6.2, Tintas.breu);
      forma([(1, -1), (6.6, -1), (5, 6.4), (1, 6)], Tintas.breu, .5);
      fenda(Tintas.sangue[2]);
      p(3, -1, Tintas.sangue[2]);
      p(5, -1, Tintas.sangue[3]);
    case Conjunto.dragao:
      for (final (x, y) in const [(-6.0, 1.0), (-5.6, -3.4), (-2.6, -6.4)]) {
        final f = noChao ? 0.0 : vento * .3;
        m(x, y, x * 1.7 - f, y * 1.5 - 2, 1.9, .4, Tintas.ouro);
      }
      bola(0, 0, 5.4, 6, Tintas.sangue);
      // Focinho
      m(3, -3, 8, -1.6, 2.5, 1.3, Tintas.sangue);
      m(2.4, 4, 6.6, 4, 1.7, 1, Tintas.sangue);
      m(1.6, -6, -2.6, -13, 1.6, .4, Tintas.ouro);
      p(3, -3.4, Tintas.raio[2]);
      p(4, -3.4, Tintas.raio[3]);
      p(6, 1, Tintas.osso[3]);
      p(8, 1, Tintas.osso[3]);
      for (var x = 3.0; x < 8; x++) {
        p(x, 1.8, contorno);
      }

    // Rogue
    case Conjunto.sombra:
      capuz(Tintas.petroleo);
      m(-7, -4, -9.4, -1.6, 2.4, 1, Tintas.petroleo);
      if (!noChao) m(5, 4.4, -1, 4.4, 1.7, 2.6, Tintas.mostarda);
    case Conjunto.andarilho:
      m(-3.4, -5, 2.6, -5.6, 2.8, 2.4, Tintas.vermelho);
      m(-6, -3, 5.4, -4, 1, 1, Tintas.vermelho);
      m(-6.4, -2.6, -11 - vento, -1, 1.4, .6, Tintas.vermelho);
      m(-6.4, -2.6, -9.6 - vento, 2, 1.3, .6, Tintas.vermelho);
      for (final (x, y) in const [(-3.0, -6.0), (0.0, -5.0), (3.0, -6.0)]) {
        p(x, y, Tintas.osso[3]);
      }
    case Conjunto.corsario:
      m(-5, -8, -11 - vento, -12, 1.6, .6, Tintas.branco);
      m(-3, -7.4, 3, -7.6, 2.6, 2.4, Tintas.marinho);
      m(-9, -5.4, 0, -4.2, 1, 1.8, Tintas.marinho);
      m(0, -4.2, 9, -6.4, 1.8, 1, Tintas.marinho);
      m(-9, -5.4, -4, -9, 1, 1.2, Tintas.marinho);
      m(9, -6.4, 4, -9, 1, 1.2, Tintas.marinho);
      for (var x = -8.0; x <= 8; x += 1) {
        p(x, -5.4 - x.abs() * .1, Tintas.ouro[x.toInt().isEven ? 2 : 3]);
      }
    case Conjunto.peste:
      capuz(Tintas.breu);
      if (noChao) {
        m(-1, 3, 3, 2, 3, 2.8, Tintas.osso);
      } else {
        m(-.4, 1.6, 3, 1.4, 4.4, 3.8, Tintas.osso);
      }
      m(5, 2, 13, 5.6, 2.5, .6, Tintas.osso);
      bola(3.6, 0, 1.7, 1.7, Tintas.sangue);
      m(-8.4, -5, 8.6, -6, 1.1, .9, Tintas.breu);
      m(-3, -8.6, 3, -9, 2.8, 2.8, Tintas.breu);
      m(-4.6, -6.6, 4.6, -7.2, .7, .7, Tintas.vermelho);
    case Conjunto.assassino:
      capuz(Tintas.branco);
      m(3, -6.4, 7.6, -3.6, 2, .5, Tintas.branco);
      if (!noChao) m(5, 4.4, -1, 4.4, 1.7, 2.6, Tintas.sangue);
      p(3, -6, Tintas.sangue[2]);
      p(4, -5, Tintas.sangue[2]);
    case Conjunto.fantasma:
      m(-6, -5, -12 - vento, -7, 2.4, .5, Tintas.purpura);
      capuz(Tintas.purpura);
      if (!noChao) bola(2.4, 1, 4, 5.2, Tintas.breu);
      m(4, -5, 4.6, -4, 1.6, 1, Tintas.purpura);
      p(3, 0, Tintas.vazio[3]);
      p(5, 0, Tintas.vazio[3]);
      p(3, 1, Tintas.vazio[1]);
      p(5, 1, Tintas.vazio[1]);

    // Feiticeiro
    case Conjunto.cinzento:
      m(-9.5, -4, 8.5, -5.4, 1.3, 1, Tintas.cinza);
      m(-.8, -7, -3, -14, 5, 2.8, Tintas.cinza);
      m(-3, -14, -8 - vento, -18, 2.8, .8, Tintas.cinza);
      m(-5, -6.6, 3.6, -7.4, 1, 1, Tintas.mostarda);
    case Conjunto.aprendiz:
      m(-4, -6, 2.6, -6.4, 3.4, 2.6, Tintas.marrom);
      m(-5.6, -4, 5, -4.6, 1.2, 1.1, Tintas.areia);
      m(-4, -8, -9 - vento, -6, 1.8, 1, Tintas.marrom);
      bola(-9.6 - vento, -5, 1.6, 1.6, Tintas.areia);
    case Conjunto.piromante:
      for (final (x, y, r) in const [
        (-4.0, -13.0, 2.4),
        (3.6, -12.0, 2.2),
        (0.0, -16.0, 3.0),
      ]) {
        m(x * .8, -7, x - vento * .5, y, r, .4, Tintas.fogo);
      }
      m(0, -7, -.4 - vento * .4, -12, 1.8, .4, Tintas.raio);
      capuz(Tintas.vermelho);
      for (var x = -2.0; x < 6; x++) {
        p(x, -4, Tintas.fogo[x.toInt().isEven ? 2 : 1]);
      }
    case Conjunto.astrologo:
      m(-11, -3.6, 10, -5.6, 1.4, 1, Tintas.marinho);
      m(-.6, -7, -1.6, -13, 5, 3, Tintas.azul);
      m(-1.6, -13, 4 + vento * .5, -17, 3, .8, Tintas.azul);
      m(-5, -6.4, 3.8, -7.2, 1, 1, Tintas.ouro);
      for (final (x, y) in const [(-2.0, -10.0), (1.0, -13.0), (2.0, -9.0)]) {
        p(x, y, Tintas.ouro[3]);
      }
      bola(4.6 + vento * .5, -16.4, 1.5, 1.5, Tintas.ouro);
    case Conjunto.necromante:
      capuz(Tintas.breu);
      m(-6, -4.6, 5.4, -5.6, 1.3, 1.3, Tintas.osso);
      for (final (x, a) in const [
        (-5.6, 4.0),
        (-2.6, 6.4),
        (.6, 8.0),
        (3.6, 6.4),
        (5.6, 3.6),
      ]) {
        m(x, -5.6, x * 1.25, -5.6 - a, 1.2, .3, Tintas.osso);
      }
      bola(4, -5.2, 1.4, 1.4, Tintas.veneno);
    case Conjunto.arquimago:
      if (!noChao) {
        for (var a = 0; a < 360; a += 15) {
          final (x, y) = anda((-1, -3), a.toDouble(), 12);
          p(x, y, Tintas.ouro[a % 45 == 0 ? 3 : 2]);
        }
      }
      forma(
        [(-6, -4), (-6.6, -11), (-.6, -17), (5, -12), (5, -5)],
        Tintas.branco,
        .1,
      );
      forma([(-.6, -5), (-.6, -17), (5, -12), (5, -5)], Tintas.branco, .5);
      m(-6, -4.6, 5.4, -5.6, 1.2, 1.2, Tintas.ouro);
      m(1.4, -7, .6, -13, .6, .6, Tintas.ouro);
      bola(1.4, -9.4, 1.8, 1.9, Tintas.cristal);

    // Bárbaro
    case Conjunto.peles:
      m(-4, -5, 2.6, -5.4, 3.4, 3, Tintas.aco);
      m(-6, -3, 5, -3.6, 1, 1, Tintas.ouro);
      m(-2.4, -6, -6.4, -9, 2, 1.5, Tintas.osso);
      m(-6.4, -9, -6, -14, 1.5, .5, Tintas.osso);
      m(3, -7, 6.4, -9.6, 1.6, 1.2, Tintas.osso);
      m(6.4, -9.6, 6, -13.6, 1.2, .5, Tintas.osso);
    case Conjunto.guerra:
      m(-6, -3.4, 5.4, -4.6, 1.2, 1.1, Tintas.vermelho);
      m(-6.6, -3, -11 - vento, 0, 1.2, .6, Tintas.vermelho);
      bola(4.4, -4.6, 1.3, 1.3, Tintas.osso);
      if (!noChao) {
        for (final (x, y) in const [
          (3.0, 2.0),
          (4.0, 2.0),
          (5.0, 2.0),
          (4.0, 3.0),
        ]) {
          p(x, y, Tintas.azul[2]);
        }
      }
    case Conjunto.lobo:
      rostoDeBicho(Tintas.cinza, redondo: false);
    case Conjunto.urso:
      rostoDeBicho(Tintas.marrom, redondo: true);
    case Conjunto.xama:
      for (final (l, e) in const [(-1.0, 0.0), (1.0, 2.6)]) {
        final x = -2.0 + e;
        m(x, -8, x + l * 4, -13, 1.2, 1, Tintas.madeira);
        m(x + l * 4, -13, x + l * 3, -18, 1, .4, Tintas.madeira);
        m(x + l * 3, -11.6, x + l * 8, -13.6, .9, .4, Tintas.madeira);
        m(x + l * 4, -14, x + l * 8, -17.6, .9, .4, Tintas.madeira);
      }
      m(-5, -3, -6 - vento * .5, 6, 2.6, 2.2, Tintas.oliva);
      m(-2.6, -6, 3, -6, 4, 3.2, Tintas.osso);
      m(4, -5, 8.6, -3, 2.3, 1.2, Tintas.osso);
      bola(3, -6, 1.3, 1.4, Tintas.breu);
      p(8.6, -3.6, contorno);
    case Conjunto.rei:
      m(-5.4, -3, -7.6 - vento, 9, 2.6, 1.2, Tintas.azul);
      m(-3.4, -5.4, 2.8, -5.8, 3.8, 3.2, Tintas.aco);
      for (final (x, a) in const [
        (-5.4, 5.0),
        (-1.8, 7.0),
        (1.8, 7.0),
        (5.0, 5.0),
      ]) {
        m(x, -5.6, x * 1.2, -7 - a, 1.4, .4, Tintas.ouro);
      }
      m(-6.4, -4.4, 5.8, -5.2, 1.5, 1.5, Tintas.ouro);
      bola(3.6, -5, 1.2, 1.2, Tintas.gelo);
      if (!noChao) m(5.4, -4, 6, 1.6, .8, .7, Tintas.ouro);

    // Arqueiro
    case Conjunto.bosque:
      m(-5, -5.4, 3, -6, 3.2, 2, Tintas.verde);
      m(-6, -3.6, 8, -4.6, 1.1, .7, Tintas.verdeEscuro);
      m(-3, -6, -10 - vento, -11, 1.1, .6, Tintas.vermelho);
    case Conjunto.cacador:
      m(-9, -3.4, 10, -4.6, 1.2, .8, Tintas.marrom);
      m(-3.4, -7, 2.4, -7.4, 3.2, 2.6, Tintas.marrom);
      m(-5.6, -5.6, 4.4, -6.4, .8, .8, Tintas.verde);
      m(-3, -7, -8 - vento, -15, 1.3, .6, Tintas.sangue);
    case Conjunto.patrulheiro:
      capuz(Tintas.oliva);
      m(-6, -5, -10 - vento * .5, -3, 2.4, .8, Tintas.oliva);
      m(3, -6.4, 6.6, -4.4, 1.7, .7, Tintas.oliva);
      p(3, -5, Tintas.ouro[3]);
      p(4, -4, Tintas.ouro[2]);
    case Conjunto.deserto:
      m(-6, -3, -8.6 - vento, 7, 2.4, 1.4, Tintas.areia);
      m(-3.6, -8, 2, -8.6, 3.2, 3, Tintas.areia);
      m(-5.4, -5, 4.6, -6.6, 2.2, 2, Tintas.areia);
      m(-5, -7.6, 4, -4.8, .7, .7, Tintas.vermelho);
      bola(4, -7.2, 1.4, 1.5, Tintas.cristal);
      if (!noChao) m(5, 4.4, -2, 4, 1.7, 2.6, Tintas.areia);
    case Conjunto.elfico:
      m(-6, -4.2, 5.8, -5, .9, .9, Tintas.prata);
      for (final (x, y) in const [(-5.0, -8.0), (-1.0, -9.0), (3.0, -9.0)]) {
        m(x, -5, x - 1.4 - vento * .2, y, 1.4, .4, Tintas.verde);
      }
      bola(5.2, -5, 1.3, 1.4, Tintas.cristal);
    case Conjunto.falcao:
      for (final (x, y) in const [
        (-12.0, -1.0),
        (-12.0, -6.0),
        (-9.0, -11.0),
      ]) {
        m(-3, -3, x - vento * .5, y, 2, .7, Tintas.branco);
      }
      bola(0, 0, 5.4, 6, Tintas.ouro);
      m(-2.4, -4.6, 3, -5, 2.8, 2.2, Tintas.branco);
      m(4.4, -1.6, 9.4, 1.6, 2.5, .6, Tintas.ouro);
      p(3, -2, contorno);
      p(4, -2, Tintas.raio[2]);
      for (var x = 3.0; x < 7; x++) {
        p(x, 2, Tintas.ouro[0]);
      }

    // Samurai
    case Conjunto.laca:
      // Os chifres dourados, o casco e as abas da nuca
      m(1.4, -8, -.6, -13, 1.2, 1, Tintas.ouro);
      m(-.6, -13, 1, -17, 1, .4, Tintas.ouro);
      kabuto(Tintas.laca, Tintas.breu);
      m(4.4, -7, 7.6, -11.6, 1.3, 1.1, Tintas.ouro);
      m(7.6, -11.6, 7, -16, 1.1, .4, Tintas.ouro);
      bola(4.2, -6.4, 1.4, 1.4, Tintas.ouro);
      if (!noChao) m(-1.4, -2, 1.4, 6, .6, .6, Tintas.branco);
    case Conjunto.ronin:
      forma(
        [(-11.6, -2.6), (-1.6, -11.6), (1.4, -11.8), (11.6, -4)],
        Tintas.areia,
        .1,
      );
      forma([(0, -3.4), (.4, -11.8), (11.6, -4)], Tintas.areia, .5);
      for (final x in const [-7.0, -3.6, 3.8, 7.4]) {
        m(x * .16, -10.6, x, -4, .3, .3, Tintas.couro);
      }
      m(-11.6, -2.6, 11.6, -4, .8, .8, Tintas.couro);
      if (!noChao) m(-1.6, -2, 1.6, 6, .6, .6, Tintas.laca);
    case Conjunto.monge:
      forma(
        [(-3, -11), (3, -11.4), (6, -8), (7.6, 5.4), (-7.6, 6), (-6, -7.4)],
        Tintas.areia,
        .1,
      );
      forma(
        [(1, -11.4), (3, -11.4), (6, -8), (7.6, 5.4), (3, 5.8)],
        [...Tintas.areia],
        .5,
      );
      // A trama da palha e a janelinha para enxergar
      for (var y = -9.0; y < 5; y += 2) {
        for (var x = -5.0; x < 7; x += 3) {
          p(x + (y + 9) % 4 * .75, y, Tintas.couro[2]);
          p(x + (y + 9) % 4 * .75 + 1, y, Tintas.couro[2]);
        }
      }
      m(-6.4, -6.6, 6, -7.2, .6, .6, Tintas.couro);
      m(-7.6, 5.8, 7.6, 5.2, .8, .8, Tintas.couro);
      for (final x in const [3.0, 5.0]) {
        p(x, -1, contorno);
        p(x, 0, contorno);
      }
    case Conjunto.raposa:
      forma([(-5.6, -4), (-6, -11), (0, -6)], Tintas.branco, .1);
      p(-4.4, -7.6, Tintas.laca[2]);
      m(-6.4, -2, 0, -3, .8, .8, Tintas.laca);
      bola(1.4, -.8, 5.2, 6.2, Tintas.branco);
      forma([(-1.6, -5), (.4, -12.4), (4.6, -4.6)], Tintas.branco, .5);
      m(.8, -6.6, .8, -8.6, .9, .4, Tintas.laca);
      m(3.6, 1.6, 9, 3.4, 2.7, .9, Tintas.branco);
      p(10, 3, contorno);
      // Olhos puxados e pintura
      for (final (x, y) in const [(2.0, .6), (3.0, 0.0), (4.4, -.8)]) {
        p(x, y, contorno);
        p(x + .4, y - 1.4, Tintas.laca[2]);
      }
      for (final (x, y) in const [
        (.4, 3.0),
        (1.6, 3.6),
        (.8, 5.0),
        (6.0, 4.4),
      ]) {
        p(x, y, Tintas.laca[2]);
      }
      for (final x in const [5.0, 6.0, 7.0]) {
        p(x, 4.6, Tintas.laca[1]);
      }
    case Conjunto.oni:
      // A juba branca desce pelas costas
      m(-3, -6, -8 - vento * .5, 3, 4.6, 4, Tintas.branco);
      m(-8 - vento * .5, 3, -9.6 - vento, 12, 4, 1.4, Tintas.branco);
      m(-3.4, -8, 2, -8.4, 3, 2.2, Tintas.branco);
      m(1, -7, -.6, -12, 1.7, 1.1, Tintas.osso);
      m(-.6, -12, 1.2, -16, 1.1, .4, Tintas.osso);
      bola(1, .4, 5.2, 6, Tintas.sangue);
      m(4.4, -6, 7.6, -10.4, 1.7, 1.2, Tintas.osso);
      m(7.6, -10.4, 7, -14.6, 1.2, .4, Tintas.osso);
      m(5, .6, 7.4, 1.4, 1.7, 1.2, Tintas.sangue);
      m(2, -2.6, 6, -1.4, .9, .9, Tintas.breu);
      p(4, 0, Tintas.raio[2]);
      p(5, 0, Tintas.raio[3]);
      for (var x = 2.0; x < 7; x++) {
        p(x, 4, contorno);
      }
      for (final (x, y) in const [(3.0, 3.0), (3.0, 5.0), (6.0, 3.0)]) {
        p(x, y, Tintas.osso[3]);
      }
    case Conjunto.xogum:
      kabuto(Tintas.breu, Tintas.ouro);
      // A lua dourada na testa, maior de um lado
      t.tira([
        for (final (x, y, r) in const [
          (-3.6, -15.0, .3),
          (-2.6, -11.4, 1.0),
          (.6, -8.4, 1.5),
          (4.6, -7.6, 1.7),
          (8.6, -9.2, 1.5),
          (11.0, -13.0, 1.0),
          (11.2, -18.0, .3),
        ])
          (em(x, y), r * k),
      ], Tintas.ouro);
      // Meia máscara
      if (!noChao) {
        bola(1.6, .4, 5, 6, Tintas.ferro);
        m(0, -3.6, 6, -3, 1.2, 1.2, Tintas.breu);
        m(5, 2, 7, 2.6, 1.6, 1, Tintas.ferro);
        p(4, -1, Tintas.ouro[3]);
        p(5, -1, Tintas.ouro[2]);
        m(2, 4, 6, 4.4, .7, .7, Tintas.ouro);
        kabuto(Tintas.breu, Tintas.ouro, abas: false);
      }
  }
}

/// O que cobre a cabeça na luta, no chão, ao lado do tronco de árvore.
void chapeuNoChao(Tela t, Conjunto c) {
  switch (c) {
    case Conjunto.aco:
      t.membro((32, -10), (37, -8), 1.6, 1, Tintas.vermelho);
      t.elipse((30, -5), 4.8, 5.4, Tintas.aco);
      t.poligono([(25, -5), (30, -5), (30, 0), (26, 0)], Tintas.aco, 0);
      for (var x = 26.0; x < 30; x++) {
        t.ponto(x, -6, contorno);
      }
    case Conjunto.sombra:
      t.membro((27, -2), (35, -2), 2.6, 1.8, Tintas.petroleo);
      t.elipse((30, -4.4), 3.6, 2.6, Tintas.petroleo);
      t.membro((27, -1), (32, -1.4), 1, 1, Tintas.mostarda);
    case Conjunto.cinzento:
      t.membro((30, -3), (32, -11), 4.6, 2.4, Tintas.cinza);
      t.membro((32, -11), (36.4, -13), 2.4, .7, Tintas.cinza);
      t.membro((26.4, -4), (34, -4), 1, 1, Tintas.mostarda);
      t.membro((23, -1), (38, -1), 1.3, 1.3, Tintas.cinza);
    case Conjunto.peles:
      t.membro((26, -4), (22.6, -9), 1.5, .5, Tintas.osso);
      t.membro((34, -4), (37.4, -9), 1.5, .5, Tintas.osso);
      t.elipse((30, -4), 4.8, 4.6, Tintas.aco);
      t.membro((26, -1), (34, -1), 1, 1, Tintas.ouro);
    case Conjunto.bosque:
      t.membro((32, -4), (38, -10), 1.1, .6, Tintas.vermelho);
      t.membro((28, -3.4), (33, -3), 2.8, 2, Tintas.verde);
      t.membro((25, -1), (36, -1), 1, .8, Tintas.verdeEscuro);
    case _:
      // Distância do centro da cabeça até a borda de baixo da peça.
      final base = switch (c) {
        Conjunto.recruta ||
        Conjunto.andarilho ||
        Conjunto.corsario ||
        Conjunto.aprendiz ||
        Conjunto.astrologo ||
        Conjunto.arquimago ||
        Conjunto.guerra ||
        Conjunto.cacador ||
        Conjunto.elfico ||
        Conjunto.ronin => -3.0,
        Conjunto.oni => 11.0,
        _ => 7.0,
      };
      desenharChapeu(t, c, (28, -base - .5), -1, .9, noChao: true);
  }
}

// ---------------------------------------------------------------------- armas

/// Arma na mão [m], apontada para [a]. [forca] é o brilho da magia, de 0 a 2.
///
/// O herói golpeia para o `lado` negativo: é dele que fica o fio de uma arma de
/// um lado só. O positivo é o das costas, virado para o herói.
///
/// Nos golpes que sobem, a arma vem [virada], com o fio para cima.
void desenharArma(
  Tela t,
  Arma arma,
  Ponto m,
  double a, {
  double forca = 0,
  bool virada = false,
}) {
  Ponto em(double d, [double lado = 0]) =>
      anda(anda(m, a, d), a + (virada ? -90 : 90), lado);
  void barra(
    double d0,
    double l0,
    double d1,
    double l1,
    double ra,
    double rb,
    Rampa cor,
  ) => t.membro(em(d0, l0), em(d1, l1), ra, rb, cor);
  // Lâmina inteiriça: (distância da mão, lado, raio) do cabo à ponta.
  void lamina(List<(double, double, double)> eixo, Rampa cor) =>
      t.tira([for (final (d, l, r) in eixo) (em(d, l), r)], cor);
  void forma(List<Ponto> pontos, Rampa cor, double luz) =>
      t.poligono([for (final (d, l) in pontos) em(d, l)], cor, luz);
  void bola(double d, double r, Rampa cor, [double lado = 0]) =>
      t.elipse(em(d, lado), r, r, cor);
  void p(double d, double lado, int cor) {
    final (x, y) = em(d, lado);
    t.ponto(x, y, cor);
  }

  void punho(Rampa guarda, {Rampa cabo = Tintas.couro, double largura = 3.4}) {
    barra(2.5, largura, 2.5, -largura, 1, 1, guarda);
    barra(0, 0, -3, 0, 1, 1.2, cabo);
  }

  // Lâmina que se curva para as costas, com o fio no lado do monstro.
  void katana(double ate, double raio, Rampa cor) => lamina([
    (3, 0, raio),
    (ate * .5, -.6, raio),
    (ate * .82, .2, raio * .95),
    (ate, 2, .4),
  ], cor);

  // Cabo de duas mãos, trançado, com a guarda redonda.
  void cabo(Rampa guarda, Rampa trama, {double largura = 2.5}) {
    barra(1, 0, -7, 0, 1.2, 1.2, trama);
    for (final d in const [-1.0, -3.0, -5.0]) {
      p(d, 0, Tintas.osso[2]);
    }
    barra(2.4, largura, 2.4, -largura, .9, .9, guarda);
  }

  // Lâmina que ondula, em chamas ou como cobra.
  void ondulada(double ate, double raio, double onda, Rampa cor) {
    var antes = (3.0, 0.0);
    const passo = 3.0;
    for (var d = 3 + passo; d <= ate; d += passo) {
      final n = ((d - 3) / passo).round();
      final lado = n.isOdd ? onda : -onda;
      final r = raio * (1 - (d - 3) / (ate - 3) * .65);
      barra(antes.$1, antes.$2, d, lado, r + .3, r, cor);
      antes = (d, lado);
    }
  }

  void raios(double de, double ate) {
    for (var d = de; d < ate; d++) {
      final fase = (d - de).toInt() % 6;
      p(
        d,
        3.4 + const [0.0, 1.0, 2.0, 1.0, 0.0, -1.0][fase],
        Tintas.raio[d.toInt().isEven ? 3 : 2],
      );
      p(
        d,
        -3.4 - const [1.0, 0.0, -1.0, 0.0, 1.0, 2.0][fase],
        Tintas.raio[d.toInt().isEven ? 2 : 1],
      );
    }
  }

  void gotas(Rampa cor, List<double> ds) {
    for (final d in ds) {
      final (x, y) = em(d);
      t.ponto(x, y + 3, cor[2]);
      t.ponto(x, y + 4, cor[1]);
    }
  }

  void haste({double de = -18, double ate = 15, Rampa cor = Tintas.madeira}) =>
      barra(de, 0, ate, 0, 1.1, 1.3, cor);
  // Pedra de magia, que cresce e solta faíscas quando o cajado é usado.
  void joia(double d, Rampa cor, {double raio = 2.7}) {
    bola(d, raio + forca * .9, cor);
    if (forca < 1) return;
    for (var i = 0; i < 8; i++) {
      final (x, y) = anda(em(d), i * 45.0, 5 + forca * (i.isEven ? 2 : 1));
      t.ponto(x, y, cor[i.isEven ? 3 : 1]);
    }
  }

  void folhaDeMachado(double l, Rampa cor, {double tamanho = 1}) {
    final s = tamanho;
    forma(
      [
        (14 - 2.5 * s, l),
        (14 - 5 * s, 6 * l * s),
        (14 - 4 * s, 8.4 * l * s),
        (14, 9.4 * l * s),
        (14 + 4 * s, 8.4 * l * s),
        (14 + 5 * s, 6 * l * s),
        (14 + 2.5 * s, l),
      ],
      cor,
      l > 0 ? .1 : -.5,
    );
    barra(
      14 - 4 * s,
      7.8 * l * s,
      14 + 4 * s,
      7.8 * l * s,
      .8,
      .8,
      cor == Tintas.ferro ? Tintas.lamina : cor,
    );
  }

  switch (arma) {
    // Guerreiro
    case Arma.espada:
      lamina(const [(3, 0, 1.6), (17, 0, 1.5), (21.4, 0, .4)], Tintas.lamina);
      punho(Tintas.ouro);
    case Arma.maca:
      barra(-3, 0, 14, 0, 1, 1.1, Tintas.madeira);
      for (final (d, l) in const [
        (21.0, 0.0), (17.0, 5.0), (17.0, -5.0), (20.0, 3.6), //
        (20.0, -3.6), (13.6, 3.6), (13.6, -3.6),
      ]) {
        barra(17, 0, d, l, 1.4, .5, Tintas.aco);
      }
      bola(17, 3.4, Tintas.ferro);
    case Arma.cimitarra:
      lamina(const [
        (3, 0, 1.4),
        (10, -.6, 1.9),
        (17, .8, 2),
        (21.6, 4.4, .4),
      ], Tintas.lamina);
      barra(8, -2, 16, -1, .5, .6, Tintas.sangue);
      punho(Tintas.ouro, cabo: Tintas.vermelho, largura: 2.8);
      gotas(Tintas.sangue, const [15]);
    case Arma.marteloDeGuerra:
      barra(-3, 0, 17, 0, 1, 1.1, Tintas.couro);
      barra(16, -5.4, 16, 4, 2.9, 2.9, Tintas.aco);
      barra(16, 4, 16, 8, 1.8, .4, Tintas.lamina);
      barra(16, -5.8, 16, -5.8, 3.2, 3.2, Tintas.ferro);
      barra(18, 0, 21, 0, 1.2, .4, Tintas.lamina);
    case Arma.bastarda:
      lamina(const [(3, 0, 2.2), (18, 0, 1.9), (23, 0, .4)], Tintas.lamina);
      barra(4, 0, 15, 0, .7, .5, Tintas.acoEscuro);
      barra(2.4, 4.6, 3.6, 0, 1, 1.1, Tintas.ferro);
      barra(2.4, -4.6, 3.6, 0, 1, 1.1, Tintas.ferro);
      barra(1, 0, -4.4, 0, 1.1, 1.1, Tintas.vinho);
      bola(-5, 1.5, Tintas.ferro);
    case Arma.espadaGlacial:
      forma(
        const [(3, 2), (9, 2.6), (10, 1.6), (17, 2.4), (22, 0), (3, 0)],
        Tintas.gelo,
        .5,
      );
      forma(
        const [(3, 0), (22, 0), (15, -2.6), (14, -1.6), (7, -2.6), (3, -2)],
        Tintas.gelo,
        0,
      );
      punho(Tintas.prata, cabo: Tintas.azul);
      for (final (d, l) in const [(8.0, 5.0), (14.0, -5.0), (19.0, 4.0)]) {
        p(d, l, Tintas.gelo[3]);
      }
    case Arma.espadaFlamejante:
      ondulada(21, 2.6, 1, Tintas.fogo);
      barra(4, 0, 16, 0, .7, .5, Tintas.raio);
      punho(Tintas.lava, cabo: Tintas.breu, largura: 3.8);
      for (final (d, l) in const [(8.0, 4.0), (13.0, -4.6), (18.0, 4.0)]) {
        p(d, l, Tintas.fogo[2]);
        p(d + 1, l, Tintas.fogo[1]);
      }
    case Arma.mataGigantes:
      // Uma chapa de ferro, mais larga que o braço, com o fio lascado
      forma(
        const [(4, 4), (20, 4.4), (23.6, -1), (21, -5), (4, -4.4)],
        Tintas.ferro,
        .1,
      );
      forma(
        const [(4, -2), (22, -2), (23.6, -1), (21, -5.4), (4, -4.8)],
        Tintas.lamina,
        0,
      );
      for (final d in const [9.0, 16.0]) {
        p(d, -4.8, Tintas.ferro[1]);
        p(d + 1, -4.8, Tintas.ferro[1]);
      }
      barra(7, 1.6, 17, 1.6, .6, .6, Tintas.breu);
      barra(3, 4.4, 3, -4.6, 1.2, 1.2, Tintas.ouro);
      barra(1, 0, -5, 0, 1.2, 1.3, Tintas.couro);
      bola(-5.6, 1.5, Tintas.ouro);
    case Arma.laminaDoTrovao:
      lamina(const [(3, 0, 2), (17, 0, 1.7), (22, 0, .4)], Tintas.marinho);
      barra(4, 0, 19, 0, .7, .5, Tintas.raio);
      punho(Tintas.raio, cabo: Tintas.marinho, largura: 4);
      raios(6, 20);
    case Arma.juramento:
      lamina(const [(3, 0, 2.2), (17, 0, 1.9), (23, 0, .4)], Tintas.branco);
      barra(4, 0, 18, 0, .7, .5, Tintas.ouro);
      // As asas da guarda e a fita da promessa, amarrada nela
      for (final l in const [1.0, -1.0]) {
        barra(2.6, 1.4 * l, 4.4, 5 * l, 1.3, .7, Tintas.ouro);
        barra(2, 1.4 * l, 2.4, 4.4 * l, .9, .5, Tintas.ouro);
      }
      barra(0, 0, -3.4, 0, 1.1, 1.2, Tintas.vermelho);
      bola(2.6, 1.7, Tintas.sangue);
      barra(-3.4, 0, -7, 2.4, .9, .7, Tintas.sangue);
      barra(-3.4, 0, -8, -1, .9, .5, Tintas.sangue);
      gotas(Tintas.sangue, const [13, 19]);
    case Arma.devoradora:
      lamina(const [(3, 0, 2.5), (18, 0, 2.2), (23, 0, .4)], Tintas.breu);
      for (final d in const [7.0, 11.0, 15.0]) {
        barra(d, 2, d + 2, 4.4, 1, .3, Tintas.breu);
        barra(d, -2, d + 2, -4.4, 1, .3, Tintas.breu);
      }
      barra(6, 0, 20, 0, .8, .4, Tintas.vazio);
      punho(Tintas.vazio, cabo: Tintas.purpura, largura: 4.4);
      bola(2.6, 1.9, Tintas.sangue);

    // Rogue
    case Arma.adagaEnvenenada:
      lamina(const [(3, 0, 1.7), (9, 0, 1.5), (12.5, 0, .4)], Tintas.veneno);
      barra(2.4, 2.6, 2.4, -2.6, .9, .9, Tintas.ouro);
      barra(0, 0, -2.6, 0, 1, 1.1, Tintas.couro);
      final (x, y) = em(10);
      t.ponto(x, y + 3, Tintas.veneno[2]);
    case Arma.punhal:
      lamina(const [(3, 0, 1.6), (10, 0, 1.4), (13.5, 0, .4)], Tintas.lamina);
      punho(Tintas.ferro, largura: 2.6);
    case Arma.kukri:
      lamina(const [
        (2, 0, 1.3),
        (8, 1.6, 1.7),
        (13, .2, 2.4),
        (17, -3.4, 1.7),
        (19, -6, .4),
      ], Tintas.lamina);
      barra(9.4, -.2, 13, -2, .6, .6, Tintas.sangue);
      barra(13, -2, 17, -5.2, .6, .5, Tintas.sangue);
      barra(1, 0, -3, 0, 1.2, 1.5, Tintas.madeira);
      gotas(Tintas.sangue, const [12]);
    case Arma.florete:
      barra(3, 0, 20, 0, 1, .4, Tintas.lamina);
      barra(1.6, 3, 1.6, -3, 1.2, 1.2, Tintas.ouro);
      barra(1.6, 3, -3, 2.6, .7, .7, Tintas.ouro);
      barra(0, 0, -3, 0, 1, 1.1, Tintas.breu);
    case Arma.krisDaVibora:
      ondulada(15, 2, 1.1, Tintas.veneno);
      punho(Tintas.verdeEscuro, cabo: Tintas.breu, largura: 3);
      bola(-3, 1.4, Tintas.ouro);
      gotas(Tintas.veneno, const [8, 13]);
    case Arma.presaDeGelo:
      forma(
        const [(2, 2), (8, 2.4), (15.5, -1), (8, -1.8), (2, -2)],
        Tintas.gelo,
        .4,
      );
      barra(4, 0, 11, 0, .7, .5, Tintas.gelo);
      punho(Tintas.prata, cabo: Tintas.azul, largura: 2.8);
      p(12, 3, Tintas.gelo[3]);
      p(7, -4, Tintas.gelo[2]);
    case Arma.foiceRubra:
      barra(-4, 0, 7, 0, 1.1, 1.1, Tintas.breu);
      lamina(const [
        (6, 0, 1.2),
        (9.6, 2.6, 1.7),
        (14.4, 2.8, 2),
        (18.4, -.6, 2),
        (19.4, -5.6, 1.6),
        (16.6, -10.4, .4),
      ], Tintas.sangue);
      // O fio, na curva de dentro
      barra(14, 1, 16.6, -1.4, .5, .5, Tintas.lamina);
      barra(16.6, -1.4, 17.6, -5.6, .5, .5, Tintas.lamina);
      barra(17.6, -5.6, 16.2, -9, .5, .4, Tintas.lamina);
    case Arma.viuvaNegra:
      lamina(const [(3, 0, 2.1), (10, 0, 1.8), (17, 0, .4)], Tintas.breu);
      barra(12, 0, 16, 0, .6, .4, Tintas.veneno);
      // A ampulheta vermelha e as pernas da aranha, que fazem a guarda
      forma(const [(5, 1.6), (5, -1.6), (7.4, 0)], Tintas.sangue, .5);
      forma(const [(10, 1.6), (10, -1.6), (7.4, 0)], Tintas.sangue, .2);
      for (final l in const [1.0, -1.0]) {
        barra(2, l, 4.6, 4.4 * l, .8, .6, Tintas.breu);
        barra(4.6, 4.4 * l, 7.4, 4.6 * l, .6, .3, Tintas.breu);
        barra(1.4, l, .6, 4.6 * l, .8, .3, Tintas.breu);
      }
      barra(1, 0, -3, 0, 1.2, 1.5, Tintas.vinho);
      gotas(Tintas.veneno, const [11, 15]);
    case Arma.sussurro:
      lamina(const [(3, 0, 2), (11, 0, 1.7), (16.5, 0, .4)], Tintas.vazio);
      barra(4, -1, 10, -1, .6, .5, Tintas.breu);
      barra(2.4, 0, 5, 4, 1.1, .4, Tintas.breu);
      barra(2.4, 0, 5, -4, 1.1, .4, Tintas.breu);
      barra(1, 0, -3, 0, 1.1, 1.3, Tintas.purpura);
      for (final (d, l) in const [(9.0, 4.0), (13.0, -3.4), (16.0, 3.0)]) {
        p(d, l, Tintas.vazio[3]);
      }

    // Feiticeiro
    case Arma.cajado:
      haste();
      barra(15, 0, 20, 3.4, 1.2, .8, Tintas.madeira);
      barra(15, 0, 20, -3.4, 1.2, .8, Tintas.madeira);
      joia(20, Tintas.cristal);
    case Arma.varinha:
      barra(-4, 0, 5, 0, 1.3, 1.1, Tintas.madeira);
      barra(5, 0, 12, .8, 1.1, .6, Tintas.madeira);
      barra(1, 0, 2, 0, 1.6, 1.6, Tintas.ouro);
      joia(13, Tintas.veneno, raio: 1.7);
    case Arma.cajadoDeFogo:
      haste(cor: Tintas.lava);
      barra(15, 0, 21, 4.4, 1.4, .5, Tintas.lava);
      barra(15, 0, 21, -4.4, 1.4, .5, Tintas.lava);
      barra(19, 0, 25, 1.4, 2, .3, Tintas.fogo);
      barra(19, 1.4, 23, 3.4, 1.4, .3, Tintas.fogo);
      barra(19, -1.4, 23.6, -3, 1.4, .3, Tintas.fogo);
      joia(19, Tintas.fogo);
    case Arma.cajadoDeGelo:
      haste(cor: Tintas.azul);
      for (final (d, l) in const [
        (24.0, 0.0), (21.0, 5.0), (21.0, -5.0), (15.0, 4.4), (15.0, -4.4), //
      ]) {
        barra(18, 0, d, l, 1.6, .4, Tintas.gelo);
      }
      joia(18, Tintas.gelo, raio: 2.4);
    case Arma.cajadoDaSerpente:
      haste(cor: Tintas.breu, ate: 18);
      for (var d = -14.0; d < 14; d += 4) {
        final l = (d ~/ 4).isEven ? 1.6 : -1.6;
        barra(d, -l, d + 4, l, 1, 1, Tintas.verde);
      }
      barra(14, 1.6, 20, -1, 1.3, 1.8, Tintas.verde);
      barra(20, -1, 21, 4.4, 2.2, 1.3, Tintas.verde);
      p(21, 1, Tintas.sangue[3]);
      joia(16, Tintas.veneno, raio: 1.8);
    case Arma.cajadoDaTempestade:
      haste(cor: Tintas.marinho);
      forma(
        const [(14, -1), (19, 5), (19, 1), (25, 3), (20, -4), (20, -1)],
        Tintas.raio,
        .3,
      );
      joia(19, Tintas.raio, raio: 2);
      if (forca >= 1) raios(8, 18);
    case Arma.cetroSolar:
      haste(cor: Tintas.ouro, de: -14);
      for (var i = 0; i < 8; i++) {
        t.membro(
          em(19),
          anda(em(19), a + i * 45, i.isEven ? 7 : 5.6),
          1.3,
          .4,
          Tintas.ouro,
        );
      }
      joia(19, Tintas.fogo, raio: 3.1);
    case Arma.cajadoDoVazio:
      haste(cor: Tintas.breu);
      // Lua crescente em volta da pedra
      for (var i = -5; i < 5; i++) {
        final r = 1.9 - i.abs() * .24;
        t.membro(
          anda(em(20), a + 180 + i * 28, 5.4),
          anda(em(20), a + 180 + (i + 1) * 28, 5.4),
          max(.5, r),
          max(.5, r),
          Tintas.breu,
        );
      }
      joia(20, Tintas.vazio, raio: 2.8);
      p(26, 3, Tintas.vazio[3]);
      p(15, -6, Tintas.vazio[2]);

    // Bárbaro
    case Arma.machado:
      barra(-10, 0, 19, 0, 1.1, 1.1, Tintas.madeira);
      folhaDeMachado(1, Tintas.lamina);
      folhaDeMachado(-1, Tintas.lamina);
      bola(14, 1.8, Tintas.ouro);
    case Arma.clava:
      barra(-10, 0, 6, 0, 1.2, 1.6, Tintas.madeira);
      barra(6, 0, 19, 0, 1.8, 3.8, Tintas.madeira);
      for (final (d, l) in const [
        (10.0, 5.0), (15.0, 6.6), (20.0, 6.0), (10.0, -5.0), //
        (15.0, -6.6), (20.0, -6.0), (24.4, 0.0),
      ]) {
        barra(d > 22 ? 21 : d, l * .5, d, l, 1, .4, Tintas.lamina);
      }
    case Arma.machadoBarbado:
      barra(-10, 0, 20, 0, 1.1, 1.1, Tintas.madeira);
      forma(
        const [(17, -1), (21, -8), (15, -10), (6, -9), (11, -4), (13, -1)],
        Tintas.aco,
        .1,
      );
      barra(20.4, -8.2, 14.6, -9.8, .8, .8, Tintas.lamina);
      barra(14.6, -9.8, 6.6, -9, .8, .7, Tintas.sangue);
      barra(15, 1, 15, 3.4, 1.4, 1, Tintas.ferro);
      gotas(Tintas.sangue, const [10]);
    case Arma.marreta:
      barra(-10, 0, 15, 0, 1.2, 1.2, Tintas.madeira);
      forma(
        const [(10, -8), (20, -8.6), (21.6, -4), (21, 5), (19, 8.6), (10, 8)],
        Tintas.pedra,
        .1,
      );
      forma(const [(17, -8), (20, -8.6), (21, 5), (17, 7)], Tintas.pedra, .6);
      barra(11, -2, 20, -2, .9, .9, Tintas.couro);
      barra(11, 2, 20, 2, .9, .9, Tintas.couro);
    case Arma.montante:
      lamina(const [(3, 0, 2.7), (23, 0, 2.2), (28, 0, .4)], Tintas.lamina);
      barra(5, 0, 21, 0, .6, .5, Tintas.aco);
      barra(5.6, 2.4, 6.6, 5, 1.1, .4, Tintas.lamina);
      barra(5.6, -2.4, 6.6, -5, 1.1, .4, Tintas.lamina);
      barra(2.4, 5.4, 2.4, -5.4, 1.2, 1.2, Tintas.ouro);
      barra(1, 0, -10, 0, 1.1, 1.1, Tintas.vermelho);
      bola(-10.6, 1.8, Tintas.ouro);
    case Arma.machadoDoInverno:
      barra(-10, 0, 20, 0, 1.1, 1.1, Tintas.azul);
      folhaDeMachado(-1, Tintas.gelo, tamanho: 1.1);
      for (final (d, l) in const [(10.0, 5.0), (14.0, 7.6), (18.0, 5.0)]) {
        barra(14, 1, d, l, 1.6, .4, Tintas.gelo);
      }
      barra(18, 0, 24, 0, 1.4, .4, Tintas.gelo);
      p(8, -11, Tintas.gelo[3]);
      p(20, -11.6, Tintas.gelo[2]);
    case Arma.quebraOssos:
      // O cabo é um fêmur, e a lâmina, uma mandíbula com os dentes para fora
      barra(-10, 0, 19, 0, 1.3, 1.4, Tintas.osso);
      bola(-10.6, 1.7, Tintas.osso, 1.2);
      bola(-10.6, 1.7, Tintas.osso, -1.2);
      forma(
        const [(19, -1), (22, -5), (20, -9), (9, -9.6), (7, -6), (12, -1)],
        Tintas.osso,
        .2,
      );
      for (final d in const [9.0, 12.6, 16.2, 19.8]) {
        barra(d, -8.8, d, -12, 1.4, .3, Tintas.branco);
      }
      barra(9, -9.4, 20, -8.8, .6, .6, Tintas.sangue);
      barra(14, 1, 15, 5, 1.6, .5, Tintas.osso);
      barra(11.6, 1.6, 17, -1.6, .8, .8, Tintas.couro);
      gotas(Tintas.sangue, const [11, 17]);
    case Arma.marretaVulcanica:
      barra(-10, 0, 15, 0, 1.2, 1.2, Tintas.breu);
      forma(
        const [
          (9, -8),
          (13, -10),
          (20, -9),
          (22, 0),
          (20, 9),
          (13, 10),
          (9, 8),
        ],
        Tintas.lava,
        0,
      );
      forma(
        const [(16, -9), (20, -9), (22, 0), (20, 9), (17, 6)],
        Tintas.lava,
        .3,
      );
      for (final (d0, l0, d1, l1) in const [
        (11.0, -7.0, 15.0, -3.0),
        (15.0, -3.0, 20.0, -5.0),
        (15.0, -3.0, 14.0, 3.0),
        (14.0, 3.0, 19.0, 6.0),
        (14.0, 3.0, 11.0, 6.0),
      ]) {
        barra(d0, l0, d1, l1, .8, .7, Tintas.fogo);
      }
      for (final (d, l) in const [(24.0, -4.0), (25.0, 3.0), (22.0, 9.0)]) {
        p(d, l, Tintas.fogo[2]);
      }
    case Arma.primeiroRei:
      barra(-10, 0, 21, 0, 1.3, 1.3, Tintas.breu);
      folhaDeMachado(1, Tintas.ouro, tamanho: 1.15);
      folhaDeMachado(-1, Tintas.ouro, tamanho: 1.15);
      // As runas gravadas nas duas folhas
      for (final l in const [6.0, -6.0]) {
        barra(11.4, l, 16.6, l, .5, .5, Tintas.lava);
        p(14, l + 1.6, Tintas.fogo[2]);
        p(14, l - 1.6, Tintas.fogo[2]);
        barra(9.6, l * 1.5, 18.4, l * 1.5, .8, .8, Tintas.osso);
      }
      // A coroa, no alto do cabo
      barra(20, 2.6, 20, -2.6, 1, 1, Tintas.ouro);
      for (final l in const [-2.6, 0.0, 2.6]) {
        barra(20, l, l == 0 ? 25 : 23.6, l * 1.2, .9, .3, Tintas.ouro);
      }
      bola(14, 2, Tintas.sangue);
      for (final d in const [-7.0, -4.0, 4.0]) {
        barra(d, 1.2, d, -1.2, .6, .6, Tintas.ouro);
      }
    case Arma.furiaDoTrovao:
      barra(-10, 0, 14, 0, 1.2, 1.2, Tintas.marinho);
      forma(
        const [(9, -9), (20, -9), (22, -6), (22, 6), (20, 9), (9, 9)],
        Tintas.prata,
        .1,
      );
      forma(
        const [(17, -9), (20, -9), (22, -6), (22, 6), (18, 8)],
        Tintas.prata,
        .6,
      );
      barra(9.6, -6, 21, -6, .8, .8, Tintas.ouro);
      barra(9.6, 6, 21, 6, .8, .8, Tintas.ouro);
      forma(
        const [(11, -1), (15, 3), (15, 1), (20, 2), (16, -3), (16, -1)],
        Tintas.raio,
        .3,
      );
      bola(-11, 1.8, Tintas.raio);
      raios(0, 9);
      p(24, -8, Tintas.raio[3]);
      p(25, 0, Tintas.raio[2]);
      p(24, 8, Tintas.raio[3]);

    // Samurai
    case Arma.katana:
      katana(23, 1.1, Tintas.lamina);
      cabo(Tintas.ouro, Tintas.breu);
    case Arma.bokken:
      katana(21, 1.4, Tintas.madeira);
      barra(3, 0, -7, 0, 1.4, 1.5, Tintas.madeira);
      barra(1, 0, -5, 0, 1.4, 1.4, Tintas.areia);
    case Arma.naginata:
      haste(de: -16, ate: 14, cor: Tintas.laca);
      lamina(const [
        (14, 0, 1.4),
        (20, -1, 1.9),
        (25, .4, 1.6),
        (28.4, 3, .4),
      ], Tintas.lamina);
      barra(14, 2.4, 14, -2.4, 1, 1, Tintas.ouro);
      barra(11.6, 0, 9.4, 0, 1.6, 1.6, Tintas.branco);
    case Arma.uchigatana:
      katana(23, 1.3, Tintas.lamina);
      barra(7, -.8, 18, -.4, .5, .6, Tintas.sangue);
      cabo(Tintas.ferro, Tintas.sangue);
      gotas(Tintas.sangue, const [12, 18]);
    case Arma.tachi:
      katana(24, 1.4, Tintas.prata);
      barra(6, .8, 19, 1.2, .4, .4, Tintas.petroleo);
      cabo(Tintas.prata, Tintas.verdeEscuro, largura: 2.8);
      // O vento que a lâmina deixa
      for (final (d, l) in const [(11.0, -3.6), (17.0, -4.0)]) {
        for (var i = 0; i < 4; i++) {
          p(d + i, l - (i == 3 ? 1 : 0), Tintas.prata[i < 2 ? 2 : 3]);
        }
      }
    case Arma.katanaDaGeada:
      katana(23, 1.5, Tintas.gelo);
      for (final (d, l) in const [(8.0, 2.6), (13.0, 3.2), (18.0, 4.0)]) {
        barra(d - 2, 0, d, l, 1.1, .3, Tintas.gelo);
      }
      cabo(Tintas.prata, Tintas.azul);
      for (final (d, l) in const [(10.0, -4.0), (17.0, -4.6), (22.0, -2.0)]) {
        p(d, l, Tintas.gelo[3]);
      }
    case Arma.nodachiDoDragao:
      katana(27, 1.8, Tintas.breu);
      barra(5, -1, 23, -1, .8, .5, Tintas.fogo);
      cabo(Tintas.ouro, Tintas.laca, largura: 3);
      for (final (d, l) in const [(9.0, -4.0), (15.0, -4.6), (21.0, -3.6)]) {
        p(d, l, Tintas.fogo[2]);
        p(d + 1, l - 1, Tintas.fogo[1]);
      }
    case Arma.odachiDoCorvo:
      katana(26, 1.9, Tintas.acoEscuro);
      barra(5, -1.4, 22, -1, .5, .5, Tintas.sangue);
      cabo(Tintas.breu, Tintas.breu, largura: 3);
      // As penas presas no cabo
      for (final (d, l) in const [(-9.0, 3.6), (-10.6, 1.0), (-9.6, -1.8)]) {
        barra(-6.4, 0, d, l, 1.2, .4, Tintas.breu);
      }
      p(-6, 0, Tintas.sangue[2]);
      gotas(Tintas.sangue, const [14, 21]);
    case Arma.muramasa:
      katana(24, 1.6, Tintas.breu);
      barra(4, -.6, 20, -.4, .6, .5, Tintas.vazio);
      cabo(Tintas.osso, Tintas.purpura);
      bola(2.6, 1.3, Tintas.sangue);
      for (final (d, l) in const [(8.0, -3.6), (14.0, 3.6), (20.0, -3.0)]) {
        p(d, l, Tintas.vazio[3]);
        p(d + 1, l, Tintas.vazio[1]);
      }
    case Arma.cerejeira:
      katana(25, 1.5, Tintas.flor);
      barra(5, .4, 18, .6, .4, .4, Tintas.branco);
      cabo(Tintas.ouro, Tintas.branco, largura: 2.8);
      // A flor na guarda e as pétalas soltas
      for (var i = 0; i < 5; i++) {
        t.elipse(anda(em(2.6), i * 72.0, 1.7), 1.2, 1.2, Tintas.flor);
      }
      p(2.6, 0, Tintas.ouro[3]);
      for (final (d, l) in const [(10.0, 4.0), (16.0, -4.0), (22.0, 5.0)]) {
        p(d, l, Tintas.flor[2]);
        p(d + 1, l, Tintas.flor[1]);
      }

    // Do Carcereiro
    case Arma.chaveMestra:
      // A argola, a haste e os dentes, que são o fio
      for (var i = 0; i < 8; i++) {
        t.membro(
          anda(em(-5.4), i * 45.0, 2.8),
          anda(em(-5.4), i * 45.0 + 45, 2.8),
          .9,
          .9,
          Tintas.ouro,
        );
      }
      barra(-2.4, 0, 22, 0, 1.4, 1.5, Tintas.ferro);
      barra(2.4, 2.8, 2.4, -2.8, 1.1, 1.1, Tintas.ouro);
      for (final (d, l) in const [(14.0, 5.0), (18.0, 6.6), (22.0, 5.4)]) {
        barra(d, 0, d, -l, 1.4, 1.2, Tintas.ferro);
        p(d, -l, Tintas.elo[3]);
      }
      barra(6, 0, 12, 0, .5, .5, Tintas.elo);
    case Arma.gazua:
      lamina(const [
        (2, 0, 1.2),
        (10, 1, 1.2),
        (14, .2, 1.2),
        (16.4, -3, 1),
        (16.6, -5.6, .5),
      ], Tintas.aco);
      // O dente, do mesmo lado do gancho: é o lado que acerta
      barra(7, -.4, 7, -3.4, .9, .5, Tintas.aco);
      barra(1, 0, -3, 0, 1.2, 1.4, Tintas.ferro);
      barra(1.6, 2, 1.6, -2, .9, .9, Tintas.ouro);
      p(16, -4, Tintas.elo[3]);
      p(15, -1, Tintas.elo[2]);
    case Arma.lanternaDaCela:
      haste(cor: Tintas.ferro, ate: 13);
      // O teto, as grades e o fundo da lanterna, com o fogo azul dentro
      joia(19, Tintas.elo, raio: 2.6);
      for (final l in const [-3.6, 3.6]) {
        barra(15, l, 23, l, .7, .7, Tintas.ferro);
      }
      barra(15, 3.8, 15, -3.8, 1, 1, Tintas.ferro);
      barra(23, 3.4, 23, -3.4, 1.1, 1.1, Tintas.ferro);
      barra(23, 0, 25.6, 0, 1.2, .5, Tintas.ouro);
    case Arma.bolaDeFerro:
      barra(-10, 0, 12, 0, 1.2, 1.2, Tintas.madeira);
      barra(11, 1.8, 11, -1.8, 1, 1, Tintas.ouro);
      for (final d in const [12.6, 14.6]) {
        p(d, 0, Tintas.elo[3]);
        p(d + 1, 1, Tintas.elo[2]);
        p(d + 1, -1, Tintas.elo[2]);
      }
      for (final (d, l) in const [
        (27.0, 0.0), (20.0, 7.4), (20.0, -7.4), (25.2, 5.2), //
        (25.2, -5.2),
      ]) {
        barra(20, 0, d, l, 1.6, .4, Tintas.aco);
      }
      bola(20, 5.2, Tintas.ferro);
      p(21, 2, Tintas.elo[2]);
      p(22, 1, Tintas.elo[3]);
    case Arma.rompeGrades:
      // Uma barra da cela, limada até virar lâmina
      katana(24, 1.7, Tintas.ferro);
      barra(5, -1.2, 22, -.6, .5, .4, Tintas.elo);
      for (final d in const [9.0, 14.0, 19.0]) {
        barra(d, -.8, d + 1, -3, .8, .4, Tintas.ferro);
      }
      cabo(Tintas.aco, Tintas.breu, largura: 2.8);
      // O elo que sobrou, preso no cabo
      for (final (d, l) in const [(-8.0, 1.0), (-9.0, 2.0), (-10.0, 1.0)]) {
        p(d, l, Tintas.elo[2]);
      }

    // Os arcos têm um desenho próprio
    case _:
      desenharArco(t, arma, m, a, null);
  }
}

/// Arco na mão [m], apontado para [a]. A corda vai até [puxada], se houver.
void desenharArco(Tela t, Arma arma, Ponto m, double a, Ponto? puxada) {
  final (cor, corda, meio) = switch (arma) {
    Arma.arcoLongo => (Tintas.areia, Tintas.osso, 15.0),
    Arma.arcoRecurvo => (Tintas.vermelho, Tintas.osso, 13.0),
    Arma.arcoDeEspinhos => (Tintas.vinho, Tintas.sangue, 14.0),
    Arma.arcoDaVibora => (Tintas.verde, Tintas.veneno, 14.0),
    Arma.arcoDoInverno => (Tintas.gelo, Tintas.gelo, 14.0),
    Arma.arcoDeMarfim => (Tintas.osso, Tintas.sangue, 14.0),
    Arma.arcoDaFenix => (Tintas.ouro, Tintas.fogo, 14.0),
    Arma.olhoDaAguia => (Tintas.marrom, Tintas.branco, 15.0),
    Arma.arcoDaTempestade => (Tintas.marinho, Tintas.raio, 15.0),
    Arma.arcoDosGrilhoes => (Tintas.ferro, Tintas.elo, 14.0),
    _ => (Tintas.madeira, Tintas.osso, 14.0),
  };
  final curva = arma == Arma.arcoLongo ? 4.0 : 5.0;
  // [d] corre pelo arco, da ponta de cima à de baixo, e [f], para a frente.
  Ponto em(double d, [double f = 0]) =>
      anda(anda(m, a + 90, d), a, 1 - curva * (d / meio) * (d / meio) + f);
  final (x0, y0) = em(-meio);
  final (x1, y1) = em(meio);
  final centro = puxada ?? ((x0 + x1) / 2, (y0 + y1) / 2);
  for (final (x, y) in [(x0, y0), (x1, y1)]) {
    for (var i = 0; i <= 16; i++) {
      t.ponto(
        x + (centro.$1 - x) * i / 16,
        y + (centro.$2 - y) * i / 16,
        corda[2],
      );
    }
  }
  for (final l in const [-1.0, 1.0]) {
    switch (arma) {
      case Arma.arcoRecurvo:
        t.membro(em(l * meio), em(l * (meio + 2), 4.4), 1.1, .6, Tintas.ouro);
      case Arma.arcoDeEspinhos:
        for (final d in const [4.0, 8.0, 12.0]) {
          t.membro(em(l * d), em(l * (d + 1), 4), 1, .3, Tintas.vinho);
        }
      case Arma.arcoDaVibora:
        t.membro(em(l * meio), em(l * (meio + 1.6), 3.4), 1.7, 1, Tintas.verde);
        final (x, y) = em(l * (meio + 1), 2);
        t.ponto(x, y, Tintas.sangue[3]);
      case Arma.arcoDoInverno:
        for (final d in const [6.0, 11.0]) {
          t.membro(em(l * d), em(l * (d + 2.6), 4.6), 1.4, .3, Tintas.gelo);
        }
      case Arma.arcoDeMarfim:
        // Duas presas nas pontas, com fitas vermelhas
        t.membro(em(l * meio), em(l * (meio + 3), 5), 1.7, .4, Tintas.branco);
        for (final d in const [5.0, 6.4, 10.0]) {
          t.membro(em(l * d, -1), em(l * d, 1.4), .7, .7, Tintas.sangue);
        }
      case Arma.olhoDaAguia:
        // As asas abertas, com as pontas de ouro
        for (final (d, f) in const [(4.0, 3.4), (8.0, 5.0), (12.0, 6.0)]) {
          t.membro(em(l * d), em(l * (d + 3), f), 1.7, .5, Tintas.branco);
        }
        t.membro(em(l * meio), em(l * (meio + 2), 4), 1.5, .4, Tintas.ouro);
      case Arma.arcoDaFenix:
        for (final (d, f) in const [(5.0, 4.0), (9.0, 6.0), (13.0, 6.6)]) {
          t.membro(em(l * d), em(l * (d + 2), f), 1.6, .3, Tintas.fogo);
        }
      case Arma.arcoDaTempestade:
        for (final (d, f) in const [(6.0, 3.6), (12.0, 5.0)]) {
          t.membro(em(l * d), em(l * (d + 3), f), 1.2, .3, Tintas.raio);
        }
      case Arma.arcoDosGrilhoes:
        // As duas algemas abertas nas pontas, e os elos no corpo
        for (final f in const [-2.4, 2.4]) {
          t.membro(
            em(l * meio, f * .4),
            em(l * (meio + 2.4), f),
            1,
            .8,
            Tintas.aco,
          );
        }
        for (final d in const [5.0, 9.0]) {
          t.membro(em(l * d, 1.6), em(l * (d + 1.4), 2.6), .9, .7, Tintas.elo);
        }
      case _:
        break;
    }
  }
  for (var d = -meio; d < meio; d += meio * 2 / 7) {
    final ate = d + meio * 2 / 7;
    double r(double d) => 1.5 - d.abs() / meio * .6;
    t.membro(em(d), em(ate), r(d), r(ate), cor);
  }
  t.membro(em(-1.6), em(1.6), 1.7, 1.7, Tintas.couro);
  if (arma.raridade == Raridade.lendario || arma == Arma.arcoDaFenix) {
    t.elipse(em(0, 1), 1.8, 1.8, brilhoDaArma(arma));
  }
  if (puxada != null) desenharFlecha(t, arma, puxada, anda(m, a, 6));
}

void desenharFlecha(Tela t, Arma arma, Ponto de, Ponto ate) {
  final cor = brilhoDaArma(arma);
  t.membro(de, ate, .7, .7, Tintas.osso);
  final (x, y) = ate;
  t.membro((x, y), (x + 2.4, y), arma.condicao == null ? 1.5 : 1.9, .5, cor);
  t.membro(
    de,
    (de.$1 + 2.6, de.$2),
    1.3,
    1,
    arma.condicao == null ? Tintas.vermelho : cor,
  );
}
