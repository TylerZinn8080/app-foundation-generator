#!/usr/bin/env bash
#
# ios-run.sh — build & run an Xcode project on a simulator in one command.
#
# Usage:
#   ./scripts/ios-run.sh [options]
#
# Options:
#   -s, --scheme   <name>     Scheme to build (auto-detected if omitted)
#   -d, --device   <name>     Simulator device name (default: first available iPhone)
#       --os       <ios|macos|watchos>   Platform (default: ios)
#   -p, --project  <path>     .xcodeproj or .xcworkspace (auto-detected if omitted)
#   -c, --config   <name>     Build configuration (default: Debug)
#       --test                Run tests instead of launching
#       --clean               Clean before building
#   -h, --help                Show this help
#
# Requires: Xcode command line tools. Pretty output via xcbeautify if installed.

set -euo pipefail

# ---- defaults -------------------------------------------------------------
SCHEME=""
DEVICE=""
PLATFORM="ios"
PROJECT=""
CONFIG="Debug"
DO_TEST=0
DO_CLEAN=0

# ---- arg parsing ----------------------------------------------------------
while [[ $# -gt 0 ]]; do
  case "$1" in
    -s|--scheme)  SCHEME="$2"; shift 2 ;;
    -d|--device)  DEVICE="$2"; shift 2 ;;
    --os)         PLATFORM="$2"; shift 2 ;;
    -p|--project) PROJECT="$2"; shift 2 ;;
    -c|--config)  CONFIG="$2"; shift 2 ;;
    --test)       DO_TEST=1; shift ;;
    --clean)      DO_CLEAN=1; shift ;;
    -h|--help)    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

# ---- helpers --------------------------------------------------------------
say() { printf '\033[1;36m▸ %s\033[0m\n' "$*"; }
die() { printf '\033[1;31m✗ %s\033[0m\n' "$*" >&2; exit 1; }

# Pipe build output through xcbeautify when present, otherwise raw.
beautify() {
  if command -v xcbeautify >/dev/null 2>&1; then xcbeautify; else cat; fi
}

# ---- locate project -------------------------------------------------------
if [[ -z "$PROJECT" ]]; then
  PROJECT="$(find . -maxdepth 2 -name '*.xcworkspace' -not -path '*/.*' | head -1)"
  [[ -z "$PROJECT" ]] && PROJECT="$(find . -maxdepth 2 -name '*.xcodeproj' -not -path '*/.*' | head -1)"
fi
[[ -z "$PROJECT" ]] && die "No .xcworkspace or .xcodeproj found. Pass one with --project."

if [[ "$PROJECT" == *.xcworkspace ]]; then PROJ_FLAG=(-workspace "$PROJECT"); else PROJ_FLAG=(-project "$PROJECT"); fi
say "Project: $PROJECT"

# ---- resolve scheme -------------------------------------------------------
if [[ -z "$SCHEME" ]]; then
  SCHEME="$(xcodebuild "${PROJ_FLAG[@]}" -list -json 2>/dev/null \
    | /usr/bin/python3 -c 'import sys,json; d=json.load(sys.stdin); s=(d.get("workspace") or d.get("project") or {}).get("schemes",[]); print(s[0] if s else "")')"
fi
[[ -z "$SCHEME" ]] && die "Could not resolve a scheme. Pass one with --scheme."
say "Scheme: $SCHEME"

