import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/deck.dart';
import '../models/card_item.dart';
import '../providers/app_provider.dart';
import '../widgets/flip_card.dart';
import 'result_screen.dart';

class StudyScreen extends StatefulWidget {
  final Deck deck;

  const StudyScreen({super.key, required this.deck});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  late List<CardItem> _cards;
  int _index = 0;
  int _known = 0;

  @override
  void initState() {
    super.initState();
    _cards = context.read<AppProvider>().cardsOf(widget.deck.id)..shuffle();
  }

  void _next(bool gotIt) {
    if (gotIt) _known++;
    if (_index + 1 >= _cards.length) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            deck: widget.deck,
            known: _known,
            total: _cards.length,
          ),
        ),
      );
    } else {
      setState(() => _index++);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Study: ${widget.deck.title}')),
        body: const Center(child: Text('Add some cards to this deck first.')),
      );
    }
    final card = _cards[_index];
    return Scaffold(
      appBar: AppBar(title: Text('Study: ${widget.deck.title}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            LinearProgressIndicator(value: (_index + 1) / _cards.length),
            const SizedBox(height: 8),
            Text('Card ${_index + 1} of ${_cards.length}'),
            const SizedBox(height: 24),
            FlipCard(
              key: ValueKey(card.id),
              question: card.question,
              answer: card.answer,
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _next(false),
                    icon: const Icon(Icons.close),
                    label: const Text('Review again'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _next(true),
                    icon: const Icon(Icons.check),
                    label: const Text('Got it'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}