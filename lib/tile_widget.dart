import 'package:flutter/material.dart';
import 'tile_data.dart';

class TileWidget extends StatefulWidget {
  final TileData tile;
  final VoidCallback onTap;
  const TileWidget({super.key, required this.tile, required this.onTap});
  @override
  State<TileWidget> createState() => _TileWidgetState();
}

class _TileWidgetState extends State<TileWidget> with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _anim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut);
  }

  @override
  void didUpdateWidget(TileWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldReveal = widget.tile.isFaceUp || widget.tile.isPaired;
    final wasRevealed = oldWidget.tile.isFaceUp || oldWidget.tile.isPaired;
    if (shouldReveal && !wasRevealed) _animCtrl.forward();
    else if (!shouldReveal && wasRevealed) _animCtrl.reverse();
  }

  @override
  void dispose() { _animCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (context, child) {
          final revealed = widget.tile.isFaceUp || widget.tile.isPaired;
          return AnimatedCrossFade(
            duration: const Duration(milliseconds: 300),
            crossFadeState: revealed ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: _buildTileBack(),
            secondChild: _buildTileFront(),
          );
        },
      ),
    );
  }

  Widget _buildTileBack() => Container(
    decoration: BoxDecoration(
      color: widget.tile.tileColor,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.white.withOpacity(0.25), width: 2),
      boxShadow: [BoxShadow(color: widget.tile.tileColor.withOpacity(0.45), blurRadius: 7, offset: const Offset(0,3))],
    ),
    child: const Center(child: Text('?', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white))),
  );

  Widget _buildTileFront() => Container(
    decoration: BoxDecoration(
      color: widget.tile.isPaired ? const Color(0xFFE8F5E9) : Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: widget.tile.isPaired ? const Color(0xFF43A047) : Colors.grey.withOpacity(0.3), width: 2),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 5, offset: const Offset(0,2))],
    ),
    child: Center(child: Text(widget.tile.symbol, style: const TextStyle(fontSize: 52))),
  );
}
