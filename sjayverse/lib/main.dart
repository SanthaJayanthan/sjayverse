import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider()..load(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sjayverse',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const TestPage(),
    );
  }
}

class TestPage extends StatelessWidget {
  const TestPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sjayverse'),
        actions: [
          Icon(app.isOnline ? Icons.cloud_done : Icons.cloud_off),
          const SizedBox(width: 16),
        ],
      ),
      body: ListView(
        children: app.decks
            .map(
              (d) => ListTile(
            title: Text(d.title),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => app.deleteDeck(d),
            ),
          ),
        )
            .toList(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => app.addDeck('Test deck', 'Created from app'),
        child: const Icon(Icons.add),
      ),
    );
  }
}