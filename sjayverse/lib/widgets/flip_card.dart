import 'dart:math';
import 'package:flutter/material.dart';

class FlipCard extends StatefulWidget {
  final String question;
  final String answer;

  const FlipCard({super.key, required this.question, required this.answer});

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard> {
  bool _showAnswer = false;

  Widget _face(String label, String text, Color color) {
    return Container(
      width: double.infinity,
      height: 260,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
          ),
          const SizedBox(height: 16),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22),
          ),
          const SizedBox(height: 16),
          const Text('Tap to flip'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () => setState(() => _showAnswer = !_showAnswer),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: _showAnswer ? 1 : 0),
        duration: const Duration(milliseconds: 400),
        builder: (context, value, child) {
          final showBack = value > 0.5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(value * pi),
            child: showBack
                ? Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()..rotateY(pi),
              child: _face('ANSWER', widget.answer, colors.secondaryContainer),
            )
                : _face('QUESTION', widget.question, colors.primaryContainer),
          );
        },
      ),
    );
  }
}