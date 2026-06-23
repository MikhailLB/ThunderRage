import 'package:flutter/material.dart';

import '../core/assets.dart';
import '../core/theme.dart';

/// The six match-3 tile types. Each one maps to a battle resource so that
/// matching gems directly drives the fight against the god.
enum GemType {
  sword, // наносит урон богу
  orb, // магический урон (игнорирует броню бога)
  ruby, // восстанавливает здоровье героя
  shield, // даёт щит, поглощающий следующую атаку
  emerald, // повышает броню (постоянное снижение урона)
  diamond, // копит энергию для удара молнии
}

extension GemTypeData on GemType {
  String get asset {
    switch (this) {
      case GemType.sword:
        return A.gemSword;
      case GemType.orb:
        return A.gemOrb;
      case GemType.ruby:
        return A.gemRuby;
      case GemType.shield:
        return A.gemShield;
      case GemType.emerald:
        return A.gemEmerald;
      case GemType.diamond:
        return A.gemDiamond;
    }
  }

  Color get glow {
    switch (this) {
      case GemType.sword:
        return AppColors.gold;
      case GemType.orb:
        return AppColors.magic;
      case GemType.ruby:
        return AppColors.health;
      case GemType.shield:
        return AppColors.goldDark;
      case GemType.emerald:
        return AppColors.emerald;
      case GemType.diamond:
        return AppColors.thunder;
    }
  }

  String get label {
    switch (this) {
      case GemType.sword:
        return 'Damage';
      case GemType.orb:
        return 'Magic';
      case GemType.ruby:
        return 'Health';
      case GemType.shield:
        return 'Shield';
      case GemType.emerald:
        return 'Armor';
      case GemType.diamond:
        return 'Energy';
    }
  }
}

/// A single tile on the board with a stable identity, so the UI can animate
/// the same gem as it falls and shifts between rows.
class Gem {
  Gem(this.id, this.type);

  final int id;
  GemType type;

  /// Transient flag used by the board to play the "destroyed" animation
  /// before the gem is actually removed from the grid.
  bool clearing = false;
}
