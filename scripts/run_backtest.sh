#!/usr/bin/env bash
# Headless MT5 Strategy Tester under Wine.
# Usage: run_backtest.sh PERIOD_CODE FROM TO REPORTNAME
# Env: EXPERT SYMBOL DEPOSIT CURRENCY LEVERAGE MODEL INPUTS_FILE
set -uo pipefail

PERIOD="${1:?period}"
FROM="${2:?from}"
TO="${3:?to}"
REPORT="${4:?report}"

EXPERT="${EXPERT:?set EXPERT=SomeEA.ex5}"
SYMBOL="${SYMBOL:-XAUUSD.sc}"
DEPOSIT="${DEPOSIT:-100}"
CURRENCY="${CURRENCY:-USD}"
LEVERAGE="${LEVERAGE:-500}"
MODEL="${MODEL:-1}"
INPUTS_FILE="${INPUTS_FILE:-}"

export WINEPREFIX="${WINEPREFIX:-$HOME/.mt5}"
export WINEARCH=win64
export WINEDLLOVERRIDES="mscoree,mshtml="
export WINEDEBUG=-all
export DISPLAY="${DISPLAY:-:99}"

MT5="${MT5:-$HOME/.mt5/drive_c/Program Files/MetaTrader 5}"
INI="$HOME/.mt5/drive_c/${REPORT}.ini"

rm -f "$MT5/${REPORT}.htm" "$MT5/${REPORT}.png" "$MT5/${REPORT}.xml"

{
  echo "[Tester]"
  echo "Expert=${EXPERT}"
  echo "Symbol=${SYMBOL}"
  echo "Period=${PERIOD}"
  echo "Model=${MODEL}"
  echo "Optimization=0"
  echo "FromDate=${FROM}"
  echo "ToDate=${TO}"
  echo "ForwardMode=0"
  echo "Deposit=${DEPOSIT}"
  echo "Currency=${CURRENCY}"
  echo "Leverage=${LEVERAGE}"
  echo "ExecutionMode=0"
  echo "Visual=0"
  echo "ShutdownTerminal=1"
  echo "Report=${REPORT}"
  echo "ReplaceReport=1"
  if [ -n "$INPUTS_FILE" ] && [ -f "$INPUTS_FILE" ]; then
    echo ""
    echo "[TesterInputs]"
    # Accept either raw Key=Value lines or MT5 .set lines (strip trailing |type)
    while IFS= read -r line || [ -n "$line" ]; do
      case "$line" in
        ''|\;*|\#*) continue ;;
      esac
      key="${line%%=*}"
      val="${line#*=}"
      val="${val%%|*}"
      echo "${key}=${val}"
    done < "$INPUTS_FILE"
  fi
} > "$INI"

echo "Wrote config: $INI"
echo "Expert=$EXPERT Symbol=$SYMBOL Period=$PERIOD $FROM->$TO Deposit=$DEPOSIT $CURRENCY Lev=$LEVERAGE"
cd "$MT5"
wine terminal64.exe /portable "/config:C:\\${REPORT}.ini"
echo "terminal exited rc=$?"
ls -la "$MT5/${REPORT}".* 2>/dev/null || echo "no report files yet"
