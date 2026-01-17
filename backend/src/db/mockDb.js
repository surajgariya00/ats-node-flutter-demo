import { nanoid } from 'nanoid';

export const db = {
  connections: new Map(),
  mockAts: {
    tokens: new Set(),
    jobs: [
      { id: 'job_001', title: 'Senior Flutter Engineer', location: 'Remote', department: 'Engineering', status: 'open' },
      { id: 'job_002', title: 'Backend Platform Engineer', location: 'Bengaluru', department: 'Engineering', status: 'open' },
      { id: 'job_003', title: 'Talent Acquisition Partner', location: 'Delhi', department: 'Talent', status: 'open' }
    ],
    candidates: [
      { id: 'cand_001', name: 'Priya Nair', email: 'priya.nair@example.com', stage: 'Applied', jobId: 'job_001' },
      { id: 'cand_002', name: 'Arjun Mehta', email: 'arjun.mehta@example.com', stage: 'Screen', jobId: 'job_002' },
      { id: 'cand_003', name: 'Sana Khalid', email: 'sana.khalid@example.com', stage: 'Interview', jobId: 'job_001' }
    ],
    applications: [
      {
        id: 'app_001',
        jobId: 'job_001',
        candidateId: 'cand_001',
        jobTitle: 'Senior Flutter Engineer',
        candidateName: 'Priya Nair',
        candidateEmail: 'priya.nair@example.com',
        stage: 'Applied',
        createdAt: '2024-07-01T09:00:00Z'
      },
      {
        id: 'app_002',
        jobId: 'job_002',
        candidateId: 'cand_002',
        jobTitle: 'Backend Platform Engineer',
        candidateName: 'Arjun Mehta',
        candidateEmail: 'arjun.mehta@example.com',
        stage: 'Screen',
        createdAt: '2024-07-02T10:30:00Z'
      },
      {
        id: 'app_003',
        jobId: 'job_001',
        candidateId: 'cand_003',
        jobTitle: 'Senior Flutter Engineer',
        candidateName: 'Sana Khalid',
        candidateEmail: 'sana.khalid@example.com',
        stage: 'Interview',
        createdAt: '2024-07-03T14:15:00Z'
      }
    ],
    events: []
  }
};

export function createConnection({ provider, accessToken }) {
  const connectionId = nanoid();
  db.connections.set(connectionId, {
    provider,
    accessToken,
    createdAt: new Date().toISOString()
  });
  return connectionId;
}
