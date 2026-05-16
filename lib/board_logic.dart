import 'package:flutter/material.dart';
import 'tile_data.dart';

class BoardLogic extends ChangeNotifier {
  static const List<String> _symbols = [
    '🚀', '🎸', '🌊', '🦁', '🍕', '⚽', '🎯', '🧸',
  ];
  static const List<Color> _colors = [
    Color(0xFF2E7D32),Color(0xFF1565C0),Color(0xFF6A1B9A),Color(0xFFE65100),
    Color(0xFF00838F),Color(0xFFAD1457),Color(0xFF4E342E),Color(0xFF37474F),
  ];

  List<TileData> tiles = [];
  List<int> openIndexes = [];
  int attempts = 0;
  int foundPairs = 0;
  bool isFrozen = false;
  bool isComplete = false;

  BoardLogic() { _setupBoard(); }

  void _setupBoard() {
    attempts = 0; foundPairs = 0; isFrozen = false;
    isComplete = false; openIndexes = [];
    List<TileData> deck = [];
    for (int i = 0; i < _symbols.length; i++) {
      deck.add(TileData(pairId: i, symbol: _symbols[i], tileColor: _colors[i]));
      deck.add(TileData(pairId: i, symbol: _symbols[i], tileColor: _colors[i]));
    }
    deck.shuffle();
    tiles = List.generate(deck.length, (index) => TileData(
      pairId: deck[index].pairId, symbol: deck[index].symbol, tileColor: deck[index].tileColor,
    ));
    notifyListeners();
  }

  void onTileTap(int index) {
    if (isFrozen || tiles[index].isFaceUp || tiles[index].isPaired) return;
    if (openIndexes.length >= 2) return;
    tiles[index].isFaceUp = true;
    openIndexes.add(index);
    notifyListeners();
    if (openIndexes.length == 2) { attempts++; _evaluatePair(); }
  }

  void _evaluatePair() async {
    final a = openIndexes[0]; final b = openIndexes[1];
    if (tiles[a].pairId == tiles[b].pairId) {
      tiles[a].isPaired = true; tiles[b].isPaired = true;
      foundPairs++; openIndexes = [];
      notifyListeners();
      if (foundPairs == _symbols.length) { isComplete = true; notifyListeners(); }
    } else {
      isFrozen = true; notifyListeners();
      await Future.delayed(const Duration(milliseconds: 900));
      tiles[a].isFaceUp = false; tiles[b].isFaceUp = false;
      openIndexes = []; isFrozen = false; notifyListeners();
    }
  }

  void resetBoard() { _setupBoard(); }
}
