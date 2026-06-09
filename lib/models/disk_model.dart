import 'package:flutter/material.dart';

class DiskModel {
  const DiskModel({
    required this.id,
    required this.number,
    required this.position,
    this.isTapped = false,
    this.isWrong = false,
  });

  final String id;
  final int number;
  final Offset position;
  final bool isTapped;
  final bool isWrong;

  DiskModel copyWith({
    bool? isTapped,
    bool? isWrong,
  }) {
    return DiskModel(
      id: id,
      number: number,
      position: position,
      isTapped: isTapped ?? this.isTapped,
      isWrong: isWrong ?? this.isWrong,
    );
  }
}
