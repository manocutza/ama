//+------------------------------------------------------------------+
//| TrendFilter.mqh                                                   |
//| Adaptive Trend Grid EA v2.0 — EMA200 + ADX + Regime Detection     |
//+------------------------------------------------------------------+

#ifndef ATG_TRENDFILTER_MQH
#define ATG_TRENDFILTER_MQH

#include "Utilities.mqh"

//====================================================================
// TREND FILTER CONFIG
//====================================================================
struct STrendFilterConfig
  {
   int               midEmaPeriod;      // e.g. 50
   int               trendEmaPeriod;    // e.g. 200
   int               adxPeriod;         // e.g. 14
   double            adxMinimum;        // e.g. 25
   bool              useAdaptiveAdx;    // adjust ADX threshold by ATR
   double            adaptiveAdxBase;   // baseline ADX when ATR is normal
   int               atrPeriod;         // for adaptive ADX / regime
   double            atrLowMult;        // below this * avg ATR => low vol
   double            atrHighMult;       // above this * avg ATR => high vol
  };

//====================================================================
// TREND FILTER
//====================================================================
class CTrendFilter
  {
private:
   CEventLogger     *m_log;
   string            m_symbol;
   ENUM_TIMEFRAMES   m_tf;
   STrendFilterConfig m_cfg;

   int               m_midHandle;
   int               m_trendHandle;
   int               m_adxHandle;
   int               m_atrHandle;

   double            m_midEma;
   double            m_trendEma;
   double            m_adx;
   double            m_atr;
   double            m_atrAvg;
   double            m_adxThreshold;
   ENUM_TREND_DIR    m_trend;
   ENUM_MARKET_REGIME m_regime;

public:
                     CTrendFilter(void)
                       : m_log(NULL),
                         m_symbol(_Symbol),
                         m_tf(PERIOD_CURRENT),
                         m_midHandle(INVALID_HANDLE),
                         m_trendHandle(INVALID_HANDLE),
                         m_adxHandle(INVALID_HANDLE),
                         m_atrHandle(INVALID_HANDLE),
                         m_midEma(0),
                         m_trendEma(0),
                         m_adx(0),
                         m_atr(0),
                         m_atrAvg(0),
                         m_adxThreshold(25.0),
                         m_trend(TREND_NONE),
                         m_regime(REGIME_RANGE) {}

                    ~CTrendFilter(void) { Release(); }

   void              Release(void)
     {
      if(m_midHandle   != INVALID_HANDLE) { IndicatorRelease(m_midHandle);   m_midHandle   = INVALID_HANDLE; }
      if(m_trendHandle != INVALID_HANDLE) { IndicatorRelease(m_trendHandle); m_trendHandle = INVALID_HANDLE; }
      if(m_adxHandle   != INVALID_HANDLE) { IndicatorRelease(m_adxHandle);   m_adxHandle   = INVALID_HANDLE; }
      if(m_atrHandle   != INVALID_HANDLE) { IndicatorRelease(m_atrHandle);   m_atrHandle   = INVALID_HANDLE; }
     }

   bool              Init(const string symbol,
                          const ENUM_TIMEFRAMES tf,
                          const STrendFilterConfig &cfg,
                          CEventLogger *logger)
     {
      Release();
      m_symbol = symbol;
      m_tf     = tf;
      m_cfg    = cfg;
      m_log    = logger;

      m_midHandle   = iMA(m_symbol, m_tf, m_cfg.midEmaPeriod,   0, MODE_EMA, PRICE_CLOSE);
      m_trendHandle = iMA(m_symbol, m_tf, m_cfg.trendEmaPeriod, 0, MODE_EMA, PRICE_CLOSE);
      m_adxHandle   = iADX(m_symbol, m_tf, m_cfg.adxPeriod);
      m_atrHandle   = iATR(m_symbol, m_tf, m_cfg.atrPeriod);

      if(m_midHandle == INVALID_HANDLE || m_trendHandle == INVALID_HANDLE ||
         m_adxHandle == INVALID_HANDLE || m_atrHandle == INVALID_HANDLE)
        {
         if(m_log != NULL)
            m_log.Error("TrendFilter: failed to create indicator handles. Err=" + IntegerToString(GetLastError()));
         return(false);
        }
      return(true);
     }

   // Update on new closed bar (shift 1) — no look-ahead
   bool              Update(void)
     {
      double midBuf[], trendBuf[], adxBuf[], atrBuf[];
      ArraySetAsSeries(midBuf, true);
      ArraySetAsSeries(trendBuf, true);
      ArraySetAsSeries(adxBuf, true);
      ArraySetAsSeries(atrBuf, true);

      // Need shift1 for signal + enough ATR history for average
      if(CopyBuffer(m_midHandle,   0, 0, 3, midBuf)   < 3) return(false);
      if(CopyBuffer(m_trendHandle, 0, 0, 3, trendBuf) < 3) return(false);
      if(CopyBuffer(m_adxHandle,   0, 0, 3, adxBuf)   < 3) return(false);
      if(CopyBuffer(m_atrHandle,   0, 0, 50, atrBuf)  < 20) return(false);

      m_midEma   = midBuf[1];
      m_trendEma = trendBuf[1];
      m_adx      = adxBuf[1];
      m_atr      = atrBuf[1];

      // ATR average (bars 1..20)
      double sum = 0.0;
      int n = 20;
      for(int i = 1; i <= n; i++)
         sum += atrBuf[i];
      m_atrAvg = sum / n;

      // Adaptive ADX threshold based on ATR relative to its average
      m_adxThreshold = m_cfg.adxMinimum;
      if(m_cfg.useAdaptiveAdx && m_atrAvg > 0.0)
        {
         double ratio = m_atr / m_atrAvg;
         // High vol → raise ADX bar slightly; low vol → lower slightly
         if(ratio >= m_cfg.atrHighMult)
            m_adxThreshold = m_cfg.adaptiveAdxBase + 5.0;
         else if(ratio <= m_cfg.atrLowMult)
            m_adxThreshold = MathMax(15.0, m_cfg.adaptiveAdxBase - 5.0);
         else
            m_adxThreshold = m_cfg.adaptiveAdxBase;
        }

      // Trend direction: Mid EMA vs Trend EMA200
      if(m_midEma > m_trendEma)
         m_trend = TREND_UP;
      else if(m_midEma < m_trendEma)
         m_trend = TREND_DOWN;
      else
         m_trend = TREND_NONE;

      // Market Regime Detection
      m_regime = DetectRegime();
      return(true);
     }

   ENUM_MARKET_REGIME DetectRegime(void) const
     {
      if(m_atrAvg <= 0.0)
         return(REGIME_RANGE);

      double ratio = m_atr / m_atrAvg;

      if(ratio >= m_cfg.atrHighMult)
         return(REGIME_HIGH_VOLATILITY);
      if(ratio <= m_cfg.atrLowMult)
         return(REGIME_LOW_VOLATILITY);

      // Trend vs Range via ADX
      if(m_adx >= m_adxThreshold)
         return(REGIME_TREND);

      return(REGIME_RANGE);
     }

   // BUY allowed: trend up + ADX ok + not low-vol dead market
   bool              AllowBuy(void) const
     {
      if(m_trend != TREND_UP)
        {
         if(m_log != NULL) m_log.Filter("TrendFilter: BUY blocked — trend not UP");
         return(false);
        }
      if(m_adx < m_adxThreshold)
        {
         if(m_log != NULL)
            m_log.Filter(StringFormat("TrendFilter: BUY blocked — ADX %.1f < thr %.1f",
                                      m_adx, m_adxThreshold));
         return(false);
        }
      if(m_regime == REGIME_LOW_VOLATILITY)
        {
         if(m_log != NULL) m_log.Filter("TrendFilter: BUY blocked — LOW_VOLATILITY regime");
         return(false);
        }
      return(true);
     }

   bool              AllowSell(void) const
     {
      if(m_trend != TREND_DOWN)
        {
         if(m_log != NULL) m_log.Filter("TrendFilter: SELL blocked — trend not DOWN");
         return(false);
        }
      if(m_adx < m_adxThreshold)
        {
         if(m_log != NULL)
            m_log.Filter(StringFormat("TrendFilter: SELL blocked — ADX %.1f < thr %.1f",
                                      m_adx, m_adxThreshold));
         return(false);
        }
      if(m_regime == REGIME_LOW_VOLATILITY)
        {
         if(m_log != NULL) m_log.Filter("TrendFilter: SELL blocked — LOW_VOLATILITY regime");
         return(false);
        }
      return(true);
     }

   // In RANGE regime, reduce grid aggression (caller uses this)
   bool              IsRange(void) const { return(m_regime == REGIME_RANGE); }

   // Accessors
   ENUM_TREND_DIR    Trend(void)         const { return(m_trend); }
   ENUM_MARKET_REGIME Regime(void)       const { return(m_regime); }
   double            MidEma(void)        const { return(m_midEma); }
   double            TrendEma(void)      const { return(m_trendEma); }
   double            Adx(void)           const { return(m_adx); }
   double            AdxThreshold(void)  const { return(m_adxThreshold); }
   double            Atr(void)           const { return(m_atr); }
   double            AtrAvg(void)        const { return(m_atrAvg); }
  };

#endif // ATG_TRENDFILTER_MQH
//+------------------------------------------------------------------+
