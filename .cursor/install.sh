#!/usr/bin/env bash
#
# Idempotent setup for compiling the MQL5 Expert Advisor on Linux.
#
# MetaTrader 5 / MetaEditor are Windows-only, so we run them through Wine.
# This script installs Wine (staging) + MetaTrader 5 and generates the MQL5
# standard library so that `scripts/compile-ea.sh` can compile the EA headlessly.
#
# Safe to re-run: every step is guarded and skipped when already satisfied,
# which keeps environment builds that boot from a snapshot fast.

set -euo pipefail

WINEPREFIX="${WINEPREFIX:-$HOME/.mt5}"
MT5_DIR="$WINEPREFIX/drive_c/Program Files/MetaTrader 5"
MT5_SETUP_URL="https://download.mql5.com/cdn/web/metaquotes.software.corp/mt5/mt5setup.exe"

export WINEPREFIX
export WINEARCH=win64
export WINEDLLOVERRIDES="mscoree,mshtml="   # skip Mono/Gecko prompts, not needed to compile
export WINEDEBUG=-all

log() { printf '\n=== %s ===\n' "$*"; }

# ---------------------------------------------------------------------------
# 1. System packages: Wine (staging) + headless X + helpers.
#    winehq-staging is required: winehq-stable trips MT5's anti-debug check
#    under Wine ("A debugger has been found running in your system").
# ---------------------------------------------------------------------------
if ! command -v wine >/dev/null 2>&1; then
  log "Installing Wine (staging) and dependencies"
  export DEBIAN_FRONTEND=noninteractive
  sudo dpkg --add-architecture i386
  sudo mkdir -pm755 /etc/apt/keyrings
  sudo wget -q -O /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key
  sudo wget -q -NP /etc/apt/sources.list.d/ https://dl.winehq.org/wine-builds/ubuntu/dists/noble/winehq-noble.sources
  sudo apt-get update -qq
  sudo apt-get install -y --install-recommends winehq-staging
  sudo apt-get install -y --no-install-recommends xvfb xauth winbind cabextract procps
else
  log "Wine already installed ($(wine --version)); skipping apt"
fi

# ---------------------------------------------------------------------------
# 2. Initialise the Wine prefix.
# ---------------------------------------------------------------------------
if [ ! -f "$WINEPREFIX/system.reg" ]; then
  log "Initialising Wine prefix at $WINEPREFIX"
  xvfb-run -a wineboot --init
  timeout 60 wineserver -w || true   # services stay resident; don't block forever
else
  log "Wine prefix already initialised; skipping wineboot"
fi

# ---------------------------------------------------------------------------
# 3. Install MetaTrader 5 (provides MetaEditor64.exe, the compiler).
# ---------------------------------------------------------------------------
if [ ! -f "$MT5_DIR/MetaEditor64.exe" ]; then
  log "Installing MetaTrader 5 (silent /auto install)"
  tmp="$(mktemp -d)"
  curl -fsSL -o "$tmp/mt5setup.exe" "$MT5_SETUP_URL"
  # /auto performs a silent install; the installer launches the terminal at the
  # end (which we don't need), so bound it with a timeout and poll for the exe.
  timeout 300 xvfb-run -a wine "$tmp/mt5setup.exe" /auto || true
  for _ in $(seq 1 30); do
    [ -f "$MT5_DIR/MetaEditor64.exe" ] && break
    sleep 5
  done
  rm -rf "$tmp"
else
  log "MetaTrader 5 already installed; skipping download"
fi

if [ ! -f "$MT5_DIR/MetaEditor64.exe" ]; then
  echo "ERROR: MetaEditor64.exe was not installed." >&2
  exit 1
fi

# ---------------------------------------------------------------------------
# 4. Generate the MQL5 data folder (standard library, incl. <Trade/Trade.mqh>)
#    by running the terminal once in portable mode. Bounded + then stopped.
# ---------------------------------------------------------------------------
if [ ! -f "$MT5_DIR/MQL5/Include/Trade/Trade.mqh" ]; then
  log "Generating MQL5 standard library"
  ( cd "$MT5_DIR" && timeout 90 xvfb-run -a wine terminal64.exe /portable >/dev/null 2>&1 || true ) &
  for _ in $(seq 1 30); do
    [ -f "$MT5_DIR/MQL5/Include/Trade/Trade.mqh" ] && break
    sleep 5
  done
  # stop the terminal we only used to populate the data folder
  for p in $(pgrep -f 'terminal64.exe' 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done
  wait 2>/dev/null || true
else
  log "MQL5 standard library already present; skipping terminal run"
fi

if [ ! -f "$MT5_DIR/MQL5/Include/Trade/Trade.mqh" ]; then
  echo "ERROR: MQL5 standard library was not generated." >&2
  exit 1
fi

log "MetaTrader 5 dev environment ready"
echo "  Wine:       $(wine --version)"
echo "  MetaEditor: $MT5_DIR/MetaEditor64.exe"
echo "  Compile the EA with: scripts/compile-ea.sh"
