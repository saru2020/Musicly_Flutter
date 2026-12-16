# Project analysis (detailed)

Based on `main` at `cc66977` (2024-09-17). Short version: [PROJECT_ANALYSIS.md](PROJECT_ANALYSIS.md).

## Purpose and current status

Musicly plays four ambient sounds (fire, rain, thunder and wind) that can be mixed, each with its own volume slider, plus a master mute toggle. The README describes it as a Flutter version of Noisli's core functionality, with no affiliation to Noisli (`README.md:2-4`), and links to a blog post about the project (`README.md:8`) and to the earlier React Native version, `saru2020/Musicly` (`README.md:41`).

It is a personal demo rather than a product. All the code was written on 2023-02-14; the later commits are README edits (2023-02-19 and 2024-09-17) and an Android screenshot (2023-02-21). There are 12 commits in total, no issues or pull requests have ever been opened, and the repository has no releases, tags, deployments or GitHub Pages site.

## Tech stack

Versions were read from the repository and compared with pub.dev, the Flutter releases manifest and endoflife.date on 2026-12-17. endoflife.date has no Flutter, Dart or Android Gradle Plugin entry.

| Item | In the repository | Latest |
| --- | --- | --- |
| Flutter | Created with 3.7.3 (`musicly/.metadata`, revision `9944297`, released 2023-02-09). No version is pinned. Checked here with 3.44.6. | 3.50.3 stable (2026-12-10, Dart 3.14.3) |
| Dart SDK constraint | `>=2.19.2 <3.0.0` (`musicly/pubspec.yaml:22`); Dart 3.12.2 accepts it, and the language version stays 2.19 | Dart 3.14.3 |
| `audioplayers` | `^3.0.1` (`pubspec.yaml:38`), resolves to 3.0.1 (2023-01-28) | 6.8.1 (2026-06-27, needs Flutter 3.44 or later) |
| `flutter_launcher_icons` | `^0.11.0` under `dependencies` (`pubspec.yaml:39`), resolves to 0.11.0 | 0.14.4 |
| `cupertino_icons` | `^1.0.2` (`pubspec.yaml:37`), resolves to 1.0.9; not used in `lib/` | 2.0.0 (needs Dart 3.12) |
| `flutter_lints` | `^2.0.0` (`pubspec.yaml:69`), resolves to 2.0.3 | 6.0.0 (needs Dart 3.8) |
| Android Gradle Plugin | 7.2.0 (`musicly/android/build.gradle:9`) | Latest not checked; Flutter 3.44.6 templates use 9.0.1 |
| Gradle | 7.5 (`musicly/android/gradle/wrapper/gradle-wrapper.properties`) | 9.9.4 (Flutter 3.44.6 templates use 9.1.0); Gradle 7 reached end of life on 2025-07-31 |
| Kotlin | 1.7.10 (`musicly/android/build.gradle:2`) | 2.5.0 (Flutter 3.44.6 templates use 2.3.20); Kotlin 1.7 reached end of life on 2022-12-28 |
| Apple targets | iOS 11.0 (`musicly/ios/Runner.xcodeproj/project.pbxproj`), macOS 10.14 (`musicly/macos/Podfile:1`) | Flutter 3.44.6 raises macOS to 10.15 on the next macOS build |

There is no `pubspec.lock` in the repository: the root `.gitignore:8` ignores it, so every `flutter pub get` resolves the newest versions the constraints allow. With Flutter 3.44.6 that is 71 packages.

## Architecture

The repository root holds the README, the licence (The Unlicense) and a `.gitignore`. Everything else is the Flutter project in `musicly/`:

| Path | Role |
| --- | --- |
| `lib/main.dart` | Entry point. `MyApp` builds one screen: the master toggle above two rows of two sound tiles (`main.dart:45-82`). |
| `lib/soundbox.dart` | `SoundBox`: a 120 by 120 tile with the sound's icon and a slider under it. Each tile owns one `AudioPlayer`. |
| `lib/volumebox.dart` | `VolumeBox`: the master toggle, a speaker icon that switches between on and off. |
| `lib/models.dart` | `DataType` (fire, rain, thunder, wind) and `Data`, which maps a type to its icon and its MP3 asset. |
| `assets/Sounds/` | `Fire.mp3` (339 s), `Rain.mp3` (205 s), `Thunder.mp3` (47 s), `Wind.mp3` (290 s), 17.8 MB together. |
| `assets/Images/MusiclyAppIcon.png` | Source image for `flutter_launcher_icons` (`pubspec.yaml:41-58`); not bundled in the app. |
| `app_screenshots/` | The four screenshots shown in the README. |
| `config.json` | Configuration for the `appdmg` tool (named in commit `d3558f4`) that packages a macOS disk image; not mentioned in the README. |
| `test/widget_test.dart` | The counter test that `flutter create` writes. |
| `android/`, `ios/`, `macos/`, `linux/`, `windows/`, `web/` | Platform projects from `flutter create` on 3.7.3, with launcher icons made by `flutter_launcher_icons`. |

How a sound plays:

