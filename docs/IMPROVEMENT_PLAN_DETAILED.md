# Improvement plan (detailed)

Short version: [IMPROVEMENT_PLAN.md](IMPROVEMENT_PLAN.md). Evidence for every item is in [PROJECT_ANALYSIS_DETAILED.md](PROJECT_ANALYSIS_DETAILED.md), based on `main` at `cc66977`.

Priorities: P0 critical or security, P1 high value, P2 worthwhile, P3 long term. Effort: S (under an hour), M (a few hours), L (a day or more).

## Modernise or archive

Musicly is a finished demo that the README and a blog post point to. Archiving it would keep it readable for those links and simply stop changes. Keeping it as a working demo is also cheap: the web build works today, and IMP-01 to IMP-04 fix the playback bugs and add checks that keep it working. Making it run on phones again is the larger step (IMP-05, IMP-06 and IMP-08) and is only worth it if the app will be shown on devices again. The recommendation is to merge the open fixes and keep it as a web-first demo, and to archive it rather than upgrade it if the mobile builds are not needed.

## Fixes

### IMP-01 Loop sounds and keep slider levels across mute (P1)

- Problem: sounds stop at the end of their file while the tile stays red, the first play ignores the slider (60) and plays at full volume, turning the master volume back on sets every sound to 1.0, and moving a slider while muted makes that sound audible. See [Code quality](PROJECT_ANALYSIS_DETAILED.md#code-quality); `musicly/lib/soundbox.dart:11-17`, `:26-41`.
- Change: set `ReleaseMode.loop` and the slider level before each `resume()`, and keep a muted flag so the master toggle and the sliders both send `muted ? 0 : slider / 100`.
- Benefit: the app behaves like the React Native version it replaces.
- Effort S. Risk: low; the change is limited to `SoundBox`. Dependencies: none.
- Acceptance: widget tests with a mocked `xyz.luan/audioplayers` channel show the loop mode, the starting level and the levels after mute and unmute; the same tests fail on `main`.
- Status: Addressed in [#2](https://github.com/saru2020/Musicly_Flutter/pull/2).

### IMP-04 Remove the asset entry for the missing Images directory (P2)

- Problem: `musicly/pubspec.yaml:85` lists `Images/`, which does not exist, so `flutter analyze` warns and every test and build prints "Error: unable to find directory entry in pubspec.yaml".
- Change: delete the line. The icon source stays in `assets/Images/` for `flutter_launcher_icons`.
- Benefit: one analyzer warning and the misleading error line go away.
- Effort S. Risk: none; the bundled assets of a web build are byte for byte the same. Dependencies: none.
- Acceptance: `flutter analyze` reports 6 issues instead of 7 and the build output has no "unable to find directory entry" line.
- Status: Addressed in [#3](https://github.com/saru2020/Musicly_Flutter/pull/3).

## Testing

### IMP-02 Replace the template test with tests of the real screen (P1)

- Problem: `musicly/test/widget_test.dart` is the `flutter create` counter test and always fails.
- Change: widget tests that pump `MyApp` with the `xyz.luan/audioplayers` method channel mocked and a fake `AudioCache`, covering the layout, play and pause, the master mute and a slider.
- Benefit: `flutter test` passes and catches regressions without playing audio.
- Effort S. Risk: none; test code only. Dependencies: none.
- Acceptance: `flutter test` passes on the branch with Flutter 3.44.6.
- Status: Addressed in [#1](https://github.com/saru2020/Musicly_Flutter/pull/1).

### IMP-09 Check playback on a device or emulator (P3)

- Problem: widget tests mock the audio plugin, so nothing checks that sounds really play and loop on a platform.
- Change: an `integration_test` that starts a sound and reads the player state, run on an Android emulator once IMP-05 is done, and on Chrome.
- Effort M. Risk: emulator jobs are slow and can be flaky. Dependencies: IMP-05.
- Acceptance: the integration test passes locally on an emulator and in CI.
- Status: Proposed.

## Developer experience

### IMP-03 Add CI (P1)

- Problem: nothing runs automatically.
- Change: a GitHub Actions workflow on pull requests and pushes to `main` (Ubuntu 24.04, Flutter 3.44.6, read-only token, 20 minute timeout) that runs `flutter pub get`, `flutter analyze --no-fatal-infos --no-fatal-warnings`, `flutter test` and `flutter build web` in `musicly/`.
- Benefit: every change is analysed, tested and compiled for the web. It deploys nothing.
- Effort S. Risk: low. Dependencies: IMP-02, which is in the same pull request so the workflow passes from the start.
- Acceptance: the workflow passes on its own pull request.
- Status: Addressed in [#1](https://github.com/saru2020/Musicly_Flutter/pull/1).

### IMP-10 Move widget state into State objects and make the analyzer strict (P2)

- Problem: `SoundBox` and `VolumeBox` keep mutable state in widget fields (`must_be_immutable`), the players are never disposed, the slider handler prints and discards errors, and there is dead code (`Util.randomColor`, commented-out blocks). CI therefore has to ignore warnings.
- Change: keep slider level, playing and muted state in the `State` classes, pass the master mute down (for example with a `ValueNotifier<bool>`), dispose the players in `dispose()`, remove the `print` calls and dead code, then drop `--no-fatal-infos --no-fatal-warnings` from the workflow.
- Benefit: `flutter analyze` is clean and stays clean.
- Effort M. Risk: low with the tests from IMP-01 and IMP-02 in place. Dependencies: IMP-01, IMP-03, IMP-04.
- Acceptance: `flutter analyze` reports no issues and CI runs it with default settings.
- Status: Proposed.

### IMP-11 Make builds reproducible (P2)

- Problem: the root `.gitignore:8` ignores `pubspec.lock`, so every `flutter pub get` resolves fresh versions, and no Flutter version is recorded outside the CI workflow.
- Change: remove `pubspec.lock` from `.gitignore`, commit the lock that `flutter pub get` writes with the Flutter version CI uses, and state that version in the README.
- Benefit: local builds and CI use the same packages; CI can run `flutter pub get --enforce-lockfile`.
- Effort S. Risk: low; the lock must be regenerated when Flutter is upgraded. Dependencies: best done together with IMP-06.
- Acceptance: a clean checkout builds with `--enforce-lockfile`.
- Status: Proposed.

## Upgrades

### IMP-05 Migrate the Android project so it builds again (P1)

- Problem: `android/app/build.gradle:26` and `android/settings.gradle:11` apply Flutter's Gradle scripts imperatively; Flutter 3.44.6 replaces both scripts with an error. The project also pins AGP 7.2.0, Gradle 7.5 (end of life 2025-07-31) and Kotlin 1.7.10 (end of life 2022-12-28), and `AndroidManifest.xml:2` still sets `package` instead of a Gradle `namespace`.
- Change: follow Flutter's migration to the `plugins {}` block (https://flutter.dev/to/flutter-gradle-plugin-apply), or regenerate `android/` with `flutter create --platforms=android .` in a copy and carry over the application ID and the launcher icons; move to the AGP, Gradle and Kotlin versions the chosen Flutter release uses (9.0.1, 9.1.0 and 2.3.20 for 3.44.6).
- Benefit: the Android app builds and runs again.
- Effort M. Risk: medium; it needs the Android SDK, and `audioplayers_android` 2.0.0 (with AGP 7.2.2 and Kotlin 1.7.10 in its own build file) may also need IMP-06. Dependencies: an Android SDK; probably IMP-06.
- Acceptance: `flutter build apk --debug` succeeds and the four sounds play on an emulator.
- Status: Proposed. Not verified here: no Android SDK on the machine used.

### IMP-06 Upgrade the dependencies (P2)

- Problem: `audioplayers` 3.0.1 (latest 6.8.1), `flutter_lints` 2.0.3 (6.0.0), `flutter_launcher_icons` 0.11.0 (0.14.4, and a build tool listed under `dependencies`), `cupertino_icons` unused, SDK constraint `>=2.19.2 <3.0.0`. `audioplayers_web` 2.2.0 uses `dart:html` and `package:js`, which blocks WebAssembly builds.
- Change: move to `audioplayers` 6.8.x (needs Flutter 3.44 or later), `flutter_lints` 6.x, `flutter_launcher_icons` 0.14.x under `dev_dependencies`, remove `cupertino_icons`, and raise the SDK constraint to Dart 3. Read the `audioplayers` 4.0, 5.0 and 6.0 changelogs and update the test mocks to the new platform interface.
- Evidence from a scratch copy with only `audioplayers` raised to `^6.8.1` (Flutter 3.44.6, all open fixes applied): the app compiled unchanged (`flutter analyze` showed the same 6 issues), the web build's Wasm dry run passed, and 7 of the 8 widget tests failed because their mocks follow the 3.x channel protocol, while 6.x adds a per-player event channel (`xyz.luan/audioplayers/events/<playerId>`). Native playback was not tried.
- Benefit: current plugin code on every platform, and no WebAssembly blockers left in the web build's dry run.
- Effort M. Risk: medium; three major versions of the audio plugin, retested on each platform. Dependencies: IMP-01 and IMP-02 first, so behaviour is pinned by tests.
- Acceptance: analyze, tests and the web build pass; sounds play on web and on at least one native platform.
- Status: Proposed.

### IMP-07 Move the web bootstrap off deprecated APIs (P2)

- Problem: `web/index.html:35-56` uses the service worker and `FlutterLoader.loadEntrypoint`, which `flutter build web` reports as deprecated; `web/manifest.json:6-7` has the placeholder colours `#AARRGGBB` copied from `pubspec.yaml:50-51`.
- Change: regenerate the web files with `flutter create --platforms=web .` in a copy (the new template loads `flutter_bootstrap.js`), keep the icons, and set real colours in the `flutter_icons` settings before regenerating the manifest.
- Benefit: no deprecation warnings, and the web app keeps working when Flutter removes the old loader.
- Effort S. Risk: low; check the built app in a browser. Dependencies: none.
- Acceptance: `flutter build web` prints no deprecation warning and the app loads.
- Status: Proposed.

### IMP-08 Bring the iOS and macOS projects up to date (P3)

- Problem: neither was built here (no full Xcode). The next macOS build runs Flutter's migrations on five tracked files (deployment target 10.14 to 10.15, `AppDelegate.swift` to `@main`), and `macos/Podfile.lock` was written by CocoaPods 1.11.3.
- Change: on a Mac with Xcode, build both, commit the migrations Flutter makes, refresh the Podfile locks and check playback.
- Effort M. Risk: low to medium. Dependencies: IMP-06 if done together.
- Acceptance: `flutter build ios --no-codesign` and `flutter build macos` succeed and the sounds play.
- Status: Proposed. Not verified here: needs Xcode.

## Infrastructure and security

### IMP-12 Prepare for a store or download release (P3)

- Problem: the identifiers are the `com.example.musicly` placeholder, the Android release build is signed with the debug key (`android/app/build.gradle:60`), and `config.json` packages the Debug macOS build under the title "Muscily".
- Change: choose real identifiers, add release signing kept out of Git (the `android/.gitignore` already ignores `key.properties` and keystores), and point `config.json` at the Release build with the right title.
- Effort M. Risk: low. Dependencies: IMP-05 and IMP-08.
- Acceptance: signed release builds with the new identifiers.
- Status: Proposed; only needed if the app is to be published.

## Enhancements

### IMP-14 Shrink the bundled audio (P3)

- Problem: the four MP3s are 17.8 MB at 160 to 192 kbit/s; they are bundled into every build, and the web app downloads each one the first time it plays.
- Change: re-encode at a lower bit rate or as shorter loops that join cleanly, and listen for gaps at the loop point.
- Effort S. Risk: audible quality loss or clicks at the loop. Dependencies: IMP-01.
- Acceptance: smaller assets with no audible seam.
- Status: Proposed.

## Documentation

### IMP-13 Correct the README and add the project documents (P2)

- Problem: the usage section (`README.md:46-61`) does not say to run the commands in `musicly/`, nothing says which platforms still build, and `musicly/README.md` is the `flutter create` template.
- Change: add the documents in `docs/`, a Documentation section in the README, the `cd musicly` step and a note on platform status. Later, replace `musicly/README.md` with a pointer to the root README.
- Effort S. Risk: none. Dependencies: none.
- Acceptance: a newcomer can build the web app from the README alone.
- Status: Addressed alongside these documents, except for `musicly/README.md`.

## Open issues

The repository has no open issues and has never had any.

## Suggested order

1. Quick wins: IMP-02 and IMP-03 (one pull request), IMP-04, IMP-01, IMP-13.
2. Next: IMP-07, IMP-10, IMP-06 with IMP-11, then IMP-05.
3. Later: IMP-08, IMP-09, IMP-12 and IMP-14, only if the app is going back onto devices or into a store.
