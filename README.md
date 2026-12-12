# Screenora — Flutter (Android)

A Flutter/Dart rewrite of the Screenora web prototype: a digital-wellbeing app
for personal use and families. It runs fully offline today (data is saved on
the phone) and is structured so you can plug in your backend by swapping a few
classes.

## Features

| Area | What it does |
| --- | --- |
| **Sign in** | Email / password, Google (needs the server; hidden without it), or link a child device by QR scan or pairing code. |
| **Overview** | Today's screen-time ring vs. daily goal, this week's and last week's daily screen time (read from the phone's usage history), top apps, featured schedule. |
| **App limits** | Daily goal, search + category filters, per-app limit / block / remove. |
| **Schedules** | Create, edit, toggle and remove time-away schedules (start, end, days). Every app is blocked while one runs. |
| **Children** | Parent mode: child profiles with QR pairing, device alerts, per-child limits and schedules. |
| **Settings / Profile** | Light & dark theme, reminders, family mode, password change, sign out, delete account. |
| **Notifications** | Bell panel built from live data: a reminder for the featured schedule, and an alert for each app that reached its limit today. Swipe left to delete, tap to jump to the related screen. |

## Run it

Requirements: Flutter 3.24 or newer, Android SDK, a device or emulator.

```bash
cd screenora
flutter pub get
flutter run            # debug on a connected Android device / emulator
flutter build apk      # release APK in build/app/outputs/flutter-apk/
flutter test           # unit tests
(cd android && ./gradlew :app:testDebugUnitTest)   # native tests (needs a JDK)
```

> If Android build files are ever reported missing (for example `gradlew`),
> run `flutter create --platforms=android .` inside the project. It only adds
> missing files and leaves `lib/` untouched.

Fonts (DM Sans and Manrope) load through `google_fonts`, which downloads them
on first launch. To work fully offline, add the `.ttf` files under
`assets/fonts/` and declare them in `pubspec.yaml`; `google_fonts` will use
the bundled copies.

## Project structure

```
assets/images/                In-app logo, light and dark (1x to 4x)
design/app_icon/              Full-size logos and the Play Store icon

lib/
├── main.dart                 Entry point
├── app.dart                  MaterialApp, themes, BlocProviders
├── app_dependencies.dart     ⭐ The ONE place that picks repository implementations
│
├── core/                     App-wide building blocks (no business logic)
│   ├── icons/                Line icons (AppIcon) and brand logos
│   ├── navigation/           Bottom-tab enum
│   ├── theme/                Colors (light/dark tokens) and ThemeData
│   └── utils/                Formatters, toast helper
│
├── data/
│   ├── models/               Plain Dart models with fromJson / toJson
│   ├── repositories/         ⭐ Abstract interfaces the app depends on
│   ├── api/                  Server implementations (used when API_URL is set)
│   ├── local/                Offline implementations (SharedPreferences + the device)
│   └── services/             Platform-channel wrappers (apps, blocker, device info, push)
│
├── state/                    Cubits (flutter_bloc), one folder each: <name>_cubit.dart + <name>_state.dart
│   ├── session/              Sign in / out, pairing, delete account
│   ├── screen_time/          Usage, limits, goal, schedules
│   ├── family/               Child profiles
│   ├── notifications/        Notifications panel
│   ├── settings/             Theme, language, reminders, family mode
│   ├── navigation/           Current tab
│   └── active_profile.dart           What the current user sees (parent vs child)
│
└── ui/
    ├── auth/                 Sign-in and child pairing screens
    ├── home/                 Shell with app bar, bottom nav, notifications, profile
    ├── overview/             Dashboard cards
    ├── app_limits/           Limits list, goal card, limit editor
    ├── schedules/            Schedule list and form
    ├── children/             Family roster and child detail (limits / schedules / device tabs)
    ├── settings/             Preferences and appearance
    ├── account/              Profile screen
    └── widgets/              Shared widgets (cards, buttons, badges, inputs…)
```

**Data flow:** `UI → cubit (state/) → repository interface (data/repositories/) → implementation (data/local/ today, your API later)`.
Screens never touch storage or HTTP directly.

## Connecting your backend

The server in `server/` already backs **accounts, child pairing and family
rules**. Run it (copy `server/.env.example` to `server/.env` and fill it in, create the database from `server/database/tables_creation.sql`, then `cd server && npm install && npm start`) and build the app
with its address:

```bash
flutter run --dart-define=API_URL=http://192.168.1.20:3000   # 10.0.2.2 from an emulator
```

With `API_URL` set, `lib/app_dependencies.dart` uses `ApiAuthRepository`,
`ApiFamilyRepository` and `SyncedScreenTimeRepository` (`lib/data/api/`);
without it, everything runs on the local (offline) repositories. The synced
repository keeps personal rules on the phone (so blocking works offline) and
backs them up to the account: changes are sent as they're made, ones that
couldn't be sent are retried at the next sign-in, and a new phone restores the
account's rules. Usage, permissions, the blocker and weekly activity stay
on the device. `server/database/tables_creation.sql` is the full current schema.

