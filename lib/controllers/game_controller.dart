import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/disk_model.dart';
import '../models/game_phase.dart';
import '../models/level_config.dart';
import '../utils/disk_position_generator.dart';

class GameState {
  const GameState({
    required this.level,
    required this.config,
    required this.phase,
    required this.disks,
    required this.nextExpectedNumber,
    required this.remainingSeconds,
    required this.showNumbers,
    required this.playAreaSize,
    required this.lives,
    this.failureMessage,
  });

  static const int maxLives = 2;

  final int level;
  final LevelConfig config;
  final GamePhase phase;
  final List<DiskModel> disks;
  final int nextExpectedNumber;
  final int remainingSeconds;
  final bool showNumbers;
  final Size playAreaSize;
  final int lives;
  final String? failureMessage;

  bool get isLastLevel => level >= 50;
  bool get isOutOfLives => lives <= 0;
  bool get showRetry => phase == GamePhase.failed && isOutOfLives;

  GameState copyWith({
    int? level,
    LevelConfig? config,
    GamePhase? phase,
    List<DiskModel>? disks,
    int? nextExpectedNumber,
    int? remainingSeconds,
    bool? showNumbers,
    Size? playAreaSize,
    int? lives,
    String? failureMessage,
    bool clearFailureMessage = false,
  }) {
    return GameState(
      level: level ?? this.level,
      config: config ?? this.config,
      phase: phase ?? this.phase,
      disks: disks ?? this.disks,
      nextExpectedNumber: nextExpectedNumber ?? this.nextExpectedNumber,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      showNumbers: showNumbers ?? this.showNumbers,
      playAreaSize: playAreaSize ?? this.playAreaSize,
      lives: lives ?? this.lives,
      failureMessage:
          clearFailureMessage ? null : (failureMessage ?? this.failureMessage),
    );
  }

  factory GameState.initial({int level = 1}) {
    final config = LevelConfig.forLevel(level);
    return GameState(
      level: level,
      config: config,
      phase: GamePhase.memorizing,
      disks: const [],
      nextExpectedNumber: 1,
      remainingSeconds: config.memorizationSeconds,
      showNumbers: true,
      playAreaSize: Size.zero,
      lives: GameState.maxLives,
    );
  }
}

class GameController extends StateNotifier<GameState> {
  GameController() : super(GameState.initial());

  final DiskPositionGenerator _positionGenerator = DiskPositionGenerator();
  Timer? _memorizationTimer;

  static const double diskDiameter = 72;

  bool _disposed = false;

  void updatePlayArea(Size size) {
    if (size == state.playAreaSize) return;
    state = state.copyWith(playAreaSize: size);
    if (state.disks.isEmpty && size != Size.zero) {
      _startLevel(state.level);
    }
  }

  void _startLevel(int level) {
    _memorizationTimer?.cancel();

    final config = LevelConfig.forLevel(level);
    final numbers = List<int>.generate(config.diskCount, (i) => i + 1)
      ..shuffle();
    final positions = _positionGenerator.generate(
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
      level: level,
      config: config,
      phase: GamePhase.memorizing,
      disks: disks,
      nextExpectedNumber: 1,
      remainingSeconds: config.memorizationSeconds,
      showNumbers: true,
      playAreaSize: state.playAreaSize,
      lives: GameState.maxLives,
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

    final nextNumber = state.nextExpectedNumber + 1;
    final completed = nextNumber > state.config.diskCount;

    state = state.copyWith(
      disks: updatedDisks,
      nextExpectedNumber: nextNumber,
      phase: completed ? GamePhase.completed : GamePhase.action,
      clearFailureMessage: true,
    );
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

      final clearedDisks = state.disks
          .map((d) => d.copyWith(isWrong: false))
          .toList();

      state = state.copyWith(
        disks: clearedDisks,
        clearFailureMessage: true,
      );
    });
  }

  void retryLevel() {
    _startLevel(state.level);
  }

  void nextLevel() {
    if (state.level >= 50) return;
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

final gameControllerProvider =
    StateNotifierProvider<GameController, GameState>((ref) {
  return GameController();
});
