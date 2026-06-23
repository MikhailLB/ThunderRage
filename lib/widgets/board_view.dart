import 'dart:math';

import 'package:flutter/material.dart';

import '../models/board.dart';
import '../state/battle_controller.dart';
import 'gem_tile.dart';

/// Renders the match-3 grid. Each gem is an [AnimatedPositioned] keyed by its
/// stable id, so swaps and collapses animate smoothly between cells.
class BoardView extends StatelessWidget {
  const BoardView({super.key, required this.controller});

  final BattleController controller;

  @override
  Widget build(BuildContext context) {
    final board = controller.board;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Pick the largest cell size that fits both the available width and
        // height, so the whole board is always visible without overflow.
        final byWidth = constraints.maxWidth / board.cols;
        final cell = constraints.maxHeight.isFinite
            ? min(byWidth, constraints.maxHeight / board.rows)
            : byWidth;
        final boardWidth = cell * board.cols;
        final boardHeight = cell * board.rows;

        final tiles = <Widget>[];
        for (var r = 0; r < board.rows; r++) {
          for (var c = 0; c < board.cols; c++) {
            final gem = board.cells[r][c];
            if (gem == null) continue;
            tiles.add(
              AnimatedPositioned(
                key: ValueKey(gem.id),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                left: c * cell,
                top: r * cell,
                width: cell,
                height: cell,
                child: GemTile(
                  gem: gem,
                  size: cell,
                  selected: controller.selected == Pos(r, c),
                  onTap: () => controller.onTap(Pos(r, c)),
                ),
              ),
            );
          }
        }

        return Center(
          child: SizedBox(
            width: boardWidth,
            height: boardHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _BoardBackground(rows: board.rows, cols: board.cols, cell: cell),
                ...tiles,
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BoardBackground extends StatelessWidget {
  const _BoardBackground({
    required this.rows,
    required this.cols,
    required this.cell,
  });

  final int rows;
  final int cols;
  final double cell;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(
        painter: _GridPainter(rows: rows, cols: cols, cell: cell),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter({required this.rows, required this.cols, required this.cell});
  final int rows;
  final int cols;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final cellPaint = Paint()..style = PaintingStyle.fill;
    final radius = Radius.circular(cell * 0.18);
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final dark = (r + c).isEven;
        cellPaint.color = dark
            ? const Color(0x33141A3D)
            : const Color(0x221F2A55);
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            c * cell + 2,
            r * cell + 2,
            cell - 4,
            cell - 4,
          ),
          radius,
        );
        canvas.drawRRect(rect, cellPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter old) =>
      old.rows != rows || old.cols != cols || old.cell != cell;
}
