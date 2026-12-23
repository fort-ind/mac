#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

usage() {
    echo "usage: scripts/run.sh [bigsur|middle|native] [--fixtures]"
    exit 2
}

tier=native
environment=()
for argument in "$@"; do
    case "$argument" in
        bigsur|middle|native) tier="$argument" ;;
        --fixtures) environment+=(--env FORT_FIXTURES=1) ;;
        *) usage ;;
    esac
done
[ "$tier" = native ] || environment+=(--env "FORT_TIER=$tier")

signing_settings "$(debug_identity)"
run_xcodebuild "$OUT/run.log" -derivedDataPath "$DEBUG_DATA" -destination "$HOST" \
    "${settings[@]}" build
open -n ${environment[@]+"${environment[@]}"} "$DEBUG_DATA/Build/Products/Debug/fort.mac.app"
echo "opened fort.mac, tier $tier"
