# Screenora

Screenora is a Flutter app for Android that tracks screen time, sets daily app limits and schedules blackouts. Parent accounts can link a child device with a one-time code or QR, manage its rules, pause its tracked apps and respond to requests for more time.

## Run locally

Use Flutter 3.50.1, the Android SDK with API 36 and NDK 28.2.13676358, a JDK compatible with Gradle 9.3.1, and Node.js 24 or later. The app runs on Android 10 and later.

From the repository root, start the API and then the Flutter app in separate terminals.

```sh
npm --prefix server start
```

```sh
flutter pub get
flutter run
```

The Android emulator connects to the local API at `http://10.0.2.2:3000`. For a USB-connected phone, forward the port and set the URL.

```sh
adb reverse tcp:3000 tcp:3000
flutter run --dart-define=SCREENORA_API=http://127.0.0.1:3000
```

On the dashboard or child screen, enable Usage Access to measure app time and enable Screenora Guard in Android Accessibility settings to enforce limits. The guard returns the device to its launcher when a restricted app is in use. A parent's changes reach the child at the next successful sync, normally within 15 seconds. The guard keeps the latest saved rules while offline. Android users can disable the guard. The app does not use device-owner enrollment or iOS supervision.

Create a **Parent** account to open Family Devices. Choose **Add Child**, enter the child's name and generate a link. On a separate Android device select **Child** and scan the QR or enter the code. Personal usage is tracked for one device per account.

## Server

The Node server uses built-in HTTP, crypto and SQLite modules. It binds to `127.0.0.1:3000` and stores data in `server/screenora.sqlite` by default. Set `HOST`, `PORT` and `SCREENORA_DB` through the environment when needed. For remote clients, serve the API through an HTTPS reverse proxy and pass its base URL with `--dart-define=SCREENORA_API=https://your-server`. Debug builds allow HTTP for local testing. Set your Android release signing keys before distributing the app.

Authentication uses email and password for Personal and Parent accounts, and one-time pairing for Child devices. The server stores account information, installed app names, recorded usage and device rules. Parents can view this information for their linked children.

## Checks

```sh
npm --prefix server test
dart analyze
flutter test
```
