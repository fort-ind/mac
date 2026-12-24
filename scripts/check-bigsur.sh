#!/bin/bash
set -uo pipefail
source "$(dirname "$0")/common.sh"

if [ $# -gt 0 ]; then
    app="$1"
else
    app="$RELEASE_DATA/Build/Products/Release/fort.mac.app"
    signing_settings "$(release_identity)"
    run_xcodebuild "$OUT/release.log" -derivedDataPath "$RELEASE_DATA" -configuration Release \
        -destination "generic/platform=macOS" "${settings[@]}" build || exit 1
fi

failed=no
fail() {
    echo "FAILED  big sur: $1"
    failed=yes
}

in_system() {
    otool -arch "$1" -l "$app/Contents/MacOS/fort.mac" |
        awk '$1 == "cmd" { rpath = ($2 == "LC_RPATH") } $1 == "path" && rpath { print $2 }' |
        grep -qxF /usr/lib/swift && grep -qxF "/usr/lib/swift/$2" "$ROOT/scripts/bigsur-libraries.txt"
}

[ -x "$app/Contents/MacOS/fort.mac" ] || { fail "no app at $app"; exit 1; }

signature="$(codesign -dvv "$app" 2>&1)"
if grep -q "^Authority=Apple Development" <<<"$signature"; then
    fail "a Release build is signed with a personal certificate, which shows a name and an email address"
fi

binaries=()
while IFS= read -r -d '' file; do
    if file -b "$file" | grep -q "Mach-O"; then
        binaries+=("$file")
    fi
done < <(find "$app/Contents" -type f -print0)

for binary in "${binaries[@]}"; do
    name="${binary#"$app/Contents/"}"
    architectures="$(lipo -archs "$binary")"
    for architecture in x86_64 arm64; do
        case " $architectures " in
            *" $architecture "*) ;;
            *) fail "$name has no $architecture code"; continue ;;
        esac
        minimum="$(vtool -arch "$architecture" -show-build "$binary" | awk '$1 == "minos" || $1 == "version" { print $2; exit }')"
        case "$minimum" in
            10.*|11.0) ;;
            *) fail "$name ($architecture) needs macOS ${minimum:-unknown}" ;;
        esac
        commands="$(otool -arch "$architecture" -l "$binary")"
        strong="$(awk '$1 == "cmd" { strong = ($2 == "LC_LOAD_DYLIB" || $2 == "LC_REEXPORT_DYLIB") } $1 == "name" && strong { print $2 }' <<<"$commands")"
        while IFS= read -r library; do
            [ -n "$library" ] || continue
            case "$library" in
                @rpath/*)
                    in_system "$architecture" "${library#@rpath/}" || [ -e "$app/Contents/Frameworks/${library#@rpath/}" ] ||
                        fail "$name ($architecture) needs $library, which is not embedded" ;;
                *)
                    grep -qxF "$library" "$ROOT/scripts/bigsur-libraries.txt" || fail "$name ($architecture) strongly links $library, which is not on the macOS 11 list" ;;
            esac
        done <<<"$strong"
        if grep -q "libswift_Concurrency.dylib" <<<"$commands" && [ ! -e "$app/Contents/Frameworks/libswift_Concurrency.dylib" ]; then
            fail "$name ($architecture) uses Swift concurrency, but libswift_Concurrency.dylib is not embedded"
        fi
    done
done

python3 "$ROOT/scripts/repo_checks.py" symbols || failed=yes

[ "$failed" = no ] || exit 1
signer="$(awk -F= '$1 == "Authority" { print $2; exit }' <<<"$signature")"
echo "ok      big sur static checks (${#binaries[@]} binaries, release signing: ${signer:-ad-hoc})"
