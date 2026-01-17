import express from 'express';
import { nanoid } from 'nanoid';

import { createConnection } from '../db/mockDb.js';
import { requireConnection } from '../middleware/requireConnection.js';
import {
  listJobs,
  listCandidates,
  listEvents,
  listApplicationsByJob,
  listApplicationsByCandidate,
  findJob,
  findCandidate,
  updateCandidateStage,
  createJob,
  applyToJob
} from '../services/mockAtsService.js';

export const apiRouter = express.Router();

apiRouter.get('/providers', (req, res) => {
  res.json({
    providers: [
      {
        id: 'mock',
        name: 'Mock ATS (for testing)',
        authType: 'oauth-mock'
      },
      {
        id: 'recruitee',
        name: 'Recruitee (real ATS)',
        authType: 'api-token'
      },
      {
        id: 'teamtailor',
        name: 'Teamtailor (real ATS)',
        authType: 'api-token'
      }
    ]
  });
});

apiRouter.post('/connections/start', (req, res) => {
  const { provider } = req.body || {};
  if (!provider) return res.status(400).json({ error: 'provider is required' });

  if (provider === 'mock') {
    const state = nanoid();
    const authUrl =
      'http://localhost:8080/mock-ats/oauth/authorize' +
      '?response_type=code&client_id=demo_client' +
      '&redirect_uri=demo://callback&state=TEST123';
    return res.json({ provider, authUrl, state });
  }

  if (provider === 'recruitee' || provider === 'teamtailor') {
    return res.status(400).json({
      error: 'This provider requires API token. Use /api/connections/api-token instead.'
    });
  }

  return res.status(400).json({ error: `Unknown provider: ${provider}` });
});

apiRouter.post('/connections/api-token', (req, res) => {
  const { provider, apiToken } = req.body || {};
  if (!provider || !apiToken) {
    return res.status(400).json({ error: 'provider and apiToken are required' });
  }
  if (!['recruitee', 'teamtailor'].includes(provider)) {
    return res.status(400).json({ error: 'provider must be recruitee or teamtailor' });
  }

  const connectionId = createConnection({ provider, accessToken: apiToken });
  return res.json({ connectionId, provider });
});

apiRouter.post('/connections/callback', async (req, res) => {
  const { provider, code } = req.body || {};
  if (provider !== 'mock') {
    return res
      .status(400)
      .json({ error: 'Only mock provider supported in this demo callback' });
  }
  if (!code) return res.status(400).json({ error: 'code is required' });

  const tokenRes = await fetch('http://localhost:8787/mock-ats/oauth/token', {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      grant_type: 'authorization_code',
      code,
      client_id: 'demo_client',
      client_secret: 'demo_secret'
    })
  });

  if (!tokenRes.ok) {
    const txt = await tokenRes.text();
    return res.status(400).json({ error: 'Token exchange failed', details: txt });
  }

  const { access_token } = await tokenRes.json();
  const connectionId = createConnection({ provider: 'mock', accessToken: access_token });

  return res.json({ connectionId, provider: 'mock' });
});

apiRouter.get('/sync/jobs', requireConnection, async (req, res) => {
  const { provider, accessToken } = req.connection;

  if (provider === 'mock') {
    const r = await fetch('http://localhost:8787/mock-ats/jobs', {
      headers: { authorization: `Bearer ${accessToken}` }
    });
    const data = await r.json();
    return res.json({ provider, jobs: data.jobs });
  }

  return res.json({
    provider,
    jobs: [],
    note: `Implement ${provider} adapter here. Token is stored as accessToken.`
  });
});

apiRouter.get('/sync/candidates', requireConnection, async (req, res) => {
  const { provider, accessToken } = req.connection;

  if (provider === 'mock') {
    const r = await fetch('http://localhost:8787/mock-ats/candidates', {
      headers: { authorization: `Bearer ${accessToken}` }
    });
    const data = await r.json();
    return res.json({ provider, candidates: data.candidates });
  }

  return res.json({ provider, candidates: [], note: `Implement ${provider} adapter here.` });
});

apiRouter.get('/sync/applications', requireConnection, async (req, res) => {
  const { provider, accessToken } = req.connection;
  const { jobId } = req.query || {};
  if (!jobId) return res.status(400).json({ error: 'jobId is required' });

  if (provider === 'mock') {
    const r = await fetch(`http://localhost:8787/mock-ats/applications?jobId=${jobId}`, {
      headers: { authorization: `Bearer ${accessToken}` }
    });
    const data = await r.json();
    return res.json({ provider, applications: data.applications });
  }

  return res.json({ provider, applications: [], note: `Implement ${provider} adapter here.` });
});

