import { nanoid } from 'nanoid';
import { db } from '../db/mockDb.js';

export function authorizeToken(token) {
  return db.mockAts.tokens.has(token);
}

export function issueToken() {
  const accessToken = `mock_access_${nanoid(18)}`;
  db.mockAts.tokens.add(accessToken);
  return accessToken;
}

export function listJobs() {
  return db.mockAts.jobs;
}

export function listCandidates() {
  return db.mockAts.candidates;
}

export function listEvents() {
  return db.mockAts.events.slice(0, 50);
}

function hydrateApplication(app) {
  const job = findJob(app.jobId);
  const candidate = findCandidate(app.candidateId);
  return {
    ...app,
    jobTitle: app.jobTitle || job?.title,
    candidateName: app.candidateName || candidate?.name,
    candidateEmail: app.candidateEmail || candidate?.email
  };
}

export function listApplicationsByJob(jobId) {
  return db.mockAts.applications
    .filter((app) => app.jobId === jobId)
    .map(hydrateApplication);
}

export function listApplicationsByCandidate(candidateId) {
  return db.mockAts.applications
    .filter((app) => app.candidateId === candidateId)
    .map(hydrateApplication);
}

export function findJob(jobId) {
  return db.mockAts.jobs.find((job) => job.id === jobId);
}

export function findCandidate(candidateId) {
  return db.mockAts.candidates.find((cand) => cand.id === candidateId);
}

export function updateCandidateStage(candidateId, stage) {
  const cand = findCandidate(candidateId);
  if (!cand) return null;
  cand.stage = stage;

  const evt = {
    id: `evt_${nanoid(10)}`,
    type: 'candidate.stage_updated',
    createdAt: new Date().toISOString(),
    payload: { candidateId, stage }
  };
  db.mockAts.events.unshift(evt);

  return { candidate: cand, event: evt };
}

export function createJob({ title, department, location }) {
  const job = {
    id: `job_${nanoid(6)}`,
    title,
    department,
    location,
    status: 'open'
  };
  db.mockAts.jobs.unshift(job);

  const evt = {
    id: `evt_${nanoid(10)}`,
    type: 'job.created',
    createdAt: new Date().toISOString(),
    payload: { jobId: job.id, title: job.title }
  };
  db.mockAts.events.unshift(evt);

  return { job, event: evt };
}

export function applyToJob({ jobId, candidate }) {
  const cand = {
    id: `cand_${nanoid(6)}`,
    name: candidate.name,
    email: candidate.email,
    stage: 'Applied',
    jobId
  };
  db.mockAts.candidates.unshift(cand);

  const application = {
    id: `app_${nanoid(6)}`,
    jobId,
    candidateId: cand.id,
    jobTitle: findJob(jobId)?.title,
    candidateName: cand.name,
    candidateEmail: cand.email,
    stage: 'Applied',
    createdAt: new Date().toISOString()
  };
  db.mockAts.applications.unshift(application);

  const evt = {
    id: `evt_${nanoid(10)}`,
    type: 'application.created',
    createdAt: new Date().toISOString(),
    payload: { jobId, candidateId: cand.id }
  };
  db.mockAts.events.unshift(evt);

  return { candidate: cand, application, event: evt };
}

export function simulateEvent() {
  const evt = {
    id: `evt_${nanoid(10)}`,
    type: 'job.created',
    createdAt: new Date().toISOString(),
    payload: { jobId: `job_${nanoid(6)}`, title: 'New Role (Simulated)' }
  };
  db.mockAts.events.unshift(evt);
  return evt;
}