```mermaid
flowchart LR
  User((User)) -->|tap tile| SoundBox
  User -->|move slider| SoundBox
  User -->|tap speaker| VolumeBox
  VolumeBox -->|onPressed| MyApp["_MyAppState.volumePressed"]
  MyApp -->|"volume(isOn)"| SoundBox
  SoundBox -->|"setSource, resume, pause, setVolume"| Player["AudioPlayer, audioplayers 3.0.1"]
  Player -->|"AssetSource Sounds/*.mp3"| Cache["AudioCache"]
  Cache -->|"native: copy to a temp file, web: asset URL"| Plugin["Platform plugin"]
```

State lives in fields of the widget classes rather than in their `State` objects: `SoundBox.currentSliderValue`, `isPlaying` and `player` (`soundbox.dart:6-9`) and `VolumeBox.isOn` (`volumebox.dart:8`). This works only because `_MyAppState` creates the four `SoundBox` widgets once and keeps them in fields (`main.dart:26-30`). Nothing is persisted; every launch starts with all sounds stopped and every slider at 60.

There are no external services. The app makes no network calls of its own; on web, `AudioCache` in `audioplayers` 3.0.1 preloads each asset with an HTTP GET to the app's own origin.

## Getting started (as verified)

Checked on macOS (arm64) with Flutter 3.44.6 and Dart 3.12.2, from `musicly/`. The Android SDK and a full Xcode were not available, so the Android, iOS and macOS builds are not verified.

| Command | Result on `main` |
| --- | --- |
| `flutter pub get` | Succeeds. It also rewrites three tracked plugin registration files that the Flutter tool maintains: `linux/flutter/generated_plugins.cmake` and `windows/flutter/generated_plugins.cmake` gain the `jni` plugin, and `macos/Flutter/GeneratedPluginRegistrant.swift` loses `path_provider_foundation`. |
| `flutter analyze` | Exits 1 with 7 issues: 3 warnings and 4 infos (see Code quality). |
| `flutter test` | Exits 1: the only test is the template counter test, and the app has no counter. |
| `flutter build web` | Succeeds in about 30 s. `build/web` is 58 MB and `main.dart.js` is 2.0 MB. |
| `python3 -m http.server --bind 127.0.0.1` in `build/web`, then a browser | The screen renders. Tapping a tile turns it red and the browser fetches that tile's MP3; whether sound comes out was not checked. The server saw no CanvasKit request, so the browser loaded the engine from Flutter's CDN, the default. |
| `flutter build apk --debug` | Not run to completion: no Android SDK. See Risks for why it cannot build with this Flutter version anyway. |
| `flutter build macos --debug` | Stops because `xcodebuild` needs a full Xcode, after Flutter's migrations have rewritten five tracked files: `musicly/.gitignore`, `macos/Podfile`, `macos/Runner.xcodeproj/project.pbxproj`, the `Runner.xcscheme` and `macos/Runner/AppDelegate.swift`. |

The README's usage section (`README.md:46-61`) gives `flutter pub get` and `flutter run` but not that both must be run inside `musicly/`; from the repository root `flutter pub get` fails because there is no `pubspec.yaml` there. No configuration, environment variables or credentials are needed.

## Code quality

The code is small (four files in `lib/`, 229 lines of Dart by `cloc`) and easy to follow. `dart format` reports no changes. The issues:

- Playback bugs, confirmed by reading the code and the `audioplayers` 3.0.1 sources:
  - Sounds do not loop. The release mode is never set, so the default (`ReleaseMode.release`) applies and a sound stops at the end of its file, while `isPlaying` stays true and the tile stays red (`soundbox.dart:26-37`). Thunder stops after 47 seconds. After that, one tap only turns the tile white and a second tap starts the sound again.
  - The first play is at full volume although the slider shows 60: the slider value is only sent to the player from the slider callback (`soundbox.dart:39-41`, `:78-90`).
  - Turning the master volume back on sets every player to 1.0 (`soundbox.dart:11-17`), so all slider levels are lost.
  - Moving a slider while muted sends `slider / 100` to the player, so that sound becomes audible while the toggle still shows muted.
  The React Native version loops (`setNumberOfLoops(-1)`), applies the slider level when a sound starts and restores each sound's own level when the volume control comes back on (`Components/SoundBox.js` in `saru2020/Musicly`), so these are regressions in the port.
- `flutter analyze` on `main`: `must_be_immutable` warnings for `SoundBox` and `VolumeBox` (mutable fields in widget classes), `asset_directory_does_not_exist` for the `- Images/` entry (`pubspec.yaml:85`; the image lives in `assets/Images/` and is only read by `flutter_launcher_icons`), three `avoid_print` infos (`soundbox.dart:62`, `:87`, `:88`) and one `sized_box_for_whitespace` info (`soundbox.dart:71`). The missing directory also prints "Error: unable to find directory entry in pubspec.yaml" on every test and build, without failing them.
- Error handling: `play()` and `volume()` are `async` functions returning `void`, so a platform error becomes an unhandled exception, and the slider callback discards errors with `.catchError((e) {})` (`soundbox.dart:83-89`).
- Dead and leftover code: `Util.randomColor` is unused (`main.dart:8-12`), there are commented-out blocks (`models.dart:4-7`, `:19-23`), the `Data.icon` and `Data.soundSource` if-chains end in fallbacks that the enum makes unreachable (`models.dart:32-58`), and `setSource` runs before every pause as well as every play (`soundbox.dart:27`).
- The players are never disposed. With a single screen that lives as long as the app, this does not leak in practice.

