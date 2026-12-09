<p align="center">
  <img src="AppIcon.icon/Assets/Icon-Dark-1024x1024.png" alt="Pirtch logo: a blue bird perched on a branch, holding an olive branch" width="160">
</p>

<h1 align="center">Pirtch for iOS</h1>

<p align="center">
  A decentralized social network client for iPhone and iPad.
</p>

## About

Pirtch for iOS is a client for decentralized social networks built on open, federated protocols. With one account you can follow people across the fediverse, read your home timeline in chronological order, and post text, images, video, audio and polls to your followers or to the public.

This project is a fork of [Mastodon for iOS](https://github.com/mastodon/mastodon-ios), rebranded as Pirtch.

## Features

- **Chronological home feed** with no algorithms, ads or clickbait
- **Explore** trending posts, hashtags, links and people
- **Post** with threads, polls, content warnings, and images, video and audio
- **Follow hashtags** and keep up with topics in real time
- **Lists and filters** to organize who you follow and hide content you don't want to see
- **Notifications**, including push notifications through the notification service extension
- **Multiple accounts** with quick switching between them
- **Share extension** to post links and media from other apps
- **Widgets** for the Home Screen
- **Translations** into dozens of languages (see [Translations](#translations))

## Building

The app builds **unsigned from source**. No Apple Developer account, signing certificate or provisioning profile is needed.

### Requirements

- macOS with Xcode 27 (CI uses Xcode 27.1 on the `xcode-27` runner)
- iOS 18.6 or later as the deployment target

### Build from the command line

Clone the repository:

```sh
git clone https://github.com/mickpister/pirtch-ios.git
cd pirtch-ios
```

Resolve the Swift package dependencies and build the app for the iOS Simulator, unsigned, as CI does:

```sh
xcodebuild -resolvePackageDependencies -project Pirtch.xcodeproj -scheme Pirtch

xcodebuild build -project Pirtch.xcodeproj -scheme Pirtch \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath build/sim \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY= DEVELOPMENT_TEAM= PROVISIONING_PROFILE_SPECIFIER=
```

Build and run the tests on a simulator, unsigned, as CI does:

```sh
xcodebuild build-for-testing -project Pirtch.xcodeproj -scheme Pirtch \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -derivedDataPath build/sim \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY= DEVELOPMENT_TEAM= PROVISIONING_PROFILE_SPECIFIER=

xcodebuild test-without-building -project Pirtch.xcodeproj -scheme Pirtch \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -derivedDataPath build/sim \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY= DEVELOPMENT_TEAM= PROVISIONING_PROFILE_SPECIFIER= \
  -skip-testing:PirtchUITests/PirtchUISnapshotTests
```

CI skips `PirtchUISnapshotTests`, the App Store screenshot generator, because those tests drive live servers and need a real account. They are still compiled in the build-for-testing step. Use any installed iPhone simulator as the destination.

Build an unsigned app for a device and package it as an `.ipa`:

```sh
xcodebuild build -project Pirtch.xcodeproj -scheme Pirtch \
  -configuration Release -destination 'generic/platform=iOS' \
  -derivedDataPath build/device \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY= DEVELOPMENT_TEAM= PROVISIONING_PROFILE_SPECIFIER=

mkdir -p ipa/Payload
cp -R "$(find build/device/Build/Products -maxdepth 2 -name Pirtch.app | head -n 1)" ipa/Payload/
(cd ipa && zip -qry ../Pirtch-unsigned.ipa Payload)
```

You can also open `Pirtch.xcodeproj` in Xcode, wait for the Swift packages to resolve, select the `Pirtch` scheme and build it.

### Configuring endpoints

All addresses the app calls are listed in one file, [`Endpoints.xcconfig`](./Endpoints.xcconfig). `PIRTCH_*` keys default to `localhost`, which means "not configured": the matching feature is hidden or skipped until a real address is set. `EXT_*` keys are live third-party services (the server directory `api.joinmastodon.org`) and keep their real values. Use `make configure-endpoints` to set values and `make check-endpoints` to check them.

## Contributing

Contributions are welcome through [pull requests](https://github.com/mickpister/pirtch-ios/pulls) against the `develop` branch. To report a bug or suggest an improvement, open a pull request describing it (GitHub Issues are currently disabled for this repository). See the [contributing notes](./Documentation/CONTRIBUTING.md) and the [architecture overview](./Documentation/How-it-works.md) for details specific to the iOS app.

## Translations

The app's strings are in Xcode String Catalogs (`.xcstrings`), mainly `Pirtch/Resources/Localizable.xcstrings` and the catalogs under `PirtchSDK/Sources/PirtchLocalization/Resources/`. Supporting translation sources are in the `Localization/` folder. To improve or add a translation, open a pull request that updates the relevant files.

## Distribution

Pirtch for iOS is not on the App Store. It is built unsigned from source; the CI workflow also publishes an unsigned `.ipa` build artifact.

## Acknowledgments

Thanks to [these open-source projects](./Documentation/Acknowledgments.md).

## License and attribution

Pirtch for iOS is free software released under the [GNU General Public License v3.0](./LICENSE), the same license as the upstream project.

It is a fork of [Mastodon for iOS](https://github.com/mastodon/mastodon-ios). Copyright for the original work belongs to Mastodon gGmbH and the upstream contributors.

The Mastodon name and logo are trademarks. If you intend to redistribute a modified version of this app, use a unique name and icon for your app that does not mistakenly imply any official connection with or endorsement by the Mastodon non-profit organisation.
