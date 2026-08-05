//+------------------------------------------------------------------+
//| RecoveryManager.mqh                                               |
//| Adaptive Trend Grid EA v2.0 — Recovery Exit (BE + Recovery Profit)|
//+------------------------------------------------------------------+

#ifndef ATG_RECOVERYMANAGER_MQH
#define ATG_RECOVERYMANAGER_MQH

#include "Utilities.mqh"
#include "TradeManager.mqh"

//====================================================================
// RECOVERY CONFIG
//====================================================================
struct SRecoveryConfig
  {
   bool              useRecoveryExit;
   double            recoveryTpMoney;    // absolute $ above break-even e.g. 5.0
   double            recoveryTpPercent;  // % of equity above BE e.g. 0.3
   double            minDrawdownToArm;   // arm only after floating went below -X $ (0=always)
  };

//====================================================================
// RECOVERY MANAGER
//====================================================================
class CRecoveryManager
  {
private:
   CEventLogger     *m_log;
   SRecoveryConfig   m_cfg;
   bool              m_armedBuy;     // armed after BUY basket went underwater
   bool              m_armedSell;
   double            m_worstBuy;     // most negative BUY basket seen
   double            m_worstSell;

public:
                     CRecoveryManager(void)
                       : m_log(NULL),
                         m_armedBuy(false),
                         m_armedSell(false),
                         m_worstBuy(0),
                         m_worstSell(0) {}

   bool              Init(const SRecoveryConfig &cfg, CEventLogger *logger)
     {
      m_cfg = cfg;
      m_log = logger;
      m_armedBuy  = false;
      m_armedSell = false;
      m_worstBuy  = 0;
      m_worstSell = 0;
      return(true);
     }

   void              ResetBuy(void)  { m_armedBuy  = false; m_worstBuy  = 0; }
   void              ResetSell(void) { m_armedSell = false; m_worstSell = 0; }

   double            RecoveryTarget(void) const
     {
      double tgt = 0.0;
      if(m_cfg.recoveryTpMoney > 0.0)
         tgt = MathMax(tgt, m_cfg.recoveryTpMoney);
      if(m_cfg.recoveryTpPercent > 0.0)
        {
         double pctTgt = CSymbolUtils::Equity() * (m_cfg.recoveryTpPercent / 100.0);
         tgt = MathMax(tgt, pctTgt);
        }
      return(tgt);
     }

   // Track underwater state and close when recovered to BE + recovery profit
   bool              ProcessBuy(CTradeManager &tm)
     {
      if(!m_cfg.useRecoveryExit)
         return(false);

      int count = tm.CountBuys();
      if(count <= 0)
        {
         ResetBuy();
         return(false);
        }

      double profit = tm.GetBasketProfit(POSITION_TYPE_BUY);

      // Arm when underwater
      if(profit < 0.0)
        {
         if(profit < m_worstBuy)
            m_worstBuy = profit;
         if(m_cfg.minDrawdownToArm <= 0.0 || (-m_worstBuy) >= m_cfg.minDrawdownToArm)
            m_armedBuy = true;
         return(false);
        }

      if(!m_armedBuy)
         return(false);

      double tgt = RecoveryTarget();
      // Recovered to break-even + recovery profit
      if(profit >= tgt)
        {
         if(m_log != NULL)
            m_log.Trade(StringFormat(
               "Recovery EXIT BUY. Profit=%.2f Target=%.2f Worst=%.2f — closing all BUY",
               profit, tgt, m_worstBuy));
         tm.CloseAllByType(POSITION_TYPE_BUY);
         ResetBuy();
         return(true);
        }
      return(false);
     }

   bool              ProcessSell(CTradeManager &tm)
     {
      if(!m_cfg.useRecoveryExit)
         return(false);

      int count = tm.CountSells();
      if(count <= 0)
        {
         ResetSell();
         return(false);
        }

      double profit = tm.GetBasketProfit(POSITION_TYPE_SELL);

      if(profit < 0.0)
        {
         if(profit < m_worstSell)
            m_worstSell = profit;
         if(m_cfg.minDrawdownToArm <= 0.0 || (-m_worstSell) >= m_cfg.minDrawdownToArm)
            m_armedSell = true;
         return(false);
        }

      if(!m_armedSell)
         return(false);

      double tgt = RecoveryTarget();
      if(profit >= tgt)
        {
         if(m_log != NULL)
            m_log.Trade(StringFormat(
               "Recovery EXIT SELL. Profit=%.2f Target=%.2f Worst=%.2f — closing all SELL",
               profit, tgt, m_worstSell));
         tm.CloseAllByType(POSITION_TYPE_SELL);
         ResetSell();
         return(true);
        }
      return(false);
     }

   bool              Process(CTradeManager &tm)
     {
      bool a = ProcessBuy(tm);
      bool b = ProcessSell(tm);
      return(a || b);
     }

   bool              IsArmedBuy(void)  const { return(m_armedBuy); }
   bool              IsArmedSell(void) const { return(m_armedSell); }
   string            StatusText(void) const
     {
      if(m_armedBuy || m_armedSell)
         return("ARMED");
      return("IDLE");
     }
  };

#endif // ATG_RECOVERYMANAGER_MQH
//+------------------------------------------------------------------+