**Google sign-in** needs an OAuth Web client ID: set it as `GOOGLE_CLIENT_ID`
in `server/.env` and pass the same value to the app with
`--dart-define=GOOGLE_SERVER_CLIENT_ID=….apps.googleusercontent.com`. An
Android OAuth client (package `com.screenora.app` + the signing key's SHA-1)
must exist in the same Google Cloud project. `POST /account/google` verifies
the ID token, then signs in, links Google to the account with the same email,
or creates a password-less account (it can set a password later, and deleting
it is confirmed by picking the Google account again).

**Instant updates (push)** use Firebase Cloud Messaging. Put the Firebase
project's `android/app/google-services.json` in place, and on the server save
the service-account key (Firebase console → Project settings → Service
accounts) as `server/firebase-service-accounts.json` (git-ignored) and set
`FIREBASE_SERVICE_ACCOUNT=./firebase-service-accounts.json` in `server/.env`.
The server then sends data-only messages: `rules_changed` / `unlinked` to a
child phone when the parent edits its rules or unlinks it, `child_updated` to
the parent when a child links or reports its apps. Messages are received
natively (`PushService.kt`): a child phone fetches and applies the new rules
itself (`RemoteRules.kt`), even while Screenora is closed, and a running app
refreshes its screens. Without the key everything still works, and changes
show up when the app is opened. The push tokens are stored in
`account_push_token` and `child_device.fcm_token`.

To move the rest (settings, notifications) to the server,
write another `Api…Repository` that takes the shared `ApiClient`. It adds the
saved session's token to every request, and `ApiClient.errorFrom` turns an
error response into an `ApiException` with the server's message. Then swap it
in inside the `backendConfigured` branch of `app_dependencies.dart`.

### Endpoints the app uses

| Repository method | Endpoint |
| --- | --- |
| `AuthRepository.signIn / signUp` | `POST /account/login`, `POST /account/register` → `{token, name, mode}` |
| `changePassword / deleteAccount` | `PUT /account/update-password`, `DELETE /account/delete` |
| `setParentalMode` | `PUT /account/update-mode` `{mode}` → new token |
| `pairChildDevice(device, code)` | `POST /child/link` `{pairingCode, androidId, deviceName}` → `{deviceToken, profileId, childName}` |
| `FamilyRepository.fetchChildren` | `GET /child/profiles` (each with `dailyGoal`, `limits`, `schedules`, device name, last seen) |
| `addChild / removeChild` | `POST /child/profile` + `POST /child/profile/:id/pairing-code` · `DELETE /child/profile/:id` |
| `regeneratePairingCode / unlinkDevice` | `POST /child/profile/:id/pairing-code` · `DELETE /child/profile/:id/device` |
| `fetchChildApps` | `GET /child/profile/:id/packages` |
| `setDailyGoal` | `PUT /screen_limit/parental/:id` `{limit}` (0 = unlimited) |
| `setAppLimit` | `PUT` / `DELETE /app_limit/parental/:id/:packageName` `{limit}` (0 = blocked) |
| `saveSchedules` | `PUT /scheduled_window/parental/:id` `{schedules}` (replaces all) |
| `ScreenTimeRepository` (personal, synced) | `GET /account/rules` → `{dailyGoal, limits, schedules}` · `PUT` / `DELETE /app_limit/personal/:packageName` · `PUT /screen_limit/personal` · `PUT /scheduled_window/personal` `{schedules}` |
| `fetchForChild` (child device) | `GET /child/device/me` (name, parent email; 403 = unlinked) + `GET /child/device/rules` |
| `reportDevice` (child device) | `PATCH /child/device` (heartbeat) + `PUT /child/device/packages` when the app list changes |
| `registerPushToken / unregisterPushToken` | `PUT` / `DELETE /account/push-token` `{token}` (adult) · `PUT /child/device/push-token` `{token}` (child device) |

JSON shapes are exactly what each model's `toJson()` produces (see
`lib/data/models/`). Schedule times are `"HH:mm"`, weekdays are `0` (Sunday)
to `6` (Saturday), and an app limit of `null` means no rule, `0` means blocked.

## Notes on behaviour

- **Child devices are read-only.** A paired child sees the rules their parent
  set and their parent's email, and cannot unlink or sign out: only the parent
  can, with *Sign child out* on the child's card.
- **Rule changes reach a child device within seconds**, through a push
  message, whether Screenora is open, in the background or closed: the native
  side fetches and enforces the new rules on its own. If a push is missed
  (Doze, an aggressive battery saver), the blocker re-checks when the screen
  comes on, at most every 15 minutes. The apps don't poll the server: they
  refresh on push, on resume, and with a pull to refresh (Overview, App
  limits, Schedules, Children and a child's detail screen all support it).
- **Without a backend** any email and password sign in (the name given at
  sign-up is kept per email), and pairing only works on the same phone: create
  a child as the parent, sign out, then choose *Link a child device* and enter
  the code.
- **Usage comes from Android** (Usage Access): today's per-app time and the
  daily totals for this week and last week. Days older than the history
  Android keeps show no data. Off Android (tests, desktop) there are no apps
  and no history.
- App limits, the daily goal and schedules are enforced on the device by the
  native blocker. While a schedule runs every app is blocked, like past the
  daily goal (the launcher, Phone, Settings and Screenora stay usable).
  A schedule's days are the ones it starts on: Friday 22:00–07:00 ends on
  Saturday morning.
- Brand logos come from [Simple Icons](https://simpleicons.org) (CC0); the
  brands themselves belong to their owners.
