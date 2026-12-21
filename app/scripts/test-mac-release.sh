#!/bin/sh
# Run a local DMG from a fresh test home. Quit the app before removing its run directory.
set -eu
umask 077
dev="$(cd "$(dirname "$0")/../.." && pwd -P)"
version="${1:-0.1.0}"
case "$version" in ''|*[!0-9.]*|.*) echo "Expected a numeric release version" >&2; exit 2;; esac
release="${2:-$dev/dist}"
sums=SHA256SUMS
if [ ! -f "$release/$sums" ]; then sums=SHA256SUMS.txt; fi
(cd "$release" && shasum -a 256 -c "$sums")
base="$dev/.tmp"
mkdir -p "$base"
run="$(mktemp -d "$base/mXXXXXX")"
echo "Test folder: $run"
mkdir "$run/mount" "$run/tmp"
export TMPDIR="$run/tmp/"
hdiutil attach -quiet -readonly -nobrowse -noautoopen -mountpoint "$run/mount" "$release/ClickIQ.dmg"
trap 'hdiutil detach -quiet "$run/mount"' EXIT
app="$run/ClickIQ.app"
ditto "$run/mount/ClickIQ.app" "$app"
hdiutil detach -quiet "$run/mount"
trap - EXIT
codesign --verify --strict --deep "$app"
test "$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")" = "$version"
cat > "$run/Launch.command" <<'LAUNCH'
#!/bin/sh
set -eu
umask 077
cd "$(dirname "$0")"
dir="$PWD"
profile="$dir/data"
if [ "${1:-}" = --self-test ]; then profile="$dir/test"; fi
mkdir -p "$profile/Library/Preferences" "$profile/tmp" "$profile/Library/Application Support/ClickIQ"
exec env -i PATH=/usr/bin:/bin:/usr/sbin:/sbin USER="$USER" LOGNAME="$USER" \
 HOME="$profile" CFFIXED_USER_HOME="$profile" TMPDIR="$profile/tmp/" \
 XDG_CONFIG_HOME="$profile/.config" XDG_CACHE_HOME="$profile/.cache" \
 CLICKIQ_UPDATE_PROFILE="$profile/Library/Application Support/ClickIQ" \
 CLICKIQ_KEYCHAIN_SERVICE="ai.clickiq.test.${dir##*/}.${profile##*/}" \
 "$dir/ClickIQ.app/Contents/MacOS/ClickIQ" "$@" >> "$profile/app.log" 2>&1
LAUNCH
chmod 700 "$run/Launch.command"
"$run/Launch.command" --self-test "$run/test/results"
plutil -extract ok raw "$run/test/results/result.json" | grep -qx true
echo "Demo self-test passed"
echo "Launch with $run/Launch.command"
