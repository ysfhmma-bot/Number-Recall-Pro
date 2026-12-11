import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum GameMode {
  classic,
  reverse,
  speedRush,
  daily;

  String get title {
    switch (this) {
      case GameMode.classic:
        return 'Classic';
      case GameMode.reverse:
        return 'Reverse';
      case GameMode.speedRush:
        return 'Speed Rush';
      case GameMode.daily:
        return 'Daily Challenge';
    }
  }

  String get subtitle {
    switch (this) {
      case GameMode.classic:
        return 'Tap disks in ascending order 1 → N';
      case GameMode.reverse:
        return 'Tap disks in descending order N → 1';
      case GameMode.speedRush:
        return 'Faster memorize window · score for speed';
      case GameMode.daily:
        return 'One seeded challenge every day';
    }
  }

  String get shortLabel {
    switch (this) {
      case GameMode.classic:
        return 'Classic';
      case GameMode.reverse:
        return 'Reverse';
      case GameMode.speedRush:
        return 'Speed';
      case GameMode.daily:
        return 'Daily';
    }
  }

  IconData get icon {
    switch (this) {
      case GameMode.classic:
        return Icons.filter_1_rounded;
      case GameMode.reverse:
        return Icons.swap_vert_rounded;
      case GameMode.speedRush:
        return Icons.bolt_rounded;
      case GameMode.daily:
        return Icons.today_rounded;
    }
  }

  Color get accentColor {
    switch (this) {
      case GameMode.classic:
        return AppTheme.accent;
      case GameMode.reverse:
        return AppTheme.reverseAccent;
      case GameMode.speedRush:
        return AppTheme.speedAccent;
      case GameMode.daily:
        return AppTheme.dailyAccent;
    }
  }

  bool get isAscending => this != GameMode.reverse;

  bool get usesSpeedRules => this == GameMode.speedRush;

  bool get hasLevelProgression => this != GameMode.daily;

  String get storageKey {
    switch (this) {
      case GameMode.classic:
        return 'classic';
      case GameMode.reverse:
        return 'reverse';
      case GameMode.speedRush:
        return 'speed';
      case GameMode.daily:
        return 'daily';
    }
  }
}
