import 'dotenv/config';

import cors from 'cors';
import express from 'express';

import { pool } from './config/database.js';
import authRoutes from './routes/auth_routes.js';

const app = express();
const port = Number(process.env.PORT ?? 3000);

app.use(cors());
app.use(express.json({ limit: '1mb' }));

app.get('/api/health', async (_req, res, next) => {
  try {
    const [rows] = await pool.query(
      'SELECT COUNT(*) AS total_books FROM BOOK',
    );

    res.json({
      status: 'ok',
      database: 'connected',
      total_books: rows[0].total_books,
    });
  } catch (error) {
    next(error);
  }
});

app.use('/api/auth', authRoutes);

app.use((req, res) => {
  res.status(404).json({ message: `Route not found: ${req.method} ${req.path}` });
});

app.use((error, _req, res, _next) => {
  console.error(error);
  res.status(500).json({
    message: 'An unexpected server or database error occurred.',
  });
});

app.listen(port, '0.0.0.0', () => {
  console.log(`MyBooks API running on http://127.0.0.1:${port}`);
});
