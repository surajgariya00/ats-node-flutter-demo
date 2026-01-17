import express from 'express';
import cors from 'cors';
import morgan from 'morgan';

import { apiRouter } from './routes/api.js';
import { mockAtsRouter } from './routes/mockAts.js';

export function createServer() {
  const app = express();
  app.use(cors());
  app.use(express.json({ limit: '1mb' }));
  app.use(morgan('dev'));

  app.use('/api', apiRouter);
  app.use('/mock-ats', mockAtsRouter);
  app.get('/health', (req, res) => res.json({ ok: true }));

  return app;
}

export function startServer(port = process.env.PORT || 8787) {
  const app = createServer();
  app.listen(port, () => {
    console.log(`Backend + Mock ATS running on http://localhost:${port}`);
  });
}
