import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/daily_challenge.dart';
import '../models/disk_model.dart';
import '../models/game_mode.dart';
import '../models/game_phase.dart';
import '../models/level_config.dart';
import '../utils/disk_position_generator.dart';
import 'progress_controller.dart';

class GameSessionArgs {
  const GameSessionArgs({
    required this.mode,
    this.level = 1,
    this.daily,
  });

  final GameMode mode;
  final int level;
  final DailyChallengeConfig? daily;

  @override
  bool operator ==(Object other) {
    return other is GameSessionArgs &&
        other.mode == mode &&
        other.level == level &&
        other.daily?.dateKey == daily?.dateKey &&
        other.daily?.seed == daily?.seed;
  }

  @override
  int get hashCode => Object.hash(mode, level, daily?.dateKey, daily?.seed);
}

class GameState {
  const GameState({
    required this.mode,
    required this.level,
    required this.config,
    required this.phase,
    required this.disks,
    required this.nextExpectedNumber,
    required this.remainingSeconds,
    required this.showNumbers,
    required this.playAreaSize,
    required this.lives,
    required this.score,
    required this.startingLives,
    required this.resultRecorded,
    this.daily,
    this.failureMessage,
  });

  static const int maxLives = 2;

  final GameMode mode;
  final int level;
  final LevelConfig config;
  final GamePhase phase;
  final List<DiskModel> disks;
  final int nextExpectedNumber;
  final int remainingSeconds;
  final bool showNumbers;
  final Size playAreaSize;
  final int lives;
  final int score;
  final int startingLives;
  final bool resultRecorded;
  final DailyChallengeConfig? daily;
  final String? failureMessage;

  bool get isLastLevel => mode.hasLevelProgression && level >= 50;
  bool get isOutOfLives => lives <= 0;
  bool get showRetry => phase == GamePhase.failed && isOutOfLives;
  bool get isPerfectClear => lives == startingLives;
  bool get isDaily => mode == GameMode.daily;

  String get orderHint {
    if (mode.isAscending) {
      return 'Tap in order: $nextExpectedNumber';
    }
    return 'Tap descending: $nextExpectedNumber';
  }

  GameState copyWith({
    GameMode? mode,
    int? level,
    LevelConfig? config,
    GamePhase? phase,
    List<DiskModel>? disks,
    int? nextExpectedNumber,
    int? remainingSeconds,
    bool? showNumbers,
    Size? playAreaSize,
    int? lives,
    int? score,
    int? startingLives,
    bool? resultRecorded,
    DailyChallengeConfig? daily,
    String? failureMessage,
    bool clearFailureMessage = false,
  }) {
    return GameState(
      mode: mode ?? this.mode,
      level: level ?? this.level,
      config: config ?? this.config,
      phase: phase ?? this.phase,
      disks: disks ?? this.disks,
      nextExpectedNumber: nextExpectedNumber ?? this.nextExpectedNumber,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      showNumbers: showNumbers ?? this.showNumbers,
      playAreaSize: playAreaSize ?? this.playAreaSize,
      lives: lives ?? this.lives,
      score: score ?? this.score,
      startingLives: startingLives ?? this.startingLives,
      resultRecorded: resultRecorded ?? this.resultRecorded,
      daily: daily ?? this.daily,
      failureMessage:
          clearFailureMessage ? null : (failureMessage ?? this.failureMessage),
    );
  }

  factory GameState.initial({
    GameMode mode = GameMode.classic,
    int level = 1,
    DailyChallengeConfig? daily,
  }) {
    final config = _configFor(mode: mode, level: level, daily: daily);
    return GameState(
      mode: mode,
      level: level,
      config: config,
      phase: GamePhase.memorizing,
      disks: const [],
      nextExpectedNumber: mode.isAscending ? 1 : config.diskCount,
      remainingSeconds: config.memorizationSeconds,
      showNumbers: true,
      playAreaSize: Size.zero,
      lives: GameState.maxLives,
      score: 0,
      startingLives: GameState.maxLives,
      resultRecorded: false,
      daily: daily,
    );
  }

  static LevelConfig _configFor({
    required GameMode mode,
    required int level,
    DailyChallengeConfig? daily,
  }) {
    if (mode == GameMode.daily && daily != null) {
      return LevelConfig(
        level: daily.levelLabel,
        diskCount: daily.diskCount,
        memorizationSeconds: daily.memorizationSeconds,
      );
    }

    final base = LevelConfig.forLevel(level);
    if (!mode.usesSpeedRules) return base;

    return LevelConfig(
      level: base.level,
      diskCount: base.diskCount,
      memorizationSeconds: max(2, base.memorizationSeconds - 1),
    );
  }
}

class GameController extends StateNotifier<GameState> {
  GameController(this._ref, {GameSessionArgs? args})
      : super(
          GameState.initial(
            mode: args?.mode ?? GameMode.classic,
            level: args?.level ?? 1,
            daily: args?.daily,
          ),
        );

  final Ref _ref;
  Timer? _memorizationTimer;
  bool _disposed = false;
  bool _pendingStart = true;

  static const double diskDiameter = 72;

  void configureSession(GameSessionArgs args) {
    _memorizationTimer?.cancel();
    _pendingStart = true;
    state = GameState.initial(
      mode: args.mode,
      level: args.level,
      daily: args.daily,
    ).copyWith(playAreaSize: state.playAreaSize);
    if (state.playAreaSize != Size.zero) {
      _startLevel(args.level);
    }
  }

