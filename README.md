# Salam

Citizen app for reporting road incidents in Mauritania. Flutter, Android first, in Arabic, French and English.

## What you need

- Flutter 3.47.7 or later (Dart 3.13.5)
- A phone or an emulator with Android 7 or later
- The Django server `pi_srv` running on your computer. Its own README explains how to start it

## Settings

Create a file named `.env.dev` in this folder. Git ignores it.

```
API_BASE_URL=http://localhost:8000
```

| Key | Value |
|---|---|
| `API_BASE_URL` | Address of the server, without a path such as `/api/v1`. A release build accepts `https://` only |
| `MAP_TILE_URL` | Optional. Address of the map images, with `{z}`, `{x}` and `{y}`. Without it, the app uses the public OpenStreetMap server, which is for development only. The app gives its ID, `mr.salam.app`, to the map server |

The address depends on where the app runs:

| Device | Address |
|---|---|
| Phone connected by USB | `http://localhost:8000`, after `adb reverse tcp:8000 tcp:8000` |
| Android emulator | `http://10.0.2.2:8000` |

Run `adb reverse` again each time the phone is reconnected.

## Run

```
flutter pub get
flutter run --dart-define-from-file=.env.dev
```

If a setting is missing or wrong, the app stops and the reason appears in the terminal.

## Sign in

The server does not send real SMS yet. It writes each code in its own log, on a line that starts with `SMS to`. Any Mauritanian number works, and the first sign-in creates the account. The server accepts one code per minute and five per hour for the same number.

The app keeps the session encrypted on the phone, and opens without a connection. Accounts of field agents cannot use it.

## Development pages

In a debug build, the Profile tab has two pages for development: Components shows every component in every state, and Server connection shows whether the server answers.

## Before each commit

```
dart format .
flutter analyze
flutter test
```

The tests do not need the server.

## Texts

Every text exists in `lib/l10n/app_ar.arb`, `app_fr.arb` and `app_en.arb`. After a change, run `flutter gen-l10n` and commit the files of `lib/l10n/generated/` too.

## Logo

`dart run tool/generate_logo.dart` draws the mark again in `assets/brand/`, from the numbers of the design file. It needs [PhotoCraft](https://getartcraft.com/apps/photocraft). The app gives the mark its color.

## Folders

| Folder | Content |
|---|---|
| `lib/app/` | The root of the app |
| `lib/core/` | Settings, network, tokens and errors, shared by all features |
| `lib/design/` | Tokens, theme and shared components |
| `lib/features/` | One folder per feature, with `data/`, `application/` and `presentation/` |
| `lib/l10n/` | Texts in the three languages |
| `assets/` | Fonts with their licenses, and the logo |
| `test/` | Same structure as `lib/` |
| `tool/` | Scripts that are not part of the app |
