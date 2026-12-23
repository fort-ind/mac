#!/bin/bash
set -uo pipefail
source "$(dirname "$0")/common.sh"

ui=no
for argument in "$@"; do
    case "$argument" in
        --ui) ui=yes ;;
        *) echo "usage: scripts/check.sh [--ui]"; exit 2 ;;
    esac
done

sdk="$(xcrun --sdk macosx --show-sdk-version)"
if [ "$sdk" != "15.2" ]; then
    echo "FAILED: macOS SDK is $sdk, this project needs 15.2 (Xcode 16.2)"
    exit 1
fi

identity="$(debug_identity)"
signing_settings "$identity"
echo "debug signing: $identity"

"$ROOT/scripts/check-bigsur.sh" >"$OUT/bigsur.txt" 2>&1 &
bigsur=$!

failed=no
step() {
    local name="$1"
    shift
    local start=$SECONDS
    if "$@"; then
        echo "ok      $name ($((SECONDS - start))s)"
    else
        echo "FAILED  $name"
        failed=yes
        return 1
    fi
}

unit_tests() {
    rm -rf "$OUT/unit.xcresult"
    run_xcodebuild "$OUT/unit.log" -derivedDataPath "$DEBUG_DATA" -destination "$HOST" \
        -resultBundlePath "$OUT/unit.xcresult" -only-testing:fort.desktopTests test-without-building
}

ui_tests() {
    local status=0
    rm -rf "$OUT/ui.xcresult" "$OUT/screenshots"
    run_xcodebuild "$OUT/ui.log" -derivedDataPath "$DEBUG_DATA" -destination "$HOST" \
        -resultBundlePath "$OUT/ui.xcresult" -only-testing:fort.desktopUITests test-without-building || status=1
    grep -a "^AUDIT" "$OUT/ui.log"
    python3 "$ROOT/scripts/export_screenshots.py" "$OUT/ui.xcresult" "$OUT/screenshots" || status=1
    return "$status"
}

step "repository checks" python3 "$ROOT/scripts/repo_checks.py" source
if step "debug build" run_xcodebuild "$OUT/debug.log" -derivedDataPath "$DEBUG_DATA" -destination "$HOST" \
    "${settings[@]}" build-for-testing; then
    step "unit tests" unit_tests
    if [ "$ui" = yes ]; then
        step "ui tests" ui_tests
    fi
fi

wait "$bigsur"
status=$?
cat "$OUT/bigsur.txt"
[ "$status" -eq 0 ] || failed=yes

if [ "$failed" = yes ]; then
    echo "CHECKS FAILED"
    exit 1
fi
echo "ALL CHECKS PASSED"
