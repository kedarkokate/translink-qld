# TransitQLD

iOS app for the TransLink South East Queensland open data feed (GTFS static + GTFS-Realtime). The on-device app is branded **TransitQLD**; the repository keeps the legacy `translink-qld` name.

**v1 scope:** nearby stops, live next departures, A→B journey planning.

> **Status (December 2026): no backend.** The Cloudflare Workers + D1 backend was shut down to stop hosting costs (it lives on in git history before this change). Until the replacement lands, the apps have no data source: network requests fail and screens show their error states.
>
> **Planned replacement (1.1):** a GitHub Action builds a compact SQLite timetable from TransLink's GTFS feed and publishes it as a GitHub Release asset; the apps download it and query it on-device, and fetch TransLink's GTFS-Realtime feed directly. No servers, no paid services.

## Repository layout

```
TransLinkQLD/
├── ios/             SwiftUI app (iOS 17+)
│   ├── project.yml          xcodegen config
│   └── TransitQLD/          Swift sources (Models, Services, Views)
├── docs/            privacy + support pages, served by GitHub Pages
└── run-local.sh     build/launch the iOS app in the Simulator
```

## Prerequisites

1. **Xcode** (full app, not just CLT) — App Store, ~15 GB. Required for any iOS build.
2. **xcodegen** — `brew install xcodegen`

## iOS setup

```bash
cd ios
xcodegen generate              # creates TransitQLD.xcodeproj
open TransitQLD.xcodeproj
```

In Xcode: pick a Simulator (e.g. iPhone 15 Pro), ⌘R to run. The first launch will prompt for location permission.

For a one-command loop (boots a Simulator, builds, installs, and sets the Sim location to Brisbane), run `./run-local.sh` from the repo root.

## Privacy and support pages

[docs/](docs/) is published with GitHub Pages:

- Privacy: https://kedarkokate.github.io/translink-qld/privacy.html
- Support: https://kedarkokate.github.io/translink-qld/support.html

These are the URLs registered in App Store Connect and linked from the app's Settings screen.

## Known limitations / next steps

- **No data source** until the on-device timetable (1.1) replaces `TransLinkClient` — see Status above.
- **No alerts feed parsing yet.** TransLink publishes GTFS-RT Alerts; the apps don't surface them.
- **Time zone handling** assumes Brisbane (UTC+10, no DST), which is correct for SEQ.

## Data attribution

> Static and Realtime data published by Queensland Department of Transport and Main Roads / TransLink under Creative Commons Attribution 4.0. https://translink.com.au/about-translink/open-data
