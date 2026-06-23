import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/board.dart';
import '../models/gem.dart';
import '../models/god.dart';

enum BattlePhase { ready, busy, won, lost }

/// A short combat-log entry shown as floating feedback above the board.
class CombatEvent {
  CombatEvent(this.text, this.color);
  final String text;
  final int color; // ARGB value, kept primitive to avoid UI imports here.
}

/// Tuning knobs for the match-3 battle economy.
class _Tune {
  static const heroMaxHp = 100;
  static const shieldCap = 80;
  static const armorCap = 15;
  static const energyMax = 100;

  static const swordDamage = 3;
  static const orbDamage = 5;
  static const rubyHeal = 4;
  static const shieldGain = 4;
  static const emeraldArmor = 1;
  static const diamondEnergy = 7;

  static const specialDamage = 35;
}

class BattleController extends ChangeNotifier {
  BattleController(this.god) {
    board = Board(rows: 8, cols: 7);
    heroHp = _Tune.heroMaxHp;
    godHp = god.maxHp;
  }

  final God god;
  late final Board board;
  final _rng = Random();

  // Hero state.
  int heroHp = 0;
  int shield = 0;
  int armor = 0;
  int energy = 0;

  // God / enemy state.
  int godHp = 0;
  int _burnPerTurn = 0; // Ares
  bool _zeusEnraged = false;

  BattlePhase phase = BattlePhase.ready;
  int turn = 1;

  /// Pair currently selected by the player (first tap).
  Pos? selected;

  final List<CombatEvent> events = [];

  int get heroMaxHp => _Tune.heroMaxHp;
  int get energyMax => _Tune.energyMax;
  double get heroHpFraction => (heroHp / heroMaxHp).clamp(0, 1);
  double get godHpFraction => (godHp / god.maxHp).clamp(0, 1);
  double get energyFraction => (energy / energyMax).clamp(0, 1);
  bool get isBusy => phase == BattlePhase.busy;

  void _log(String text, int color) {
    events.insert(0, CombatEvent(text, color));
    if (events.length > 6) events.removeLast();
  }

  /// Handles a tap on a gem. First tap selects, second adjacent tap attempts a
  /// swap. Tapping the same gem deselects it.
  Future<void> onTap(Pos p) async {
    if (phase != BattlePhase.ready) return;
    final current = selected;
    if (current == null) {
      selected = p;
      notifyListeners();
      return;
    }
    if (current == p) {
      selected = null;
      notifyListeners();
      return;
    }
    if (!current.isAdjacent(p)) {
      selected = p; // re-select the new gem
      notifyListeners();
      return;
    }
    selected = null;
    await _attemptSwap(current, p);
  }

