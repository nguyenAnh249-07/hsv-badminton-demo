# HSV Badminton Demo

A Flutter portfolio demo for browsing sample courts, choosing a date and time, reviewing the total, and viewing bookings. Bookings are stored locally with Hive. The interface is in Vietnamese.

This is a separate demo, not an official release or a real booking service. It starts in guest mode and does not ask for personal information. Courts, prices and vouchers are mock data. There is no payment, production backend or release signing material.

## Run

Use Flutter 3.35 or newer with Dart 3.9.2 or newer.

```sh
flutter pub get
flutter run -d chrome
flutter test
```

### Run on Android

The original Android signing and platform configuration are not distributed. Generate a clean Android shell in a separate directory and copy the demo source into it. Run these commands from the root of this repository:

```sh
flutter create --platforms=android --org dev.portfolio --project-name hsv_badminton ../hsv-badminton-android
cp -R lib/. ../hsv-badminton-android/lib/
cp pubspec.yaml analysis_options.yaml ../hsv-badminton-android/
cd ../hsv-badminton-android
flutter pub get
flutter devices
flutter run
```

The generated shell uses a separate application ID and debug signing. It cannot update the original application.

## Try a booking

1. Open a sample court and select a date.
2. Choose an available time and confirm.
3. Open **Lịch** to view the saved demo booking.
4. Reopen the same court and date to see that overlapping slots are unavailable.

## Verification

The Dart source was checked for syntax. The included booking test is ready to run after dependency installation; it was not run in the publishing environment. No signed APK is included.

## Code structure

- `lib/screens/`: court list, booking, schedule, statistics, mock vouchers and settings.
- `lib/services/database_service.dart`: local storage and availability checks.
- `test/booking_test.dart`: duration and slot overlap tests.
