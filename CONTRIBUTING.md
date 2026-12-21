# Contributing to Relief

Thanks for your interest! Relief is a small native macOS app (Swift, macOS 14+), built with
Swift Package Manager — no Xcode project needed.

## Build and run

```sh
./build.sh install   # build, install /Applications/Relief.app and relaunch
./build.sh test      # run the tests (swift test)
./build.sh dmg       # build/Relief.dmg
```

Permissions the app uses: *System Audio Recording* (process taps); nothing is recorded or saved. Builds are signed with a local certificate created on the
first build, so macOS keeps the permissions you granted between builds.

## Before opening a pull request

- `./build.sh test` passes. Add a test for a bug you fix when the code can be tested without the UI
  (see `Tests/`).
- Interface text goes through `Localization.swift` and gets all five languages (English, French,
  Spanish, German, Japanese). If you don't speak one of them, write the English text and say so in
  the pull request.
- Keep the app's promise: the sound is processed on your Mac and never leaves it.
- One change per pull request, with a short description of what it does and how you checked it.

Every pull request is built and tested on a Mac by GitHub Actions.

## Releases (maintainer)

Change `CFBundleShortVersionString` in `Resources/Info.plist`, add the changes to `CHANGELOG.md`
and push to `main`: GitHub builds, signs and publishes the release, and the app offers the update.
The repository needs its signing secrets once (`./build.sh setup-signing` on the maintainer's Mac).

## Licence

By contributing, you agree that your contribution is released under the MIT licence of the project.
