import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/deck.dart';
import '../models/card_item.dart';
import '../providers/app_provider.dart';
import 'card_form_screen.dart';
import 'study_screen.dart';

class CardListScreen extends StatelessWidget {
  final Deck deck;

  const CardListScreen({super.key, required this.deck});

  Future<void> _confirmDelete(BuildContext context, CardItem card) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete card?'),
        content: const Text('This card will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      // DELETE
      context.read<AppProvider>().deleteCard(card);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final cards = app.cardsOf(deck.id);
    return Scaffold(
      appBar: AppBar(
        title: Text(deck.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.school),
            tooltip: 'Study',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => StudyScreen(deck: deck)),
              );
            },
          ),
        ],
      ),
      body: cards.isEmpty
          ? const Center(child: Text('No cards yet. Tap + to add one.'))
          : ListView.builder(
        itemCount: cards.length,
        itemBuilder: (context, index) {
          final card = cards[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text(card.question),
              subtitle: Text(card.answer),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CardFormScreen(
                          deckId: deck.id,
                          card: card,
                        ),
                      ),
                    );
                  } else {
                    _confirmDelete(context, card);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CardFormScreen(deckId: deck.id),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}