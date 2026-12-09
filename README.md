# Pirtch for iOS

> Pirtch is a fork of the official [Mastodon for iOS](https://github.com/mastodon/mastodon-ios) app (GPL-3). Upstream copyright and license notices are retained.

[![CI](https://github.com/mickpister/pirtch-ios/actions/workflows/build-only.yml/badge.svg)](https://github.com/mickpister/pirtch-ios/actions/workflows/build-only.yml) [![Crowdin](https://badges.crowdin.net/mastodon-for-ios/localized.svg)](https://crowdin.com/project/mastodon-for-ios)

<a href="https://apps.apple.com/us/app/pirtch-for-iphone/id1571998974?itsct=apps_box_badge&amp;itscg=30200" style="display: inline-block; overflow: hidden; border-top-left-radius: 13px; border-top-right-radius: 13px; border-bottom-right-radius: 13px; border-bottom-left-radius: 13px; width: 250px; height: 83px;"><img src="https://tools.applemediaservices.com/api/badges/download-on-the-app-store/black/en-us?size=250x83&amp;releaseDate=1627603200&h=72b0c8495c2c0af1291efef280c4c2c1" alt="Download on the App Store" style="border-top-left-radius: 13px; border-top-right-radius: 13px; border-bottom-right-radius: 13px; border-bottom-left-radius: 13px; width: 250px; height: 83px;"></a>

## Introduction

This is the repository for the official iOS app for Pirtch.

You can install the app from the App Store. You can build the app from source and file bug reports here.

Please note that this app is intended to be used with Pirtch servers. Our team does not have bandwidth to ensure compatibility with other server software, which means that unsolicited pull requests focused on that goal will most likely be closed.

Read this blog post for this app to learn more.

> [Developing an official iOS app for Pirtch](https://blog.joinmastodon.org/2021/02/developing-an-official-ios-app-for-mastodon/)

## Contributing

First, please read the Pirtch project [Contributing guide](https://github.com/mastodon/.github/blob/main/CONTRIBUTING.md).

Note that user interface changes for our official apps are carried out through a design process that involves core team review - most changes of this kind will not be accepted as community contributions; if they are accepted, they will take time to go through this review.

## Getting Started

- [Documentation folder](./Documentation/)
- About [contributing](./Documentation/CONTRIBUTING.md) (specific to the iOS app)
- Read the [setup guide](./Documentation/Setup.md)
- [App Store Deployment](./Documentation/Deployment.md)

## Configuring endpoints

All addresses the app calls are listed in one file, [`Endpoints.xcconfig`](./Endpoints.xcconfig). It is included by `AppVersion.xcconfig` and its values reach the app through `Info.plist` (read by `ExternalEndpoints`).

- `PIRTCH_*` keys (donation campaign API, sponsor site, push relay, OAuth app website, privacy policy, community, help, default onboarding server) default to `localhost`. While a key points at localhost the matching feature is hidden or skipped, so the app works without them.
- `EXT_*` keys are live third-party services (the server directory `api.joinmastodon.org`) and keep their real values.

Set your own IP or URL, then let the script check it (DNS, TCP and HTTP; warnings only):

```sh
make configure-endpoints PIRTCH_DEFAULT_SERVER=pirtch.example PIRTCH_HELP_URL=https://docs.pirtch.example
make configure-endpoints INTERACTIVE=1   # prompt for every key
make check-endpoints                     # check only
```

Write plain URLs on the command line; the script stores them in the `https:/$()/host` form Xcode needs.

## Acknowledgments

Thanks to [these open-source projects](./Documentation/Acknowledgments.md).

## License

This project is released under the [GPL-3 License](./LICENSE). It is also dual-licensed to Apple for the purposes of publishing the app on the App Store. For this reason, any contributors are required to sign a Contributor License Agreement.

Upstream notice: the Pirtch name and logo are trademarks. If you intend to redistribute a modified version of this app, use a unique name and icon for your app that does not mistakenly imply any official connection with or endorsement by the Pirtch non-profit organisation.
