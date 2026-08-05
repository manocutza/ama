#!/usr/bin/env bash
#
# Compile an MQL5 source file with MetaEditor (via Wine) and report the result.
#
# Usage:
#   scripts/compile-ea.sh                       # compile the main EA
#   scripts/compile-ea.sh path/to/Other.mq5     # compile a specific source file
#
# Notes on the drive mappings below:
#   * MetaEditor's command line silently fails on paths containing spaces
#     (e.g. "C:\Program Files\MetaTrader 5\..."). We therefore expose
#     space-free Wine drives:
#         w:  ->  the EA project directory   (source + local Include/)
#         m:  ->  the MQL5 data folder root  (standard library, e.g. Trade/)
#   * MetaEditor's exit code is unreliable, so success is determined by the
#     presence of the .ex5 output and a "0 errors" line in the compile log.

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT_DIR="$REPO_ROOT/AdaptiveTrendGridEA_v2"
DEFAULT_SRC="$PROJECT_DIR/AdaptiveTrendGridEA_v2.mq5"
SRC="${1:-$DEFAULT_SRC}"

# Resolve to an absolute path inside the project.
SRC="$(cd "$(dirname "$SRC")" && pwd)/$(basename "$SRC")"
case "$SRC" in
  "$PROJECT_DIR"/*) ;;
  *) echo "ERROR: source must live under $PROJECT_DIR" >&2; exit 2 ;;
esac

export WINEPREFIX="${WINEPREFIX:-$HOME/.mt5}"
export WINEARCH=win64
export WINEDLLOVERRIDES="mscoree,mshtml="
export WINEDEBUG="${WINEDEBUG:--all}"

MT5_DIR="$WINEPREFIX/drive_c/Program Files/MetaTrader 5"
METAEDITOR="$MT5_DIR/MetaEditor64.exe"
MQL5_DIR="$MT5_DIR/MQL5"

if [ ! -f "$METAEDITOR" ]; then
  echo "ERROR: MetaEditor not found at $METAEDITOR" >&2
  echo "       Run the environment setup first: .cursor/install.sh" >&2
  exit 2
fi
if [ ! -d "$MQL5_DIR/Include/Trade" ]; then
  echo "ERROR: MQL5 standard library missing at $MQL5_DIR/Include" >&2
  echo "       Run the environment setup first: .cursor/install.sh" >&2
  exit 2
fi

# Map space-free drives (idempotent).
ln -sfn "$PROJECT_DIR" "$WINEPREFIX/dosdevices/w:"
ln -sfn "$MQL5_DIR"    "$WINEPREFIX/dosdevices/m:"

# Build the w:\ Windows path for the source file.
REL="${SRC#"$PROJECT_DIR"/}"
WIN_SRC='w:\'"${REL//\//\\}"

LOG_OUT="${SRC%.*}.log"
EX5_OUT="${SRC%.*}.ex5"
rm -f "$LOG_OUT" "$EX5_OUT"

echo "Compiling $REL ..."
wine "$METAEDITOR" /compile:"$WIN_SRC" /inc:'m:' /log >/dev/null 2>&1 || true

if [ ! -f "$LOG_OUT" ]; then
  echo "ERROR: no compile log produced ($LOG_OUT). Compilation did not run." >&2
  exit 1
fi

# MetaEditor writes logs as UTF-16LE; convert and drop the noisy progress lines.
LOG_TXT="$(iconv -f UTF-16LE -t UTF-8 "$LOG_OUT" 2>/dev/null || cat "$LOG_OUT")"
echo "$LOG_TXT" | sed '/generating code [0-9]/d' | grep -vE '^[[:space:]]*$' || true

RESULT_LINE="$(echo "$LOG_TXT" | grep -i 'Result:' | tail -1)"

if [ -f "$EX5_OUT" ] && echo "$RESULT_LINE" | grep -qi '0 errors'; then
  echo ""
  echo "OK: $REL compiled -> ${EX5_OUT#"$REPO_ROOT"/}"
  exit 0
fi

echo "" >&2
echo "FAILED: $REL did not compile cleanly." >&2
exit 1
