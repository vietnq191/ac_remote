# AC Remote

A Flutter app that turns an Android phone's built-in IR blaster into a universal
air conditioner remote. Pick a brand, control it like a normal remote, and the
app encodes the right infrared signal and transmits it.

## Download

**[⬇ Download APK](dist/ac-remote-release.apk)** (Android, ~46 MB)

Not on the Play Store — install manually: download the APK on your phone,
then open it (Android will prompt to allow installs from this source once).
The APK is signed with the debug key, so Android may show an "unverified
app" warning; that's expected for a manually distributed build.

This link is a file committed straight into the repo, so it always points to
whatever build is currently checked in. To ship a new version: run
`flutter build apk --release`, copy the result over `dist/ac-remote-release.apk`,
and commit it.

## Features

- Control power, mode, temperature, fan speed, swing, turbo, sleep, and light
  for 10 AC brands.
- Off-timer with a real countdown — the app switches itself off when the timer
  ends, even if you left the screen or closed the app in between.
- Remote state (power, temperature, mode, ...) is remembered per device and
  restored when you come back.
- Set one device as default to jump straight to its remote on app launch.
- Vietnamese / English UI.

### Supported brands

Aqua (Haier), Daikin, Panasonic, Samsung, LG, Sumikura, Mitsubishi, Toshiba,
Carrier, Gree — some with more than one remote model/protocol (e.g. Samsung
14-byte vs 28-byte, Panasonic old vs new).

## Requirements

- Flutter SDK `^3.11.5` (see `pubspec.yaml`).
- **Android device with a physical IR blaster.** IR transmission uses
  Android's `ConsumerIrManager` (see `MainActivity.kt`), which most modern
  phones no longer have. The app detects this and warns the user instead of
  silently failing. Other platforms (iOS/macOS/web/etc.) build and run but
  cannot transmit IR — they're just the default `flutter create` scaffolding.

## Getting started

```bash
flutter pub get
flutter run
```

## Project structure

```
lib/
  main.dart
  models/
    ac_state.dart       # AC settings: power, mode, temperature, fan, swing...
    ac_brand.dart        # Single source of truth for brand name + logo asset
  protocols/             # One IR encoder per brand/model (bit-level signal encoding)
  services/
    ir_database_service.dart   # Picks the right protocol/model list for a brand
    ir_platform_channel.dart   # Talks to the native Android IR blaster
    language_service.dart      # vi/en translations, persisted language choice
  screens/
    home/                 # Device list screen
      home_screen.dart
      widgets/
    remote/               # Remote control screen
      remote_screen.dart
      remote_controller.dart   # All state/logic: settings, timer, persistence, IR send
      widgets/
  widgets/                # Small widgets shared across screens (e.g. background)
```

Each screen follows the same split: `*_screen.dart` is UI only, a
`*_controller.dart` (where present) owns state and side effects, and reusable
UI pieces live in that screen's `widgets/` folder.

## Adding a new brand

1. Add one value to the `AcBrand` enum in `lib/models/ac_brand.dart` (display
   name + logo asset path). The compiler will then flag every `switch` that
   needs to handle it.
2. Implement the IR encoder in `lib/protocols/` (extend `AcProtocol`).
3. Wire the new brand into `IrDatabaseService.getModelsForBrand` /
   `getProtocol` in `lib/services/ir_database_service.dart`.
4. Drop the logo PNG into `assets/logos/`.

No other file needs to change — the brand automatically shows up in the
device list and "Add device" dialog.
