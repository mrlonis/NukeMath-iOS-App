#!/usr/bin/env bash
# Build and test Nuke Math on whatever iOS simulators this Mac has installed.
# Full xcodebuild logs go to build/logs/; only warnings, errors and results are printed.
# Exits non-zero on any build failure, test failure or compiler warning.
set -euo pipefail
cd "$(dirname "$0")/.."

PROJECT=NukeMath.xcodeproj
SCHEME=NukeMath
LOG_DIR=build/logs
NOISE='appintentsmetadataprocessor'  # Known tooling warning, not from our code.

usage() {
  cat <<'EOF'
Usage: scripts/dev.sh <command>
  sims   Show which simulators the other commands use
  build  Build the app on the newest iOS simulator
  unit   Run unit tests (NukeMathTests) on the newest iOS simulator
  test   Run all tests on the newest iOS and on the minimum supported iOS
EOF
}

die() { echo "error: $*" >&2; exit 1; }

# Prints "udid<TAB>name<TAB>iOS version" of an available iPhone simulator, or nothing.
#   pick_sim latest       -> newest installed iOS runtime
#   pick_sim min 18.0     -> oldest runtime with the same major version, at or above 18.0
pick_sim() {
  jq -nr --arg mode "$1" --arg min "${2:-0}" \
    --argjson rt "$(xcrun simctl list runtimes --json)" \
    --argjson dv "$(xcrun simctl list devices available --json)" '
    [ $rt.runtimes[]
      | select(.platform == "iOS" and .isAvailable)
      | . as $r
      | ($dv.devices[$r.identifier] // [])[]
      | select(.name | startswith("iPhone"))
      | {udid, name, version: $r.version, v: ($r.version | split(".") | map(tonumber))} ]
    | if $mode == "latest" then .
      else ($min | split(".") | map(tonumber)) as $m
        | map(select(.v[0] == $m[0] and .v >= $m)) end
    | if length == 0 then empty else
        (map(.v) | if $mode == "latest" then max else min end) as $pick
        | map(select(.v == $pick)) | first
        | "\(.udid)\t\(.name)\t\(.version)"
      end'
}

# The app's iOS deployment target, e.g. 18.0.
deployment_target() {
  xcodebuild -project "$PROJECT" -scheme "$SCHEME" -showBuildSettings 2>/dev/null |
    awk '$1 == "IPHONEOS_DEPLOYMENT_TARGET" { print $3; exit }'
}

# Boots a simulator, if it isn't running, and waits until it has finished starting up. Left to
# xcodebuild, the first app launch on a slow machine can time out while the simulator is still starting.
# Simulators booted here are shut down again when the script exits.
booted_here=""
boot() {
  mkdir -p "$LOG_DIR"
  if ! xcrun simctl list devices booted --json |
    jq -e --arg id "$1" '[.devices[][].udid] | index($id)' >/dev/null; then
    booted_here="$booted_here $1"
  fi
  xcrun simctl bootstatus "$1" -b >>"$LOG_DIR/boot.log" 2>&1 ||
    die "Couldn't boot simulator $1 (full log: $LOG_DIR/boot.log)."
}
shutdown_booted() {
  local id
  for id in $booted_here; do xcrun simctl shutdown "$id" >/dev/null 2>&1 || true; done
}
trap shutdown_booted EXIT

# run <log name> <xcodebuild args...>
run() {
  local name=$1 log="$LOG_DIR/$1.log" rc=0 warnings
  shift
  mkdir -p "$LOG_DIR"
  xcodebuild -project "$PROJECT" -scheme "$SCHEME" "$@" >"$log" 2>&1 || rc=$?
  # Skip the noise and Swift's indented "|" copy of each diagnostic.
  awk -v noise="$NOISE" '$0 ~ noise || /^ *\|/ { next }
    /: (warning|error):|✘|\*\* .* (SUCCEEDED|FAILED) \*\*/ && !seen[$0]++' "$log"
  warnings=$(awk -v noise="$NOISE" '$0 ~ noise { next } /: warning:/ && !seen[$0]++ { n++ } END { print n + 0 }' "$log")
  if [ "$rc" -ne 0 ]; then
    echo "FAILED: $name (full log: $log)"
    return 1
  elif [ "$warnings" -gt 0 ]; then
    echo "FAILED: $name built with $warnings compiler warning(s) (full log: $log)"
    return 1
  fi
  echo "OK: $name"
}

cmd=${1:-}
case "$cmd" in
  sims | build | unit | test) ;;
  *) usage; exit 2 ;;
esac

xcodebuild -version >/dev/null 2>&1 ||
  die "xcodebuild can't run. Install Xcode, then choose it in Xcode > Settings > Locations > Command Line Tools."

latest=$(pick_sim latest)
[ -n "$latest" ] || die "No iPhone simulator found. Add an iOS runtime in Xcode > Settings > Components."
IFS=$'\t' read -r latest_id latest_name latest_ver <<<"$latest"
echo "Newest:  $latest_name (iOS $latest_ver)"

min_id=""
if [ "$cmd" = sims ] || [ "$cmd" = test ]; then
  target=$(deployment_target)
  [ -n "$target" ] || die "Couldn't read IPHONEOS_DEPLOYMENT_TARGET from $PROJECT."
  min=$(pick_sim min "$target")
  if [ -n "$min" ]; then
    IFS=$'\t' read -r min_id min_name min_ver <<<"$min"
    echo "Minimum: $min_name (iOS $min_ver; deployment target $target)"
  else
    echo "Minimum: none installed for deployment target $target." \
      "Add an iOS ${target%%.*}.x runtime in Xcode > Settings > Components."
  fi
fi

case "$cmd" in
  sims) ;;
  build) run build build -destination "id=$latest_id" ;;
  unit)
    boot "$latest_id"
    run unit test -destination "id=$latest_id" -only-testing:NukeMathTests
    ;;
  test)
    boot "$latest_id"
    run test-newest test -destination "id=$latest_id"
    if [ -z "$min_id" ]; then
      echo "SKIPPED: tests on the minimum supported iOS (no simulator installed for it)"
    elif [ "$min_id" = "$latest_id" ]; then
      echo "OK: test-minimum (same simulator as newest)"
    else
      boot "$min_id"
      run test-minimum test -destination "id=$min_id"
    fi
    ;;
esac
