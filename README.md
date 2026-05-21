# HeadHunter

A Flutter recruitment app for **employees** (job seekers) and **recruiters**. Employees browse companies, apply for jobs, and message recruiters. Recruiters explore registered employee accounts, save favorites, and chat in real time.

Firebase project: **`headhunter-application`**

## Features

### Employee

- Explore companies and job categories
- Search and filter jobs
- Book appointments (applications with optional meeting time)
- **Chat** with recruiters (Firebase users with role `recruiter`)
- Swipe left to remove appointments
- Account settings (theme, accent color)

### Recruiter

- **Explore** real employee accounts from Firestore (not mock profiles only)
- Save / hide candidates, open profiles, start chats
- **Chat** list of employees to message
- Account settings

### Shared

- Email/password auth with role at sign-up (`employee` or `recruiter`)
- Firestore-backed 1:1 chat (room id = two sorted user UIDs)
- Local persistence (Drift/SQLite + SharedPreferences) for favorites, applications, search history

## Tech stack

| Layer | Tools |
|--------|--------|
| UI | Flutter, Material 3, Riverpod, GoRouter |
| Local data | Drift (SQLite), SharedPreferences |
| Backend | Firebase Auth, Cloud Firestore, Cloud Functions |
| Functions tests | TypeScript (`functions/`), Flutter integration tests (`test/`) |

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3.3+)
- [Firebase CLI](https://firebase.google.com/docs/cli) (`npm install -g firebase-tools`)
- Node.js 20 (for Cloud Functions)
- Android Studio (for emulator; API 34 platform recommended)
- A Firebase project on the **Blaze** plan if you deploy Functions (Firestore works on Spark for development)

## Quick start

```bash
git clone <your-repo-url>
cd headhunter
flutter pub get
flutter run
```

Choose a device (Chrome, Android emulator, etc.). On first launch, sign up and pick **Employee** or **Recruiter**.

### Firebase (first time)

1. Open [Firebase Console](https://console.firebase.google.com/project/headhunter-application) for `headhunter-application`.
2. Enable **Authentication → Email/Password**.
3. Create a **Firestore** database.
4. Deploy security rules from this repo:

   ```bash
   firebase login
   firebase deploy --only firestore:rules
   ```

5. Optional: generate full platform config (Android/iOS) if you target more than web:

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

   Web config is already in `lib/firebase_options.dart`.

### Two accounts for chat testing

Use two different emails (e.g. in Chrome and an incognito window):

| Account | Role at sign-up |
|---------|------------------|
| `employee@test.com` | Employee |
| `recruiter@test.com` | Recruiter |

Each sign-up creates `users/{uid}` in Firestore with `email`, `displayName`, and `role`. Both sides appear in each other’s **Chat** tab.

## Run on Android emulator

The project uses `compileSdk 34` and Android Gradle Plugin 8.1.

```bash
flutter clean
flutter pub get
flutter run
```

Install **Android SDK Platform 34** in Android Studio if the build asks for it.

## App icons

Place your PNGs in `assets/app_icon/`:

| File | Size |
|------|------|
| `icon_512.png` | 512×512 |
| `icon_192.png` | 192×192 |
| `icon_144.png` | 144×144 |
| `icon_96.png` | 96×96 |
| `icon_72.png` | 72×72 |

Then **copy** them into Android, web, and the login screen (editing only `assets/app_icon/` is not enough):

```bash
chmod +x scripts/setup_app_icons.sh
./scripts/setup_app_icons.sh
```

Restart the app:

- **Chrome:** stop `flutter run`, start again, then hard refresh (`Cmd+Shift+R`) or empty cache for localhost. If the tab icon is still old, bump `?v=` in `web/index.html` favicon links.
- **Android:** full restart or reinstall if the launcher icon does not update.

## Testing

### Flutter tests

```bash
# All tests (including widget/golden tests under test/)
flutter test

# Firebase Functions integration (see below)
flutter test test/firebase_functions_test.dart
```

### Firebase Functions (Flutter)

Integration tests call `healthCheck` and `validateProfile` on the local emulator when port **5001** is open.

**Terminal 1:**

```bash
cd functions
npm install
npm run build
firebase emulators:start --only functions
```

**Terminal 2:**

```bash
flutter test test/firebase_functions_test.dart
```

Without the emulator you get **2 passing** unit tests and **3 skipped** integration tests (`+2 ~3`) — that is normal.

Force integration tests:

```bash
flutter test test/firebase_functions_test.dart \
  --dart-define=RUN_FIREBASE_INTEGRATION_TESTS=true
```

### Cloud Functions (Node)

```bash
cd functions
npm test
```

### Emulators (Functions + Firestore + UI)

```bash
firebase emulators:start
```

Emulator UI: http://localhost:4000

## Deploy

```bash
# Firestore rules only
firebase deploy --only firestore:rules

# Cloud Functions (requires Blaze)
cd functions && npm run build
firebase deploy --only functions
```

## Project structure

```
headhunter/
├── lib/
│   ├── main.dart              # App entry, GoRouter, Firebase init
│   ├── home.dart              # Shell + bottom navigation
│   ├── screens/               # Login, explore, jobs, chat, appointments, account
│   ├── components/            # Cards, auth form, chat UI, swipe-to-delete
│   ├── models/                # User, chat, applications, companies, candidates
│   ├── services/              # Persistence, user directory, Cloud Functions client
│   ├── data/                  # Drift database + repository
│   └── providers.dart         # Riverpod providers
├── functions/                 # Cloud Functions (TypeScript) + npm tests
├── test/
│   ├── firebase_functions_test.dart
│   └── helpers/firebase_test_setup.dart
├── assets/                    # Images, app icons source files
├── android/                   # Android app (SDK 34)
├── web/                       # PWA icons + favicon
├── firestore.rules            # Security rules
├── firebase.json              # Firebase project config + emulators
└── scripts/setup_app_icons.sh
```

## Cloud Functions

| Function | Type | Description |
|----------|------|-------------|
| `healthCheck` | Callable | Returns `{ status: 'ok', ... }` |
| `validateProfile` | Callable | Validates email, displayName, role |
| `syncChatLastMessage` | Firestore trigger | Updates `chats/{roomId}` when a message is created |

## Firestore layout (main paths)

```
users/{uid}                    # profile: email, displayName, role
users/{uid}/applications/...   # optional sync target
chats/{uidA_uidB}              # room metadata, lastMessage
chats/{uidA_uidB}/messages/... # chat messages
```

Chat room ids use **sorted Firebase UIDs**, not company or mock candidate ids.

## Troubleshooting

| Issue | What to try |
|-------|-------------|
| Wrong UI after login (always employee) | Sign out; check `users/{uid}` has `role: "recruiter"` or `"employee"` in Firestore |
| Chat list empty | Other role must have signed up; deploy `firestore.rules` |
| Appointments empty after apply | Apply from a company page; data is in SharedPreferences + local DB |
| Android `android-35` / aapt2 error | Project uses SDK **34**; avoid forcing API 35 on old Gradle |
| Functions tests skipped (`~3`) | Start `firebase emulators:start --only functions` |

## License

Private / educational use — see repository owner for terms.
