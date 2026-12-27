/// A reference to an item within a clue: `v` is the item id (e.g. "var_0_3")
/// and `y` is the row the item belongs to.
class ClueRef {
  final String v;
  final int y;

  ClueRef({required this.v, required this.y});

  factory ClueRef.fromJson(Map<String, dynamic> json) => ClueRef(
        v: json['v'] as String,
        y: json['y'] as int,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'v': v,
        'y': y,
      };

  @override
  String toString() => 'ClueRef(v: $v, y: $y)';
}

/// A single logical clue with an optional second item reference.
class Clue {
  final String type;
  final ClueRef a;
  final ClueRef? b;

  Clue({required this.type, required this.a, this.b});

  factory Clue.fromJson(Map<String, dynamic> json) => Clue(
        type: json['type'] as String,
        a: ClueRef.fromJson(json['a'] as Map<String, dynamic>),
        b: json['b'] != null
            ? ClueRef.fromJson(json['b'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'type': type,
        'a': a.toJson(),
        if (b != null) 'b': b!.toJson(),
      };

  @override
  String toString() => 'Clue(type: $type, a: $a, b: $b)';
}

/// A single puzzle: its solution grid and the list of clues.
class Puzzle {
  final List<List<String>> solution;
  final List<Clue> clues;

  Puzzle({required this.solution, required this.clues});

  factory Puzzle.fromJson(Map<String, dynamic> json) => Puzzle(
        solution: (json['solution'] as List)
            .map((row) => (row as List).cast<String>())
            .toList(),
        clues: (json['clues'] as List)
            .map((c) => Clue.fromJson(c as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'solution': solution,
        'clues': clues.map((c) => c.toJson()).toList(),
      };

  int get width => solution.isEmpty ? 0 : solution.first.length;
  int get height => solution.length;
}

/// A grid size within a pack, containing its puzzles.
class Grid {
  final int w;
  final int h;
  final List<Puzzle> puzzles;

  Grid({required this.w, required this.h, required this.puzzles});

  factory Grid.fromJson(Map<String, dynamic> json) => Grid(
        w: json['w'] as int,
        h: json['h'] as int,
        puzzles: (json['puzzles'] as List)
            .map((p) => Puzzle.fromJson(p as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'w': w,
        'h': h,
        'puzzles': puzzles.map((p) => p.toJson()).toList(),
      };
}

/// A puzzle pack loaded from `assets/puzzles/pack_N.json`.
class PuzzlePack {
  final int id;
  final String name;
  final List<Grid> grids;

  PuzzlePack({required this.id, required this.name, required this.grids});

  factory PuzzlePack.fromJson(Map<String, dynamic> json) => PuzzlePack(
        id: json['id'] as int,
        name: json['name'] as String,
        grids: (json['grids'] as List)
            .map((g) => Grid.fromJson(g as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'grids': grids.map((g) => g.toJson()).toList(),
      };

  int get puzzleCount =>
      grids.fold(0, (sum, g) => sum + g.puzzles.length);
}
