# Luna - Product Requirements Document

## Overview

Luna is an iOS app where a chatbot matchmaker named Luna gets to know users through a voice-first conversational interface and sets them up on blind dates at specific times and places. Luna's personality is that of the popular girl from school who became your best friend and genuinely wants to help you find your match. The default interaction is text-based chat, with a voice mode toggle available for users who prefer to speak.

---

## Core Concept

Luna is not a traditional swipe-based dating app. There are no profiles to browse and no matches to manage. Instead, users have an ongoing conversation with Luna, an AI matchmaker — primarily through voice. Luna learns about the user, curates matches behind the scenes, and arranges blind dates when she finds someone right.

---

## User Experience

### 1. Onboarding

The onboarding begins with phone verification, then transitions to Luna's conversational interface. Luna texts the user as if she's a friend getting to know them for the first time.

**Flow:**

0. **Phone Verification** - Before anything else, users verify their phone number via SMS (Firebase Phone Auth). They enter their number, receive a 6-digit code, and verify it. This serves as the app's primary authentication and ensures real users on the waitlist.
1. **Name** - Luna opens the conversation by introducing herself and asking the user's name.
2. **Age** - Luna asks how old the user is.
3. **Gender** - Luna asks the user's gender.
4. **Dating gender preference** - Luna asks what gender(s) the user is interested in dating.
5. **Dating intentions** - Luna asks what the user is looking for in a match. This is open-ended and conversational. Luna should draw out descriptors about the type of person the user hopes to meet (personality traits, lifestyle, interests, values, etc.). Luna may ask follow-up questions to get a richer picture.
6. **Photos** - Luna asks the user to share 3-4 photos of themselves. The app should present a native photo picker when the user taps to add photos.
7. **Push notifications** - Luna asks the user if they'd like her to send push notifications so she can reach them when she has a match or a question. If the user says yes, the app triggers the iOS push notification permission prompt.

**Design notes:**
- The entire onboarding should feel like a natural text conversation, not a form.
- Luna's tone is warm, casual, and enthusiastic. She uses the energy of a well-connected friend who's excited to help.
- Each question should be its own message bubble with a brief pause between messages to simulate real texting cadence.
- The user responds via a standard text input field at the bottom of the screen.
- For structured inputs (gender, dating preferences), the app may present quick-reply buttons in addition to free-text input to make it easy while keeping the conversational feel.

### 2. Waitlist

After onboarding is complete, Luna transitions the user to a waitlist state. Users should be informed that if they're in New York Luna should be in contact soon. If they're in another city Luna has to wait for a few more people to join the waitlist before having enough people to start matching.

**Flow:**

1. Luna wraps up the onboarding conversation with a message along the lines of: *"Okay, I've got a great sense of who you are. I'm going to get to work finding someone perfect for you. I'll message you when I have someone who's right or when I have more questions. Talk soon!"*
2. The user remains on a single chat screen with Luna. There is no separate "waitlist" screen. The chat simply goes quiet until Luna has something to share.
3. Luna may re-engage at any time to ask follow-up questions, share updates, or propose a date.
4. If the user continues to message Luna then Luna will engage on learning more about what the user

### 3. Ongoing Conversation with Luna

After onboarding and during the waitlist, the user can message Luna at any time. Luna is always available to chat.

**Luna's personality:**
- Feels like the popular girl from school who became your best friend.
- Warm, confident, socially savvy, and genuinely invested in the user's love life.
- Uses casual, friendly language. Not robotic or formal.
- Shares her intention openly: her goal is to set the user up on "blind" dates with people at specific times and places.

**Luna's capabilities in conversation:**
- Answer questions about how Luna works.
- Revisit or update the user's preferences and profile info.
- Ask the user follow-up questions to refine her understanding.
- Propose a blind date (time, place, and minimal info about the match).
- Debrief after a date to learn how it went and improve future matches.

---

## Screens

### Navigation
- The app uses a hamburger menu (slide-out side menu) accessed via a ☰ icon in the top-left of the header.
- The top item in the menu is "Luna" which takes the user to the main conversation screen.
- Additional pages will be added to this menu over time.
- The app is fullscreen — content extends edge-to-edge with proper safe area handling.

### Shared Header
- A shared header bar sits at the top of the app across both voice and text modes.
- Left side: hamburger menu button (☰) + Luna avatar + "Luna" title + "Your matchmaker" subtitle.
- Right side: voice/text mode toggle — a segmented control with mic icon (voice) and keyboard icon (text).
- Switching modes is instant and shares the same conversation history and ViewModel.

