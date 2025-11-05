require('dotenv').config();
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');
const authRoutes = require('./routes/auth');
const authMiddleware = require('./middleware/auth');

const app = express();
const PORT = process.env.PORT || 4000;

app.use(cors());
app.use(express.json());

if (!process.env.MONGODB_URI) {
  console.error('MONGODB_URI not defined in environment');
  process.exit(1);
}
connectDB(process.env.MONGODB_URI);

// after mongoose connects, we can log the selected database and collections for debugging
const mongoose = require('mongoose');
mongoose.connection.once('open', async () => {
  try {
    const dbName = mongoose.connection.db.databaseName;
    console.log('Connected to MongoDB database:', dbName);
    const cols = await mongoose.connection.db.listCollections().toArray();
    console.log('Collections in DB:', cols.map(c => c.name));
  } catch (err) {
    console.error('Error listing collections:', err.message || err);
  }
});

app.use('/api/auth', authRoutes);

app.get('/api/protected', authMiddleware, (req, res) => {
  res.json({ message: 'This is protected data', user: req.user });
});

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
