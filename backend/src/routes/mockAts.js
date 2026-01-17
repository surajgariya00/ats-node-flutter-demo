import express from 'express';

import {
  authorizeToken,
  issueToken,
  listJobs,
  listCandidates,
  listEvents,
  listApplicationsByJob,
  listApplicationsByCandidate,
  updateCandidateStage,
  createJob,
  applyToJob,
  simulateEvent
} from '../services/mockAtsService.js';

export const mockAtsRouter = express.Router();

function mockAuth(req, res, next) {
  const h = req.header('authorization') || '';
  const token = h.startsWith('Bearer ') ? h.slice('Bearer '.length) : '';
  if (!token || !authorizeToken(token)) {
    return res.status(401).json({ error: 'Unauthorized (mock ATS)' });
  }
  req.mockToken = token;
  next();
}

mockAtsRouter.get('/oauth/authorize', (req, res) => {
  const { redirect_uri, state } = req.query;
  const code = `code_${Math.random().toString(36).slice(2, 12)}`;
  const redirect = `${redirect_uri}?code=${encodeURIComponent(code)}&state=${encodeURIComponent(state || '')}`;
  res.type('html').send(`
    <html>
      <body style="font-family: Arial; padding: 24px;">
        <h2>Mock ATS Consent Screen</h2>
        <p>This is a fake OAuth consent screen.</p>
        <p><a href="${redirect}">Click here to approve and redirect back</a></p>
        <p style="color:#666; margin-top:16px;">Redirect URL: ${redirect_uri}</p>
      </body>
    </html>
  `);
});

mockAtsRouter.post('/oauth/token', (req, res) => {
  const { grant_type, code } = req.body || {};
  if (grant_type !== 'authorization_code' || !code) {
    return res.status(400).json({ error: 'Invalid grant' });
  }

  const access_token = issueToken();
  res.json({ access_token, token_type: 'bearer', expires_in: 3600 });
});

mockAtsRouter.get('/jobs', mockAuth, (req, res) => {
  res.json({ jobs: listJobs() });
});

mockAtsRouter.post('/jobs', mockAuth, (req, res) => {
  const { title, department, location } = req.body || {};
  if (!title || !department || !location) {
    return res.status(400).json({ error: 'title, department, and location required' });
  }
  const result = createJob({ title, department, location });
  res.json({ ok: true, job: result.job, event: result.event });
});

mockAtsRouter.get('/candidates', mockAuth, (req, res) => {
  res.json({ candidates: listCandidates() });
});

mockAtsRouter.post('/candidates/:id/stage', mockAuth, (req, res) => {
  const { id } = req.params;
  const { stage } = req.body || {};
  if (!stage) return res.status(400).json({ error: 'stage required' });

  const result = updateCandidateStage(id, stage);
  if (!result) return res.status(404).json({ error: 'Candidate not found' });
  res.json({ ok: true, candidate: result.candidate, event: result.event });
});

mockAtsRouter.get('/applications', mockAuth, (req, res) => {
  const { jobId } = req.query || {};
  if (!jobId) return res.status(400).json({ error: 'jobId is required' });
  res.json({ applications: listApplicationsByJob(jobId) });
});

mockAtsRouter.get('/candidate-applications', mockAuth, (req, res) => {
  const { candidateId } = req.query || {};
  if (!candidateId) return res.status(400).json({ error: 'candidateId is required' });
  res.json({ applications: listApplicationsByCandidate(candidateId) });
});

mockAtsRouter.post('/apply', mockAuth, (req, res) => {
  const { jobId, candidate } = req.body || {};
  if (!jobId || !candidate?.name || !candidate?.email) {
    return res.status(400).json({ error: 'jobId and candidate {name, email} required' });
  }
  const result = applyToJob({ jobId, candidate });
  res.json({ ok: true, candidate: result.candidate, application: result.application, event: result.event });
});

mockAtsRouter.get('/events', mockAuth, (req, res) => {
  res.json({ events: listEvents() });
});

mockAtsRouter.post('/simulate/event', mockAuth, (req, res) => {
  const event = simulateEvent();
  res.json({ ok: true, event });
});
