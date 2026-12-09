# CornerClock

A tiny native macOS menu-bar clock that stays visible while the menu bar is hidden — a lightweight alternative to [Corner Time](https://corner.inc).

The clock lives as a borderless, click-through overlay pinned to a corner of the screen. It keeps its position when the menu bar appears and disappears, works across Spaces and full-screen apps, and can be shown on every display.

## Features

- Six anchor positions: top/bottom × left/center/right.
- Four configurable margins plus inner horizontal/vertical padding.
- Optional auto-hide when the menu bar appears (independent of position).
- 24/12-hour time, seconds, date, weekday, and a custom `DateFormatter` pattern.
- Fonts: SF Pro, SF Rounded, SF Mono; adjustable size.
- Automatic or custom text color; optional background with color, opacity, and corner radius.
- Show on all displays or only the main one.
- Launch at login via `SMAppService`.
- Localized in 12 languages (including Arabic RTL) with a language picker.
- Fixed-width rendering: tabular digits, so the pill never resizes with the seconds.

## Requirements

- macOS 13.0 or later.

## Build

Requires [XcodeGen](https://github.com/yonaskolb/XcodeGen) and Xcode.

```bash
make build   # generates the Xcode project and builds Release
make run     # builds and opens the app
```

The built app is written to `dist/CornerClock.app`.

## Signing

The app is ad-hoc signed (`CODE_SIGN_IDENTITY: "-"`) and not notarized. It is intended for personal use on your own Mac, not for distribution to others.

## License

Public domain, released under [CC0 1.0 Universal](LICENSE). No conditions, no attribution required.
