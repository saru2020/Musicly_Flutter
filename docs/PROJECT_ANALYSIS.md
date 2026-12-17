# Project analysis

Musicly is a small Flutter app that recreates the core of Noisli: four ambient sounds (fire, rain, thunder and wind) that play together, each with its own volume slider, plus a master mute toggle. It is a personal demo, written in February 2023 after an earlier React Native version.

The app is four Dart files in `musicly/lib` on top of `audioplayers` 3.0.1, with the sounds bundled as MP3 assets, so it needs no backend, accounts or configuration. The Android, iOS, macOS, Linux, Windows and web projects come from `flutter create` on Flutter 3.7.3.

With Flutter 3.44.6 the web build works, `flutter analyze` reports 7 issues and the only test, the unchanged template counter test, fails. The top risks:

- The Android project applies Flutter's Gradle plugin in the old imperative way, which Flutter 3.44.6 rejects, and it uses Gradle 7.5 and Kotlin 1.7, both past end of life. No Android, iOS or macOS build could be run for this analysis.
- Sounds stop at the end of their file while the tile still shows them playing, and the master toggle resets every slider to full volume.
- Dependencies are far behind (`audioplayers` 3.0.1 against 6.8.1), with no lockfile, no working tests and no CI.

iOS and macOS were not checked because no full Xcode was available. The README explains how to install and run the app from `musicly/`.

Full details: [PROJECT_ANALYSIS_DETAILED.md](PROJECT_ANALYSIS_DETAILED.md).
