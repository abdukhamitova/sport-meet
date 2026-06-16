# SportMeet

A Flutter mobile application for discovering and joining local sports events. Users can browse events, connect with other athletes, chat, and manage their sports profile.

## Tech Stack

- **Flutter** — cross-platform mobile (Android & iOS)
- **BLoC** — state management
- **Supabase** — backend (auth, database, real-time)
- **go_router** — navigation
- **Google Fonts** — typography
- **image_picker** — profile photo upload

## Features

- **Auth** — sign up / login via Supabase
- **Events** — browse and join local sports events
- **Feed** — activity feed from followed users
- **Chat** — real-time messaging between users
- **Profile** — user profile with avatar and sports preferences

## Project Structure

```
lib/
├── core/            # Theme, constants, shared utilities
├── features/
│   ├── auth/        # Login & registration
│   ├── events/      # Events browsing and creation
│   ├── feed/        # Activity feed
│   ├── chat/        # Real-time chat
│   └── profile/     # User profile
├── main.dart
└── router.dart
```

## Getting Started

```bash
git clone https://github.com/abdukhamitova/sport-meet.git
cd sport-meet
flutter pub get
flutter run
```

## Requirements

- Flutter 3.11+
- Dart 3.x
- Supabase project (add `.env` with your credentials)
