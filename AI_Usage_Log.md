# AI Usage Log — FocusNFlow

**Project team:** Abubeker Mohammed and Jalen Artis

## Android release build

I used AI to understand why my Android release build failed. The error showed that Flutter required Android Gradle Plugin 9.1.1, but my project used 9.1.0. I updated the plugin version and ran the release build again.

The APK built successfully. I installed it on the Android emulator, signed in, and confirmed that my saved profile loaded from Firestore.

## Testing with two accounts

When I signed in as the second user, the first user appeared signed out in the other browser tab. I asked AI how to keep both accounts signed in. I used Chrome for the group owner and Brave for the group member.

With both accounts open, I paused the shared focus timer and confirmed that both windows showed 1:49 remaining. Only the owner’s window showed the Resume button.