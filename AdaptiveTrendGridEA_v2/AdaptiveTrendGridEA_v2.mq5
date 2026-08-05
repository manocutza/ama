//+------------------------------------------------------------------+
//| AdaptiveTrendGridEA_v2.mq5                                        |
//| Adaptive Trend Grid EA v2.0.0 — Professional Edition              |
//| Sprint 1: Core Trading Engine                                     |
//|                                                                   |
//| BUY / SELL mirror · EMA13/33 Cross · EMA200+ADX Trend             |
//| ATR Adaptive Grid · Basket TP · Recovery Exit                     |
//| Spread Filter · Floating DD · Modular Architecture                |
//+------------------------------------------------------------------+
#property copyright   "Adaptive Trend Grid EA"
#property link        ""
#property version     "2.00"
#property description "Adaptive Trend Grid EA v2.0 — Core Engine"
#property description "BUY/SELL · EMA Cross · Trend Filter · ATR Grid · Basket · Risk"
// MQL5 is always strict-mode; #property strict is MQL4-only and omitted here

#include "Include/Utilities.mqh"
#include "Include/TradeManager.mqh"
#include "Include/TrendFilter.mqh"
#include "Include/SignalEngine.mqh"
#include "Include/GridEngine.mqh"
#include "Include/BasketManager.mqh"
#include "Include/RiskManager.mqh"
#include "Include/RecoveryManager.mqh"
#include "Include/AI_Scoring.mqh"
#include "Include/Dashboard.mqh"

//====================================================================
// INPUTS — all optimizable
//====================================================================
input group "=== General ==="
input ulong             InpMagicNumber     = 20260805;           // Magic Number
input string            InpComment         = "ATG_v2";           // Order Comment
input ENUM_TRADE_MODE   InpTradeMode       = TRADE_MODE_BUY_SELL;// Trade Mode
input string            InpTradeSymbol     = "";                 // Symbol override (empty=chart)
input ENUM_TIMEFRAMES   InpSignalTF        = PERIOD_CURRENT;     // Signal Timeframe
input bool              InpAllowHedge      = false;              // Allow Hedge (BUY+SELL together)
input int               InpSlippagePoints  = 30;                 // Slippage (points)
input bool              InpEnableLogging   = true;               // Event Logging
input bool              InpShowDashboard   = true;               // Show Dashboard

input group "=== Trend Filter ==="
input int               InpMidEmaPeriod    = 50;                 // Mid EMA (vs Trend)
input int               InpTrendEmaPeriod  = 200;                // Trend EMA
input int               InpAdxPeriod       = 14;                 // ADX Period
input double            InpAdxMinimum      = 25.0;               // ADX Minimum
input bool              InpUseAdaptiveAdx  = true;               // Adaptive ADX by ATR
input double            InpAdaptiveAdxBase = 25.0;               // Adaptive ADX Base
input double            InpAtrLowMult      = 0.7;                // Low Vol ATR ratio
input double            InpAtrHighMult     = 1.5;                // High Vol ATR ratio

input group "=== Signal (EMA Cross) ==="
input int               InpFastEmaPeriod   = 13;                 // Fast EMA
input int               InpSlowEmaPeriod   = 33;                 // Slow EMA
input ENUM_MA_METHOD    InpMaMethod        = MODE_EMA;           // MA Method
input ENUM_APPLIED_PRICE InpAppliedPrice   = PRICE_CLOSE;        // Applied Price

input group "=== Grid (ATR Adaptive) ==="
input int               InpAtrPeriod       = 14;                 // ATR Period
input double            InpAtrMultiplier   = 1.5;                // ATR Multiplier (base grid)
input double            InpGridExpansion   = 0.3;                // Grid Expansion per step
input int               InpMaxOrders       = 6;                  // Maximum Orders per side
input bool              InpReduceInRange   = true;               // Widen grid in RANGE regime
input double            InpRangeGridMult   = 1.5;                // Range Grid Multiplier

