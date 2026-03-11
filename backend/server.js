// Mock Backend Server - Node.js + Express
// Run with: npm install && node server.js

const express = require('express');
const jwt = require('jsonwebtoken');
const bodyParser = require('body-parser');
const cors = require('cors');

const app = express();
const PORT = 3000;
const JWT_SECRET = 'super_secret_key_for_assignment';

app.use(cors());
app.use(bodyParser.json());

// ----- In-memory "database" -----
const users = [
  { id: 1, email: 'student@test.com', password: 'password123' },
  { id: 2, email: 'user@demo.com',    password: 'demo1234'    },
];

// notes stored as { userId -> [ {id, title, body, createdAt} ] }
const notesDB = {
  1: [{ id: 1, title: 'Welcome!', body: 'This is your first note.', createdAt: new Date().toISOString() }],
  2: [],
};
let nextNoteId = 100;

// ─── Middleware: authenticateToken ────────────────────────────────────────────
function authenticateToken(req, res, next) {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1]; // Bearer <token>

  if (!token) return res.status(401).json({ error: 'No token provided' });

  jwt.verify(token, JWT_SECRET, (err, user) => {
    if (err) return res.status(403).json({ error: 'Invalid or expired token' });
    req.user = user; // { id, email, iat, exp }
    next();
  });
}

// ─── POST /login ──────────────────────────────────────────────────────────────
app.post('/login', (req, res) => {
  const { email, password } = req.body;
  if (!email || !password)
    return res.status(400).json({ error: 'Email and password required' });

  const user = users.find(u => u.email === email && u.password === password);
  if (!user) return res.status(401).json({ error: 'Invalid credentials' });

  // Token expires in 1 hour
  const token = jwt.sign({ id: user.id, email: user.email }, JWT_SECRET, { expiresIn: '1h' });
  return res.json({ token });
});

// ─── GET /notes  (protected) ──────────────────────────────────────────────────
app.get('/notes', authenticateToken, (req, res) => {
  const userNotes = notesDB[req.user.id] || [];
  return res.json({ notes: userNotes });
});

// ─── POST /notes (protected) ──────────────────────────────────────────────────
app.post('/notes', authenticateToken, (req, res) => {
  const { title, body } = req.body;
  if (!title) return res.status(400).json({ error: 'Title is required' });

  const note = {
    id: nextNoteId++,
    title,
    body: body || '',
    createdAt: new Date().toISOString(),
  };

  if (!notesDB[req.user.id]) notesDB[req.user.id] = [];
  notesDB[req.user.id].push(note);

  return res.status(201).json({ id: note.id, title: note.title });
});

app.listen(PORT, () => console.log(`Backend running on http://localhost:${PORT}`));