# ---- macOS path -----------------------------------------------------------
if [[ "$PLATFORM" == "macos" ]]; then
  DEST='platform=macOS'
  [[ $DO_CLEAN == 1 ]] && xcodebuild "${PROJ_FLAG[@]}" -scheme "$SCHEME" clean | beautify
  if [[ $DO_TEST == 1 ]]; then
    say "Testing (macOS)…"
    xcodebuild "${PROJ_FLAG[@]}" -scheme "$SCHEME" -configuration "$CONFIG" -destination "$DEST" test | beautify
    exit 0
  fi
  say "Building (macOS)…"
  xcodebuild "${PROJ_FLAG[@]}" -scheme "$SCHEME" -configuration "$CONFIG" -destination "$DEST" build | beautify
  APP="$(xcodebuild "${PROJ_FLAG[@]}" -scheme "$SCHEME" -configuration "$CONFIG" -showBuildSettings 2>/dev/null \
    | awk -F' = ' '/ TARGET_BUILD_DIR /{d=$2} / FULL_PRODUCT_NAME /{n=$2} END{print d"/"n}')"
  say "Launching $APP"
  open "$APP"
  exit 0
fi

# ---- pick a simulator (ios / watchos) -------------------------------------
RUNTIME_PREFIX="iOS"; DEVICE_FILTER="iPhone"
if [[ "$PLATFORM" == "watchos" ]]; then RUNTIME_PREFIX="watchOS"; DEVICE_FILTER="Apple Watch"; fi

if [[ -z "$DEVICE" ]]; then
  DEVICE="$(xcrun simctl list devices available --json \
    | /usr/bin/python3 -c "import sys,json,re
d=json.load(sys.stdin)['devices']
best=None
for rt,devs in d.items():
    if '$RUNTIME_PREFIX' not in rt: continue
    for x in devs:
        if x.get('isAvailable') and '$DEVICE_FILTER' in x['name']:
            best=x['name']
if best: print(best)")"
fi
[[ -z "$DEVICE" ]] && die "No available $DEVICE_FILTER simulator found. Pass one with --device."
say "Simulator: $DEVICE"

DEST="platform=$([[ $PLATFORM == watchos ]] && echo 'watchOS Simulator' || echo 'iOS Simulator'),name=$DEVICE"

# ---- clean / test ---------------------------------------------------------
[[ $DO_CLEAN == 1 ]] && { say "Cleaning…"; xcodebuild "${PROJ_FLAG[@]}" -scheme "$SCHEME" clean | beautify; }

if [[ $DO_TEST == 1 ]]; then
  say "Testing on $DEVICE…"
  xcodebuild "${PROJ_FLAG[@]}" -scheme "$SCHEME" -configuration "$CONFIG" -destination "$DEST" test | beautify
  exit 0
fi

# ---- build ----------------------------------------------------------------
say "Building…"
xcodebuild "${PROJ_FLAG[@]}" -scheme "$SCHEME" -configuration "$CONFIG" -destination "$DEST" build | beautify

# ---- derive built .app + bundle id ----------------------------------------
SETTINGS="$(xcodebuild "${PROJ_FLAG[@]}" -scheme "$SCHEME" -configuration "$CONFIG" -destination "$DEST" -showBuildSettings 2>/dev/null)"
BUILD_DIR="$(echo "$SETTINGS" | awk -F' = ' '/ TARGET_BUILD_DIR /{print $2; exit}')"
PRODUCT="$(echo "$SETTINGS" | awk -F' = ' '/ FULL_PRODUCT_NAME /{print $2; exit}')"
BUNDLE_ID="$(echo "$SETTINGS" | awk -F' = ' '/ PRODUCT_BUNDLE_IDENTIFIER /{print $2; exit}')"
APP_PATH="$BUILD_DIR/$PRODUCT"
[[ -d "$APP_PATH" ]] || die "Built app not found at $APP_PATH"

# ---- boot, install, launch ------------------------------------------------
say "Booting simulator…"
xcrun simctl boot "$DEVICE" 2>/dev/null || true
open -a Simulator
xcrun simctl bootstatus "$DEVICE" -b >/dev/null 2>&1 || true

say "Installing $PRODUCT…"
xcrun simctl install "$DEVICE" "$APP_PATH"

say "Launching $BUNDLE_ID…"
xcrun simctl launch "$DEVICE" "$BUNDLE_ID"
say "Running on $DEVICE ✓"
