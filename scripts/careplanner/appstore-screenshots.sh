#!/bin/bash
# Takes CremePlanner's raw App Store pictures 01–07 and 09–10 (2.0: percent
# formula, batch comparison) in one language on one simulator (08, the
# widget on the home screen, is placed by hand). With PAYWALL=1 also the
# purchase page for the review of the in-app purchase (90-pro-kaufseite).
#
#   scripts/careplanner/appstore-screenshots.sh <udid> <device folder> <de|en|fr> [duo]
#
# Needs a Debug build of CarePlanner for the simulator in $APP (default
# /tmp/care-dd/Build/Products/Debug-iphonesimulator/CarePlanner.app). The
# app is installed afresh with the demo data (-CareDemoData) in the
# language of the run, the recipe photos from docs/careplanner/appstore/demo/pictures;
# the pictures go to docs/careplanner/appstore/1.0/<device folder>/<language>/roh/.
# With "duo" the Duo simulator is unfolded and its inner display taken.
set -euo pipefail

UDID=$1; DEVICE=$2; LANGUAGE=$3; DUO=${4:-}
APP=${APP:-/tmp/care-dd/Build/Products/Debug-iphonesimulator/CarePlanner.app}
BUNDLE=de.hpm64625.CarePlanner
case $LANGUAGE in
    de) LOCALE=de_DE ;;
    en) LOCALE=en_US ;;
    fr) LOCALE=fr_FR ;;
    *) echo "Unknown language $LANGUAGE" >&2; exit 1 ;;
esac
OUT=docs/careplanner/appstore/1.0/$DEVICE/$LANGUAGE/roh
PHOTOS=$(cd docs/careplanner/appstore/demo/pictures && pwd)
mkdir -p "$OUT"

xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
if [ -n "$DUO" ]; then
    hinge -d "$UDID" open
    hinge -d "$UDID" orient landscape-left
fi
xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 \
    --wifiBars 3 --cellularBars 4
# Installed over the app that is there: a new installation would ask for
# the notification permission over every picture (allow it once by hand on
# a fresh simulator). -CareResetData empties the store instead.
xcrun simctl install "$UDID" "$APP"

COMMON=(-CareDemoData -CareDemoPhotos "$PHOTOS" -AppleLanguages "($LANGUAGE)" -AppleLocale $LOCALE)

# The first launch seeds the demo data and is slow; it can stay white.
xcrun simctl terminate "$UDID" $BUNDLE 2>/dev/null || true
xcrun simctl launch "$UDID" $BUNDLE -CareResetData "${COMMON[@]}" >/dev/null
sleep 15
for warmup in 1 2; do
    xcrun simctl terminate "$UDID" $BUNDLE 2>/dev/null || true
    xcrun simctl launch "$UDID" $BUNDLE "${COMMON[@]}" >/dev/null
    sleep 10
done

shot() {
    local name=$1; shift
    xcrun simctl terminate "$UDID" $BUNDLE 2>/dev/null || true
    xcrun simctl launch "$UDID" $BUNDLE "$@" "${COMMON[@]}" >/dev/null
    sleep 9
    if [ -n "$DUO" ]; then
        xcrun simctl io "$UDID" screenshot --display 3 "$OUT/$name.png" >/dev/null 2>&1
    else
        xcrun simctl io "$UDID" screenshot "$OUT/$name.png" >/dev/null 2>&1
    fi
    echo "$OUT/$name.png"
}

shot 01-rezepte
shot 02-rezept -CareScreen recipe
shot 03-ergebnis -CareScreen result
shot 04-ruehrtag -CareScreen stirday
shot 05-ruehren -CareScreen stirmode
shot 06-chargen -CareScreen batches
shot 07-etikett -CareScreen label
shot 09-prozent -CareScreen percent
shot 10-vergleich -CareScreen compare
if [ -n "${PAYWALL:-}" ]; then
    shot 90-pro-kaufseite -CareScreen paywall -CareProRequired 1 -CareProDisplayPrice "${PRICE:-4,99 €}"
fi

xcrun simctl status_bar "$UDID" clear
