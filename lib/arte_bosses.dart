/// Os quadros da folha de cada boss, na ordem de tool/arte_bosses.py, e as
/// medidas de cada desenho.
library;

import 'dart:ui';

import 'package:flame/components.dart' show Vector2;

import 'boss.dart';
import 'lutador.dart';
import 'som.dart';

/// As partes do golpe pesado, além das [Pose]s comuns. Cada boss usa algumas.
enum PoseDoBoss {
  ruge,
  prepara,
  agacha,
  salta,
  cai,
  morde1,
  morde2,
  morde3,
  sopra,
  recua,
  lanca,
  levanta,
}

final quadroDoBoss = Vector2(304, 212);
const peDoBoss = Offset(160, 206);
const colunasDoBoss = 6;

/// O que a cena precisa saber do desenho de um boss. As medidas são em pixels
/// da arte.
class ArteDoBoss {
  const ArteDoBoss({
    required this.poses,
    required this.altura,
    required this.frente,
    required this.alcance,
    required this.voz,
    required this.tom,
    this.vista = 268,
    this.larguraDoGelo = 78,
    this.larguraDaSombra = 150,
  });

  final Map<Enum, Quadros> poses;

  /// Dos pés até o alto da cabeça.
  final double altura;

  /// Do pé até onde os golpes do herói acertam.
  final double frente;

  /// Do pé do boss ao herói, quando o golpe comum acerta.
  final double alcance;

  /// O que se ouve quando ele ruge.
  final Efeito voz;
  final double tom;

  /// Quanto do cenário precisa caber na tela, para o boss caber junto.
  final double vista;
  final double larguraDoGelo, larguraDaSombra;

  /// O último quadro da queda, quando o corpo já está se desfazendo.
  int get ultimoQuadro => poses[Pose.caindo]!.ate;
}

const artesDosBosses = {
  Boss.preguica: ArteDoBoss(
    altura: 112,
    frente: 32,
    alcance: 128,
    voz: Efeito.rugido,
    tom: .55,
    vista: 234,
    poses: {
      Pose.parado: (de: 0, ate: 5, tempo: .24, repete: true),
      Pose.correndo: (de: 6, ate: 11, tempo: .11, repete: true),
      Pose.atacando: (de: 12, ate: 17, tempo: .12, repete: false),
      Pose.ferido: (de: 18, ate: 19, tempo: .12, repete: false),
      PoseDoBoss.ruge: (de: 20, ate: 21, tempo: .3, repete: false),
      PoseDoBoss.prepara: (de: 20, ate: 21, tempo: .3, repete: false),
      PoseDoBoss.agacha: (de: 22, ate: 22, tempo: .1, repete: false),
      PoseDoBoss.salta: (de: 23, ate: 23, tempo: .1, repete: false),
      PoseDoBoss.cai: (de: 24, ate: 25, tempo: .3, repete: false),
      PoseDoBoss.levanta: (de: 25, ate: 26, tempo: .16, repete: false),
      Pose.caindo: (de: 27, ate: 32, tempo: .2, repete: false),
    },
  ),
  Boss.hidra: ArteDoBoss(
    altura: 190,
    frente: 30,
    alcance: 130,
    voz: Efeito.rugido,
    tom: .85,
    larguraDoGelo: 84,
    larguraDaSombra: 190,
    poses: {
      Pose.parado: (de: 0, ate: 5, tempo: .22, repete: true),
      Pose.atacando: (de: 6, ate: 11, tempo: .11, repete: false),
      Pose.ferido: (de: 12, ate: 13, tempo: .12, repete: false),
      PoseDoBoss.prepara: (de: 14, ate: 15, tempo: .16, repete: true),
      PoseDoBoss.ruge: (de: 16, ate: 17, tempo: .1, repete: true),
      PoseDoBoss.morde1: (de: 18, ate: 19, tempo: .08, repete: false),
      PoseDoBoss.morde2: (de: 20, ate: 21, tempo: .08, repete: false),
      PoseDoBoss.morde3: (de: 22, ate: 23, tempo: .08, repete: false),
      PoseDoBoss.levanta: (de: 24, ate: 25, tempo: .16, repete: false),
      Pose.caindo: (de: 26, ate: 31, tempo: .2, repete: false),
    },
  ),
  Boss.dragao: ArteDoBoss(
    altura: 164,
    frente: 22,
    alcance: 128,
    voz: Efeito.rugido,
    tom: .42,
    larguraDoGelo: 84,
    larguraDaSombra: 180,
    poses: {
      Pose.parado: (de: 0, ate: 5, tempo: .26, repete: true),
      Pose.atacando: (de: 6, ate: 11, tempo: .12, repete: false),
      Pose.ferido: (de: 12, ate: 13, tempo: .12, repete: false),
      PoseDoBoss.ruge: (de: 12, ate: 12, tempo: .6, repete: false),
      PoseDoBoss.prepara: (de: 14, ate: 16, tempo: .3, repete: false),
      PoseDoBoss.lanca: (de: 17, ate: 17, tempo: .1, repete: false),
      PoseDoBoss.sopra: (de: 18, ate: 21, tempo: .08, repete: true),
      PoseDoBoss.levanta: (de: 22, ate: 23, tempo: .2, repete: false),
      Pose.caindo: (de: 24, ate: 29, tempo: .2, repete: false),
    },
  ),
  Boss.relogio: ArteDoBoss(
    altura: 192,
    frente: 16,
    alcance: 118,
    voz: Efeito.sino,
    tom: .5,
    larguraDoGelo: 52,
    larguraDaSombra: 110,
    poses: {
      Pose.parado: (de: 0, ate: 5, tempo: .25, repete: true),
      Pose.atacando: (de: 6, ate: 11, tempo: .12, repete: false),
      Pose.ferido: (de: 12, ate: 13, tempo: .12, repete: false),
      PoseDoBoss.ruge: (de: 14, ate: 17, tempo: .16, repete: false),
      PoseDoBoss.prepara: (de: 14, ate: 19, tempo: .24, repete: false),
      PoseDoBoss.recua: (de: 20, ate: 20, tempo: .2, repete: false),
      PoseDoBoss.lanca: (de: 21, ate: 22, tempo: .07, repete: false),
      PoseDoBoss.levanta: (de: 23, ate: 25, tempo: .14, repete: false),
      Pose.caindo: (de: 26, ate: 31, tempo: .2, repete: false),
    },
  ),
};
