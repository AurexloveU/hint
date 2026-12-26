# Hint
[![TravisCI](https://api.travis-ci.org/crsmithdev/hint.svg?branch=master)](https://travis-ci.org/crsmithdev/hint)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Hint is a simple mindfulness reminder for macOS.

**[Upstream releases](https://github.com/crsmithdev/hint/releases)**

## Requirements

- macOS 12 or later for this build
- Xcode with Swift 5 language mode for development

## Features

- 25 mindfulness-focused quotes delivered by notification
- Configurable notification intervals from 10 minutes to 8 hours
- Configurable reading time, including the option to keep a quote visible until clicked
- Configurable notification sounds
- Quote shuffle
- Pause for preset intervals, or until resumed
- Auto-launch on startup

## Reading a hint

In the menu bar, choose **Display Duration** and select **8 Seconds** (the default),
**15 Seconds**, **30 Seconds**, **60 Seconds**, or **Until Clicked**.
Choose **Show Hint Now** to try it. Timing starts once the quote has slid into
view. Click anywhere on the hint to dismiss it early.

Your choice is saved for future hints. It leaves **Interval** (how often
hints appear) unchanged. A reminder that falls due while you are still
reading will neither interrupt you nor skip the next quote.

## Screenshots

![Menu](https://raw.githubusercontent.com/crsmithdev/hint/master/Screenshots/menu.png)
![Notification](https://raw.githubusercontent.com/crsmithdev/hint/master/Screenshots/notification.png)

## Installation

### Build the display-duration change

The original releases linked above predate this change. For a local build,
run the following from the project directory with Xcode installed.

```sh
xcodebuild -project Hint.xcodeproj -scheme HintTests -configuration Release \
  -destination 'generic/platform=macOS' -derivedDataPath build \
  CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= \
  CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO build
```

Open `build/Build/Products/Release/Hint.app`. This build is signed locally.
To run the tests, use the HintTests scheme in Xcode.

### Original releases
1. Download `Hint.zip` from the latest [release](https://github.com/crsmithdev/hint/releases)
2. Extract `Hint.zip`
3. Open the `Hint` folder
4. Drag the `Hint` app into your `Applications` folder
5. Run `Hint`
6. To launch it automatically on startup, toggle the `Auto Launch` item on the menu

## To Do

- Additional, specifically-focused quote collections
- User-defined quote collections & custom messages
- User-defined interval option
- Additional sounds
- Settings window
- v1.0 release
- App store publication
