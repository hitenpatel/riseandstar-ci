# riseandstar-ci

GitHub Actions workflows for Rise and Star. The source lives on a private host and is cloned at run time; nothing from it is stored here. Runs are started by hand for a given commit, and once a week.

- `ios.yml`: builds the app for the iOS simulator and runs the Maestro smoke flow on an iPad simulator.
- `android.yml`: builds the debug app and runs the Maestro smoke flow on an Android emulator.
