import 'package:flutter_test/flutter_test.dart';

import 'package:thunderrage/models/board.dart';

void main() {
  test('initial board has no pre-made matches', () {
    final board = Board(seed: 42);
    expect(board.findMatches(), isEmpty);
  });

  test('board can always offer a move after reshuffle', () {
    final board = Board(seed: 7);
    board.reshuffle();
    expect(board.hasAvailableMove(), isTrue);
    expect(board.findMatches(), isEmpty);
  });
}
