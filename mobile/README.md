# FVMMS Mobile

Flutter app for captains and fishermen in **Nautilus / FVMMS**, a fishing vessel monitoring and management system.
It talks to the [FVMMS backend](../backend/), while authorities work in the
[desktop app](../desktop/).

Part of the [Nautilus monorepo](../README.md).

**Stack:** Flutter · Dart · flutter_bloc (Cubit) · Dio · sqflite · flutter_map · geolocator · flutter_secure_storage

## Features

- Sign in with JWT, tokens kept in secure storage and refreshed automatically
- Dashboard with the vessel's current status and unread alerts
- Trip management: plan a trip, pick crew, follow it while at sea
- Electronic fishing logbook with catch by species
- Vessel information, documents and crew records
- Map with GPS position, cached map tiles and weather
- Local SQLite storage and connectivity checks for poor coverage at sea
- Notifications

Feature specs and use cases (in Vietnamese) are in [`docs/`](docs/).

## Getting started

Requirements: the [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3.9+) and a running
[FVMMS backend](../backend/README.md#quick-start) on port 3000.

```bash
flutter pub get
flutter run
```

By default the app calls `http://10.0.2.2:3000` on the Android emulator (the host machine) and
`http://localhost:3000` elsewhere. To use another server, such as the backend on your computer from a real phone:

```bash
flutter run --dart-define=API_URL=http://192.168.1.10:3000
```

The address logic lives in [`lib/core/config/app_config.dart`](lib/core/config/app_config.dart).

## Project structure

```
lib/
  core/       config, local database, network client (Dio + auth interceptor), services
  features/   one folder per feature (auth, dashboard, trip_management, fishing_log, vessel_manage,
              map_weather, notifications, ...), split into data and presentation layers
  app/        app shell
```
