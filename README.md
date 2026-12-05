# FocusNFlow

FocusNFlow is a Flutter campus study organizer for assignments, study groups,
shared course resources, and personalized study schedules.

## Run the app

The app currently uses local mock data and needs no Firebase configuration.
From the project directory, run:

```shell
flutter pub get
flutter run
```

The splash screen opens the login form. Any non-empty email and password can
sign in; registration also works locally. Data is kept in memory while the app
is running and resets when it restarts.

## Project layout

- `lib/main.dart` creates the app and shared service instances.
- `lib/models/` contains the data models and map serialization.
- `lib/services/` contains mock behavior and TODO markers for Firebase calls.
- `lib/screens/auth/` contains splash, login, and account creation screens.
- `lib/screens/dashboard/` contains the five-tab shell and dashboard.
- `lib/screens/assignments/` contains the assignment list and add/edit form.
- `lib/screens/groups/`, `resources/`, and `profile/` contain those app tabs.
- `lib/screens/planner/` contains the fake-AI study schedule screen.
- `lib/widgets/` contains small reusable UI widgets.
- `lib/utils/app_theme.dart` contains the Material 3 blue theme.

## Firebase integration

Firebase is intentionally not configured in this project. Replace the marked
TODOs in `lib/services/auth_service.dart` with Firebase Authentication calls.
Replace the mock list operations in the other service files with Firestore
queries and writes; resource file upload/download belongs in
`lib/services/resource_service.dart` using Firebase Storage. The AI integration
point is documented in `lib/services/ai_service.dart`; call a trusted backend
for Gemini/OpenAI rather than embedding a provider API key in the mobile app.