## Testing

`test/widget_test.dart` is the unchanged `flutter create` counter test and fails on `main`. Nothing else is tested, and nothing runs automatically. Widget tests can cover the real behaviour without audio hardware by mocking the `xyz.luan/audioplayers` method channel that `audioplayers` 3.0.1 uses on every platform except web.

## Security

- `gitleaks` 8.30.1 finds nothing in the tree or in the history. The app has no credentials, accounts, network code or user data.
- `osv-scanner` 2.6.0 reports no known vulnerabilities in the 71 packages that Flutter 3.44.6 resolves.
- The Android release build is signed with the debug key (`android/app/build.gradle:60`), the `flutter create` default. That is fine for a demo but blocks a store release.
- The macOS debug and profile entitlements allow incoming network connections (`macos/Runner/DebugProfile.entitlements`), the `flutter create` default for those builds; the release entitlements only enable the sandbox.
- Without a lockfile, a build can pick up a different version of any dependency than the one tested.

## Performance and scalability

The bundled MP3s are 17.8 MB at 160 to 192 kbit/s. On Android, iOS, macOS, Linux and Windows, `AudioCache` copies each one to a temporary file on its first play. The web build loads `main.dart.js` (2.0 MB) plus CanvasKit, which by default comes from Flutter's CDN rather than from `build/web`. The Wasm dry run that `flutter build web` performs reports that `audioplayers_web` 2.2.0 uses `dart:html` and `package:js`, so the app cannot be built for WebAssembly. Scalability does not apply to a single-screen app without a backend.

## Tooling and delivery

- Linting comes from `flutter_lints` 2.0.3 through `analysis_options.yaml`; nothing enforces it.
- There is no CI, no Git hooks and no release automation. No workflows, deployments or GitHub Pages site exist, so nothing deploys from this repository.
- `web/index.html` still uses the service worker and `FlutterLoader.loadEntrypoint`, which `flutter build web` reports as deprecated (`index.html:37`, `:46`).
- `config.json` packages `build/macos/Build/Products/Debug/musicly.app`, a debug build, and its title is spelt "Muscily".
- Template placeholders remain: the `com.example.musicly` application and bundle identifiers, the description "A new Flutter project." (`pubspec.yaml:2`, `web/index.html:21`, `web/manifest.json:8`, `musicly/README.md`) and the web manifest colours `#AARRGGBB` (`web/manifest.json:6-7`), copied from the `flutter_icons` settings (`pubspec.yaml:50-51`).

## Documentation

The README has screenshots for macOS, iOS, Android and Chrome, the blog link and a two-command usage section. The usage section misses the `cd musicly` step and does not say which platforms still build. `musicly/README.md` is the `flutter create` template text.

## Risks and known issues

| Severity | Issue | Evidence |
| --- | --- | --- |
| High | The Android project cannot build with Flutter 3.44.6. It applies Flutter's Gradle plugin imperatively, and in that release `flutter.gradle` and `app_plugin_loader.gradle` only throw "You are applying Flutter's main Gradle plugin imperatively ... not possible anymore". Gradle 7.5 and Kotlin 1.7.10 are past end of life, and the manifest still uses the `package` attribute instead of a Gradle `namespace`. | `android/app/build.gradle:24-26`, `android/settings.gradle:11`, `android/app/src/main/AndroidManifest.xml:2` |
| Medium | Sounds stop at the end of their file while shown as playing, the first play ignores the slider, and the master toggle resets or bypasses the slider levels. | `soundbox.dart:11-17`, `:26-41` |
| Medium | No working test and no CI, so regressions are only found by hand. | `test/widget_test.dart` |
| Medium | Dependencies are far behind: `audioplayers` 3.0.1 against 6.8.1, `flutter_lints` 2.0.3 against 6.0.0. The web build cannot use Wasm and its bootstrap is deprecated. | `pubspec.yaml:37-39`, `:69`, `web/index.html:35-56` |
| Low | iOS and macOS are unverified, and the next macOS build rewrites five tracked files through Flutter's migrations. | Getting started |
| Low | No lockfile and no pinned Flutter version, and `flutter pub get` rewrites three tracked plugin registration files. | `.gitignore:8` |
| Low | Template placeholders (identifiers, descriptions, web colours) and the debug build in `config.json`. | Tooling and delivery |

## Strengths

- Small, readable code with one runtime dependency doing real work (`audioplayers`).
- No backend or accounts: the sounds are bundled, so it needs no keys or server.
- One codebase with platform projects for six targets and launcher icons for five of them, and the web build works with Flutter 3.44.6.
- The README shows the app running on four platforms.

## Improvement plan

See [IMPROVEMENT_PLAN_DETAILED.md](IMPROVEMENT_PLAN_DETAILED.md).
