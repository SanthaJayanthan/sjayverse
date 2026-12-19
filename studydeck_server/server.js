const express = require('express');
const cors = require('cors');
const fs = require('fs');
const { DatabaseSync } = require('node:sqlite');

const app = express();
app.use(cors());
app.use(express.json());

const db = new DatabaseSync('studydeck.db');

db.exec(`
  CREATE TABLE IF NOT EXISTS decks (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT DEFAULT '',
    updatedAt TEXT
  );
  CREATE TABLE IF NOT EXISTS cards (
    id TEXT PRIMARY KEY,
    deckId TEXT NOT NULL,
    question TEXT NOT NULL,
    answer TEXT NOT NULL,
    updatedAt TEXT
  );
`);

const deckCount = db.prepare('SELECT COUNT(*) AS n FROM decks').get().n;
if (deckCount === 0 && fs.existsSync('data.json')) {
  const old = JSON.parse(fs.readFileSync('data.json', 'utf8'));
  const addDeck = db.prepare('INSERT OR REPLACE INTO decks VALUES (?, ?, ?, ?)');
  const addCard = db.prepare('INSERT OR REPLACE INTO cards VALUES (?, ?, ?, ?, ?)');
  old.decks.forEach((d) => addDeck.run(d.id, d.title, d.description || '', d.updatedAt));
  old.cards.forEach((c) => addCard.run(c.id, c.deckId, c.question, c.answer, c.updatedAt));
  console.log('Imported old data from data.json');
}

app.get('/decks', (req, res) => {
  res.json(db.prepare('SELECT * FROM decks').all());
});

// CREATE
app.post('/decks', (req, res) => {
  const { id, title, description } = req.body;
  if (!title) return res.status(400).json({ error: 'Title is required' });
  
  const deck = {
    id: id || Date.now().toString(),
    title,
    description: description || '',
    updatedAt: new Date().toISOString(),
  };
  db.prepare('INSERT OR REPLACE INTO decks VALUES (?, ?, ?, ?)').run(
    deck.id, deck.title, deck.description, deck.updatedAt
  );
  res.status(201).json(deck);
});

// UPDATE
app.put('/decks/:id', (req, res) => {
  const deck = db.prepare('SELECT * FROM decks WHERE id = ?').get(req.params.id);
  if (!deck) return res.status(404).json({ error: 'Deck not found' });
  const title = req.body.title || deck.title;
  const description = req.body.description ?? deck.description;
  const updatedAt = new Date().toISOString();
  db.prepare('UPDATE decks SET title = ?, description = ?, updatedAt = ? WHERE id = ?').run(
    title, description, updatedAt, req.params.id
  );
  res.json({ id: req.params.id, title, description, updatedAt });
});

// DELETE
app.delete('/decks/:id', (req, res) => {
  db.prepare('DELETE FROM cards WHERE deckId = ?').run(req.params.id);
  db.prepare('DELETE FROM decks WHERE id = ?').run(req.params.id);
  res.json({ message: 'Deck deleted' });
});

app.get('/decks/:id/cards', (req, res) => {
    res.json(db.prepare('SELECT * FROM cards WHERE deckId = ?').all(req.params.id));
});

// CREATE
app.post('/cards', (req, res) => {
  const { id, deckId, question, answer } = req.body;
  if (!deckId || !question || !answer) {
    return res.status(400).json({ error: 'deckId, question and answer are required' });
  }
  
  const card = {
    id: id || Date.now().toString(),
    deckId,
    question,
    answer,
    updatedAt: new Date().toISOString(),
  };
  db.prepare('INSERT OR REPLACE INTO cards VALUES (?, ?, ?, ?, ?)').run(
    card.id, card.deckId, card.question, card.answer, card.updatedAt
  );
  res.status(201).json(card);
});

// UPDATE
app.put('/cards/:id', (req, res) => {
  const card = db.prepare('SELECT * FROM cards WHERE id = ?').get(req.params.id);
  if (!card) return res.status(404).json({ error: 'Card not found' });
  const question = req.body.question || card.question;
  const answer = req.body.answer || card.answer;
  const updatedAt = new Date().toISOString();
  db.prepare('UPDATE cards SET question = ?, answer = ?, updatedAt = ? WHERE id = ?').run(
    question, answer, updatedAt, req.params.id
  );
  res.json({ id: req.params.id, deckId: card.deckId, question, answer, updatedAt });
});

// DELETE
app.delete('/cards/:id', (req, res) => {
  db.prepare('DELETE FROM cards WHERE id = ?').run(req.params.id);
  res.json({ message: 'Card deleted' });
});

app.listen(4000, () => console.log('Server running on port 4000'));
