# RAFFZ CAR 2.0 App

A Flutter car booking app for RAFFZ CAR 2.0, using the REST API of [raffzcar-admin-panel](https://github.com/rifkihariyanto25/raffzcar-admin-panel).

## Features

- Register, log in, and log out
- Car list with price per day and availability
- Booking form with date range, pickup and return locations, driver option, and total price
- Optional KTP and SIM photo upload from the gallery
- Booking list with status, and cancellation while pending
- Login session kept on the device
- In-app notice when a booking status changes (checked when the app opens or the booking list loads)

Not included: push notifications, which need an external service.

## Tech Stack

- Flutter (Dart SDK 2.18 up to, but not including, 3.0)
- `http`, `image_picker`, and `shared_preferences` packages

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
