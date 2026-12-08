# PlayConnect

A Flutter & Firebase mobile application for **sports turf discovery, atomic time-slot booking, and player matchmaking**, built with a Material 3 dark theme and lime-green (`#CCFF00`) accent.

## Features

- **Firebase Authentication (`AuthGate` & `AuthService`)**
  - Email/password registration and login with display name persistence.
  - Reactive auth state routing between `LoginScreen` and `MainNavigationShell`.
  - Secure logout with confirmation dialog from the Profile screen.
- **User Profile Persistence (`users/{uid}`)**
  - Automatic Firestore profile creation on registration and retrieval on login via `UserProfileService`.
  - Editable display name, phone, favorite sport, skill level, and bio synced to Firestore and Firebase Auth.
- **Turf Discovery & Atomic Slot Booking (`FirestoreBookingService`)**
  - Browse football and cricket venues with sport filtering (`Home`, `Turfs`, `TurfDetailsScreen`).
  - Atomic Firestore transactions across `bookings`, private `slot_locks/{turfId}__{slot}`, and public `slot_availability/{turfId}__{slot}` to prevent double bookings across concurrent users without exposing other users' IDs.
  - Cancel active reservations in `MyActivityScreen` to atomically release slot locks.
- **Player Matchmaking (`FirestoreMatchService`)**
  - Host new matches (`CreateMatchScreen`) with sport, turf, date, time, skill level, player capacity, and optional description.
  - Real-time match browsing (`MatchesScreen`), match details modal, atomic join/leave transactions, automatic `Open`/`Full` status updates, and host cancellation.

## Tech Stack

- **Frontend:** Flutter (Material 3, `ChangeNotifier` state management via `AppState`)
- **Backend / Cloud:** Firebase Core, Firebase Authentication, Cloud Firestore
- **Security & Testing:** Cloud Firestore Security Rules (`firestore.rules`), Firebase Emulator Suite (`@firebase/rules-unit-testing`), Flutter unit tests (`flutter_test`)

## Project Structure

```text
playconnect/
├── lib/
│   ├── data/                  # Sample turf & fallback fixture data
│   ├── models/                # Turf, Booking, Match, UserProfile models
│   ├── screens/               # Login, Home, Turfs, TurfDetails, Matches, CreateMatch, MyActivity, Profile
│   ├── services/              # AuthService, UserProfileService, FirestoreBookingService, FirestoreMatchService
│   ├── state/                 # AppState (ChangeNotifier + Firestore stream coordinator)
│   ├── widgets/               # TurfCard, MatchCard, MatchActions, SportFilter, EmptyState
│   ├── app.dart               # Theme, AuthGate, and MainNavigationShell
│   └── main.dart              # Firebase initialization and app entry point
├── test/                      # Flutter unit tests (booking_service_test, match_service_test)
├── firestore.rules            # Cloud Firestore Security Rules
├── firestore_tests/           # Firestore Emulator security rules test suite (27 tests)
└── firebase.json              # FlutterFire & local Emulator configuration
```

## Firestore Collections

- `users/{uid}` — Owner-only user profile documents.
- `bookings/{bookingId}` — Private booking records owned by `userId`.
- `slot_locks/{turfId}__{slot}` — Owner-readable atomic lock documents preventing concurrent double bookings.
- `slot_availability/{turfId}__{slot}` — Public-to-authenticated-users availability flags (`turfId`, `slot`, `isActive`) without `userId` or `bookingId`.
- `matches/{matchId}` — Matchmaking lobbies with atomic participant join/leave and host cancellation rules.

## Getting Started

### Prerequisites
- Flutter SDK (`^3.12.2` Dart SDK)
- Node.js & Firebase CLI (optional, for running local Firestore Emulator rules tests)

### Run the App

```bash
flutter pub get
flutter run
```

### Verification & Tests

```bash
# Static analysis
flutter analyze

# Flutter service unit tests
flutter test test/booking_service_test.dart test/match_service_test.dart

# Firestore Security Rules tests (requires Firebase CLI & Java)
cd firestore_tests && npm install && cd ..
firebase emulators:exec --only firestore --project playconnect-b6e0e "cd firestore_tests && node --test rules.test.mjs"
```

### Deploying Firestore Rules

```bash
firebase deploy --only firestore:rules --project playconnect-b6e0e
```
