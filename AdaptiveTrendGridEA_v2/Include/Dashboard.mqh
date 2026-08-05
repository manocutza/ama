//+------------------------------------------------------------------+
//| Dashboard.mqh                                                     |
//| Adaptive Trend Grid EA v2.0 — On-chart status panel (Sprint1)     |
//| Full graphical panel + buttons arrive in Sprint 2 / v2.3          |
//+------------------------------------------------------------------+

#ifndef ATG_DASHBOARD_MQH
#define ATG_DASHBOARD_MQH

#include "Utilities.mqh"
#include "TradeManager.mqh"
#include "TrendFilter.mqh"
#include "SignalEngine.mqh"
#include "GridEngine.mqh"
#include "RiskManager.mqh"
#include "RecoveryManager.mqh"
#include "AI_Scoring.mqh"

//====================================================================
// DASHBOARD STATE SNAPSHOT
//====================================================================
struct SDashboardState
  {
   ENUM_TREND_DIR    trend;
   ENUM_SIGNAL_DIR   signal;
   ENUM_MARKET_REGIME regime;
   ENUM_EA_STATUS    status;
   int               buyScore;
   int               sellScore;
   double            atr;
   double            gridDist;
   int               buyCount;
   int               sellCount;
   double            floatingDd;
   double            basketBuy;
   double            basketSell;
   double            spread;
   string            recoveryStatus;
   double            adx;
   double            adxThr;
   double            fastEma;
   double            slowEma;
  };

//====================================================================
// DASHBOARD
//====================================================================
class CDashboard
  {
private:
   bool              m_enabled;
   string            m_title;

public:
                     CDashboard(void): m_enabled(true), m_title("Adaptive Trend Grid EA v2") {}

   void              Init(const bool enabled, const string title)
     {
      m_enabled = enabled;
      m_title   = title;
     }

   void              Clear(void)
     {
      Comment("");
     }

   void              Render(const SDashboardState &st)
     {
      if(!m_enabled)
         return;

      string txt = "";
      txt += "╔══════════════════════════════════╗\n";
      txt += "║  " + m_title + "\n";
      txt += "╠══════════════════════════════════╣\n";
      txt += "  Trend      : " + CSymbolUtils::TrendToString(st.trend) + "\n";
      txt += "  Regime     : " + CSymbolUtils::RegimeToString(st.regime) + "\n";
      txt += "  Signal     : " + CSymbolUtils::SignalToString(st.signal) + "\n";
      txt += "  BUY Score  : " + IntegerToString(st.buyScore) + "\n";
      txt += "  SELL Score : " + IntegerToString(st.sellScore) + "\n";
      txt += "  ADX        : " + DoubleToString(st.adx, 1) + " / " + DoubleToString(st.adxThr, 1) + "\n";
      txt += "  Fast EMA   : " + DoubleToString(st.fastEma, _Digits) + "\n";
      txt += "  Slow EMA   : " + DoubleToString(st.slowEma, _Digits) + "\n";
      txt += "──────────────────────────────────\n";
      txt += "  ATR        : " + DoubleToString(st.atr, _Digits) + "\n";
      txt += "  Grid Dist  : " + DoubleToString(st.gridDist, _Digits) + "\n";
      txt += "  BUY / SELL : " + IntegerToString(st.buyCount) + " / " + IntegerToString(st.sellCount) + "\n";
      txt += "  FloatingDD : " + DoubleToString(st.floatingDd, 2) + "%\n";
      txt += "  Basket BUY : " + DoubleToString(st.basketBuy, 2) + "$\n";
      txt += "  Basket SELL: " + DoubleToString(st.basketSell, 2) + "$\n";
      txt += "  Spread     : " + DoubleToString(st.spread, 1) + " pts\n";
      txt += "  Recovery   : " + st.recoveryStatus + "\n";
      txt += "  Status     : " + CSymbolUtils::StatusToString(st.status) + "\n";
      txt += "╚══════════════════════════════════╝\n";

      Comment(txt);
     }

   // Convenience builder from live modules
   void              Update(CTradeManager &tm,
                            CTrendFilter &trend,
                            CSignalEngine &signal,
                            CGridEngine &grid,
                            CRiskManager &risk,
                            CRecoveryManager &recovery,
                            CAiScoring &ai,
                            const ENUM_EA_STATUS status)
     {
      SDashboardState st;
      st.trend          = trend.Trend();
      st.signal         = signal.Signal();
      st.regime         = trend.Regime();
      st.status         = status;
      st.buyScore       = ai.BuyScore();
      st.sellScore      = ai.SellScore();
      st.atr            = grid.Atr();
      st.gridDist       = (grid.LastGridDistance() > 0.0 ? grid.LastGridDistance() : grid.BaseDistance());
      st.buyCount       = tm.CountBuys();
      st.sellCount      = tm.CountSells();
      st.floatingDd     = risk.FloatingDdPercent(tm);
      st.basketBuy      = tm.GetBasketProfit(POSITION_TYPE_BUY);
      st.basketSell     = tm.GetBasketProfit(POSITION_TYPE_SELL);
      st.spread         = CSymbolUtils::SpreadPoints(tm.Symbol());
      st.recoveryStatus = recovery.StatusText();
      st.adx            = trend.Adx();
      st.adxThr         = trend.AdxThreshold();
      st.fastEma        = signal.FastEma();
      st.slowEma        = signal.SlowEma();
      Render(st);
     }
  };

#endif // ATG_DASHBOARD_MQH
//+------------------------------------------------------------------+
