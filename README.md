# tdb_shuttle_mobile

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Testing trip deep links

Install/run the app on the target device or simulator, then open:

`tdbshuttle://trips?route=NLK-PMB&date=2026-12-27`

Android emulator/device:

```sh
adb shell am start -a android.intent.action.VIEW -d "tdbshuttle://trips?route=NLK-PMB&date=2026-12-27"
```

iOS simulator:

```sh
xcrun simctl openurl booted "tdbshuttle://trips?route=NLK-PMB&date=2026-12-27"
```

Supported route codes are `NLK-PMB`, `PMB-NLK`, and `ERU-PMB`. The date must use
`YYYY-MM-DD`; an omitted or invalid parameter falls back to the saved/default
selection.

## Booking flow TalkBack/VoiceOver walkthrough

1. Enable TalkBack/VoiceOver and open Trips.
2. Swipe to the language control, activate it, and choose English or Malayalam.
3. Swipe to Route and choose a route, then swipe to a date and activate it.
4. Swipe to a trip; the announcement includes route, departure time and
   availability. Activate an available trip.
5. On the form, use the announced Pilgrim Name, Phone Number and Number of Seats
   fields, enter the values, then activate Confirm Booking.
6. Listen for the success or error announcement. Success moves to Booking
   Confirmed; failure remains on the form with entered values preserved.

## Safe booking retries

Booking requests carry a client-generated idempotency key. The mock API stores
the confirmed booking by that key: if the server commits a booking but the
response is lost, retrying the same key returns the existing booking instead of
decrementing seats again. Set `mockPostCommitFailureRate` in `AppConfig` to
exercise response-loss failures (for example `1.0` for deterministic tests).
