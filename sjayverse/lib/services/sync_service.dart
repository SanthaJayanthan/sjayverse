import '../models/deck.dart';
import '../models/card_item.dart';
import 'api_service.dart';
import 'local_storage.dart';

class SyncService {
  final ApiService api = ApiService();
  final LocalStorage local = LocalStorage();

  Future<void> _send(Map<String, dynamic> op) async {
    final data = op['data'];
    switch (op['action']) {
      // CREATE
      case 'createDeck':
        await api.createDeck(Deck.fromJson(data));
        break;
      // UPDATE
      case 'updateDeck':
        await api.updateDeck(Deck.fromJson(data));
        break;
      // DELETE
      case 'deleteDeck':
        await api.deleteDeck(data['id']);
        break;
      // CREATE
      case 'createCard':
        await api.createCard(CardItem.fromJson(data));
        break;
      // UPDATE
      case 'updateCard':
        await api.updateCard(CardItem.fromJson(data));
        break;
      // DELETE
      case 'deleteCard':
        await api.deleteCard(data['id']);
        break;
    }
  }

  Future<bool> pushPending() async {
    final pending = await local.loadPending();
    final remaining = <Map<String, dynamic>>[];
    var stopped = false;

    for (final op in pending) {
      if (stopped) {
        remaining.add(op);
        continue;
      }
      try {
        await _send(op);
      } catch (e) {
        if (e.toString().contains('Server error 4')) {
          continue;
        }
        stopped = true;
        remaining.add(op);
      }
    }

    await local.savePending(remaining);
    return remaining.isEmpty;
  }

  Future<void> pullFromServer() async {
    final decks = await api.getDecks();
    final cards = <CardItem>[];
    for (final deck in decks) {
      cards.addAll(await api.getCards(deck.id));
    }
    await local.saveDecks(decks);
    await local.saveCards(cards);
  }

  Future<bool> sync() async {
    try {
      final allSent = await pushPending();
      if (!allSent) return false;
      await pullFromServer();
      return true;
    } catch (e) {
      return false;
    }
  }
}
