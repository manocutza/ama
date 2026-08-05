# Adaptive Trend Grid EA v2.0 (Professional Edition)

Modular MT5 Expert Advisor — BUY/SELL mirror grid with trend filters, ATR-adaptive spacing, basket TP, recovery exit, and risk controls.

**Version:** 2.0.0 (Sprint 1 — Core Trading Engine)  
**Markets:** XAUUSD (primary), EURUSD, GBPUSD, USDJPY  
**Timeframes:** M15 (primary), M30 (secondary)  
**Accounts:** Standard and Cent

---

## Install (MetaTrader 5)

1. Copy the folder `AdaptiveTrendGridEA_v2` into:
   ```
   <MT5_Data>/MQL5/Experts/AdaptiveTrendGridEA_v2/
   ```
2. Open MetaEditor → compile `AdaptiveTrendGridEA_v2.mq5` (F7).
3. Attach to chart, or load a preset from `Presets/`.

## Compile on Linux (headless, CI / Cloud Agent)

MetaTrader 5 / MetaEditor are Windows tools, so on Linux they run through Wine.
The Cursor Cloud Agent environment (`.cursor/environment.json` → `.cursor/install.sh`)
installs Wine (staging) + MetaTrader 5 and the MQL5 standard library automatically.
Once set up, compile the EA from the repository root with:

```
scripts/compile-ea.sh                    # compile the main EA
scripts/compile-ea.sh path/to/File.mq5   # compile a specific source file
```

The script prints the MetaEditor compile log and exits non-zero on errors, so it
doubles as a CI check. See `.cursor/install.sh` for the underlying setup.

```
AdaptiveTrendGridEA_v2/
├── AdaptiveTrendGridEA_v2.mq5      # Main EA
├── Include/
│   ├── Utilities.mqh               # Enums, logger, new-bar, symbol helpers
│   ├── TradeManager.mqh            # Open/close, lot sizing, basket P/L
│   ├── TrendFilter.mqh             # EMA50/200, ADX, Adaptive ADX, Regime
│   ├── SignalEngine.mqh            # EMA13/33 cross (closed bar)
│   ├── GridEngine.mqh              # ATR × multiplier + dynamic expansion
│   ├── BasketManager.mqh           # Basket TP $ / %
│   ├── RiskManager.mqh             # Spread, DD, daily loss, equity stop
│   ├── RecoveryManager.mqh         # Recovery exit (BE + profit)
│   ├── AI_Scoring.mqh              # Score filter (lightweight in Sprint1)
│   └── Dashboard.mqh               # On-chart status panel
└── Presets/
    ├── XAUUSD_M15.set
    ├── EURUSD_M30.set
    └── GBPUSD_M30.set
```

---

## Decision Flow (Sprint 1)

```
Tick
 ├─ Equity Stop?        → Close All
 ├─ Basket TP?          → Close side basket
 ├─ Recovery Exit?      → Close side basket
 └─ New Bar?
      ├─ Spread / Session / Floating DD / Daily / Equity gate
      ├─ Trend Filter (EMA200 + ADX + Regime)
      ├─ EMA Cross signal
      ├─ AI Score (optional)
      └─ ATR Grid distance → Open BUY or SELL
```

### Entry (BUY — SELL is mirror)

1. New closed bar only (no repaint / no look-ahead)
2. EMA13 cross up EMA33
3. Mid EMA > Trend EMA200 and ADX ≥ threshold (adaptive optional)
4. Not LOW_VOLATILITY regime
5. AI Score ≥ min (if enabled)
6. Spread / Floating DD / risk OK
7. First order, **or** price moved against last entry by `ATR × Mult × expansion factor`
8. Under `MaxOrders`; hedge rules respected

### Grid distance (dynamic)

| Order | Distance factor |
|------:|-----------------|
| 1     | — (signal only) |
| 2     | 1.0 × ATR × Mult |
| 3     | (1 + Exp) × base |
| 4     | (1 + 2×Exp) × base |
| …     | expands each step |

In RANGE regime (optional), distance is multiplied by `RangeGridMult`.

### Exits (priority)

1. Equity Stop → close all  
2. Basket TP ($ and/or % equity) → close that side  
3. Recovery Exit — after basket was underwater, close when back to BE + recovery profit  

No classic Stop Loss / Take Profit / Trailing on individual tickets. No martingale.

---

## Sprint Roadmap

| Sprint | Version | Scope |
|--------|---------|--------|
| **1 (done)** | v2.0.0 | Modular core, BUY/SELL, EMA cross, EMA200+ADX, ATR grid, Basket TP, Spread, Floating DD, Recovery, Dashboard comment, presets |
| 2 | v2.1–v2.2 | Full AI Score (RSI/Momentum/Candle), Smart Basket Exit, richer Recovery, graphic Dashboard |
| 3 | v2.3–v2.4 | Session/News filters, Dynamic lot polish, Multi-level exit, Optimization presets |

---

## Coding Standards

- Closed-bar signals only (shift 1 / shift 2)
- Modular classes — logic / risk / trade separated
- No hardcoded magic numbers — all key values are inputs (optimizable)
- Event logging for filter/trade/risk decisions
- Cent and Standard safe (money/% based on account equity)

---

## Quick Backtest Tips

1. Symbol: XAUUSD, Period: M15, Model: Every tick based on real ticks (or 1-minute OHLC for smoke test)
2. Load `Presets/XAUUSD_M15.set`
3. Deposit sized for your lot (e.g. 0.01 on Cent vs Standard)
4. Optimize first: `InpAtrMultiplier`, `InpAdxMinimum`, `InpBasketTpMoney`, `InpMaxOrders`
