import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/card_item.dart';
import '../providers/app_provider.dart';

class CardFormScreen extends StatefulWidget {
  final String deckId;
  final CardItem? card;

  const CardFormScreen({super.key, required this.deckId, this.card});

  @override
  State<CardFormScreen> createState() => _CardFormScreenState();
}

class _CardFormScreenState extends State<CardFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _question;
  late final TextEditingController _answer;

  @override
  void initState() {
    super.initState();
    _question = TextEditingController(text: widget.card?.question ?? '');
    _answer = TextEditingController(text: widget.card?.answer ?? '');
  }

  @override
  void dispose() {
    _question.dispose();
    _answer.dispose();
    super.dispose();
  }

  String? _check(String? value, String name) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the $name';
    }
    if (value.trim().length > 200) {
      return 'Keep the $name under 200 characters';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final app = context.read<AppProvider>();
    final question = _question.text.trim();
    final answer = _answer.text.trim();
    if (widget.card == null) {
      // CREATE
      app.addCard(widget.deckId, question, answer);
    } else {
      // UPDATE
      app.updateCard(widget.card!, question, answer);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.card == null;
    return Scaffold(
      appBar: AppBar(title: Text(isNew ? 'New card' : 'Edit card')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _question,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Question',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _check(value, 'question'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _answer,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Answer',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _check(value, 'answer'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(isNew ? 'Create card' : 'Save changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}