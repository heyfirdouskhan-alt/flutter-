const express = require('express');
const cors = require('cors');
const { WebSocketServer } = require('ws');
const { v4: uuidv4 } = require('uuid');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

const bossState = {
  id: uuidv4(),
  name: 'The Couch Potato King',
  maxHp: 10000,
  currentHp: 10000,
  weekStart: new Date(),
  teams: [
    { id: uuidv4(), name: 'Team Alpha', color: '#4CAF50', members: [], totalDamage: 0 },
    { id: uuidv4(), name: 'Team Beta', color: '#FF6B6B', members: [], totalDamage: 0 },
  ],
};

const leaderboard = [];
const activeUsers = new Map();

app.post('/api/workout/complete', (req, res) => {
  const { userId, userName, teamId, durationMinutes, difficulty, calories } = req.body;

  const baseDamage = (durationMinutes || 3) * 50;
  const multiplier = { easy: 1.0, medium: 1.5, hard: 2.0 };
  const damage = Math.round(baseDamage * (multiplier[difficulty?.toLowerCase()] || 1.0));

  bossState.currentHp = Math.max(0, bossState.currentHp - damage);

  if (teamId && bossState.teams) {
    const team = bossState.teams.find(t => t.id === teamId);
    if (team) {
      team.totalDamage += damage;
      if (!team.members.includes(userId)) {
        team.members.push(userId);
      }
    }
  }

  const userEntry = leaderboard.find(e => e.userId === userId);
  if (userEntry) {
    userEntry.totalDamage += damage;
    userEntry.workoutCount += 1;
  } else {
    leaderboard.push({
      userId,
      userName: userName || 'Anonymous',
      totalDamage: damage,
      workoutCount: 1,
    });
  }
  leaderboard.sort((a, b) => b.totalDamage - a.totalDamage);

  broadcastBossUpdate();

  res.json({
    success: true,
    damage,
    bossHp: bossState.currentHp,
    bossMaxHp: bossState.maxHp,
    bossDefeated: bossState.currentHp <= 0,
  });
});

app.get('/api/boss/state', (req, res) => {
  res.json({
    ...bossState,
    leaderboard: leaderboard.slice(0, 50),
  });
});

app.post('/api/boss/respawn', (req, res) => {
  const names = [
    'The Procrastination Dragon',
    'Sir Sedentary',
    'The Laziness Leviathan',
    'Count Couchula',
    'The Inactivity Giant',
  ];

  bossState.id = uuidv4();
  bossState.name = names[Math.floor(Math.random() * names.length)];
  bossState.maxHp = 10000 + Math.floor(Math.random() * 5000);
  bossState.currentHp = bossState.maxHp;
  bossState.weekStart = new Date();
  bossState.teams.forEach(t => {
    t.totalDamage = 0;
    t.members = [];
  });

  broadcastBossUpdate();

  res.json({ success: true, boss: bossState });
});

const server = app.listen(PORT, () => {
  console.log(`MicroFit API server running on port ${PORT}`);
});

const wss = new WebSocketServer({ server });

wss.on('connection', (ws) => {
  console.log('Client connected');

  ws.send(JSON.stringify({
    type: 'boss_update',
    data: { ...bossState, leaderboard: leaderboard.slice(0, 50) },
  }));

  ws.on('message', (message) => {
    try {
      const data = JSON.parse(message);
      if (data.type === 'join') {
        activeUsers.set(data.userId, ws);
      }
    } catch (e) {
      console.error('Invalid message:', e);
    }
  });

  ws.on('close', () => {
    activeUsers.forEach((client, userId) => {
      if (client === ws) activeUsers.delete(userId);
    });
  });
});

function broadcastBossUpdate() {
  const update = JSON.stringify({
    type: 'boss_update',
    data: { ...bossState, leaderboard: leaderboard.slice(0, 50) },
  });

  wss.clients.forEach((client) => {
    if (client.readyState === 1) {
      client.send(update);
    }
  });
}

console.log('WebSocket server ready');
