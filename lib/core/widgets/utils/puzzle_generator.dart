import 'dart:math';
import 'package:kakuro/models/kakuro_cell.dart';

class KakuroGenerator {
  final _rnd = Random();

  KakuroBoard generate(Difficulty difficulty) {
    int rows, cols, playRows, playCols, blockCount;
    switch (difficulty) {
      case Difficulty.easy:
        rows = cols = 5;
        playRows = playCols = 4;
        blockCount = 3;
        break;
      case Difficulty.normal:
        rows = cols = 7;
        playRows = playCols = 6;
        blockCount = 6;
        break;
      case Difficulty.hard:
        rows = cols = 9;
        playRows = playCols = 8;
        blockCount = 12;
        break;
    }

    // STEP 1 — start with blocks everywhere
    final cells = List.generate(
      rows,
      (_) => List.generate(cols, (_) => KakuroCell.block()),
    );

    // Mark playable area
    for (int r = 1; r <= playRows; r++) {
      for (int c = 1; c <= playCols; c++) {
        cells[r][c] = KakuroCell.play();
      }
    }

    // STEP 2 — randomize block positions
    final playPositions = [
      for (int r = 1; r <= playRows; r++)
        for (int c = 1; c <= playCols; c++) BoardPos(r, c),
    ]..shuffle(_rnd);

    int placed = 0;
    while (placed < blockCount && playPositions.isNotEmpty) {
      final pos = playPositions.removeLast();
      if (_canPlaceBlock(cells, pos.r, pos.c, playRows, playCols)) {
        cells[pos.r][pos.c] = KakuroCell.block();
        placed++;
      }
    }

    // STEP 3 — prepare solution grid
    final solution = List.generate(rows, (_) => List<int?>.filled(cols, null));

    // Fill all groups with numbers using backtracking so across/down match
    _fillSolutionBacktracking(cells, solution, playRows, playCols);

    // STEP 4 — generate clues
    final groupsAcross = <String, List<BoardPos>>{};
    final groupsDown = <String, List<BoardPos>>{};

    // Across
    for (int r = 1; r <= playRows; r++) {
      int c = 1;
      while (c <= playCols) {
        while (c <= playCols && cells[r][c].kind != CellKind.play) {
          c++;
        }
        int start = c;
        while (c <= playCols && cells[r][c].kind == CellKind.play) {
          c++;
        }
        int end = c - 1;
        if (end - start + 1 >= 2) {
          final group = [for (int cc = start; cc <= end; cc++) BoardPos(r, cc)];
          final sum = group.fold<int>(
            0,
            (s, p) => s + (solution[p.r][p.c] ?? 0),
          );
          cells[r][start - 1] = KakuroCell.clue(across: sum);
          groupsAcross['$r,${start - 1}'] = group;
        }
        c++;
      }
    }

    // Down
    for (int c = 1; c <= playCols; c++) {
      int r = 1;
      while (r <= playRows) {
        while (r <= playRows && cells[r][c].kind != CellKind.play) {
          r++;
        }
        int start = r;
        while (r <= playRows && cells[r][c].kind == CellKind.play) {
          r++;
        }
        int end = r - 1;
        if (end - start + 1 >= 2) {
          final group = [for (int rr = start; rr <= end; rr++) BoardPos(rr, c)];
          final sum = group.fold<int>(
            0,
            (s, p) => s + (solution[p.r][p.c] ?? 0),
          );
          cells[start - 1][c] = KakuroCell.clue(down: sum);
          groupsDown['${start - 1},$c'] = group;
        }
        r++;
      }
    }

    // STEP 5 — remove any clue cell that has no across & no down
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final cell = cells[r][c];
        if (cell.kind == CellKind.clue &&
            cell.clueAcross == null &&
            cell.clueDown == null) {
          cells[r][c] = KakuroCell.block();
        }
      }
    }

    // STEP 6 — hide player values
    for (int r = 1; r <= playRows; r++) {
      for (int c = 1; c <= playCols; c++) {
        if (cells[r][c].kind == CellKind.play) {
          cells[r][c].value = null;
        }
      }
    }

    return KakuroBoard(
      difficulty: difficulty,
      rows: rows,
      cols: cols,
      cells: cells,
      groupsAcross: groupsAcross,
      groupsDown: groupsDown,
      solution: solution,
    );
  }

  bool _canPlaceBlock(
    List<List<KakuroCell>> cells,
    int r,
    int c,
    int playRows,
    int playCols,
  ) {
    if (r == 1 || c == 1) return false;
    int left = 0, right = 0, up = 0, down = 0;
    for (int cc = c - 1; cc >= 1 && cells[r][cc].kind == CellKind.play; cc--) {
      left++;
    }
    for (
      int cc = c + 1;
      cc <= playCols && cells[r][cc].kind == CellKind.play;
      cc++
    ) {
      right++;
    }
    for (int rr = r - 1; rr >= 1 && cells[rr][c].kind == CellKind.play; rr--) {
      up++;
    }
    for (
      int rr = r + 1;
      rr <= playRows && cells[rr][c].kind == CellKind.play;
      rr++
    ) {
      down++;
    }
    return left >= 1 && right >= 1 && up >= 1 && down >= 1;
  }

  bool _fillSolutionBacktracking(
    List<List<KakuroCell>> cells,
    List<List<int?>> solution,
    int playRows,
    int playCols,
  ) {
    // Find first empty cell
    for (int r = 1; r <= playRows; r++) {
      for (int c = 1; c <= playCols; c++) {
        if (cells[r][c].kind == CellKind.play && solution[r][c] == null) {
          // Try digits 1–9
          final digits = List.generate(9, (i) => i + 1)..shuffle(_rnd);
          for (final d in digits) {
            if (_canPlaceNumber(cells, solution, r, c, d, playRows, playCols)) {
              solution[r][c] = d;
              if (_fillSolutionBacktracking(
                cells,
                solution,
                playRows,
                playCols,
              )) {
                return true;
              }
              solution[r][c] = null;
            }
          }
          return false; // No valid number here → backtrack
        }
      }
    }
    return true; // Filled all
  }

  bool _canPlaceNumber(
    List<List<KakuroCell>> cells,
    List<List<int?>> solution,
    int r,
    int c,
    int val,
    int playRows,
    int playCols,
  ) {
    // Check across row
    int cc = c;
    while (cc > 1 && cells[r][cc - 1].kind == CellKind.play) {
      cc--;
    }
    final acrossDigits = <int>{};
    for (
      int col = cc;
      col <= playCols && cells[r][col].kind == CellKind.play;
      col++
    ) {
      if (solution[r][col] != null) acrossDigits.add(solution[r][col]!);
    }
    if (acrossDigits.contains(val)) return false;

    // Check down column
    int rr = r;
    while (rr > 1 && cells[rr - 1][c].kind == CellKind.play) {
      rr--;
    }
    final downDigits = <int>{};
    for (
      int row = rr;
      row <= playRows && cells[row][c].kind == CellKind.play;
      row++
    ) {
      if (solution[row][c] != null) downDigits.add(solution[row][c]!);
    }
    if (downDigits.contains(val)) return false;

    return true;
  }
}
