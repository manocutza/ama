//+------------------------------------------------------------------+
//| GridEngine.mqh                                                    |
//| Adaptive Trend Grid EA v2.0 — ATR Adaptive + Dynamic Expansion    |
//+------------------------------------------------------------------+

#ifndef ATG_GRIDENGINE_MQH
#define ATG_GRIDENGINE_MQH

#include "Utilities.mqh"
#include "TradeManager.mqh"

//====================================================================
// GRID CONFIG
//====================================================================
struct SGridConfig
  {
   int               atrPeriod;         // e.g. 14
   double            atrMultiplier;     // base multiplier e.g. 1.5
   double            gridExpansion;     // expansion step e.g. 0.3 → 1.0, 1.3, 1.6, 1.9...
   int               maxOrders;         // max per side
   bool              reduceInRange;     // if regime=RANGE, require wider grid
   double            rangeGridMult;     // extra multiplier in range e.g. 1.5
  };

//====================================================================
// GRID ENGINE
//====================================================================
class CGridEngine
  {
private:
   CEventLogger     *m_log;
   string            m_symbol;
   ENUM_TIMEFRAMES   m_tf;
   SGridConfig       m_cfg;

   int               m_atrHandle;
   double            m_atr;
   double            m_baseDistance;    // ATR * multiplier
   double            m_lastGridDistance;

public:
                     CGridEngine(void)
                       : m_log(NULL),
                         m_symbol(_Symbol),
                         m_tf(PERIOD_CURRENT),
                         m_atrHandle(INVALID_HANDLE),
                         m_atr(0),
                         m_baseDistance(0),
                         m_lastGridDistance(0) {}

                    ~CGridEngine(void) { Release(); }

   void              Release(void)
     {
      if(m_atrHandle != INVALID_HANDLE)
        {
         IndicatorRelease(m_atrHandle);
         m_atrHandle = INVALID_HANDLE;
        }
     }

   bool              Init(const string symbol,
                          const ENUM_TIMEFRAMES tf,
                          const SGridConfig &cfg,
                          CEventLogger *logger)
     {
      Release();
      m_symbol = symbol;
      m_tf     = tf;
      m_cfg    = cfg;
      m_log    = logger;

      m_atrHandle = iATR(m_symbol, m_tf, m_cfg.atrPeriod);
      if(m_atrHandle == INVALID_HANDLE)
        {
         if(m_log != NULL)
            m_log.Error("GridEngine: failed to create ATR handle. Err=" + IntegerToString(GetLastError()));
         return(false);
        }
      return(true);
     }

   bool              Update(void)
     {
      double atrBuf[];
      ArraySetAsSeries(atrBuf, true);
      if(CopyBuffer(m_atrHandle, 0, 0, 3, atrBuf) < 3)
         return(false);

      m_atr = atrBuf[1]; // closed bar
      m_baseDistance = m_atr * m_cfg.atrMultiplier;
      return(true);
     }

   // Dynamic grid distance for next order index (1-based after existing count)
   // Grid1 = 1.0 * base, Grid2 = (1+exp)*base, Grid3 = (1+2*exp)*base ...
   double            DistanceForOrder(const int nextOrderIndex, const bool isRangeRegime) const
     {
      if(nextOrderIndex <= 1)
         return(0.0); // first order has no grid distance requirement

      int step = nextOrderIndex - 1; // 1 for 2nd order, 2 for 3rd...
      double factor = 1.0 + (step - 1) * m_cfg.gridExpansion;
      // step=1 → factor=1.0; step=2 → 1+exp; step=3 → 1+2*exp
      double dist = m_baseDistance * factor;

      if(m_cfg.reduceInRange && isRangeRegime)
         dist *= m_cfg.rangeGridMult;

      return(dist);
     }

   // Can open first order? (always true from grid perspective)
   bool              CanOpenFirst(void) const
     {
      return(m_cfg.maxOrders > 0);
     }

   // Can open next BUY grid leg?
   bool              CanOpenNextBuy(CTradeManager &tm, const bool isRangeRegime)
     {
      int count = tm.CountBuys();
      if(count <= 0)
         return(CanOpenFirst());
      if(count >= m_cfg.maxOrders)
        {
         if(m_log != NULL) m_log.Filter("GridEngine: MaxOrders BUY reached (" + IntegerToString(m_cfg.maxOrders) + ")");
         return(false);
        }

      double lastEntry = tm.GetLatestEntryPrice(POSITION_TYPE_BUY);
      if(lastEntry <= 0.0)
         return(false);

      int nextIdx = count + 1;
      double dist = DistanceForOrder(nextIdx, isRangeRegime);
      m_lastGridDistance = dist;

      double bid = CSymbolUtils::Bid(m_symbol);
      // Price must move DOWN from last entry by at least dist
      bool ok = (bid <= lastEntry - dist);
      if(!ok && m_log != NULL)
        {
         m_log.Filter(StringFormat(
            "GridEngine: BUY grid not ready. Bid=%s Last=%s NeedDist=%s",
            DoubleToString(bid, CSymbolUtils::Digits(m_symbol)),
            DoubleToString(lastEntry, CSymbolUtils::Digits(m_symbol)),
            DoubleToString(dist, CSymbolUtils::Digits(m_symbol))));
        }
      return(ok);
     }

   // Can open next SELL grid leg? (mirror)
   bool              CanOpenNextSell(CTradeManager &tm, const bool isRangeRegime)
     {
      int count = tm.CountSells();
      if(count <= 0)
         return(CanOpenFirst());
      if(count >= m_cfg.maxOrders)
        {
         if(m_log != NULL) m_log.Filter("GridEngine: MaxOrders SELL reached (" + IntegerToString(m_cfg.maxOrders) + ")");
         return(false);
        }

      double lastEntry = tm.GetLatestEntryPrice(POSITION_TYPE_SELL);
      if(lastEntry <= 0.0)
         return(false);

      int nextIdx = count + 1;
      double dist = DistanceForOrder(nextIdx, isRangeRegime);
      m_lastGridDistance = dist;

      double ask = CSymbolUtils::Ask(m_symbol);
      // Price must move UP from last entry by at least dist
      bool ok = (ask >= lastEntry + dist);
      if(!ok && m_log != NULL)
        {
         m_log.Filter(StringFormat(
            "GridEngine: SELL grid not ready. Ask=%s Last=%s NeedDist=%s",
            DoubleToString(ask, CSymbolUtils::Digits(m_symbol)),
            DoubleToString(lastEntry, CSymbolUtils::Digits(m_symbol)),
            DoubleToString(dist, CSymbolUtils::Digits(m_symbol))));
        }
      return(ok);
     }

   double            Atr(void)             const { return(m_atr); }
   double            BaseDistance(void)    const { return(m_baseDistance); }
   double            LastGridDistance(void) const { return(m_lastGridDistance); }
   int               MaxOrders(void)       const { return(m_cfg.maxOrders); }
  };

#endif // ATG_GRIDENGINE_MQH
//+------------------------------------------------------------------+
