# Screenora — Flutter (Android)

A Flutter/Dart rewrite of the Screenora web prototype: a digital-wellbeing app
for personal use and families. It runs fully offline today (data is saved on
the phone) and is structured so you can plug in your backend by swapping a few
classes.

## Features

| Area | What it does |
| --- | --- |
| **Sign in** | Email / password, "Google" (demo), or link a child device by QR scan or pairing code (`DEMO-KIDS` opens a sample child). |
| **Overview** | Today's screen-time ring vs. daily goal, weekly bar chart, top apps, focus timer, featured schedule. |
| **App limits** | Daily goal, search + category filters, per-app limit / block / remove. |
| **Schedules** | Create, edit, toggle and remove time-away schedules with days and apps. |
| **Children** | Parent mode: child profiles with QR pairing, device alerts, per-child limits and schedules. |
| **Settings / Profile** | Light & dark theme, reminders, family mode, password change, sign out, delete account. |
| **Notifications** | Bell panel; swipe left to delete, tap to jump to the related screen. |

## Run it

Requirements: Flutter 3.24 or newer, Android SDK, a device or emulator.

```bash
cd screenora
flutter pub get
flutter run            # debug on a connected Android device / emulator
flutter build apk      # release APK in build/app/outputs/flutter-apk/
flutter test           # unit tests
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
lib/
├── main.dart                 Entry point
├── app.dart                  MaterialApp, themes, providers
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
│   └── local/                Offline implementations (SharedPreferences + demo data)
│
├── state/                    ChangeNotifier controllers (provider)
│   ├── session_controller.dart       Sign in / out, pairing, delete account
│   ├── screen_time_controller.dart   Usage, limits, goal, schedules, focus settings
│   ├── family_controller.dart        Child profiles
│   ├── notification_controller.dart  Notifications panel
│   ├── settings_controller.dart      Theme, reminders, family mode
│   ├── focus_timer_controller.dart   Focus countdown
│   ├── navigation_controller.dart    Current tab
│   └── active_profile.dart           What the current user sees (parent vs child)
│
└── ui/
    ├── auth/                 Sign-in and child pairing screens
    ├── home/                 Shell with app bar, bottom nav, notifications, profile
    ├── overview/             Dashboard cards
    ├── app_limits/           Limits list, goal card, limit editor
    ├── schedules/            Schedule list and form
    ├── children/             Family roster and child detail
    ├── settings/             Preferences and appearance
    ├── account/              Profile screen
    └── widgets/              Shared widgets (cards, buttons, badges, inputs…)
```

**Data flow:** `UI → controller (state/) → repository interface (data/repositories/) → implementation (data/local/ today, your API later)`.
Screens never touch storage or HTTP directly.

## Connecting your backend

1. **Add an HTTP client**, e.g. `flutter pub add http` (or `dio`).
2. **Implement the interfaces** in `lib/data/repositories/`. Each method maps
   naturally to an endpoint, and every model already has `fromJson` / `toJson`.

   ```dart
   // lib/data/api/api_screen_time_repository.dart
   class ApiScreenTimeRepository implements ScreenTimeRepository {
     ApiScreenTimeRepository(this._client, this._baseUrl);

     final http.Client _client;
     final String _baseUrl;

     @override
     Future<List<TrackedApp>> fetchApps(String userId) async {
       final response = await _client.get(Uri.parse('$_baseUrl/users/$userId/apps'));
       final list = jsonDecode(response.body) as List<dynamic>;
       return list.map((e) => TrackedApp.fromJson(e as Map<String, dynamic>)).toList();
     }

     @override
     Future<void> saveAppLimit(String userId, String appName, int? limit) async {
       await _client.put(
         Uri.parse('$_baseUrl/users/$userId/apps/${Uri.encodeComponent(appName)}/limit'),
         headers: {'Content-Type': 'application/json'},
         body: jsonEncode({'limit': limit}),
       );
     }

     // …the remaining methods follow the same pattern.
   }
   ```

3. **Swap it in** — edit only `lib/app_dependencies.dart`:

   ```dart
   final ScreenTimeRepository screenTimeRepository =
       ApiScreenTimeRepository(http.Client(), 'https://api.example.com');
   ```

4. **Auth tokens:** `PersonalSession` already has a `token` field. Return it
   from your `AuthRepository.signIn`, and have your API client add it as a
   header. Throw `AuthException('message')` on failure — the sign-in screen
   shows the message.

### Suggested endpoints

| Repository method | Suggested endpoint |
| --- | --- |
| `AuthRepository.signIn / signUp` | `POST /auth/login`, `POST /auth/register` → `{name, email, token}` |
| `AuthRepository.pairChildDevice(code)` | `POST /pairing/{code}` → child session |
| `ScreenTimeRepository.fetchApps` | `GET /users/{id}/apps` → `[TrackedApp]` |
| `ScreenTimeRepository.saveAppLimit` | `PUT /users/{id}/apps/{app}/limit` `{limit}` |
| `fetchDailyGoal / saveDailyGoal` | `GET / PUT /users/{id}/goal` |
| `fetchSchedules / saveSchedules` | `GET / PUT /users/{id}/schedules` |
| `fetchFocusSettings / saveFocusSettings` | `GET / PUT /users/{id}/focus` |
| `fetchWeeklyActivity` | `GET /users/{id}/activity/weekly` |
| `FamilyRepository.fetchChildren` | `GET /parents/{email}/children` |
| `addChild / updateChild / removeChild` | `POST / PUT / DELETE /children/{code}` |
| `regeneratePairingCode` | `POST /children/{code}/regenerate` |
| `fetchStatus` | `GET /children/{code}/status` → `active` / `idle` / `disconnected` |
| `NotificationRepository.*` | `GET /notifications`, `POST /notifications/{id}/read`, `DELETE /notifications/{id}` |

JSON shapes are exactly what each model's `toJson()` produces (see
`lib/data/models/`). Schedule times are `"HH:mm"`, weekdays are `0` (Monday)
to `6` (Sunday), and an app limit of `null` means no rule, `0` means blocked.

## Notes on behaviour

- **Child devices are read-only.** A paired child sees the rules their parent
  set. For testing on one phone, the child's Profile screen has
  *Unlink this device*.
- **Pairing without a backend** only works on the same phone: create a child
  as the parent, sign out, then choose *Link a child device* and enter the code.
- Limits, blocks and schedules are shown inside Screenora only — enforcing them
  on the device would need Android's Usage Stats / Device Admin APIs.
- Usage numbers are sample data until your backend (or a usage-stats plugin)
  provides real values.
- Brand logos come from [Simple Icons](https://simpleicons.org) (CC0); the
  brands themselves belong to their owners.
