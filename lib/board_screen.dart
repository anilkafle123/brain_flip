import 'package:flutter/material.dart';
import 'board_logic.dart';
import 'tile_widget.dart';

class BoardScreen extends StatefulWidget {
  const BoardScreen({super.key});
  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> with SingleTickerProviderStateMixin {
  late BoardLogic _logic;
  late AnimationController _completeAnimCtrl;
  late Animation<double> _completeScaleAnim;

  @override
  void initState() {
    super.initState();
    _logic = BoardLogic();
    _logic.addListener(_onStateChange);
    _completeAnimCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _completeScaleAnim = CurvedAnimation(parent: _completeAnimCtrl, curve: Curves.elasticOut);
  }

  void _onStateChange() {
    setState(() {});
    if (_logic.isComplete) {
      Future.delayed(const Duration(milliseconds: 300), () => _completeAnimCtrl.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _logic.removeListener(_onStateChange);
    _logic.dispose();
    _completeAnimCtrl.dispose();
    super.dispose();
  }

  void _resetGame() { _completeAnimCtrl.reset(); _logic.resetBoard(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        title: const Text('Brain Flip', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
        centerTitle: true,
        elevation: 0,
        actions: [IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _resetGame)],
      ),
      body: SafeArea(
        child: Column(children: [
          _buildScoreBar(),
          if (_logic.isComplete) _buildCompletePanel(),
          Expanded(child: _buildGrid()),
          _buildResetButton(),
        ]),
      ),
    );
  }

  Widget _buildScoreBar() => Container(
    color: const Color(0xFF2E7D32),
    padding: const EdgeInsets.fromLTRB(16,0,16,12),
    child: Row(children: [
      _ScorePill(icon: Icons.ads_click_rounded, label: '${_logic.attempts} attempts'),
      const SizedBox(width: 12),
      _ScorePill(icon: Icons.check_circle_outline_rounded, label: '${_logic.foundPairs}/8 found'),
      const Spacer(),
      Text('Match all symbols! 🧠', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12, fontWeight: FontWeight.w600)),
    ]),
  );

  Widget _buildCompletePanel() => ScaleTransition(
    scale: _completeScaleAnim,
    child: Container(
      margin: const EdgeInsets.fromLTRB(12,8,12,0),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF43A047), width: 2)),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text('🎉', style: TextStyle(fontSize: 24)),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('All symbols matched!', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1B5E20))),
          Text('Finished in ${_logic.attempts} attempts', style: const TextStyle(fontSize: 12, color: Color(0xFF2E7D32))),
        ]),
      ]),
    ),
  );

  Widget _buildGrid() => Padding(
    padding: const EdgeInsets.all(8),
    child: GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1.4),
      itemCount: _logic.tiles.length,
      itemBuilder: (context, index) => TileWidget(
        tile: _logic.tiles[index],
        onTap: () => _logic.onTileTap(index),
      ),
    ),
  );

  Widget _buildResetButton() => Padding(
    padding: const EdgeInsets.fromLTRB(12,0,12,12),
    child: SizedBox(width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _resetGame,
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('New Game', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      ),
    ),
  );
}

class _ScorePill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ScorePill({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: Colors.white),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
    ]),
  );
}
