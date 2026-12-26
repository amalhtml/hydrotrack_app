# AquaPulse Flutter app

This directory contains the Flutter package (`pubspec.yaml`). The app currently has Firebase configuration for Android and web (Chrome).

## Prerequisites

- Flutter **3.38 or later** with Dart **3.10.4 or later** (`flutter --version`).
- Android Studio with the Android SDK and an emulator, or an Android device with USB debugging enabled, for Android runs.
- Java 17 for Android Gradle builds.
- Google Chrome for web runs.
- Internet access for fetching packages, Google Fonts, Firebase Authentication, and Firestore synchronization. Hydration data is also stored locally for offline use.

Run `flutter doctor` and resolve any required Android toolchain issues before building for Android.

## Firebase setup and project configuration

The checked-in FlutterFire configuration currently targets the Firebase project `aquapulse-watertracker`:

- Android: `android/app/google-services.json`
- Android and web app options: `lib/firebase_options.dart`
- Firestore rules: `firestore.rules`, referenced by `firebase.json`

Before testing account flows:

1. Confirm that you have access to the configured Firebase project.
2. In Firebase Console, enable **Authentication → Sign-in method → Email/Password**.
3. Confirm that the default Firestore database exists and deploy the repository's user-scoped rules if needed:

   ```powershell
   firebase login
   firebase deploy --only firestore:rules --project aquapulse-watertracker
   ```

   The Firebase CLI is only needed for Firebase administration/deploying rules; it is not required to run the app with the checked-in configuration.

If the team switches to a different Firebase project, register Android and web apps for it and regenerate the configuration:

```powershell
flutterfire configure --project <firebase-project-id> --platforms android,web
```

Do not commit Firebase service-account keys or other administrator credentials. The FlutterFire options and `google-services.json` are client app configuration; protect the Firebase project with appropriate API restrictions, Authentication settings, and Firestore rules.

## Get dependencies

Run commands from this directory:

```powershell
flutter pub get
```

## Run the app

### Chrome

```powershell
flutter run -d chrome
```

### Android

Start an emulator or connect an Android device, then find its ID and run the app:

```powershell
flutter devices
flutter run -d <device-id>
```

If only one target device is available, `flutter run` selects it automatically. On first use, select **Create Account** to create a Firebase Email/Password account.

## Tests and analysis

```powershell
flutter analyze
flutter test
```

## Build and install an Android APK

```powershell
flutter build apk --debug
```

The debug APK is generated at `build/app/outputs/flutter-apk/app-debug.apk`. With an Android device connected, install the current build with:

```powershell
flutter install
```

The release build currently uses the debug signing configuration. Set up a release keystore and signing configuration before distributing a production APK.

## Project structure

- `lib/main.dart` — Firebase startup, app theme, and authentication routing.
- `lib/models/app_state.dart` — Provider state, hydration records, local persistence, and Firestore sync.
- `lib/screens/` — Authentication, home, logging, history, achievements, reports, rewards, reminders, and profile screens.
- `lib/widgets/` — Shared pet and quick-log UI.
- `reference/stitch_aquapulse_underwater_tracker/` — Original Stitch HTML, screenshots, design notes, and assets. Keep these references and source assets intact.

## Current implementation notes

- Firestore documents are under `users/{uid}` and `firestore.rules` restricts access to the authenticated owner.
- Hydration state is cached using `shared_preferences` on the current device and synchronized to Firestore when online. This local cache is not encrypted or isolated per signed-in account; do not use multiple accounts on a shared device for sensitive data.
- A fresh local install currently starts with sample hydration entries. Clear the app's local data before testing a clean account, or remove the sample initialization before production use.
- The Reminders screen currently provides schedule and interval controls, but the controls are not yet connected to Android/web OS notification scheduling.
- Android and web are configured. Other platforms need their own Firebase app registration and FlutterFire configuration before they can run.

## Troubleshooting

- **Firebase sign-in says the provider is disabled:** Enable Email/Password in Firebase Authentication.
- **Firestore returns `permission-denied`:** Verify that the user is signed in and deploy `firestore.rules` to the configured Firebase project.
- **Firebase reports no configuration for a platform:** Run `flutterfire configure` for that platform and verify `lib/firebase_options.dart` and the native Firebase config.
- **Android build fails before compiling Dart:** Check `flutter doctor`, Android SDK installation/licenses, and Java 17.
- **Fonts appear differently offline:** The Fredoka and Spinnaker fonts are loaded through `google_fonts`; allow network access on first load.
