//+------------------------------------------------------------------+
//| AI_Scoring.mqh                                                    |
//| Adaptive Trend Grid EA v2.0 — Score Engine (Sprint1 stub / ready) |
//| Full RSI/Momentum/Candle/Volume layers activate in Sprint 2       |
//+------------------------------------------------------------------+

#ifndef ATG_AI_SCORING_MQH
#define ATG_AI_SCORING_MQH

#include "Utilities.mqh"
#include "TrendFilter.mqh"
#include "SignalEngine.mqh"

//====================================================================
// AI SCORE CONFIG
//====================================================================
struct SAiScoreConfig
  {
   bool              useAiScore;         // if false → always pass (score=100)
   int               minScoreToEnter;    // e.g. 75
   // Weights (must sum conceptually to 100 — used in Sprint2)
   int               wTrend;             // 35
   int               wMomentum;          // 25
   int               wRsi;               // 15
   int               wCandle;            // 15
   int               wAtrVol;            // 10
   int               rsiPeriod;
   double            rsiBuyMax;          // e.g. 70
   double            rsiSellMin;         // e.g. 30
  };

//====================================================================
// AI SCORING
//====================================================================
class CAiScoring
  {
private:
   CEventLogger     *m_log;
   string            m_symbol;
   ENUM_TIMEFRAMES   m_tf;
   SAiScoreConfig    m_cfg;

   int               m_rsiHandle;
   int               m_buyScore;
   int               m_sellScore;

public:
                     CAiScoring(void)
                       : m_log(NULL),
                         m_symbol(_Symbol),
                         m_tf(PERIOD_CURRENT),
                         m_rsiHandle(INVALID_HANDLE),
                         m_buyScore(100),
                         m_sellScore(100) {}

                    ~CAiScoring(void) { Release(); }

   void              Release(void)
     {
      if(m_rsiHandle != INVALID_HANDLE)
        {
         IndicatorRelease(m_rsiHandle);
         m_rsiHandle = INVALID_HANDLE;
        }
     }

   bool              Init(const string symbol,
                          const ENUM_TIMEFRAMES tf,
                          const SAiScoreConfig &cfg,
                          CEventLogger *logger)
     {
      Release();
      m_symbol = symbol;
      m_tf     = tf;
      m_cfg    = cfg;
      m_log    = logger;

      if(m_cfg.useAiScore)
        {
         m_rsiHandle = iRSI(m_symbol, m_tf, m_cfg.rsiPeriod, PRICE_CLOSE);
         if(m_rsiHandle == INVALID_HANDLE)
           {
            if(m_log != NULL)
               m_log.Error("AI_Scoring: RSI handle failed. Err=" + IntegerToString(GetLastError()));
            return(false);
           }
        }
      return(true);
     }

   // Sprint1: lightweight score from Trend + ADX + basic RSI (if enabled)
   // Sprint2 will expand Momentum / Candle / ATR layers fully
   bool              Update(CTrendFilter &trend, CSignalEngine &signal)
     {
      if(!m_cfg.useAiScore)
        {
         m_buyScore  = 100;
         m_sellScore = 100;
         return(true);
        }

      int buy  = 0;
      int sell = 0;

      // --- Trend layer ---
      if(trend.Trend() == TREND_UP)
         buy += m_cfg.wTrend;
      else if(trend.Trend() == TREND_DOWN)
         sell += m_cfg.wTrend;

      // ADX strength contributes half momentum weight
      if(trend.Adx() >= trend.AdxThreshold())
        {
         int halfMom = m_cfg.wMomentum / 2;
         if(trend.Trend() == TREND_UP)   buy  += halfMom;
         if(trend.Trend() == TREND_DOWN) sell += halfMom;
        }

      // Regime: TREND gets remaining momentum; RANGE gets none
      if(trend.Regime() == REGIME_TREND)
        {
         int halfMom = m_cfg.wMomentum - (m_cfg.wMomentum / 2);
         if(trend.Trend() == TREND_UP)   buy  += halfMom;
         if(trend.Trend() == TREND_DOWN) sell += halfMom;
        }

      // --- RSI layer ---
      double rsi = 50.0;
      if(m_rsiHandle != INVALID_HANDLE)
        {
         double rsiBuf[];
         ArraySetAsSeries(rsiBuf, true);
         if(CopyBuffer(m_rsiHandle, 0, 0, 3, rsiBuf) >= 3)
            rsi = rsiBuf[1];
        }

      if(rsi < m_cfg.rsiBuyMax && rsi > 40.0)
         buy += m_cfg.wRsi;
      else if(rsi < 40.0)
         buy += m_cfg.wRsi / 2;

      if(rsi > m_cfg.rsiSellMin && rsi < 60.0)
         sell += m_cfg.wRsi;
      else if(rsi > 60.0)
         sell += m_cfg.wRsi / 2;

      // --- ATR / Volume proxy ---
      if(trend.Regime() != REGIME_LOW_VOLATILITY)
        {
         buy  += m_cfg.wAtrVol;
         sell += m_cfg.wAtrVol;
        }

      // --- Candle placeholder (Sprint2) — award if cross aligns ---
      if(signal.IsCrossUp())
         buy += m_cfg.wCandle;
      if(signal.IsCrossDown())
         sell += m_cfg.wCandle;

      // Clamp 0..100
      m_buyScore  = (int)MathMax(0, MathMin(100, buy));
      m_sellScore = (int)MathMax(0, MathMin(100, sell));
      return(true);
     }

   bool              PassBuy(void) const
     {
      if(!m_cfg.useAiScore)
         return(true);
      bool ok = (m_buyScore >= m_cfg.minScoreToEnter);
      if(!ok && m_log != NULL)
         m_log.Filter(StringFormat("AI Score BUY %d < min %d", m_buyScore, m_cfg.minScoreToEnter));
      return(ok);
     }

   bool              PassSell(void) const
     {
      if(!m_cfg.useAiScore)
         return(true);
      bool ok = (m_sellScore >= m_cfg.minScoreToEnter);
      if(!ok && m_log != NULL)
         m_log.Filter(StringFormat("AI Score SELL %d < min %d", m_sellScore, m_cfg.minScoreToEnter));
      return(ok);
     }

   int               BuyScore(void)  const { return(m_buyScore); }
   int               SellScore(void) const { return(m_sellScore); }
  };

#endif // ATG_AI_SCORING_MQH
//+------------------------------------------------------------------+
