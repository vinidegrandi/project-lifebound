/// O golpe especial de cada arma: o nome e a força. Só Dart, sem Flutter.
///
/// As regras de quando ele sai estão em luta.dart, e a cena de cada um, em
/// especiais.dart.
library;

import 'equipamento.dart';

/// Quantas vezes o dano comum o especial tira.
double forcaDoEspecial(Arma a) =>
    const [1.5, 1.75, 2.0, 2.5, 3.0][a.raridade.index] +
    // Sem condição, o especial é só pancada: bate um pouco mais.
    (a.condicao == null ? .25 : 0);

String nomeDoEspecial(Arma a) => switch (a) {
  // Guerreiro
  Arma.espada => 'Lua Crescente',
  Arma.maca => 'Quebra-Elmo',
  Arma.cimitarra => 'Dança do Deserto',
  Arma.marteloDeGuerra => 'Abalo',
  Arma.bastarda => 'Guarda Quebrada',
  Arma.espadaGlacial => 'Inverno Súbito',
  Arma.espadaFlamejante => 'Corte em Brasa',
  Arma.mataGigantes => 'Queda do Titã',
  Arma.laminaDoTrovao => 'Juízo do Trovão',
  Arma.juramento => 'Promessa Cumprida',
  Arma.devoradora => 'Banquete de Almas',
  // Rogue
  Arma.adagaEnvenenada => 'Beijo Venenoso',
  Arma.punhal => 'Pelas Costas',
  Arma.kukri => 'Marca do Caçador',
  Arma.florete => 'Estocada Perfeita',
  Arma.krisDaVibora => 'Bote da Víbora',
  Arma.presaDeGelo => 'Mordida do Inverno',
  Arma.foiceRubra => 'Colheita Rubra',
  Arma.viuvaNegra => 'Teia da Viúva',
  Arma.sussurro => 'Mil Sussurros',
  // Feiticeiro
  Arma.cajado => 'Estilhaço Arcano',
  Arma.varinha => 'Faísca Travessa',
  Arma.cajadoDeFogo => 'Bola de Fogo',
  Arma.cajadoDeGelo => 'Lanças de Gelo',
  Arma.cajadoDaSerpente => 'Abraço da Serpente',
  Arma.cajadoDaTempestade => 'Chamado da Tempestade',
  Arma.cetroSolar => 'Sol do Meio-Dia',
  Arma.cajadoDoVazio => 'Fim da Luz',
  // Bárbaro
  Arma.machado => 'Giro do Norte',
  Arma.clava => 'Pancada Bruta',
  Arma.machadoBarbado => 'Talho Fundo',
  Arma.marreta => 'Racha-Chão',
  Arma.montante => 'Fúria do Clã',
  Arma.machadoDoInverno => 'Avalanche',
  Arma.quebraOssos => 'Fome de Lobo',
  Arma.marretaVulcanica => 'Erupção',
  Arma.primeiroRei => 'Terra Partida',
  Arma.furiaDoTrovao => 'Martelo dos Céus',
  // Arqueiro
  Arma.arco => 'Tiro Certeiro',
  Arma.arcoLongo => 'Flecha Perfurante',
  Arma.arcoDeEspinhos => 'Chuva de Espinhos',
  Arma.arcoRecurvo => 'Rajada',
  Arma.arcoDaVibora => 'Ninho de Víboras',
  Arma.arcoDoInverno => 'Nevasca',
  Arma.arcoDeMarfim => 'Caçada Final',
  Arma.arcoDaFenix => 'Voo da Fênix',
  Arma.olhoDaAguia => 'Mergulho da Águia',
  Arma.arcoDaTempestade => 'Céu Partido',
  // Samurai
  Arma.katana => 'Saque Veloz',
  Arma.bokken => 'Lição do Mestre',
  Arma.naginata => 'Moinho de Vento',
  Arma.uchigatana => 'Lírio Vermelho',
  Arma.tachi => 'Corte do Vento',
  Arma.katanaDaGeada => 'Primeira Neve',
  Arma.nodachiDoDragao => 'Dragão Ascendente',
  Arma.odachiDoCorvo => 'Revoada',
  Arma.muramasa => 'Cem Demônios',
  Arma.cerejeira => 'Última Primavera',
  // Do Carcereiro
  Arma.chaveMestra => 'Trancafiar',
  Arma.gazua => 'Arrombamento',
  Arma.lanternaDaCela => 'Luz da Masmorra',
  Arma.bolaDeFerro => 'Pena Perpétua',
  Arma.arcoDosGrilhoes => 'Mil Elos',
  Arma.rompeGrades => 'Grande Fuga',
};
