# BBVK-IOS

A fan-made iOS companion app for watching the live channels on [bbvipkosovo.com](https://bbvipkosovo.com/).

## Features
- Custom BBVK-inspired home screen
- Quick access to all four live channels
- Embedded website playback using Apple's WKWebView
- Reload control and swipe navigation
- GitHub Actions workflow to build an unsigned IPA on a macOS runner

## Build an IPA from your iPhone using GitHub
1. Open the Actions tab in this repository.
2. Select Build BBVK-IOS IPA and tap Run workflow (or push a commit to main).
3. Wait for the workflow to finish successfully.
4. Open the completed run and download the BBVK-IOS-unsigned-ipa artifact.
5. The artifact is unsigned; sign it with your normal sideloading tool before installing.

## Notes
- Bundle ID: com.bbvk.ios
- Minimum iOS target: iOS 16
- This is an unofficial fan app. It is not affiliated with or endorsed by Big Brother VIP Kosova or the streaming website.
- The app displays content hosted by the linked website; stream availability and playback restrictions are controlled by that site.
