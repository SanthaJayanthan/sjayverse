import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/deck.dart';
import '../models/card_item.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:4000';
  static const Map<String, String> headers = {'Content-Type': 'application/json'};
  static const Duration wait = Duration(seconds: 5);

  void _check(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Server error ${res.statusCode}');
    }
  }

  Future<List<Deck>> getDecks() async {
    final res = await http.get(Uri.parse('$baseUrl/decks')).timeout(wait);
    _check(res);
    final List data = jsonDecode(res.body);
    return data.map((e) => Deck.fromJson(e)).toList();
  }

  // CREATE
  Future<void> createDeck(Deck deck) async {
    final res = await http
        .post(Uri.parse('$baseUrl/decks'),
            headers: headers, body: jsonEncode(deck.toJson()))
        .timeout(wait);
    _check(res);
  }

  // UPDATE
  Future<void> updateDeck(Deck deck) async {
    final res = await http
        .put(Uri.parse('$baseUrl/decks/${deck.id}'),
            headers: headers, body: jsonEncode(deck.toJson()))
        .timeout(wait);
    _check(res);
  }

  // DELETE
  Future<void> deleteDeck(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/decks/$id')).timeout(wait);
    _check(res);
  }

  Future<List<CardItem>> getCards(String deckId) async {
    final res = await http.get(Uri.parse('$baseUrl/decks/$deckId/cards')).timeout(wait);
    _check(res);
    final List data = jsonDecode(res.body);
    return data.map((e) => CardItem.fromJson(e)).toList();
  }

  // CREATE
  Future<void> createCard(CardItem card) async {
    final res = await http
        .post(Uri.parse('$baseUrl/cards'),
            headers: headers, body: jsonEncode(card.toJson()))
        .timeout(wait);
    _check(res);
  }

  // UPDATE
  Future<void> updateCard(CardItem card) async {
    final res = await http
        .put(Uri.parse('$baseUrl/cards/${card.id}'),
            headers: headers, body: jsonEncode(card.toJson()))
        .timeout(wait);
    _check(res);
  }

  // DELETE
  Future<void> deleteCard(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/cards/$id')).timeout(wait);
    _check(res);
  }
}
