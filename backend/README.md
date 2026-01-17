# ATS Integration Demo (Backend)

This Node.js app simulates:
- Your product backend (`/api/*`)
- A mock ATS vendor (`/mock-ats/*`)

## Run

```bash
cd backend
npm i
npm run dev
```

Server: `http://localhost:8787`

## Core flow

1. Flutter app calls `GET /api/providers`
2. Start mock OAuth: `POST /api/connections/start` (provider: `mock`)
3. Open the returned `authUrl` in a browser → it redirects to your redirect URI with `code`
4. Exchange `code` via `POST /api/connections/callback` to create a `connectionId`
5. Use header `x-connection-id: <connectionId>` for:
   - `GET /api/sync/jobs`
   - `GET /api/sync/candidates`
   - `POST /api/push/candidate-stage`
   - `GET /api/events`

## Real ATS notes

- Recruitee and Teamtailor are included as placeholders using **API token** connection via `POST /api/connections/api-token`.
- Implement each provider adapter inside `/api/sync/*` endpoints (or move to a clean adapter layer).
