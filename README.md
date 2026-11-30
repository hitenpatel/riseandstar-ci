# riseandstar-ci

GitHub Actions workflows for Rise and Star. The source lives on a private host and is cloned at run time; nothing from it is stored here. Runs are started by hand for a given commit, and once a week.

- `ios.yml`: builds the app for the iOS simulator and runs the Maestro smoke flow on an iPad simulator.
- `android.yml`: builds the debug app and runs the Maestro smoke flow on an Android emulator.
- `android-release.yml`: builds the unsigned release app bundle (kept as the `android-release` artifact, with its R8 mapping and sha256) and a release APK signed with a throwaway key made in the job, and runs the same Maestro flows against that APK on an Android emulator.
