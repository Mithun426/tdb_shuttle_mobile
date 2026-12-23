# tdb_shuttle_mobile

TDB shuttle booking mobile app.

## Run

Prerequisites: Flutter SDK 3.13 or newer.

```sh
flutter pub get
flutter run
```

## Test

```sh
flutter analyze
flutter test
```

## Pull requests

- [P1 - Trip List and Booking Form](https://github.com/Mithun426/tdb_shuttle_mobile/pull/1)
- [P2 - Deep Links and State Restoration](https://github.com/Mithun426/tdb_shuttle_mobile/pull/2)
- [P3 - Safe Submit](https://github.com/Mithun426/tdb_shuttle_mobile/pull/3)
- [P4 - My Bookings and Cancellation](https://github.com/Mithun426/tdb_shuttle_mobile/pull/4)
- [P5 - Accessibility and Malayalam](https://github.com/Mithun426/tdb_shuttle_mobile/pull/5)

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
