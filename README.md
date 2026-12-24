# RAFFZ CAR 2.0 App

A Flutter car booking app for RAFFZ CAR 2.0, using the REST API of [raffzcar-admin-panel](https://github.com/rifkihariyanto25/raffzcar-admin-panel).

## Features

- Register, log in, and log out
- Car list with price per day and availability
- Booking form with date range, pickup and return locations, driver option, and total price
- Booking list with status

The car list needs a `GET /api/cars` endpoint, which the admin panel does not provide yet.

Not included yet: KTP and SIM photo upload, saved login session, and notifications.

## Tech Stack

- Flutter (Dart SDK 2.18 up to, but not including, 3.0)
- `http` package

## Getting Started

Prerequisites: Flutter with a compatible Dart SDK.

```bash
git clone https://github.com/rifkihariyanto25/raffzcar-mobile-app.git
cd raffzcar-mobile-app
flutter pub get
flutter run
flutter test
```

The app connects to `http://10.0.2.2:8000` (the host computer, seen from the Android emulator). To use another server:

```bash
flutter run --dart-define=API_URL=https://example.com
```

## License

Copyright (c) 2025 RAFFZ Project. All rights reserved. See [LICENSE](LICENSE). Contact: [Rifki Aditya Hariyanto](https://github.com/rifkihariyanto25).