  Future<void> _attemptSwap(Pos a, Pos b) async {
    phase = BattlePhase.busy;
    notifyListeners();

    if (!board.swapCreatesMatch(a, b)) {
      // Invalid: do a quick visual swap-and-return.
      board.swap(a, b);
      notifyListeners();
      await Future<void>.delayed(const Duration(milliseconds: 220));
      board.swap(a, b);
      notifyListeners();
      await Future<void>.delayed(const Duration(milliseconds: 160));
      phase = BattlePhase.ready;
      notifyListeners();
      return;
    }

    board.swap(a, b);
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 220));

    await _resolveCascades();

    if (godHp <= 0) {
      godHp = 0;
      phase = BattlePhase.won;
      notifyListeners();
      return;
    }

    await _enemyTurn();

    if (heroHp <= 0) {
      heroHp = 0;
      phase = BattlePhase.lost;
      notifyListeners();
      return;
    }

    if (!board.hasAvailableMove()) {
      board.reshuffle();
      _log('Board shuffled', 0xFFB7BEE0);
      notifyListeners();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }

    turn++;
    phase = BattlePhase.ready;
    notifyListeners();
  }

  Future<void> _resolveCascades() async {
    var cascade = 0;
    final tally = <GemType, int>{};

    while (true) {
      final matches = board.findMatches();
      if (matches.isEmpty) break;
      cascade++;

      for (final g in matches) {
        tally[g.type] = (tally[g.type] ?? 0) + 1;
        g.clearing = true;
      }
      notifyListeners();
      await Future<void>.delayed(const Duration(milliseconds: 230));

      board.removeGems(matches);
      notifyListeners();
      await Future<void>.delayed(const Duration(milliseconds: 60));

      board.applyGravity();
      notifyListeners();
      await Future<void>.delayed(const Duration(milliseconds: 200));

      board.refill();
      notifyListeners();
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }

    _applyTally(tally, cascade);
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }

  void _applyTally(Map<GemType, int> tally, int cascade) {
    if (tally.isEmpty) return;
    final mult = 1 + 0.5 * (cascade - 1); // cascades amplify offense

    final swords = tally[GemType.sword] ?? 0;
    final orbs = tally[GemType.orb] ?? 0;
    final rubies = tally[GemType.ruby] ?? 0;
    final shields = tally[GemType.shield] ?? 0;
    final emeralds = tally[GemType.emerald] ?? 0;
    final diamonds = tally[GemType.diamond] ?? 0;

    var physical = (swords * _Tune.swordDamage * mult).round();
    final magic = (orbs * _Tune.orbDamage * mult).round();

    if (physical > 0 || magic > 0) {
      final total = physical + magic;
      godHp -= total;
      _log('-$total to god', 0xFFF4C95D);
    }

    if (rubies > 0) {
      final raw = rubies * _Tune.rubyHeal;
      final healed = god.power == GodPower.curse ? (raw / 2).round() : raw;
      heroHp = min(heroMaxHp, heroHp + healed);
      if (healed > 0) _log('+$healed HP', 0xFFFF5470);
    }

    if (shields > 0) {
      shield = min(_Tune.shieldCap, shield + shields * _Tune.shieldGain);
      _log('+shield', 0xFFB8860B);
    }

    if (emeralds > 0) {
      armor = min(_Tune.armorCap, armor + emeralds * _Tune.emeraldArmor);
      _log('+armor', 0xFF3FCF6A);
    }

    if (diamonds > 0) {
      energy += diamonds * _Tune.diamondEnergy;
      if (energy >= _Tune.energyMax) {
        energy = 0;
        godHp -= _Tune.specialDamage;
        _log('LIGHTNING -${_Tune.specialDamage}!', 0xFF49C7FF);
      }
    }
  }

  Future<void> _enemyTurn() async {
    await Future<void>.delayed(const Duration(milliseconds: 280));

    // Ares burn ticks first.
    if (_burnPerTurn > 0) {
      _damageHero(_burnPerTurn, ignoreShield: true);
      _log('Flame -$_burnPerTurn', 0xFFFF6B3D);
    }

    if (godHp <= 0) return;

    var hits = 1;
    if (god.power == GodPower.thunder && _rng.nextDouble() < 0.35) {
      hits = 2;
      _zeusEnraged = true;
    }

    for (var i = 0; i < hits; i++) {
      _damageHero(god.attack);
    }
    _log(
      hits > 1 ? '${god.name}: double strike!' : '${god.name} attacks',
      0xFFB7BEE0,
    );

    // Ares ignites the hero for subsequent turns.
    if (god.power == GodPower.inferno) {
      _burnPerTurn = min(9, _burnPerTurn + 3);
    }

    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  void _damageHero(int amount, {bool ignoreShield = false}) {
    var dmg = max(0, amount - armor);
    if (!ignoreShield && shield > 0) {
      if (shield >= dmg) {
        shield -= dmg;
        dmg = 0;
      } else {
        dmg -= shield;
        shield = 0;
      }
    }
    heroHp = max(0, heroHp - dmg);
  }

  bool get zeusEnraged => _zeusEnraged;
}
