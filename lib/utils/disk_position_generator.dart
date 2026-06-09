import 'dart:math';

import 'package:flutter/material.dart';

class DiskPositionGenerator {
  DiskPositionGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// Generates non-overlapping [count] disk positions within [playArea].
  List<Offset> generate({
    required int count,
    required Size playArea,
    required double diskDiameter,
    int maxAttempts = 500,
  }) {
    if (count <= 0) return const [];

    final padding = diskDiameter / 2 + 8;
    final minX = padding;
    final maxX = playArea.width - padding;
    final minY = padding;
    final maxY = playArea.height - padding;

    if (maxX <= minX || maxY <= minY) {
      return List.generate(count, (_) => Offset(playArea.width / 2, playArea.height / 2));
    }

    final positions = <Offset>[];
    final minDistance = diskDiameter * 1.15;

    for (var i = 0; i < count; i++) {
      Offset? candidate;
      for (var attempt = 0; attempt < maxAttempts; attempt++) {
        final x = minX + _random.nextDouble() * (maxX - minX);
        final y = minY + _random.nextDouble() * (maxY - minY);
        final next = Offset(x, y);

        if (_isValid(next, positions, minDistance)) {
          candidate = next;
          break;
        }
      }

      positions.add(
        candidate ??
            Offset(
              minX + (maxX - minX) * ((i + 1) / (count + 1)),
              minY + (maxY - minY) * (0.3 + 0.4 * (i % 3)),
            ),
      );
    }

    return positions;
  }

  bool _isValid(Offset candidate, List<Offset> existing, double minDistance) {
    for (final position in existing) {
      if ((candidate - position).distance < minDistance) {
        return false;
      }
    }
    return true;
  }
}
