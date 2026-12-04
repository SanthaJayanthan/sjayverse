import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/deck.dart';
import '../providers/app_provider.dart';
import 'deck_form_screen.dart';
import 'card_list_screen.dart';

class DeckListScreen extends StatelessWidget {
  const DeckListScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, Deck deck) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete deck?'),
        content: Text('"${deck.title}" and all its cards will be deleted.'),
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
      context.read<AppProvider>().deleteDeck(deck);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sjayverse'),
        actions: [
          if (app.isSyncing)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: Icon(app.isOnline ? Icons.cloud_done : Icons.cloud_off),
              tooltip: app.isOnline ? 'Online - tap to sync' : 'Offline - tap to retry',
              onPressed: app.syncNow,
            ),
        ],
      ),
      body: app.decks.isEmpty
          ? const Center(child: Text('No decks yet. Tap + to add one.'))
          : RefreshIndicator(
        onRefresh: app.syncNow,
        child: ListView.builder(
          itemCount: app.decks.length,
          itemBuilder: (context, index) {
            final deck = app.decks[index];
            final count = app.cardsOf(deck.id).length;
            final text = deck.description.isEmpty
                ? 'No description'
                : deck.description;
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                leading: const Icon(Icons.style),
                title: Text(deck.title),
                subtitle: Text('$text\n$count cards'),
                isThreeLine: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CardListScreen(deck: deck)),
                  );
                },
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DeckFormScreen(deck: deck),
                        ),
                      );
                    } else {
                      _confirmDelete(context, deck);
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
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DeckFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}