#!/bin/bash
# Takes CookPlanner's raw App Store pictures in one language on one simulator.
#
#   scripts/cookplanner/appstore-screenshots.sh <udid> <device folder> <de|en|fr> [duo]
#
# Needs a Debug build of CookPlanner for the simulator in $APP (default
# /tmp/cp-dd/Build/Products/Debug-iphonesimulator/CookPlanner.app). The
# app is installed afresh, so the history demo starts empty; the pictures
# go to docs/cookplanner/appstore/1.0/<device folder>/<language>/roh/.
# With "duo" the Duo simulator is unfolded and its inner display taken.
# The captions are set afterwards with scripts/bakeplanner/appstore-captions.swift
# (see docs/cookplanner/CookPlanner-Store.md, "Bildschirmfotos").
set -euo pipefail

UDID=$1; DEVICE=$2; LANGUAGE=$3; DUO=${4:-}
APP=${APP:-/tmp/cp-dd/Build/Products/Debug-iphonesimulator/CookPlanner.app}
BUNDLE=de.hpm64625.CookPlanner
case $LANGUAGE in
    de) LOCALE=de_DE ;;
    en) LOCALE=en_US ;;
    fr) LOCALE=fr_FR ;;
    *) echo "Unknown language $LANGUAGE" >&2; exit 1 ;;
esac
OUT=docs/cookplanner/appstore/1.0/$DEVICE/$LANGUAGE/roh
mkdir -p "$OUT"

xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
if [ -n "$DUO" ]; then
    hinge -d "$UDID" open
    hinge -d "$UDID" orient landscape-left
fi
xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 \
    --wifiBars 3 --cellularBars 4
xcrun simctl uninstall "$UDID" $BUNDLE 2>/dev/null || true
xcrun simctl install "$UDID" "$APP"

# Pro is shown as bought: the statistics and the menu are Pro features.
COMMON=(-settings.budgetMinutes 35 -CookProPurchased 1 -AppleLanguages "($LANGUAGE)" -AppleLocale $LOCALE)

# The first launch after installing is slow and drops arguments.
xcrun simctl launch "$UDID" $BUNDLE "${COMMON[@]}" >/dev/null
sleep 10

shot() {
    local name=$1; shift
    xcrun simctl terminate "$UDID" $BUNDLE 2>/dev/null || true
    xcrun simctl launch "$UDID" $BUNDLE "$@" >/dev/null
    sleep 6
    if [ -n "$DUO" ]; then
        xcrun simctl io "$UDID" screenshot --display 3 "$OUT/$name.png" >/dev/null 2>&1
    else
        xcrun simctl io "$UDID" screenshot "$OUT/$name.png" >/dev/null 2>&1
    fi
    echo "$OUT/$name.png"
}

shot 01-gerichte "${COMMON[@]}"
shot 02-plan -PlanSample 1 "${COMMON[@]}"
shot 03-zeitachse -TimelineSample 1 -TimelineNow 13.5 "${COMMON[@]}"
shot 04-kochen -CookSample 1 -CookElapsed 200 -settings.clockMode challenge "${COMMON[@]}"
shot 05-einkauf -ShoppingSample 1 "${COMMON[@]}"
shot 06-gekocht -HistoryDemo statistics "${COMMON[@]}"
# The five-course example menu (index 5 of the examples); its budget
# comes first: the later argument would win.
shot 07-menue -PlanSample 5 -settings.budgetMinutes 120 -CookProPurchased 1 -AppleLanguages "($LANGUAGE)" -AppleLocale $LOCALE

xcrun simctl status_bar "$UDID" clear
