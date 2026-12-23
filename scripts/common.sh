ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT="$ROOT/fort.desktop.xcodeproj"
SCHEME="fort.desktop"
OUT="$ROOT/build"
DEBUG_DATA="$OUT/DerivedData"
RELEASE_DATA="$OUT/ReleaseData"
HOST="platform=macOS,arch=$(uname -m)"
mkdir -p "$OUT"

can_sign() {
    local probe status=0
    probe="$(mktemp -d)"
    cp /bin/echo "$probe/probe"
    codesign --force --sign "$1" --timestamp=none "$probe/probe" >/dev/null 2>&1 || status=1
    rm -rf "$probe"
    return "$status"
}

debug_identity() {
    local name="fort.mac"
    if [ -f "$ROOT/Config/Local.xcconfig" ]; then
        name="$(awk -F ' *= *' '$1 == "CODE_SIGN_IDENTITY" { print $2 }' "$ROOT/Config/Local.xcconfig")"
    fi
    if can_sign "$name"; then echo "$name"; else echo "-"; fi
}

release_identity() {
    if can_sign "fort.mac"; then echo "fort.mac"; else echo "-"; fi
}

signing_settings() {
    settings=(CODE_SIGN_IDENTITY="$1")
    if [ "$1" = "-" ]; then
        settings+=(DEVELOPMENT_TEAM=)
    fi
}

run_xcodebuild() {
    local log="$1"
    shift
    if ! xcodebuild -project "$PROJECT" -scheme "$SCHEME" "$@" >"$log" 2>&1; then
        echo "FAILED: see $log"
        grep -aE "error:|errSec|recorded an issue|failed on|failed after" "$log" | sort -u | head -40
        return 1
    fi
    if grep -a "warning:" "$log" | grep -v "Metadata extraction skipped. No AppIntents.framework dependency found." | sort -u | grep .; then
        echo "FAILED: warnings in $log"
        return 1
    fi
}
