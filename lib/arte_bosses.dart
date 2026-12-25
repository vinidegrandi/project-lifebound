/// Os quadros da folha de cada boss, na ordem de tool/arte_bosses.py.
library;

import 'dart:ui';

import 'package:flame/components.dart' show Vector2;

import 'lutador.dart';

/// As partes do golpe pesado, além das [Pose]s comuns.
enum PoseDoBoss { prepara, agacha, salta, cai, levanta }

final quadroDoBoss = Vector2(304, 212);
const peDoBoss = Offset(160, 206);
const colunasDoBoss = 6;

/// O último quadro da queda, quando o corpo já está se desfazendo.
const ultimoQuadroDoBoss = 32;

const posesDoBoss = <Enum, Quadros>{
  Pose.parado: (de: 0, ate: 5, tempo: .24, repete: true),
  Pose.correndo: (de: 6, ate: 11, tempo: .11, repete: true),
  Pose.atacando: (de: 12, ate: 17, tempo: .12, repete: false),
  Pose.ferido: (de: 18, ate: 19, tempo: .12, repete: false),
  PoseDoBoss.prepara: (de: 20, ate: 21, tempo: .3, repete: false),
  PoseDoBoss.agacha: (de: 22, ate: 22, tempo: .1, repete: false),
  PoseDoBoss.salta: (de: 23, ate: 23, tempo: .1, repete: false),
  PoseDoBoss.cai: (de: 24, ate: 25, tempo: .3, repete: false),
  PoseDoBoss.levanta: (de: 25, ate: 26, tempo: .16, repete: false),
  Pose.caindo: (de: 27, ate: 32, tempo: .2, repete: false),
};