input group "=== Basket ==="
input bool              InpUseBasketTpMoney   = true;            // Use Basket TP ($)
input double            InpBasketTpMoney      = 30.0;            // Basket TP ($)
input bool              InpUseBasketTpPercent = false;           // Use Basket TP (%)
input double            InpBasketTpPercent    = 0.5;             // Basket TP (% equity)
input bool              InpUseSmartBasketExit = false;           // Smart Basket Exit (Sprint2)

input group "=== Recovery ==="
input bool              InpUseRecoveryExit    = true;            // Use Recovery Exit
input double            InpRecoveryTpMoney    = 5.0;             // Recovery TP ($)
input double            InpRecoveryTpPercent  = 0.3;             // Recovery TP (% equity)
input double            InpRecoveryMinDdArm   = 0.0;             // Min DD $ to arm (0=any)

input group "=== Risk ==="
input double            InpMaxSpreadPoints    = 25.0;            // Max Spread (points)
input double            InpMaxFloatingDdPct   = 15.0;            // Max Floating DD (%)
input double            InpMaxDailyLossPct    = 3.0;             // Max Daily Loss (%)
input double            InpEquityStopPct      = 20.0;            // Equity Stop (%)
input int               InpCooldownMinutes    = 60;              // Cooldown (minutes)
input bool              InpUseSessionFilter   = false;           // Session Filter (Sprint3)
input int               InpSessionStartHour   = 8;               // Session Start Hour
input int               InpSessionEndHour     = 20;              // Session End Hour

input group "=== Lot ==="
input ENUM_LOT_MODE     InpLotMode            = LOT_MODE_FIXED;  // Lot Mode
input double            InpFixedLot           = 0.01;            // Fixed Lot
input double            InpRiskPercent        = 1.0;             // Risk % (Auto mode)

input group "=== AI Score (Sprint1 lightweight) ==="
input bool              InpUseAiScore         = false;           // Use AI Score Filter
input int               InpMinScoreToEnter    = 75;              // Min Score to Enter
input int               InpWTrend             = 35;              // Weight: Trend
input int               InpWMomentum          = 25;              // Weight: Momentum
input int               InpWRsi               = 15;              // Weight: RSI
input int               InpWCandle            = 15;              // Weight: Candle
input int               InpWAtrVol            = 10;              // Weight: ATR/Vol
input int               InpRsiPeriod          = 14;              // RSI Period
input double            InpRsiBuyMax          = 70.0;            // RSI Buy Max
input double            InpRsiSellMin         = 30.0;            // RSI Sell Min

//====================================================================
// MODULE INSTANCES
//====================================================================
CEventLogger       g_log;
CNewBarDetector    g_newBar;
CTradeManager      g_trade;
CTrendFilter       g_trend;
CSignalEngine      g_signal;
CGridEngine        g_grid;
CBasketManager     g_basket;
CRiskManager       g_risk;
CRecoveryManager   g_recovery;
CAiScoring         g_ai;
CDashboard         g_dash;

string             g_symbol;
ENUM_TIMEFRAMES    g_tf;
ENUM_EA_STATUS     g_status = STATUS_READY;

//====================================================================
// HELPERS
//====================================================================
bool ValidateInputs(void)
  {
   if(InpFastEmaPeriod <= 0 || InpSlowEmaPeriod <= 0)
     {
      Print("ERROR: EMA periods must be > 0");
      return(false);
     }
   if(InpFastEmaPeriod >= InpSlowEmaPeriod)
      Print("WARNING: Fast EMA should normally be < Slow EMA");

   if(InpTrendEmaPeriod <= 0 || InpMidEmaPeriod <= 0)
     {
      Print("ERROR: Trend/Mid EMA periods must be > 0");
      return(false);
     }
   if(InpAdxPeriod <= 0 || InpAtrPeriod <= 0)
     {
      Print("ERROR: ADX/ATR periods must be > 0");
      return(false);
     }
   if(InpMaxOrders <= 0)
     {
      Print("ERROR: MaxOrders must be > 0");
      return(false);
     }
   if(InpAtrMultiplier <= 0.0)
     {
      Print("ERROR: ATR Multiplier must be > 0");
      return(false);
     }
   if(InpLotMode == LOT_MODE_FIXED && InpFixedLot <= 0.0)
     {
      Print("ERROR: Fixed Lot must be > 0");
      return(false);
     }
   if(InpLotMode == LOT_MODE_AUTO_RISK && InpRiskPercent <= 0.0)
     {
      Print("ERROR: Risk % must be > 0");
      return(false);
     }
   return(true);
  }

