//+------------------------------------------------------------------+
//| BasketManager.mqh                                                 |
//| Adaptive Trend Grid EA v2.0 — Basket TP ($ and %)                 |
//+------------------------------------------------------------------+

#ifndef ATG_BASKETMANAGER_MQH
#define ATG_BASKETMANAGER_MQH

#include "Utilities.mqh"
#include "TradeManager.mqh"

//====================================================================
// BASKET CONFIG
//====================================================================
struct SBasketConfig
  {
   bool              useBasketTpMoney;   // close when basket $ >= target
   double            basketTpMoney;      // e.g. 30.0
   bool              useBasketTpPercent; // close when basket % of equity >= target
   double            basketTpPercent;    // e.g. 0.5 (%)
   bool              useSmartExit;       // Sprint2+: require momentum/ATR soft conditions
  };

//====================================================================
// BASKET MANAGER
//====================================================================
class CBasketManager
  {
private:
   CEventLogger     *m_log;
   SBasketConfig     m_cfg;

public:
                     CBasketManager(void): m_log(NULL) {}

   bool              Init(const SBasketConfig &cfg, CEventLogger *logger)
     {
      m_cfg = cfg;
      m_log = logger;
      return(true);
     }

   // Target money for current account equity (percent-based)
   double            TargetFromPercent(void) const
     {
      if(!m_cfg.useBasketTpPercent || m_cfg.basketTpPercent <= 0.0)
         return(0.0);
      return(CSymbolUtils::Equity() * (m_cfg.basketTpPercent / 100.0));
     }

   bool              IsTargetHit(const double basketProfit) const
     {
      if(m_cfg.useBasketTpMoney && m_cfg.basketTpMoney > 0.0)
        {
         if(basketProfit >= m_cfg.basketTpMoney)
            return(true);
        }
      if(m_cfg.useBasketTpPercent && m_cfg.basketTpPercent > 0.0)
        {
         double tgt = TargetFromPercent();
         if(tgt > 0.0 && basketProfit >= tgt)
            return(true);
        }
      return(false);
     }

   // Evaluate & close BUY basket if TP hit
   // smartOk: when useSmartExit, caller passes momentum/ATR soft-exit flag (Sprint1: always true)
   bool              ProcessBuyBasket(CTradeManager &tm, const bool smartOk = true)
     {
      int count = tm.CountBuys();
      if(count <= 0)
         return(false);

      double profit = tm.GetBasketProfit(POSITION_TYPE_BUY);
      if(!IsTargetHit(profit))
         return(false);

      if(m_cfg.useSmartExit && !smartOk)
        {
         if(m_log != NULL)
            m_log.Info(StringFormat("Basket BUY TP reached (%.2f) but smart exit not ready — hold", profit));
         return(false);
        }

      if(m_log != NULL)
         m_log.Trade(StringFormat("Basket TP BUY hit. Profit=%.2f — closing all BUY", profit));
      tm.CloseAllByType(POSITION_TYPE_BUY);
      return(true);
     }

   bool              ProcessSellBasket(CTradeManager &tm, const bool smartOk = true)
     {
      int count = tm.CountSells();
      if(count <= 0)
         return(false);

      double profit = tm.GetBasketProfit(POSITION_TYPE_SELL);
      if(!IsTargetHit(profit))
         return(false);

      if(m_cfg.useSmartExit && !smartOk)
        {
         if(m_log != NULL)
            m_log.Info(StringFormat("Basket SELL TP reached (%.2f) but smart exit not ready — hold", profit));
         return(false);
        }

      if(m_log != NULL)
         m_log.Trade(StringFormat("Basket TP SELL hit. Profit=%.2f — closing all SELL", profit));
      tm.CloseAllByType(POSITION_TYPE_SELL);
      return(true);
     }

   // Process both sides
   bool              Process(CTradeManager &tm, const bool smartOk = true)
     {
      bool a = ProcessBuyBasket(tm, smartOk);
      bool b = ProcessSellBasket(tm, smartOk);
      return(a || b);
     }
  };

#endif // ATG_BASKETMANAGER_MQH
//+------------------------------------------------------------------+