### Voice Screen
- An alternative interaction mode toggled from the header. Dark gradient background (black → purple).
- **Top area**: Luna's last response displayed as centered white text (scrollable if long, max ~200pt height).
- **Center area**: User's live transcription appears while recording.
- **Bottom area**: Large hold-to-talk mic button (purple/pink gradient, glows when active). Waveform animation appears above the button during recording.
- **Transcript button**: Small "Transcript" button below the mic opens a sheet with full conversation history (reuses MessageBubbleView).
- **Quick reply chips**: Appear above the mic button during onboarding stages that have structured options (gender, dating preference, notifications).
- **Photo button**: Appears when Luna asks for photos, above the mic button.
- Luna's responses are spoken aloud via text-to-speech.

### Text Screen (Default)
- The default interaction mode. Standard iMessage-style chat interface.
- Luna's messages appear on the left. User's messages appear on the right.
- Text input field with send button at the bottom.
- Photo attachment button for sharing photos.
- Quick-reply buttons appear inline when Luna asks structured questions (e.g., gender selection, yes/no for notifications).

### Photo Picker
- Native iOS photo picker triggered when Luna asks for photos or when the user taps the photo attachment button.
- User can select 3-4 photos.
- Selected photos appear as image bubbles in the chat.

### Push Notification Permission
- Standard iOS system prompt, triggered after the user agrees to notifications in the chat.

---

## Data Model

### User Profile
| Field | Type | Description |
|---|---|---|
| id | UUID | Unique user identifier |
| name | String | User's first name |
| age | Int | User's age |
| gender | String | User's gender |
| dating_gender_preference | String | Gender(s) the user wants to date |
| dating_intentions | String | Free-text description of what the user is looking for |
| photos | [Image] | 3-4 user photos |
| push_notifications_enabled | Bool | Whether the user opted into push notifications |
| onboarding_complete | Bool | Whether onboarding has been completed |
| created_at | Date | Account creation timestamp |

### Message
| Field | Type | Description |
|---|---|---|
| id | UUID | Unique message identifier |
| sender | Enum (luna, user) | Who sent the message |
| content | String | Text content of the message |
| image | Image? | Optional image attachment |
| quick_replies | [String]? | Optional quick-reply options to display |
| timestamp | Date | When the message was sent |

---

## Technical Considerations

### AI / LLM Integration
- Luna's responses are powered by an LLM (e.g., Claude API) with a system prompt that defines her personality, goals, and the current state of the conversation.
- The system prompt should encode Luna's persona (popular-girl-best-friend energy), her matchmaking goal, and context about what she already knows about the user.
- Conversation history is passed as context for each response.

### Backend
- A backend service is needed to store user profiles, conversation history, and manage the matchmaking logic.
- Push notification delivery via APNs (Apple Push Notification service).

### Voice
- Speech-to-text via Apple's `SFSpeechRecognizer` + `AVAudioEngine` for hold-to-talk input.
- Text-to-speech via `AVSpeechSynthesizer` for Luna's spoken responses.
- Audio session coordination: `.record` mode during mic input, `.playback` mode for TTS — never simultaneous (hold-to-talk design guarantees this).
- Voice-aware system prompt: when in voice mode, Luna avoids emoji and keeps responses natural for speech.
- Requires `NSMicrophoneUsageDescription` and `NSSpeechRecognitionUsageDescription` permission keys.

### iOS App
- Built in Swift/SwiftUI targeting iOS 14.0+.
- Text mode as the default interface, voice mode as a toggle option.
- Shared ViewModel architecture — both voice and text views share the same `ChatViewModel`.
- Local persistence of conversation history for offline access.
- Photo upload and storage.

---

## MVP Scope

For the initial build, the MVP includes:

1. **Voice-first interface** - Hold-to-talk voice input with live transcription and Luna's responses spoken aloud via TTS.
2. **Text interface** - iMessage-style chat screen as secondary mode, toggled via header control.
3. **Onboarding flow** - Luna-driven conversational onboarding collecting all required user info (works in both voice and text modes).
4. **Photo upload** - Ability to attach and display photos in chat.
5. **Push notification opt-in** - Conversational prompt + iOS system permission.
6. **Waitlist state** - Post-onboarding message from Luna, conversation remains available.
7. **Luna AI responses** - LLM-powered responses maintaining Luna's persona throughout the conversation.
8. **Shared conversation** - Voice and text modes share the same conversation history and state.

**Out of scope for MVP:**
- Actual matchmaking algorithm / matching with other users.
- Date scheduling and logistics.
- Payment / subscription.
- User authentication (sign-up/login beyond onboarding).
- Backend infrastructure (MVP can be a self-contained iOS app with local storage and direct LLM API calls).

---

## Open Questions

1. **Waitlist details** - The original description of the waitlist experience was partially cut off. Is the above interpretation correct, or is there additional waitlist behavior to define?
2. **Authentication** - How do users sign up / log back in? Phone number? Apple ID? Email?
3. **Match presentation** - When Luna proposes a blind date, how much info does she share about the match? Name? Photo? Or truly blind?
4. **Backend vs. local** - Should the MVP have a backend, or should it be a self-contained app that talks directly to the LLM API?
5. **Monetization** - Any plans for how the app will be monetized?
