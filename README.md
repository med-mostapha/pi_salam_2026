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

The first screen shows whether the server answers. If a setting is missing or wrong, the app stops and the reason appears in the terminal.

## Before each commit

```
dart format .
flutter analyze
flutter test
```

The tests do not need the server.

## Texts

Every text exists in `lib/l10n/app_ar.arb`, `app_fr.arb` and `app_en.arb`. After a change, run `flutter gen-l10n` and commit the files of `lib/l10n/generated/` too.

## Folders

| Folder | Content |
|---|---|
| `lib/app/` | The root of the app |
| `lib/core/` | Settings, network and errors, shared by all features |
| `lib/features/` | One folder per feature, with `data/`, `application/` and `presentation/` |
| `lib/l10n/` | Texts in the three languages |
| `test/` | Same structure as `lib/` |

`CLAUDE.md` holds the working rules.
