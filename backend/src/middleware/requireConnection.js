import { db } from '../db/mockDb.js';

export function requireConnection(req, res, next) {
  const connectionId = req.header('x-connection-id');
  if (!connectionId) {
    return res.status(401).json({ error: 'Missing x-connection-id header' });
  }
  const conn = db.connections.get(connectionId);
  if (!conn) return res.status(401).json({ error: 'Invalid connection' });
  req.connection = conn;
  req.connectionId = connectionId;
  next();
}
