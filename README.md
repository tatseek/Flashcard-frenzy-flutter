# Flashcard Frenzy — Flutter

A real-time multiplayer trivia battle app built with Flutter.

## Background

I already had a working web version of this project built with Next.js, with the backend and MongoDB database already in place. I used this as an opportunity to practice Flutter by converting it into a mobile app — focusing on layout building, state management, and REST API integration in Flutter.

The backend was not rebuilt — the existing Next.js API (deployed on Vercel) and MongoDB database were reused as-is. All the Flutter work was done from scratch.

## What I practised

- Building responsive layouts in Flutter
- Bottom navigation and screen switching
- State management using Provider
- REST API integration with a live backend
- Local storage with SharedPreferences (match history)
- Real-time polling to sync game state across players
- Building and releasing an Android APK

## Tech Stack

| Layer | Technology |
|---|---|
| Mobile App | Flutter (Dart) |
| Backend | Next.js (pre-existing) |
| Database | MongoDB Atlas (pre-existing) |
| Realtime sync | Supabase (pre-existing) |
| Deployment | Vercel (backend), APK (Android) |

## Features

- Create or join a multiplayer game room via a room code
- Real-time trivia questions with a 15 second timer
- Speed-based scoring — faster answers earn more points
- Live leaderboard during the game
- Match history saved locally on device
- Bottom navigation between Create Game, Join Game and Match History

## Running Locally

1. Clone the repo
2. Copy `lib/core/constants.example.dart` to `lib/core/constants.dart` and fill in your credentials
3. Run `flutter pub get`
4. Start the backend locally or point `baseUrl` to the deployed Vercel URL
5. Run `flutter run`

## Building the APK

```bash
flutter clean
flutter pub get
flutter build apk --release
```

APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`
