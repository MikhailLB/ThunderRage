import 'package:flutter/material.dart';

import '../core/assets.dart';
import '../core/theme.dart';

/// The signature ability of each god, applied on the god's turn.
enum GodPower {
  /// Zeus: chance to strike twice (chain lightning).
  thunder,

  /// Ares: ignites the hero — damage at the start of each following turn.
  inferno,

  /// Hades: curse — hero healing is halved.
  curse,
}

class God {
  const God({
    required this.id,
    required this.name,
    required this.title,
    required this.portrait,
    required this.locationAsset,
    required this.locationName,
    required this.maxHp,
    required this.attack,
    required this.power,
    required this.powerName,
    required this.powerDescription,
    required this.accent,
  });

  final String id;
  final String name;
  final String title;
  final String portrait;
  final String locationAsset;
  final String locationName;
  final int maxHp;
  final int attack;
  final GodPower power;
  final String powerName;
  final String powerDescription;
  final Color accent;
}

/// The campaign: three gods across three locations, increasing in difficulty.
const List<God> kCampaign = [
  God(
    id: 'ares',
    name: 'Ares',
    title: 'God of War',
    portrait: A.godAres,
    locationAsset: A.locationHell,
    locationName: 'Fields of Discord',
    maxHp: 140,
    attack: 11,
    power: GodPower.inferno,
    powerName: 'War Flame',
    powerDescription: 'Ignites the hero: deals damage at the start of each turn.',
    accent: Color(0xFFFF6B3D),
  ),
  God(
    id: 'hades',
    name: 'Hades',
    title: 'Lord of the Dead',
    portrait: A.godHades,
    locationAsset: A.locationUnderworld,
    locationName: 'The Underworld',
    maxHp: 190,
    attack: 14,
    power: GodPower.curse,
    powerName: 'Shadow Curse',
    powerDescription: 'Weakens hero healing by half.',
    accent: Color(0xFF9B59B6),
  ),
  God(
    id: 'zeus',
    name: 'Zeus',
    title: 'The Thunderer',
    portrait: A.godZeus,
    locationAsset: A.locationOlympus,
    locationName: 'Mount Olympus',
    maxHp: 250,
    attack: 17,
    power: GodPower.thunder,
    powerName: 'Chain Lightning',
    powerDescription: 'May strike twice in a single turn.',
    accent: AppColors.thunder,
  ),
];
