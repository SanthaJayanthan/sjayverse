import 'package:flutter/foundation.dart';
import '../models/deck.dart';
import '../models/card_item.dart';
import '../services/local_storage.dart';
import '../services/sync_service.dart';

class AppProvider extends ChangeNotifier {
  final LocalStorage _local = LocalStorage();
  final SyncService _sync = SyncService();

  List<Deck> decks = [];
  List<CardItem> cards = [];
  bool isOnline = true;
  bool isSyncing = false;
  bool _syncAgain = false;

  List<CardItem> cardsOf(String deckId) {
    return cards.where((c) => c.deckId == deckId).toList();
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> load() async {
    decks = await _local.loadDecks();
    cards = await _local.loadCards();
    notifyListeners();
    await syncNow();
  }

  Future<void> syncNow() async {
    if (isSyncing) {
      _syncAgain = true;
      return;
    }
    isSyncing = true;
    notifyListeners();
    do {
      _syncAgain = false;
      isOnline = await _sync.sync();
      decks = await _local.loadDecks();
      cards = await _local.loadCards();
    } while (_syncAgain && isOnline);
    isSyncing = false;
    notifyListeners();
  }

  // CREATE
  Future<void> addDeck(String title, String description) async {
    final deck = Deck(id: _newId(), title: title, description: description);
    decks.add(deck);
    await _local.saveDecks(decks);
    await _local.addPending('createDeck', deck.toJson());
    notifyListeners();
    syncNow();
  }

  // UPDATE
  Future<void> updateDeck(Deck deck, String title, String description) async {
    deck.title = title;
    deck.description = description;
    await _local.saveDecks(decks);
    await _local.addPending('updateDeck', deck.toJson());
    notifyListeners();
    syncNow();
  }

  // DELETE
  Future<void> deleteDeck(Deck deck) async {
    decks.removeWhere((d) => d.id == deck.id);
    cards.removeWhere((c) => c.deckId == deck.id);
    await _local.saveDecks(decks);
    await _local.saveCards(cards);
    await _local.addPending('deleteDeck', {'id': deck.id});
    notifyListeners();
    syncNow();
  }

  // CREATE
  Future<void> addCard(String deckId, String question, String answer) async {
    final card = CardItem(
      id: _newId(),
      deckId: deckId,
      question: question,
      answer: answer,
    );
    cards.add(card);
    await _local.saveCards(cards);
    await _local.addPending('createCard', card.toJson());
    notifyListeners();
    syncNow();
  }

  // UPDATE
  Future<void> updateCard(CardItem card, String question, String answer) async {
    card.question = question;
    card.answer = answer;
    await _local.saveCards(cards);
    await _local.addPending('updateCard', card.toJson());
    notifyListeners();
    syncNow();
  }

  // DELETE
  Future<void> deleteCard(CardItem card) async {
    cards.removeWhere((c) => c.id == card.id);
    await _local.saveCards(cards);
    await _local.addPending('deleteCard', {'id': card.id});
    notifyListeners();
    syncNow();
  }
}