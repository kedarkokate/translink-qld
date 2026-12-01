#!/usr/bin/env bash
#
# run-local.sh — build and run the TransitQLD iOS app in the Simulator.
#
# Sequence:
#   1. Boot an iOS Simulator (existing one or first available iPhone model).
#   2. Build the Debug configuration of the iOS app.
#   3. Install and launch the app on the booted Simulator.
#   4. Force the Sim's CoreLocation to Brisbane after launch (override only
#      affects the simulator — on real hardware the app uses the device's
#      actual GPS, no toggle needed).
#
# Usage:
#   ./run-local.sh                              # default: Sim located at Brisbane CBD
#   ./run-local.sh --location -27.480,153.024   # use a custom location
#   ./run-local.sh --no-location                # leave Sim's existing location alone
#
# The script is idempotent — re-running it just rebuilds the app and
# reinstalls it.
#

set -euo pipefail

# Resolve to the directory the script lives in, so it works from anywhere.
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IOS_DIR="$PROJECT_DIR/ios"
BUNDLE_ID="au.com.transitqld.app"
SCHEME="TransitQLD"
SIM_FALLBACKS=("iPhone 17 Pro" "iPhone 17" "iPhone 16 Pro" "iPhone 16" "iPhone 15 Pro" "iPhone 15")

# --- arg parsing ---------------------------------------------------------
# The Simulator defaults to Apple Park; overwrite with Brisbane CBD so the
# nearby stops and journeys are useful out of the box.
DEFAULT_LOCATION="-27.4698,153.0251"
SET_LOCATION="$DEFAULT_LOCATION"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --location)
      SET_LOCATION="${2:-}"; shift 2
      [[ -z "$SET_LOCATION" ]] && { echo "--location needs lat,lon"; exit 1; }
      ;;
    --no-location)
      SET_LOCATION=""; shift
      ;;
    -h|--help)
      sed -n '2,/^$/{ /^#!/d; s/^# \{0,1\}//p; }' "$0"
      exit 0
      ;;
    *)
      echo "unknown arg: $1"; exit 1
      ;;
  esac
done

# --- 1) boot a Simulator -------------------------------------------------
if ! xcrun simctl list devices booted 2>&1 | grep -q "Booted"; then
  BOOTED=""
  for SIM in "${SIM_FALLBACKS[@]}"; do
    if xcrun simctl boot "$SIM" 2>/dev/null; then
      BOOTED="$SIM"
      break
    fi
  done
  if [[ -z "$BOOTED" ]]; then
    echo "✗ no iPhone simulator from fallbacks: ${SIM_FALLBACKS[*]}"
    exit 1
  fi
  echo "✓ booted $BOOTED"
else
  echo "✓ Simulator already booted"
fi
open -a Simulator

# --- 2) set Sim location (Brisbane by default; --no-location skips) -----
if [[ -n "$SET_LOCATION" ]]; then
  xcrun simctl location booted set "$SET_LOCATION"
  echo "✓ Sim location set to $SET_LOCATION"
fi

# --- 3) build the Debug app ---------------------------------------------
echo "▸ building $SCHEME (Debug)"
cd "$IOS_DIR"
xcodebuild \
  -project "$SCHEME.xcodeproj" \
  -scheme "$SCHEME" \
  -destination 'generic/platform=iOS Simulator' \
  -configuration Debug build \
  CODE_SIGNING_ALLOWED=NO 2>&1 \
  | tail -3

# --- 4) install + launch -------------------------------------------------
# Xcode also writes an indexing stub under `Index.noindex/Build/...` that
# has no Info.plist; skip it so simctl install doesn't choke on a missing
# bundle ID.
APP=$(find ~/Library/Developer/Xcode/DerivedData \
        -name "$SCHEME.app" -type d \
        -path "*/Debug-iphonesimulator/*" \
        -not -path "*/Index.noindex/*" \
        2>/dev/null | head -1)
if [[ -z "$APP" ]]; then
  echo "✗ couldn't locate the built .app bundle"
  exit 1
fi

echo "▸ installing $APP"
xcrun simctl terminate booted "$BUNDLE_ID" 2>/dev/null || true
xcrun simctl install booted "$APP"
xcrun simctl launch booted "$BUNDLE_ID"

# --- 5) re-pin Sim location after launch --------------------------------
# Setting the location before launch isn't always sticky: the freshly-launched
# CLLocationManager can latch onto a cached Apple Park fix before our earlier
# `simctl location set` propagates. Push it once more now that the app is
# alive so the first user-location callback fires inside Brisbane.
#
# Production builds running on a real iPhone never enter this branch — the
# script only touches the simulator. The app itself has no hardcoded location;
# `LocationManager` always uses CoreLocation, which on hardware means real
# GPS / Wi-Fi triangulation.
if [[ -n "$SET_LOCATION" ]]; then
  sleep 1
  xcrun simctl location booted set "$SET_LOCATION"
  echo "✓ Sim location re-pinned to $SET_LOCATION after launch"
fi

cat <<EOF

✓ Done. App is running in the Simulator.

   xcrun simctl location booted set <lat>,<lon>     # change Sim location
EOF