apiRouter.get('/sync/candidate-applications', requireConnection, async (req, res) => {
  const { provider, accessToken } = req.connection;
  const { candidateId } = req.query || {};
  if (!candidateId) return res.status(400).json({ error: 'candidateId is required' });

  if (provider === 'mock') {
    const r = await fetch(
      `http://localhost:8787/mock-ats/candidate-applications?candidateId=${candidateId}`,
      {
        headers: { authorization: `Bearer ${accessToken}` }
      }
    );
    const data = await r.json();
    return res.json({ provider, applications: data.applications });
  }

  return res.json({ provider, applications: [], note: `Implement ${provider} adapter here.` });
});

apiRouter.get('/jobs/:jobId', requireConnection, async (req, res) => {
  const { provider } = req.connection;
  const { jobId } = req.params;

  if (provider === 'mock') {
    const job = findJob(jobId);
    if (!job) return res.status(404).json({ error: 'Job not found' });
    return res.json({ provider, job });
  }

  return res.status(404).json({ error: `Implement ${provider} adapter here.` });
});

apiRouter.get('/candidates/:candidateId', requireConnection, async (req, res) => {
  const { provider } = req.connection;
  const { candidateId } = req.params;

  if (provider === 'mock') {
    const candidate = findCandidate(candidateId);
    if (!candidate) return res.status(404).json({ error: 'Candidate not found' });
    return res.json({ provider, candidate });
  }

  return res.status(404).json({ error: `Implement ${provider} adapter here.` });
});

apiRouter.post('/push/candidate-stage', requireConnection, async (req, res) => {
  const { provider, accessToken } = req.connection;
  const { candidateId, stage } = req.body || {};
  if (!candidateId || !stage) {
    return res.status(400).json({ error: 'candidateId and stage required' });
  }

  if (provider === 'mock') {
    const r = await fetch(`http://localhost:8787/mock-ats/candidates/${candidateId}/stage`, {
      method: 'POST',
      headers: { 'content-type': 'application/json', authorization: `Bearer ${accessToken}` },
      body: JSON.stringify({ stage })
    });
    const data = await r.json();
    return res.json({ provider, result: data });
  }

  return res.json({ provider, ok: false, note: `Implement ${provider} adapter here.` });
});

apiRouter.post('/push/job', requireConnection, async (req, res) => {
  const { provider, accessToken } = req.connection;
  const { title, department, location } = req.body || {};
  if (!title || !department || !location) {
    return res.status(400).json({ error: 'title, department, and location required' });
  }

  if (provider === 'mock') {
    const r = await fetch('http://localhost:8787/mock-ats/jobs', {
      method: 'POST',
      headers: { 'content-type': 'application/json', authorization: `Bearer ${accessToken}` },
      body: JSON.stringify({ title, department, location })
    });
    const data = await r.json();
    return res.json({ provider, job: data.job });
  }

  return res.json({ provider, ok: false, note: `Implement ${provider} adapter here.` });
});

apiRouter.post('/push/apply', requireConnection, async (req, res) => {
  const { provider, accessToken } = req.connection;
  const { jobId, candidate } = req.body || {};
  if (!jobId || !candidate?.name || !candidate?.email) {
    return res.status(400).json({ error: 'jobId and candidate {name, email} required' });
  }

  if (provider === 'mock') {
    const r = await fetch('http://localhost:8787/mock-ats/apply', {
      method: 'POST',
      headers: { 'content-type': 'application/json', authorization: `Bearer ${accessToken}` },
      body: JSON.stringify({ jobId, candidate })
    });
    const data = await r.json();
    return res.json({ provider, application: data.application });
  }

  return res.json({ provider, ok: false, note: `Implement ${provider} adapter here.` });
});

apiRouter.get('/events', requireConnection, async (req, res) => {
  const { provider, accessToken } = req.connection;

  if (provider === 'mock') {
    const r = await fetch('http://localhost:8787/mock-ats/events', {
      headers: { authorization: `Bearer ${accessToken}` }
    });
    const data = await r.json();
    return res.json({ provider, events: data.events });
  }

  return res.json({ provider, events: [], note: `Implement ${provider} adapter here.` });
});

apiRouter.get('/health', (req, res) => res.json({ ok: true }));
