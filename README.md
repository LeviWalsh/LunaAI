# LunaAI

Luna is an iOS dating app where an AI matchmaker named Luna gets to know you over chat (or voice) and sets you up on blind dates. See [PRD.md](PRD.md) for the full product spec.

## What's here

- `Luna/` – SwiftUI iOS app (Xcode project: `Luna.xcodeproj`). Firebase (phone auth, Firestore) via Swift Package Manager; Claude API for Luna's conversation.
- `dashboard/` – static web admin dashboard that reads users and chats from Firestore.

## Setup

These files hold secrets and are git-ignored. Create them locally before building:

1. `Luna/Config.plist` – copy `Luna/Config.example.plist` and set `CLAUDE_API_KEY`.
2. `Luna/GoogleService-Info.plist` – download from Firebase Console > Project Settings > iOS app.
3. `dashboard/app.js` – paste your Firebase web config into `firebaseConfig`.

> Note: the Claude API key is currently bundled into the app. Before release, route Claude calls through a backend (e.g. a Firebase Function) so the key isn't shipped to devices.
