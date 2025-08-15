enum Difficulty { easy, normal, hard }

enum CellKind { block, clue, play }

class BoardPos {
  final int r, c;
  const BoardPos(this.r, this.c);

  Map<String, dynamic> toJson() => {'r': r, 'c': c};
  factory BoardPos.fromJson(Map<String, dynamic> j) => BoardPos(j['r'], j['c']);
}

class KakuroCell {
  final CellKind kind;
  final int? clueAcross;
  final int? clueDown;
  int? value;

  KakuroCell._({
    required this.kind,
    this.clueAcross,
    this.clueDown,
    this.value,
  });

  factory KakuroCell.block() => KakuroCell._(kind: CellKind.block);
  factory KakuroCell.play([int? v]) =>
      KakuroCell._(kind: CellKind.play, value: v);

  factory KakuroCell.clue({int? across, int? down}) =>
      KakuroCell._(kind: CellKind.clue, clueAcross: across, clueDown: down);

  bool get isEditable => kind == CellKind.play;

  Map<String, dynamic> toJson() => {
    'k': kind.index,
    'a': clueAcross,
    'd': clueDown,
    'v': value,
  };

  factory KakuroCell.fromJson(Map<String, dynamic> j) {
    final kind = CellKind.values[j['k']];
    switch (kind) {
      case CellKind.block:
        return KakuroCell.block();
      case CellKind.clue:
        return KakuroCell.clue(across: j['a'], down: j['d']);
      case CellKind.play:
        return KakuroCell.play(j['v']);
    }
  }
}

class KakuroBoard {
  final Difficulty difficulty;
  final int rows, cols;
  final List<List<int?>>? solution; // Add this
  final List<List<KakuroCell>> cells;
  final Map<String, List<BoardPos>> groupsAcross;
  final Map<String, List<BoardPos>> groupsDown;

  KakuroBoard({
    this.solution,
    required this.difficulty,
    required this.rows,
    required this.cols,
    required this.cells,
    required this.groupsAcross,
    required this.groupsDown,
  });

  Map<String, dynamic> toJson() => {
    'd': difficulty.index,
    'r': rows,
    'solution': solution?.map((row) => row.map((v) => v).toList()).toList(),
    'c': cols,
    'cells': cells.map((row) => row.map((e) => e.toJson()).toList()).toList(),
    'ga': groupsAcross.map(
      (k, v) => MapEntry(k, v.map((p) => p.toJson()).toList()),
    ),
    'gd': groupsDown.map(
      (k, v) => MapEntry(k, v.map((p) => p.toJson()).toList()),
    ),
  };

  factory KakuroBoard.fromJson(Map<String, dynamic> j) => KakuroBoard(
    difficulty: Difficulty.values[j['d']],
    rows: j['r'],
    cols: j['c'],
    solution: j['solution'] == null
        ? null
        : (j['solution'] as List)
              .map((row) => (row as List).map((v) => v as int?).toList())
              .toList(),
    cells: (j['cells'] as List)
        .map((row) => (row as List).map((m) => KakuroCell.fromJson(m)).toList())
        .toList(),
    groupsAcross: (j['ga'] as Map<String, dynamic>).map(
      (k, v) =>
          MapEntry(k, (v as List).map((p) => BoardPos.fromJson(p)).toList()),
    ),
    groupsDown: (j['gd'] as Map<String, dynamic>).map(
      (k, v) =>
          MapEntry(k, (v as List).map((p) => BoardPos.fromJson(p)).toList()),
    ),
  );
}
