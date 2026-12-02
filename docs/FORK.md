# Building this fork on a Mac

The `local-build` branch of `jsladerman/Hammerspoon2` tracks reviewed upstream
tags. It builds an Apple Development-signed app for local use. The build omits
Sparkle and the binary SwiftLint build plugin. Swift dependencies use the
revisions in `Package.resolved`, and the help generator uses `npm ci --ignore-scripts`
with `package-lock.json`. The build disables coverage instrumentation and
checks the signed app and helpers for debugger-attachment entitlements.

## Build and install

Use macOS 27 or later, full Xcode with a macOS 27 SDK, and Node.js 24 or later
with npm on your PATH. Use Xcode to create an Apple Development certificate
if you need one. Keep using the same signing identity for local updates so
macOS can recognize the updated app. Use the team ID from Xcode Accounts for
`HS2_DEVELOPMENT_TEAM`. The certificate display name can end in a different ID.

```sh
git clone -b local-build https://github.com/jsladerman/Hammerspoon2.git
cd Hammerspoon2
git remote add upstream https://github.com/Hammerspoon/Hammerspoon2.git
git fetch upstream tag 1.0.0-beta.5
security find-identity -v -p codesigning
export HS2_SIGN_IDENTITY='Apple Development: Your Name (CERTIFICATE_ID)'
export HS2_DEVELOPMENT_TEAM='TEAMID'
scripts/build-local.sh
```

Copy `build/local/DerivedData/Build/Products/Release/Hammerspoon 2.app` to
`/Applications`. For a rebuild, quit Hammerspoon 2 and move the old bundle
aside before copying the new one so files from the old bundle cannot carry over.
After launch, grant Accessibility in System Settings when you are ready to use
the app for window management.

The local signing command omits upstream's provisioning-profile-backed
Keychain access group. The `hs.keychain` module that uses that group is
unavailable in this build.

## Update from a reviewed upstream tag

First fetch the tag and inspect the commits and dependency changes since the
last tag in use. Rebase the fork patches onto the reviewed tag. Build the
bundle again with the same signing identity and install it as above.

```sh
git fetch upstream --tags
git log --oneline "$(git describe --tags --abbrev=0)"..<new-tag>
git rebase --onto <new-tag> "$(git describe --tags --abbrev=0)"
scripts/build-local.sh
```

Hammerspoon uses `init.js` from the config directory selected during onboarding.
A separate personal dotfiles repo can carry that file between Macs.
