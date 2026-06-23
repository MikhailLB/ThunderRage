import 'dart:math';

import 'gem.dart';

/// Immutable-ish grid coordinate.
class Pos {
  const Pos(this.row, this.col);
  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      other is Pos && other.row == row && other.col == col;

  @override
  int get hashCode => row * 31 + col;

  bool isAdjacent(Pos o) =>
      (row == o.row && (col - o.col).abs() == 1) ||
      (col == o.col && (row - o.row).abs() == 1);
}

/// Pure match-3 grid logic. Holds [Gem]s with stable ids so the view layer can
/// animate individual tiles as they swap, collapse and refill.
class Board {
  Board({this.rows = 8, this.cols = 7, int? seed})
      : _rng = Random(seed),
        cells = List.generate(
          rows,
          (_) => List<Gem?>.filled(cols, null, growable: false),
          growable: false,
        ) {
    _fillInitial();
  }

  final int rows;
  final int cols;
  final Random _rng;
  final List<List<Gem?>> cells;
  int _nextId = 0;

  static const List<GemType> _palette = GemType.values;

  GemType _randomType() => _palette[_rng.nextInt(_palette.length)];

  Gem _spawn(GemType type) => Gem(_nextId++, type);

  /// Fills the board ensuring there are no pre-made matches at the start.
  void _fillInitial() {
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        GemType type;
        do {
          type = _randomType();
        } while (_createsImmediateMatch(r, c, type));
        cells[r][c] = _spawn(type);
      }
    }
  }

  bool _createsImmediateMatch(int r, int c, GemType type) {
    // Check two to the left.
    if (c >= 2 &&
        cells[r][c - 1]?.type == type &&
        cells[r][c - 2]?.type == type) {
      return true;
    }
    // Check two above.
    if (r >= 2 &&
        cells[r - 1][c]?.type == type &&
        cells[r - 2][c]?.type == type) {
      return true;
    }
    return false;
  }

  Gem? gemAt(Pos p) => cells[p.row][p.col];

  Pos? positionOf(Gem gem) {
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (identical(cells[r][c], gem)) return Pos(r, c);
      }
    }
    return null;
  }

  void swap(Pos a, Pos b) {
    final tmp = cells[a.row][a.col];
    cells[a.row][a.col] = cells[b.row][b.col];
    cells[b.row][b.col] = tmp;
  }

  /// Returns the set of gems that are part of any horizontal or vertical
  /// run of three or more identical types.
  Set<Gem> findMatches() {
    final matched = <Gem>{};

    // Horizontal runs.
    for (var r = 0; r < rows; r++) {
      var runStart = 0;
      for (var c = 1; c <= cols; c++) {
        final same = c < cols &&
            cells[r][c] != null &&
            cells[r][runStart] != null &&
            cells[r][c]!.type == cells[r][runStart]!.type;
        if (!same) {
          if (c - runStart >= 3) {
            for (var k = runStart; k < c; k++) {
              matched.add(cells[r][k]!);
            }
          }
          runStart = c;
        }
      }
    }

    // Vertical runs.
    for (var c = 0; c < cols; c++) {
      var runStart = 0;
      for (var r = 1; r <= rows; r++) {
        final same = r < rows &&
            cells[r][c] != null &&
            cells[runStart][c] != null &&
            cells[r][c]!.type == cells[runStart][c]!.type;
        if (!same) {
          if (r - runStart >= 3) {
            for (var k = runStart; k < r; k++) {
              matched.add(cells[k][c]!);
            }
          }
          runStart = r;
        }
      }
    }

    return matched;
  }

  /// Simulates a swap and reports whether it would create a match, without
  /// permanently changing the board.
  bool swapCreatesMatch(Pos a, Pos b) {
    swap(a, b);
    final has = findMatches().isNotEmpty;
    swap(a, b);
    return has;
  }

  /// Removes the given gems from the grid (leaving holes).
  void removeGems(Set<Gem> gems) {
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final g = cells[r][c];
        if (g != null && gems.contains(g)) cells[r][c] = null;
      }
    }
  }

  /// Drops gems down to fill holes within each column. Returns true if any
  /// gem moved.
  bool applyGravity() {
    var moved = false;
    for (var c = 0; c < cols; c++) {
      var write = rows - 1;
      for (var r = rows - 1; r >= 0; r--) {
        if (cells[r][c] != null) {
          if (write != r) {
            cells[write][c] = cells[r][c];
            cells[r][c] = null;
            moved = true;
          }
          write--;
        }
      }
    }
    return moved;
  }

  /// Spawns fresh gems into every empty cell.
  void refill() {
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        cells[r][c] ??= _spawn(_randomType());
      }
    }
  }

  /// Whether at least one swap can produce a match. Used to detect dead boards.
  bool hasAvailableMove() {
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final here = Pos(r, c);
        if (c + 1 < cols && swapCreatesMatch(here, Pos(r, c + 1))) return true;
        if (r + 1 < rows && swapCreatesMatch(here, Pos(r + 1, c))) return true;
      }
    }
    return false;
  }

  /// Reshuffles all gem types in place until a playable, match-free board is
  /// produced. Gem ids are preserved so the view can animate the change.
  void reshuffle() {
    final gems = <Gem>[];
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (cells[r][c] != null) gems.add(cells[r][c]!);
      }
    }
    do {
      for (final g in gems) {
        g.type = _randomType();
      }
    } while (findMatches().isNotEmpty || !hasAvailableMove());
  }
}
