# Improvement plan

The top priorities:

1. IMP-01: make sounds loop, start at their slider level and keep each slider level when the master volume is muted and unmuted. Addressed in [#2](https://github.com/saru2020/Musicly_Flutter/pull/2).
2. IMP-02 and IMP-03: replace the failing template test with tests of the real screen, and add CI that runs analyze, the tests and a web build on every pull request. Addressed in [#1](https://github.com/saru2020/Musicly_Flutter/pull/1).
3. IMP-04: remove the asset entry for the `Images/` directory that does not exist. Addressed in [#3](https://github.com/saru2020/Musicly_Flutter/pull/3).
4. IMP-05: migrate the Android project to Flutter's declarative Gradle setup and current Gradle and Kotlin, so it builds again. Proposed; needs an Android SDK.
5. IMP-06: upgrade `audioplayers` from 3.0.1 to 6.x with the other dependencies. Proposed.

The app is a finished demo, so the plan also weighs keeping it as a web-first demo against archiving it.

Full plan, with every item and the suggested order: [IMPROVEMENT_PLAN_DETAILED.md](IMPROVEMENT_PLAN_DETAILED.md).
