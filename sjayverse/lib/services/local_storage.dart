import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/deck.dart';
import '../models/card_item.dart';

class LocalStorage {
  Future<void> saveDecks(List<Deck> decks) async {
    final prefs = await SharedPreferences.getInstance();
    final list = decks.map((d) => d.toJson()).toList();
    await prefs.setString('decks', jsonEncode(list));
  }

  Future<List<Deck>> loadDecks() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString('decks');
    if (text == null) return [];
    final List data = jsonDecode(text);
    return data.map((e) => Deck.fromJson(e)).toList();
  }

  Future<void> saveCards(List<CardItem> cards) async {
    final prefs = await SharedPreferences.getInstance();
    final list = cards.map((c) => c.toJson()).toList();
    await prefs.setString('cards', jsonEncode(list));
  }

  Future<List<CardItem>> loadCards() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString('cards');
    if (text == null) return [];
    final List data = jsonDecode(text);
    return data.map((e) => CardItem.fromJson(e)).toList();
  }

  Future<List<Map<String, dynamic>>> loadPending() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString('pending');
    if (text == null) return [];
    final List data = jsonDecode(text);
    return data.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> savePending(List<Map<String, dynamic>> pending) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pending', jsonEncode(pending));
  }

  Future<void> addPending(String action, Map<String, dynamic> data) async {
    final pending = await loadPending();
    pending.add({'action': action, 'data': data});
    await savePending(pending);
  }
}
