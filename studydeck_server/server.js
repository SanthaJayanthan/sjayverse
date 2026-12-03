const express = require('express');
const cors = require('cors');
const fs = require('fs');

const app = express();
app.use(cors());
app.use(express.json());

const FILE = 'data.json';

function load() {
  if (!fs.existsSync(FILE)) return { decks: [], cards: [] };
  return JSON.parse(fs.readFileSync(FILE, 'utf8'));
}

function save(data) {
  fs.writeFileSync(FILE, JSON.stringify(data, null, 2));
}

app.get('/decks', (req, res) => {
  res.json(load().decks);
});

// CREATE
app.post('/decks', (req, res) => {
  const { id, title, description } = req.body;
  if (!title) return res.status(400).json({ error: 'Title is required' });
  const data = load();
  const deck = {
    id: id || Date.now().toString(),
    title,
    description: description || '',
    updatedAt: new Date().toISOString(),
  };
  data.decks.push(deck);
  save(data);
  res.status(201).json(deck);
});

// UPDATE
app.put('/decks/:id', (req, res) => {
  const data = load();
  const deck = data.decks.find((d) => d.id === req.params.id);
  if (!deck) return res.status(404).json({ error: 'Deck not found' });
  deck.title = req.body.title || deck.title;
  deck.description = req.body.description ?? deck.description;
  deck.updatedAt = new Date().toISOString();
  save(data);
  res.json(deck);
});

// DELETE
app.delete('/decks/:id', (req, res) => {
  const data = load();
  data.decks = data.decks.filter((d) => d.id !== req.params.id);
  data.cards = data.cards.filter((c) => c.deckId !== req.params.id);
  save(data);
  res.json({ message: 'Deck deleted' });
});

app.get('/decks/:id/cards', (req, res) => {
  res.json(load().cards.filter((c) => c.deckId === req.params.id));
});

// CREATE
app.post('/cards', (req, res) => {
  const { id, deckId, question, answer } = req.body;
  if (!deckId || !question || !answer) {
    return res.status(400).json({ error: 'deckId, question and answer are required' });
  }
  const data = load();
  const card = {
    id: id || Date.now().toString(),
    deckId,
    question,
    answer,
    updatedAt: new Date().toISOString(),
  };
  data.cards.push(card);
  save(data);
  res.status(201).json(card);
});

// UPDATE
app.put('/cards/:id', (req, res) => {
  const data = load();
  const card = data.cards.find((c) => c.id === req.params.id);
  if (!card) return res.status(404).json({ error: 'Card not found' });
  card.question = req.body.question || card.question;
  card.answer = req.body.answer || card.answer;
  card.updatedAt = new Date().toISOString();
  save(data);
  res.json(card);
});

// DELETE
app.delete('/cards/:id', (req, res) => {
  const data = load();
  data.cards = data.cards.filter((c) => c.id !== req.params.id);
  save(data);
  res.json({ message: 'Card deleted' });
});

app.listen(4000, () => console.log('Server running on port 4000'));
