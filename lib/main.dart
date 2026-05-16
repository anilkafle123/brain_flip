import 'package:flutter/material.dart';
import 'board_screen.dart';

void main() {
  runApp(const BrainFlipApp());
}

class BrainFlipApp extends StatelessWidget {
  const BrainFlipApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brain Flip',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        useMaterial3: true,
      ),
      home: BoardScreen(),
    );
  }
}
