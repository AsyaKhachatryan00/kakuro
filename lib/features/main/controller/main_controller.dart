import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:kakuro/core/confing/constants/storage_keys.dart';
import 'package:kakuro/core/widgets/utils/puzzle_generator.dart';
import 'package:kakuro/core/widgets/utils/shared_prefs.dart';
import 'package:kakuro/models/kakuro_cell.dart';
import 'package:kakuro/service_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MainController extends GetxController {
  final storage = locator<SharedPrefs>();

  RxBool isPremium = false.obs;
  RxBool isNotsOn = true.obs;

  final board = Rxn<KakuroBoard>();
  final selected = Rxn<BoardPos>();
  final hasChecked = false.obs;
  final mistakesSet = <String>{}.obs;
  final seconds = 0.obs;

  final games = 0.obs;
  final gamesNoMistakes = 0.obs;
  final bestSeconds = RxnInt();
  final recentSeconds = RxnInt();

  // Difficulty-filtered stats
  final gamesByDifficulty = <Difficulty, int>{}.obs;
  final gamesNoMistakesByDifficulty = <Difficulty, int>{}.obs;
  final bestSecondsByDifficulty = <Difficulty, int?>{}.obs;
  final recentSecondsByDifficulty = <Difficulty, int?>{}.obs;

  Timer? _timer;
  final _gen = KakuroGenerator();

  Difficulty currentDifficulty = Difficulty.easy;
  final RxBool showNumbers = false.obs;

  @override
  void onInit() {
    super.onInit();
    storage.init().then((_) async {
      getPremium();
      isNotsOn.value = getNots();
    });
    _loadAll();
    _loadStats();
  }

  void getPremium() {
    isPremium.value = storage.getBool(StorageKeys.isPremium);
  }

  Future<void> setPremium() async {
    isPremium.value = await storage.setBool(StorageKeys.isPremium, true);
    Get.back();
  }

  bool getNots() => storage.getBool(StorageKeys.isNotificationsOn);

  Future<void> setNots(bool value) async {
    await storage.setBool(StorageKeys.isNotificationsOn, value);
    isNotsOn.value = value;
  }

  void newGame(Difficulty d) {
    stopTimer();
    currentDifficulty = d;
    board.value = _gen.generate(d);
    hasChecked.value = false;
    mistakesSet.clear();
    seconds.value = 0;
    _startTimer();
    _saveCurrent();
  }

  bool get canContinue => _hasSavedGame;

  void tapCell(int r, int c) {
    final b = board.value;
    if (b == null) return;
    final cell = b.cells[r][c];
    if (!cell.isEditable) return;
    selected.value = BoardPos(r, c);
    selected.refresh();
    showNumbers.value = true;

    update();
  }

  void unfocusSelected(){
    selected.value = null;
    showNumbers.value = false;
    update();
  }

  void inputNumber(int n) {
    hasChecked.value = false;
    final b = board.value;
    final sel = selected.value;
    if (b == null || sel == null) return;
    b.cells[sel.r][sel.c].value = n;
    board.refresh();
    _saveCurrent();
  }

  void clearCell() {
    final b = board.value;
    final sel = selected.value;
    if (b == null || sel == null) return;
    b.cells[sel.r][sel.c].value = null;
    board.refresh();
    _saveCurrent();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => seconds.value++);
  }

  void stopTimer() {
    _timer?.cancel();
  }

  void checkSolution() {
    selected.value = null;
    final b = board.value;
    if (b == null || b.solution == null) return;
    mistakesSet.clear();
    for (int r = 0; r < b.rows; r++) {
      for (int c = 0; c < b.cols; c++) {
        if (b.cells[r][c].kind == CellKind.play) {
          final user = b.cells[r][c].value;
          final correct = b.solution![r][c];
          if (user == null || user != correct) {
            mistakesSet.add('$r,$c');
          }
        }
      }
    }
    hasChecked.value = true;

    if (hasChecked.value && mistakesSet.isEmpty) {
      showNumbers.value = false;
      stopTimer();
    }
    games.value++;
    if (mistakesSet.isEmpty) {
      gamesNoMistakes.value++;
      if (bestSeconds.value == null || seconds.value < bestSeconds.value!) {
        bestSeconds.value = seconds.value;
      }
    }
    recentSeconds.value = seconds.value;

    final diff = currentDifficulty;
    gamesByDifficulty[diff] = (gamesByDifficulty[diff] ?? 0) + 1;
    if (mistakesSet.isEmpty) {
      gamesNoMistakesByDifficulty[diff] =
          (gamesNoMistakesByDifficulty[diff] ?? 0) + 1;
    }
    if (bestSecondsByDifficulty[diff] == 0 ||
        seconds.value < bestSecondsByDifficulty[diff]!) {
      bestSecondsByDifficulty[diff] = seconds.value;
    }

    recentSecondsByDifficulty[diff] = seconds.value;
    _saveStats();

    update();
  }

  String get recentTimeStr =>
      recentSeconds.value == null ? '--:--' : formatTime(recentSeconds.value!);
  String get bestTimeStr =>
      bestSeconds.value == null ? '--:--' : formatTime(bestSeconds.value!);

  String formatTime(int totalSec) {
    final m = totalSec ~/ 60;
    final s = totalSec % 60;
    String two(int x) => x.toString().padLeft(2, '0');
    return '${two(m)}:${two(s)}';
  }

  bool _hasSavedGame = false;
  Future<void> _loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    games.value = prefs.getInt('games') ?? 0;
    gamesNoMistakes.value = prefs.getInt('gamesNoMistakes') ?? 0;
    bestSeconds.value = prefs.getInt('bestSeconds');
    recentSeconds.value = prefs.getInt('recentSeconds');
    _hasSavedGame = prefs.containsKey('board');
  }

  Future<void> _saveCurrent() async {
    final prefs = await SharedPreferences.getInstance();
    final b = board.value;
    if (b == null) return;
    prefs.setString('board', jsonEncode(b.toJson()));
    prefs.setInt('seconds', seconds.value);
    prefs.setBool('hasChecked', hasChecked.value);
    prefs.setStringList('mistakes', mistakesSet.toList());
    prefs.setInt('difficulty', currentDifficulty.index);
    _hasSavedGame = true;
  }

  bool isBoardFull() {
    final b = board.value;
    if (b == null) return false;
    for (var row in b.cells) {
      for (var cell in row) {
        if (cell.isEditable && cell.value == null) return false;
      }
    }
    return true;
  }

  Future<void> loadCurrent() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('board')) return;
    try {
      board.value = KakuroBoard.fromJson(jsonDecode(prefs.getString('board')!));
    } catch (_) {}
    seconds.value = prefs.getInt('seconds') ?? 0;
    hasChecked.value = prefs.getBool('hasChecked') ?? false;
    mistakesSet
      ..clear()
      ..addAll(prefs.getStringList('mistakes') ?? []);
    currentDifficulty = Difficulty.values[prefs.getInt('difficulty') ?? 0];
    _startTimer();
  }

  Future<void> resetStats() async {
    await storage.remove('games');
    await storage.remove('gamesNoMistakes');
    await storage.remove('bestSeconds');
    await storage.remove('recentSeconds');
    games.value = 0;
    gamesNoMistakes.value = 0;
    bestSeconds.value = null;
    recentSeconds.value = null;

    for (final d in Difficulty.values) {
      await storage.remove('games_${d.name}');
      await storage.remove('gamesNoMistakes_${d.name}');
      await storage.remove('bestSeconds_${d.name}');
      await storage.remove('recentSeconds_${d.name}');
      gamesByDifficulty[d] = 0;
      gamesNoMistakesByDifficulty[d] = 0;
      bestSecondsByDifficulty[d] = null;
      recentSecondsByDifficulty[d] = null;
    }
  }

  Future<void> _saveStats() async {
    await storage.setInt('games', games.value);
    await storage.setInt('gamesNoMistakes', gamesNoMistakes.value);
    await storage.setInt('bestSeconds', bestSeconds.value ?? 0);
    await storage.setInt('recentSeconds', recentSeconds.value ?? 0);

    for (final d in Difficulty.values) {
      await storage.setInt('games_${d.name}', gamesByDifficulty[d] ?? 0);
      await storage.setInt(
        'gamesNoMistakes_${d.name}',
        gamesNoMistakesByDifficulty[d] ?? 0,
      );
      await storage.setInt(
        'bestSeconds_${d.name}',
        bestSecondsByDifficulty[d] ?? 0,
      );
      await storage.setInt(
        'recentSeconds_${d.name}',
        recentSecondsByDifficulty[d] ?? 0,
      );
    }
  }

  Future<void> _loadStats() async {
    for (final d in Difficulty.values) {
      gamesByDifficulty[d] = storage.getInt('games_${d.name}');
      gamesNoMistakesByDifficulty[d] = storage.getInt(
        'gamesNoMistakes_${d.name}',
      );
      bestSecondsByDifficulty[d] = storage.getInt('bestSeconds_${d.name}');
      recentSecondsByDifficulty[d] = storage.getInt('recentSeconds_${d.name}');
    }
  }
}
