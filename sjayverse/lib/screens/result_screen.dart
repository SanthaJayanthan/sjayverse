import 'package:flutter/material.dart';
import '../models/deck.dart';
import 'study_screen.dart';

class ResultScreen extends StatelessWidget {
  final Deck deck;
  final int known;
  final int total;

  const ResultScreen({
    super.key,
    required this.deck,
    required this.known,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0 : (known * 100 / total).round();
    return Scaffold(
      appBar: AppBar(title: const Text('Results')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events, size: 80),
              const SizedBox(height: 16),
              Text(
                '$known / $total',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const Text('cards known'),
              const SizedBox(height: 8),
              Text('$percent%'),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => StudyScreen(deck: deck)),
                  );
                },
                child: const Text('Study again'),
              ),
              TextButton(
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                child: const Text('Back to decks'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}