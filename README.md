# FocusNFlow

- **Project team:** Abubeker Mohammed and Jalen Artis
- **Course:** CSC 4360 — Mobile App Development
- **Track:** Undergraduate

FocusNFlow is a Flutter campus study organizer. Students can save study preferences, track assignments, check simulated study room occupancy, compare study plans, and coordinate with study groups.

## Presentation

[Download the final PowerPoint](FocusNFlow_Final_Presentation.pptx)

| Project question | Presenter | Slide |
|---|---|---|
| FOC-U1 — Room discovery and live occupancy updates | Jalen Artis | 5 |
| FOC-U2 — Comparing two study plans | Abubeker Mohammed | 8 |

## Android APK

[Download FocusNFlow.apk from release v0.2.0](https://github.com/abubekerm1/focusnflow/releases/download/v0.2.0/FocusNFlow.apk)

The v0.2.0 release APK installed successfully on an Android 17 emulator (API 37, ARM64). An earlier Android build was used to verify sign-in and loading saved study preferences from Firestore.

To install the downloaded APK, start an Android emulator and run these commands from the folder containing the APK:

```sh
adb devices
adb -s emulator-5554 install -r FocusNFlow.apk
```

Use the device ID shown by `adb devices` if it differs. If `adb` is unavailable in your terminal, use the executable in your Android SDK’s `platform-tools` folder. Open **FocusNFlow** after the installation reports `Success`.

## Run from source

The development environment used Flutter 3.50.2 and Dart 3.14.2. Run these commands from the project folder:

```sh
flutter pub get
flutter run -d chrome
```

To build an Android APK, set up the Android SDK and run `flutter build apk --release`. The APK is saved at `build/app/outputs/flutter-apk/app-release.apk`.

## Firebase setup

The included Android and Web configuration points to `focusnflow-13f11`. Use **Create an account** in the app to register a test account. Email/Password sign-in must be enabled in Firebase Authentication.

For a separate Firebase project, configure FlutterFire for Android and Web, enable Email/Password sign-in, create the default Firestore database, and deploy the included `firestore.rules` to that project. A profile is created when a signed-in user clicks **Save profile**. Each user can read and save their own profile at `users/{uid}`.

### Simulated study rooms

The Study Rooms screen reads from the Firestore `rooms` collection. To reproduce the demo in your Firebase project, create these two documents.

| Document ID | `name` | `capacity` | `occupancy` | `amenities` | `isAvailable` |
|---|---|---:|---:|---|---|
| `library-201` | Library Room 201 | 6 | 2 | Empty array | `true` |
| `library-305` | Library Room 305 | 12 | 12 | Array containing `Outlets` | `true` |

Use integers for capacity and occupancy, and give each room an `updatedAt` timestamp set to the current time. To test an update, change Room 305’s occupancy from `12` to `8` and update the timestamp while Study Rooms stays open.

### Group scheduling and shared timer

Install Node.js, the Firebase CLI, and a Java runtime before running the Firebase Emulator Suite. In one terminal at the project root, run:

```sh
npm --prefix functions ci
firebase emulators:start --only auth,firestore,functions --project focusnflow-13f11
```

Leave those emulators running. In a second terminal, run:

```sh
flutter run -d chrome --web-port=8082 --dart-define=USE_FIREBASE_EMULATORS=true
```

Open `http://localhost:8082` in two separate browser profiles or browsers. Register two local test accounts. As the first user, create a group with capacity two. As the second user, join it.

- **Scheduling.** Open the group’s sessions screen. Propose a future session at `:00` or `:30`. Try proposing the same time again and check that it is rejected as an overlap. Accept the original session as the second member, then revise it as the owner and check that the second member can accept the new time.
- **Shared focus timer.** Open the same sessions screen in both browsers. As the owner, start the two-minute timer and pause it. Check that both screens show the same remaining time and that the owner has the **Resume** button.

## Study Planner

From **Home**, open **Make a focused plan** and enter available hours for each of the next three days. Both plans use one 30-minute block per assignment. The deadline-first baseline fills the earliest eligible block. The recommended plan tries to distribute the work across eligible days. If balancing would leave more assignments unscheduled, it uses the deadline-first plan.

The workload gap is the difference between the busiest and lightest available days. In the fixed demo scenario, the recommended plan scheduled 60 and 30 minutes, for a **30-minute gap**. The baseline scheduled 90 and 0 minutes, for a **90-minute gap**. Both plans scheduled all three assignments. If an assignment cannot fit before its deadline, the planner marks it as unscheduled and gives the reason.

The planner runs locally using rules and fixed test scenarios. Assignment data stays on the device during planning.

## Architecture and security

| Component | Responsibility |
|---|---|
| Flutter | Displays the app screens, collects input, and subscribes to Firebase data. |
| Firebase Authentication | Signs users in and provides the user ID used in access checks. |
| Cloud Firestore | Stores profiles, simulated room data, study groups, chat messages, schedules, and timer state. |
| Cloud Functions | Validates scheduling and timer requests and applies updates in transactions. |

Firestore rules limit profile access to the signed-in user’s own record. Group chat, schedules, and timer state are readable by group members. Members can remove the text of their own chat messages. Scheduling and timer writes go through callable functions, which check the signed-in user and group permissions. Only the group owner can control the focus timer.

## Testing

```sh
flutter analyze --no-fatal-infos
flutter test
```

Six automated tests passed after the shared timer changes. The fixed planner cases cover spreading work across available days, a task that cannot fit before its deadline, and zero available hours.

| Manual check | Observed result |
|---|---|
| Sign-in and profile | Firebase sign-in worked, and saved courses and availability loaded from Firestore on the earlier Android build. |
| Room occupancy | Room filters and changes to simulated Firestore occupancy were checked, including stale and updated readings. |
| Group capacity | A two-person group reached capacity, and a third account could not join. |
| Group chat | Two members exchanged messages. An offline message showed **Pending sync** and appeared once for the other member after reconnecting. |
| Group scheduling | A duplicate time was rejected. Two members accepted the session, and a revision reset the second member’s acceptance. |
| Shared focus timer | Both browsers showed **Paused · 1:49**. The owner’s screen showed **Resume**. |
| Android v0.2.0 | The APK built and installed successfully on the Android emulator. |

## Project layout and limitations

- `lib/main.dart` initializes Firebase and opens the app.
- `lib/services/` contains authentication, group, planner, and demo services.
- `lib/screens/` contains the dashboard, tasks, groups, resources, planner, and profile screens.
- `firestore.rules` defines Firestore access rules.
- `functions/index.js` contains the scheduling and focus timer functions.
- `test/` contains widget and planner tests.

Assignments use in-memory demo data. Resource file upload and download are placeholders. Room occupancy is simulated. Scheduling and the shared focus timer were tested in browsers using the local Firebase Emulator Suite. Their behavior against hosted Cloud Functions from the Android release is unverified.

## Team history and AI usage

- [GitHub commit history](https://github.com/abubekerm1/focusnflow/commits/main/)
- [AI usage log](AI_Usage_Log.md)