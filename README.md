**Project team:** Abubeker Mohammed and Jalen Artis
# FocusNFlow

FocusNFlow is a Flutter campus study organizer for CSC 4360. Students can sign
in, save study preferences, check study room occupancy, and compare two study
schedules.

## Tested Android APK

Download `FocusNFlow.apk` from the [v0.1.0 release](https://github.com/abubekerm1/focusnflow/releases/tag/v0.1.0).
This build was made from commit `635cc09`. I installed it on an Android emulator,
signed in, and confirmed that my saved courses and availability loaded from
Firestore.

## Run from source

I used Flutter 3.50.2 and Dart 3.14.2. From the project folder, run:

```sh
flutter pub get
flutter run -d chrome
```

To build an Android APK, set up the Android SDK and run:

```sh
flutter build apk --release
```

The APK is saved at `build/app/outputs/flutter-apk/app-release.apk`.

## Firebase setup

The included Android and Web configuration points to `focusnflow-13f11`.
Use the app's **Create an account** screen to register a test account. Email and
password sign-in must be enabled in Firebase Authentication.

For a separate Firebase project, configure FlutterFire for Android and Web,
enable Email/Password sign-in, create the default Firestore database, and deploy
the included `firestore.rules` to that project. Profiles are created when a
signed-in user clicks **Save profile**. The rules allow each user to read and
save their own profile at `users/{uid}`.

The Study Rooms screen reads simulated data from the Firestore `rooms`
collection. To reproduce the demo, add these two documents in the Firebase
Console:

| Document ID | `name` | `capacity` | `occupancy` | `amenities` | `isAvailable` |
|---|---|---:|---:|---|---|
| `library-201` | Library Room 201 | 6 | 2 | Empty array | `true` |
| `library-305` | Library Room 305 | 12 | 12 | Array containing `Outlets` | `true` |

Use integers for capacity and occupancy. Give each room an `updatedAt` timestamp
set to the current time. Updated occupancy can be tested by changing Room 305
from `12` to `8` and updating its timestamp while the app's Study Rooms screen
stays open. Room counts are simulated.

## Study Planner

From **Home**, open **Make a focused plan**. Enter available hours for each of
the next three days. Both plans use one 30-minute block per assignment. The
deadline-first baseline fills the earliest eligible block. The recommended plan
tries to distribute study time across eligible days. If balancing would leave
more tasks unscheduled, it uses the deadline-first plan.

The workload gap is the difference between the busiest and lightest available
days. In the recorded demo, the recommended plan scheduled 60 and 30 minutes
for a 30-minute gap. The baseline scheduled 90 and 0 minutes for a 90-minute
gap. Both scheduled all three assignments. If a task cannot fit before its
deadline, the planner lists it as unscheduled and gives the reason.

## Testing

```sh
flutter analyze --no-fatal-infos
flutter test
```

Six automated tests passed. The three fixed planner cases cover spreading
work across two days, an assignment that cannot fit before its deadline, and
zero available hours. Manual checks covered Firebase sign-in, profile saving
and reloading, room occupancy updates, room filters, and Android release
sign-in and profile loading.

## Project layout and current scope

- `lib/main.dart` initializes Firebase and opens the app.
- `lib/services/` contains authentication, planning, and in-memory demo services.
- `lib/screens/` contains the dashboard, tasks, groups, resources, planner,
  and profile screens.
- `firestore.rules` contains access rules for profiles and study rooms.
- `test/` contains widget tests and fixed planner tests.

Assignments and groups currently use in-memory demo data. Group chat, shared
session scheduling, and the shared focus timer are incomplete. Resource file
upload and download are placeholders.