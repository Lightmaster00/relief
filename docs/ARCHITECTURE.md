# How Relief is built

Relief is one Swift package (`Package.swift`): an executable target in `Sources/Relief`
and its tests in `Tests/ReliefTests`. `build.sh` turns the executable into a signed
`Relief.app` with `Resources/Info.plist`.

## Source files

| File | Lines | Role |
|------|------:|------|
| `AppAudio.swift` | 116 | Apps playing sound and their volume. |
| `AppDelegate.swift` | 176 | Menu bar item, shortcuts and wiring. |
| `AudioEngine.swift` | 601 | Core Audio process tap on every app, aggregate device and output; standby after silence. |
| `AudioPermission.swift` | 63 | System Audio Recording permission. |
| `Brand.swift` | 45 | Colours and the app icon drawn in code. |
| `CoreAudioHelpers.swift` | 192 | Thin wrappers around Core Audio properties. |
| `DSP.swift` | 423 | Filters and effects (biquads, crossfeed, binaural, compressor, limiter). |
| `HeadphoneEQ.swift` | 99 | Headphone model correction from AutoEq data. |
| `HotKeys.swift` | 67 | Global shortcuts through the Carbon hot-key API (needs no Accessibility permission). |
| `HUD.swift` | 94 | On-screen confirmation, like the system volume overlay. |
| `Localization.swift` | 187 | Interface strings in English, French, Spanish, German and Japanese, picked from the system language. |
| `Model.swift` | 405 | App state and presets. |
| `OutputDevices.swift` | 202 | Output devices, speakers or headphones per output. |
| `PanelView.swift` | 681 | Menu bar panel. |
| `SettingsView.swift` | 145 | Settings window. |
| `Shortcuts.swift` | 226 | Shortcut recorder and the list of actions that can get a shortcut. |
| `SoundProcessor.swift` | 514 | Real-time chain: per-app volume, equalizer, effects, 3D, booster and limiter. |
| `SoundSettings.swift` | 177 | Sound settings shared with the audio thread. |
| `Updater.swift` | 311 | In-app updates: reads the latest GitHub release, downloads the `.zip`, checks that the new app satisfies the running app's code-signing requirement, then swaps it in and relaunches. |

## Tests

`swift test` runs `DSPTests.swift`, `RenderTests.swift`. They cover the logic that runs without the
interface; screens are checked by hand.

## Continuous integration

- `.github/workflows/ci.yml`: on every push and pull request, builds the app and runs the tests on a Mac.
- `.github/workflows/release.yml`: on a push to `main` whose `CFBundleShortVersionString` has no
  release yet, tests, builds, signs and publishes `Relief.dmg` (downloads) and `Relief.zip`
  (in-app updates). Without the signing secrets it stops with a notice.

## Updates

`Updater.swift` reads the latest release of this repository, downloads the `.zip`, checks with
`codesign` that the new app satisfies the running app's designated requirement (same certificate),
then replaces the app and relaunches it.
