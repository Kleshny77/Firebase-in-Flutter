# Firebase in Flutter

[Русский](README.md) · **English**

A Flutter demo and accompanying presentation about Firebase. A task list demonstrates signing in, storing tasks in Cloud Firestore, and sending diagnostic events to Crashlytics.

## What to explore

- [Presentation materials](FIREBASE_PRESENTATION.md) provide a Firebase overview and integration examples.
- [Sign-in screen](lib/auth/login_screen.dart) demonstrates Firebase Authentication.
- [Task list](lib/tasks/tasks_screen.dart) demonstrates adding and deleting tasks, changing their status and priority, and logging.

## Run with your own Firebase project

Create a test Firebase project, enable email and password sign-in, and configure Cloud Firestore. Generate the FlutterFire configuration for your target platform.

```bash
flutter pub get
flutterfire configure
flutter run
```

Run `flutter devices` to see the available devices. Use a test project and a supported platform when testing Crashlytics.

## Firestore access rules

The [Firestore rules](firestore.rules) allow profiles and tasks to be accessed only by their owner. To verify the rules, use Firebase Emulator Suite with the local project `demo-flutter-tasks`. Before deploying, check your Firebase project ID and restrict the client API key to Firebase services in Google Cloud. Deploy the rules to your chosen test project.

```bash
firebase emulators:start --only firestore --project demo-flutter-tasks
```