bool IsBuyModeAllowed(void)
  {
   return(InpTradeMode == TRADE_MODE_BUY_ONLY || InpTradeMode == TRADE_MODE_BUY_SELL);
  }

bool IsSellModeAllowed(void)
  {
   return(InpTradeMode == TRADE_MODE_SELL_ONLY || InpTradeMode == TRADE_MODE_BUY_SELL);
  }

// Hedge gate: if hedge disabled and opposite side open → block
bool HedgeAllowsBuy(void)
  {
   if(InpAllowHedge)
      return(true);
   return(g_trade.CountSells() == 0);
  }

bool HedgeAllowsSell(void)
  {
   if(InpAllowHedge)
      return(true);
   return(g_trade.CountBuys() == 0);
  }

//====================================================================
// EXIT PIPELINE (every tick)
// Priority: 1 Equity Stop → 2 Basket TP → 3 Recovery Exit
//====================================================================
void ProcessExits(void)
  {
   // 1) Equity Stop — force close all
   if(g_risk.ShouldForceCloseAll())
     {
      g_trade.CloseAll();
      g_status = STATUS_BLOCKED_RISK;
      return;
     }

   // 2) Basket TP (Smart exit flag reserved for Sprint2 — always true in Sprint1
   //    unless InpUseSmartBasketExit is on, in which case we still pass true
   //    until momentum soft-exit is fully wired)
   bool smartOk = true;
   g_basket.Process(g_trade, smartOk);

   // 3) Recovery Exit
   if(g_recovery.Process(g_trade))
      g_status = STATUS_RECOVERY;
  }

//====================================================================
// ENTRY PIPELINE (new bar only)
//====================================================================
void ProcessEntries(void)
  {
   // Update indicators (closed bar)
   if(!g_trend.Update())
     {
      g_status = STATUS_NO_TRADE;
      return;
     }
   if(!g_signal.Update())
     {
      g_status = STATUS_NO_TRADE;
      return;
     }
   if(!g_grid.Update())
     {
      g_status = STATUS_NO_TRADE;
      return;
     }
   g_ai.Update(g_trend, g_signal);

   // Risk gate
   if(!g_risk.AllowNewOrder(g_trade))
     {
      g_status = g_risk.LastBlock();
      return;
     }

   bool isRange = g_trend.IsRange();

   //---------------- BUY ----------------
   if(IsBuyModeAllowed() && g_signal.IsCrossUp())
     {
      if(!HedgeAllowsBuy())
        {
         g_log.Filter("BUY blocked — hedge not allowed while SELL open");
        }
      else if(!g_trend.AllowBuy())
        {
         g_status = STATUS_BLOCKED_TREND;
        }
      else if(!g_ai.PassBuy())
        {
         g_status = STATUS_WAIT_SIGNAL;
        }
      else
        {
         int buys = g_trade.CountBuys();
         if(buys >= g_grid.MaxOrders())
           {
            g_status = STATUS_MAX_ORDERS;
            g_log.Filter("MaxOrders BUY reached");
           }
         else if(buys == 0)
           {
            if(g_trade.OpenBuy(1))
               g_status = STATUS_READY;
           }
         else if(g_grid.CanOpenNextBuy(g_trade, isRange))
           {
            if(g_trade.OpenBuy(buys + 1))
               g_status = STATUS_READY;
           }
         else
           {
            g_status = STATUS_WAIT_SIGNAL;
           }
        }
     }

   //---------------- SELL (mirror) ----------------
   if(IsSellModeAllowed() && g_signal.IsCrossDown())
     {
      if(!HedgeAllowsSell())
        {
         g_log.Filter("SELL blocked — hedge not allowed while BUY open");
        }
      else if(!g_trend.AllowSell())
        {
         g_status = STATUS_BLOCKED_TREND;
        }
      else if(!g_ai.PassSell())
        {
         g_status = STATUS_WAIT_SIGNAL;
        }
      else
        {
         int sells = g_trade.CountSells();
         if(sells >= g_grid.MaxOrders())
           {
            g_status = STATUS_MAX_ORDERS;
            g_log.Filter("MaxOrders SELL reached");
           }
         else if(sells == 0)
           {
            if(g_trade.OpenSell(1))
               g_status = STATUS_READY;
           }
         else if(g_grid.CanOpenNextSell(g_trade, isRange))
           {
            if(g_trade.OpenSell(sells + 1))
               g_status = STATUS_READY;
           }
         else
           {
            g_status = STATUS_WAIT_SIGNAL;
           }
        }
     }

   if(g_status == STATUS_READY && !g_signal.IsCrossUp() && !g_signal.IsCrossDown())
      g_status = STATUS_WAIT_SIGNAL;
  }

