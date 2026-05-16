import 'package:flutter/material.dart';

class TileData {
  final int pairId;
  final String symbol;
  final Color tileColor;
  bool isFaceUp;
  bool isPaired;

  TileData({
    required this.pairId,
    required this.symbol,
    required this.tileColor,
    this.isFaceUp = false,
    this.isPaired = false,
  });
}
