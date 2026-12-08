#!/bin/bash
# Build environment setup. No signing, no Ruby/fastlane required.
set -e
brew list swiftgen >/dev/null 2>&1 || brew install swiftgen || true
