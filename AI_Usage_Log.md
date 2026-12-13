**Project team:** Abubeker Mohammed and Jalen Artis
# AI Usage Log — FocusNFlow

I used AI to understand why my Android release build failed. The error
showed that Flutter required Android Gradle Plugin 9.1.1, but my project used
9.1.0. I updated the plugin version and ran the release build again.

The APK built successfully. I installed it on the Android emulator, signed in,
and confirmed that my saved profile loaded from Firestore.