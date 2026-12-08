# Deployment

Pirtch iOS is distributed without an Apple developer certificate, the App Store or any signing secrets.

CI (`.github/workflows/build-only.yml`) builds the app with `CODE_SIGNING_ALLOWED=NO` and uploads an unsigned
`Pirtch-unsigned.ipa` as a workflow artifact. Install it by sideloading (for example AltStore, Sideloadly or
TrollStore) or host it with a third-party distribution service.

To run on your own device from Xcode, adjust the signing settings in Xcode to your own team.
