# ATS Integration Demo (Flutter + Node.js)

This demo shows the standard architecture:

**Flutter app → Your backend → ATS**

Why?
- ATS secrets/tokens must NOT live in the mobile app.
- Webhooks need a server endpoint.
- Refresh tokens + encryption + auditing belong on the backend.

## What’s inside
- `backend/` Node.js Express server that includes:
  - `/api/*` your product-style API
  - `/mock-ats/*` a fake ATS vendor so you can test immediately
- `flutter_client/` Flutter source (Riverpod + GoRouter) to call `/api/*`

## Quick start

### 1) Run backend
```bash
cd backend
npm i
npm run dev
```

### 2) Run Flutter app
Create a Flutter project, then copy the `flutter_client` contents:
```bash
flutter create ats_demo_app
cd ats_demo_app
# copy flutter_client/lib -> lib
# copy flutter_client/pubspec.yaml -> pubspec.yaml
flutter pub get
flutter run
```

## Demo flow
1) In app → Connect ATS → Start Mock OAuth
2) Open auth URL in browser → click approve
3) Copy `code=...` from redirect URL and paste back in app
4) Sync Jobs / Candidates
5) Update candidate stage → generates an event
6) View Events
