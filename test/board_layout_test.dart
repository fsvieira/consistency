import 'package:flutter_test/flutter_test.dart';
import 'package:consistency/models/board.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/widgets/board_widget.dart';

void main() {
  const side = 100.0;

  final board = boardFromPuzzle(
    Puzzle(
      solution: const [
        ['var_0_0', 'var_0_1'],
        ['var_1_1', 'var_1_0'],
      ],
      clues: const [],
    ),
  );

  group('cardOffsets', () {
    test('count 1 keeps the single centered card', () {
      expect(cardOffsets(1, side), [Offset.zero]);
    });

    test('counts 2-3 keep the existing fan layout', () {
      final two = cardOffsets(2, side);
      expect(two.length, 2);
      expect(two[0].dx, closeTo(-7.5, 1e-9));
      expect(two[1].dx, closeTo(7.5, 1e-9));
      expect(two[0].dy, closeTo(2.25, 1e-9));
      expect(two[1].dy, closeTo(2.25, 1e-9));

      final three = cardOffsets(3, side);
      expect(three.length, 3);
      expect(three[0].dx, closeTo(-15, 1e-9));
      expect(three[1].dx, closeTo(0, 1e-9));
      expect(three[2].dx, closeTo(15, 1e-9));
      expect(three[0].dy, closeTo(4.5, 1e-9));
      expect(three[1].dy, closeTo(0, 1e-9));
      expect(three[2].dy, closeTo(4.5, 1e-9));
    });

    test('4-6 layout: top row first, then bottom row', () {
      const cases = {
        4: (top: 2, bottom: 2),
        5: (top: 3, bottom: 2),
        6: (top: 3, bottom: 3),
      };
      for (final entry in cases.entries) {
        final count = entry.key;
        final offsets = cardOffsets(count, side);
        expect(offsets.length, count);
        for (var j = 0; j < count; j++) {
          expect(cardRow(j, count), j < entry.value.top ? 0 : 1);
        }
      }
    });

    test('rows are centered and bottom row sits below top row', () {
      for (final count in [4, 5, 6]) {
        final offsets = cardOffsets(count, side);
        for (var j = 0; j < offsets.length; j++) {
          if (cardRow(j, count) == 1) {
            expect(offsets[j].dy, greaterThan(0));
          } else {
            expect(offsets[j].dy, lessThan(0));
          }
        }
      }
      // Top row of a 3-wide row is x-symmetric around the cell center.
      final six = cardOffsets(6, side);
      expect(six[0].dx, closeTo(-26, 1e-9));
      expect(six[1].dx, closeTo(0, 1e-9));
      expect(six[2].dx, closeTo(26, 1e-9));
      expect(six[3].dx, closeTo(-26, 1e-9));
      expect(six[4].dx, closeTo(0, 1e-9));
      expect(six[5].dx, closeTo(26, 1e-9));
    });

    test('all cards fit inside the cell for counts 4-6', () {
      for (final count in [4, 5, 6]) {
        final offsets = cardOffsets(count, side);
        final half = cardSide(count, side) / 2;
        for (final off in offsets) {
          expect(off.dx.abs() + half, lessThanOrEqualTo(side / 2));
          expect(off.dy.abs() + half, lessThanOrEqualTo(side / 2));
        }
      }
    });
  });

  group('cardRotation', () {
    test('counts 1-3 keep the existing rotations', () {
      expect(cardRotation(0, 1), 0);
      expect(cardRotation(0, 2), -2);
      expect(cardRotation(1, 2), 2);
      expect(cardRotation(0, 3), -4);
      expect(cardRotation(1, 3), 0);
      expect(cardRotation(2, 3), 4);
    });

    test('4-6: only the outer cards of 3-wide rows tilt', () {
      for (var j = 0; j < 4; j++) {
        expect(cardRotation(j, 4), 0);
      }
      expect(cardRotation(0, 5), -2);
      expect(cardRotation(1, 5), 0);
      expect(cardRotation(2, 5), 2);
      expect(cardRotation(3, 5), 0);
      expect(cardRotation(4, 5), 0);
      expect(cardRotation(0, 6), -2);
      expect(cardRotation(1, 6), 0);
      expect(cardRotation(2, 6), 2);
      expect(cardRotation(3, 6), -2);
      expect(cardRotation(4, 6), 0);
      expect(cardRotation(5, 6), 2);
    });
  });

  group('cardSide', () {
    test('matches the painter sizes per count band', () {
      expect(cardSide(1, side), side * 0.78);
      expect(cardSide(2, side), side * 0.42);
      expect(cardSide(3, side), side * 0.42);
      expect(cardSide(4, side), side * 0.44);
      expect(cardSide(5, side), side * 0.44);
      expect(cardSide(6, side), side * 0.44);
    });
  });

  group('BoardPainter.shouldRepaint', () {
    BoardPainter painterWith(Set<String> highlightKeys) => BoardPainter(
          board: board,
          highlightKeys: highlightKeys,
        );

    test('repaints when highlightKeys differ in either direction', () {
      final pinned = painterWith({'0:0:var_0_0'});
      final empty = painterWith({});
      expect(pinned.shouldRepaint(empty), isTrue);
      expect(empty.shouldRepaint(pinned), isTrue);
    });

    test('does not repaint when highlightKeys are equal', () {
      final keys = {'0:0:var_0_0'};
      final a = painterWith(keys);
      final b = painterWith(keys);
      expect(a.shouldRepaint(b), isFalse);
      expect(b.shouldRepaint(a), isFalse);
    });
  });
}