  void updatePlayArea(Size size) {
    if (size == state.playAreaSize) return;
    state = state.copyWith(playAreaSize: size);
    if (_pendingStart && size != Size.zero) {
      _startLevel(state.level);
    }
  }

  void _startLevel(int level) {
    _memorizationTimer?.cancel();
    _pendingStart = false;

    final config = GameState._configFor(
      mode: state.mode,
      level: level,
      daily: state.daily,
    );

    final random = state.daily != null
        ? Random(state.daily!.seed ^ level)
        : Random();
    final generator = DiskPositionGenerator(random: random);

    final numbers = List<int>.generate(config.diskCount, (i) => i + 1)
      ..shuffle(random);
    final positions = generator.generate(
      count: config.diskCount,
      playArea: state.playAreaSize,
      diskDiameter: diskDiameter,
    );

    final disks = List<DiskModel>.generate(
      config.diskCount,
      (index) => DiskModel(
        id: 'disk_$index',
        number: numbers[index],
        position: positions[index],
      ),
    );

    state = GameState(
      mode: state.mode,
      level: level,
      config: config,
      phase: GamePhase.memorizing,
      disks: disks,
      nextExpectedNumber: state.mode.isAscending ? 1 : config.diskCount,
      remainingSeconds: config.memorizationSeconds,
      showNumbers: true,
      playAreaSize: state.playAreaSize,
      lives: GameState.maxLives,
      score: 0,
      startingLives: GameState.maxLives,
      resultRecorded: false,
      daily: state.daily,
    );

    _startMemorizationTimer();
  }

  void _startMemorizationTimer() {
    _memorizationTimer?.cancel();
    _memorizationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final remaining = state.remainingSeconds - 1;
      if (remaining <= 0) {
        timer.cancel();
        state = state.copyWith(
          remainingSeconds: 0,
          showNumbers: false,
          phase: GamePhase.action,
          clearFailureMessage: true,
        );
      } else {
        state = state.copyWith(remainingSeconds: remaining);
      }
    });
  }

  void onDiskTap(DiskModel disk) {
    if (state.phase != GamePhase.action) return;
    if (disk.isTapped) return;

    if (disk.number != state.nextExpectedNumber) {
      _handleWrongTap(disk);
      return;
    }

    final updatedDisks = state.disks
        .map((d) => d.id == disk.id ? d.copyWith(isTapped: true) : d)
        .toList();

    final nextNumber = state.mode.isAscending
        ? state.nextExpectedNumber + 1
        : state.nextExpectedNumber - 1;

    final completed = state.mode.isAscending
        ? nextNumber > state.config.diskCount
        : nextNumber < 1;

    var score = state.score;
    if (completed) {
      score = _calculateScore(
        livesLeft: state.lives,
        diskCount: state.config.diskCount,
        memorizeSeconds: state.config.memorizationSeconds,
        mode: state.mode,
      );
    }

    state = state.copyWith(
      disks: updatedDisks,
      nextExpectedNumber: nextNumber,
      phase: completed ? GamePhase.completed : GamePhase.action,
      score: score,
      clearFailureMessage: true,
    );

    if (completed) {
      unawaited(_recordOutcome(won: true));
    }
  }

  int _calculateScore({
    required int livesLeft,
    required int diskCount,
    required int memorizeSeconds,
    required GameMode mode,
  }) {
    final base = diskCount * 100 + livesLeft * 50;
    if (!mode.usesSpeedRules) return base;
    return base + memorizeSeconds * 25 + livesLeft * 25;
  }

  void _handleWrongTap(DiskModel disk) {
    final updatedDisks = state.disks
        .map((d) => d.id == disk.id ? d.copyWith(isWrong: true) : d)
        .toList();

    final remainingLives = state.lives - 1;

    if (remainingLives <= 0) {
      state = state.copyWith(
        disks: updatedDisks,
        lives: 0,
        phase: GamePhase.failed,
        failureMessage: 'No lives left. Tap Retry to try again.',
      );
      unawaited(_recordOutcome(won: false));
      return;
    }

    state = state.copyWith(
      disks: updatedDisks,
      lives: remainingLives,
      phase: GamePhase.action,
      failureMessage:
          'Wrong order! $remainingLives ${remainingLives == 1 ? 'life' : 'lives'} remaining.',
    );

    Future.delayed(const Duration(milliseconds: 700), () {
      if (_disposed || state.showRetry) return;

      final clearedDisks =
          state.disks.map((d) => d.copyWith(isWrong: false)).toList();

      state = state.copyWith(
        disks: clearedDisks,
        clearFailureMessage: true,
      );
    });
  }

  Future<void> _recordOutcome({required bool won}) async {
    if (state.resultRecorded) return;
    state = state.copyWith(resultRecorded: true);

    await _ref.read(progressControllerProvider.notifier).recordLevelOutcome(
          mode: state.mode,
          level: state.level,
          won: won,
          perfect: won && state.isPerfectClear,
          dailyDateKey: state.daily?.dateKey,
        );
  }

  void retryLevel() {
    _startLevel(state.level);
  }

  void nextLevel() {
    if (!state.mode.hasLevelProgression || state.level >= 50) return;
    _startLevel(state.level + 1);
  }

  void restartLevel() {
    retryLevel();
  }

  @override
  void dispose() {
    _disposed = true;
    _memorizationTimer?.cancel();
    super.dispose();
  }
}

final gameControllerProvider = StateNotifierProvider.autoDispose
    .family<GameController, GameState, GameSessionArgs>((ref, args) {
  return GameController(ref, args: args);
});