//====================================================================
// OnInit
//====================================================================
int OnInit()
  {
   if(!ValidateInputs())
      return(INIT_PARAMETERS_INCORRECT);

   g_symbol = (InpTradeSymbol == "" ? _Symbol : InpTradeSymbol);
   g_tf     = InpSignalTF;

   // Ensure symbol is selected in Market Watch
   if(!SymbolSelect(g_symbol, true))
     {
      Print("ERROR: Cannot select symbol ", g_symbol);
      return(INIT_FAILED);
     }

   g_log.Enable(InpEnableLogging);
   g_newBar.Init(g_symbol, g_tf);

   // Trade manager
   if(!g_trade.Init(g_symbol, InpMagicNumber, InpComment, InpSlippagePoints,
                    InpLotMode, InpFixedLot, InpRiskPercent, GetPointer(g_log)))
      return(INIT_FAILED);

   // Trend filter
   STrendFilterConfig tcfg;
   tcfg.midEmaPeriod    = InpMidEmaPeriod;
   tcfg.trendEmaPeriod  = InpTrendEmaPeriod;
   tcfg.adxPeriod       = InpAdxPeriod;
   tcfg.adxMinimum      = InpAdxMinimum;
   tcfg.useAdaptiveAdx  = InpUseAdaptiveAdx;
   tcfg.adaptiveAdxBase = InpAdaptiveAdxBase;
   tcfg.atrPeriod       = InpAtrPeriod;
   tcfg.atrLowMult      = InpAtrLowMult;
   tcfg.atrHighMult     = InpAtrHighMult;
   if(!g_trend.Init(g_symbol, g_tf, tcfg, GetPointer(g_log)))
      return(INIT_FAILED);

   // Signal engine
   SSignalConfig scfg;
   scfg.fastEmaPeriod = InpFastEmaPeriod;
   scfg.slowEmaPeriod = InpSlowEmaPeriod;
   scfg.maMethod      = InpMaMethod;
   scfg.appliedPrice  = InpAppliedPrice;
   if(!g_signal.Init(g_symbol, g_tf, scfg, GetPointer(g_log)))
      return(INIT_FAILED);

   // Grid
   SGridConfig gcfg;
   gcfg.atrPeriod     = InpAtrPeriod;
   gcfg.atrMultiplier = InpAtrMultiplier;
   gcfg.gridExpansion = InpGridExpansion;
   gcfg.maxOrders     = InpMaxOrders;
   gcfg.reduceInRange = InpReduceInRange;
   gcfg.rangeGridMult = InpRangeGridMult;
   if(!g_grid.Init(g_symbol, g_tf, gcfg, GetPointer(g_log)))
      return(INIT_FAILED);

   // Basket
   SBasketConfig bcfg;
   bcfg.useBasketTpMoney   = InpUseBasketTpMoney;
   bcfg.basketTpMoney      = InpBasketTpMoney;
   bcfg.useBasketTpPercent = InpUseBasketTpPercent;
   bcfg.basketTpPercent    = InpBasketTpPercent;
   bcfg.useSmartExit       = InpUseSmartBasketExit;
   g_basket.Init(bcfg, GetPointer(g_log));

   // Risk
   SRiskConfig rcfg;
   rcfg.maxSpreadPoints      = InpMaxSpreadPoints;
   rcfg.maxFloatingDdPercent = InpMaxFloatingDdPct;
   rcfg.maxDailyLossPercent  = InpMaxDailyLossPct;
   rcfg.equityStopPercent    = InpEquityStopPct;
   rcfg.cooldownMinutes      = InpCooldownMinutes;
   rcfg.useSessionFilter     = InpUseSessionFilter;
   rcfg.sessionStartHour     = InpSessionStartHour;
   rcfg.sessionEndHour       = InpSessionEndHour;
   g_risk.Init(g_symbol, rcfg, GetPointer(g_log));

   // Recovery
   SRecoveryConfig recfg;
   recfg.useRecoveryExit   = InpUseRecoveryExit;
   recfg.recoveryTpMoney   = InpRecoveryTpMoney;
   recfg.recoveryTpPercent = InpRecoveryTpPercent;
   recfg.minDrawdownToArm  = InpRecoveryMinDdArm;
   g_recovery.Init(recfg, GetPointer(g_log));

   // AI Score
   SAiScoreConfig acfg;
   acfg.useAiScore      = InpUseAiScore;
   acfg.minScoreToEnter = InpMinScoreToEnter;
   acfg.wTrend          = InpWTrend;
   acfg.wMomentum       = InpWMomentum;
   acfg.wRsi            = InpWRsi;
   acfg.wCandle         = InpWCandle;
   acfg.wAtrVol         = InpWAtrVol;
   acfg.rsiPeriod       = InpRsiPeriod;
   acfg.rsiBuyMax       = InpRsiBuyMax;
   acfg.rsiSellMin      = InpRsiSellMin;
   if(!g_ai.Init(g_symbol, g_tf, acfg, GetPointer(g_log)))
      return(INIT_FAILED);

   g_dash.Init(InpShowDashboard, "Adaptive Trend Grid EA v2");

   g_log.Info(StringFormat(
      "Initialized v2.0.0 | Symbol=%s TF=%s Magic=%I64u Mode=%d Hedge=%s",
      g_symbol,
      EnumToString(g_tf),
      InpMagicNumber,
      (int)InpTradeMode,
      (InpAllowHedge ? "YES" : "NO")));

   return(INIT_SUCCEEDED);
  }

//====================================================================
// OnDeinit
//====================================================================
void OnDeinit(const int reason)
  {
   g_trend.Release();
   g_signal.Release();
   g_grid.Release();
   g_ai.Release();
   g_dash.Clear();
   g_log.Info("Deinitialized. Reason=" + IntegerToString(reason));
  }

//====================================================================
// OnTick
// Decision order:
//   Spread/Risk exits → Basket → Recovery → (NewBar) Trend → Signal → Grid Entry
//====================================================================
void OnTick()
  {
   // Exits run every tick (Basket / Recovery / Equity Stop)
   ProcessExits();

   // Entries only on new bar (closed-bar signals — no repaint)
   if(g_newBar.IsNewBar())
      ProcessEntries();

   // Dashboard
   if(g_status == STATUS_READY && g_trade.CountAll() == 0 &&
      !g_signal.IsCrossUp() && !g_signal.IsCrossDown())
      g_status = STATUS_WAIT_SIGNAL;

   g_dash.Update(g_trade, g_trend, g_signal, g_grid, g_risk, g_recovery, g_ai, g_status);
  }

//+------------------------------------------------------------------+
