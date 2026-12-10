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

## Demo mode

Debug builds (what Xcode installs on a plugged-in phone) run in demo mode:

- Phone verification is skipped and nothing is synced to Firestore.
- At the photos step, a **Use sample photos** button fills in stock photos.
- After onboarding, Luna comes back "2 days later" with mock match intros: a profile card, a personalized pitch from Claude, and buttons to ask more, say yes (Luna books a blind date) or pass (Luna asks why and introduces someone else).
- **Restart demo** in the side menu starts over.

Run `./scripts/fetch-demo-photos.sh` once to download the stock photos (Unsplash). Without them, the app shows placeholders.

> Note: the Claude API key is currently bundled into the app. Before release, route Claude calls through a backend (e.g. a Firebase Function) so the key isn't shipped to devices.
