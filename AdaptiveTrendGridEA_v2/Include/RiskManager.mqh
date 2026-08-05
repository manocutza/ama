//+------------------------------------------------------------------+
//| RiskManager.mqh                                                   |
//| Adaptive Trend Grid EA v2.0 — Spread / DD / Daily / Equity / CD   |
//+------------------------------------------------------------------+

#ifndef ATG_RISKMANAGER_MQH
#define ATG_RISKMANAGER_MQH

#include "Utilities.mqh"
#include "TradeManager.mqh"

//====================================================================
// RISK CONFIG
//====================================================================
struct SRiskConfig
  {
   double            maxSpreadPoints;     // e.g. 25
   double            maxFloatingDdPercent;// e.g. 15.0
   double            maxDailyLossPercent; // e.g. 3.0
   double            equityStopPercent;   // e.g. 20.0 (from day-start equity)
   int               cooldownMinutes;     // after equity/daily stop
   bool              useSessionFilter;     // stub for Sprint3
   int               sessionStartHour;    // server hour
   int               sessionEndHour;
  };

//====================================================================
// RISK MANAGER
//====================================================================
class CRiskManager
  {
private:
   CEventLogger     *m_log;
   string            m_symbol;
   SRiskConfig       m_cfg;

   double            m_dayStartEquity;
   int               m_dayStamp;          // yyyymmdd
   datetime          m_cooldownUntil;
   bool              m_tradingHalted;
   ENUM_EA_STATUS    m_lastBlock;

public:
                     CRiskManager(void)
                       : m_log(NULL),
                         m_symbol(_Symbol),
                         m_dayStartEquity(0),
                         m_dayStamp(0),
                         m_cooldownUntil(0),
                         m_tradingHalted(false),
                         m_lastBlock(STATUS_READY) {}

   bool              Init(const string symbol,
                          const SRiskConfig &cfg,
                          CEventLogger *logger)
     {
      m_symbol = symbol;
      m_cfg    = cfg;
      m_log    = logger;
      m_tradingHalted = false;
      m_cooldownUntil = 0;
      ResetDayIfNeeded();
      return(true);
     }

   void              ResetDayIfNeeded(void)
     {
      MqlDateTime dt;
      TimeToStruct(TimeCurrent(), dt);
      int stamp = dt.year * 10000 + dt.mon * 100 + dt.day;
      if(stamp != m_dayStamp)
        {
         m_dayStamp       = stamp;
         m_dayStartEquity = CSymbolUtils::Equity();
         m_tradingHalted  = false;
         if(m_log != NULL)
            m_log.Info(StringFormat("RiskManager: new day — start equity=%.2f", m_dayStartEquity));
        }
     }

   ENUM_EA_STATUS    LastBlock(void) const { return(m_lastBlock); }

   //------------------------------------------------------------------
   // Individual checks (order: Spread → Session → Floating DD → Daily → Equity)
   //------------------------------------------------------------------
   bool              CheckSpread(void)
     {
      double spr = CSymbolUtils::SpreadPoints(m_symbol);
      if(m_cfg.maxSpreadPoints > 0.0 && spr > m_cfg.maxSpreadPoints)
        {
         m_lastBlock = STATUS_BLOCKED_SPREAD;
         if(m_log != NULL)
            m_log.Filter(StringFormat("Risk: spread %.1f > max %.1f", spr, m_cfg.maxSpreadPoints));
         return(false);
        }
      return(true);
     }

   bool              CheckSession(void)
     {
      if(!m_cfg.useSessionFilter)
         return(true);

      MqlDateTime dt;
      TimeToStruct(TimeCurrent(), dt);
      int h = dt.hour;

      bool inSession;
      if(m_cfg.sessionStartHour <= m_cfg.sessionEndHour)
         inSession = (h >= m_cfg.sessionStartHour && h < m_cfg.sessionEndHour);
      else
         // wraps midnight
         inSession = (h >= m_cfg.sessionStartHour || h < m_cfg.sessionEndHour);

      if(!inSession)
        {
         m_lastBlock = STATUS_NO_TRADE;
         if(m_log != NULL) m_log.Filter("Risk: outside trading session");
         return(false);
        }
      return(true);
     }

   bool              CheckFloatingDd(CTradeManager &tm)
     {
      if(m_cfg.maxFloatingDdPercent <= 0.0)
         return(true);

      double equity = CSymbolUtils::Equity();
      if(equity <= 0.0)
         return(true);

      double floating = tm.GetTotalFloatingProfit();
      if(floating >= 0.0)
         return(true);

      double ddPct = (-floating / equity) * 100.0;
      if(ddPct >= m_cfg.maxFloatingDdPercent)
        {
         m_lastBlock = STATUS_BLOCKED_DD;
         if(m_log != NULL)
            m_log.Filter(StringFormat("Risk: Floating DD %.2f%% >= max %.2f%%",
                                      ddPct, m_cfg.maxFloatingDdPercent));
         return(false);
        }
      return(true);
     }

   bool              CheckDailyLoss(void)
     {
      ResetDayIfNeeded();
      if(m_cfg.maxDailyLossPercent <= 0.0 || m_dayStartEquity <= 0.0)
         return(true);

      double equity = CSymbolUtils::Equity();
      double lossPct = ((m_dayStartEquity - equity) / m_dayStartEquity) * 100.0;
      if(lossPct >= m_cfg.maxDailyLossPercent)
        {
         m_lastBlock = STATUS_BLOCKED_RISK;
         HaltTrading("Daily loss limit hit");
         return(false);
        }
      return(true);
     }

   bool              CheckEquityStop(void)
     {
      ResetDayIfNeeded();
      if(m_cfg.equityStopPercent <= 0.0 || m_dayStartEquity <= 0.0)
         return(true);

      double equity = CSymbolUtils::Equity();
      double dropPct = ((m_dayStartEquity - equity) / m_dayStartEquity) * 100.0;
      if(dropPct >= m_cfg.equityStopPercent)
        {
         m_lastBlock = STATUS_BLOCKED_RISK;
         HaltTrading("Equity stop hit");
         return(false);
        }
      return(true);
     }

   bool              CheckCooldown(void)
     {
      if(m_tradingHalted)
        {
         if(TimeCurrent() < m_cooldownUntil)
           {
            m_lastBlock = STATUS_COOLDOWN;
            return(false);
           }
         // cooldown expired
         m_tradingHalted = false;
         if(m_log != NULL) m_log.Info("RiskManager: cooldown expired — trading resumed");
        }
      return(true);
     }

   void              HaltTrading(const string reason)
     {
      m_tradingHalted = true;
      m_cooldownUntil = TimeCurrent() + (datetime)(m_cfg.cooldownMinutes * 60);
      if(m_log != NULL)
         m_log.Warn(StringFormat("Risk HALT: %s — cooldown %d min", reason, m_cfg.cooldownMinutes));
     }

   // Full gate for opening new orders
   bool              AllowNewOrder(CTradeManager &tm)
     {
      ResetDayIfNeeded();

      if(!CheckCooldown())     return(false);
      if(!CheckSpread())       return(false);
      if(!CheckSession())      return(false);
      if(!CheckFloatingDd(tm)) return(false);
      if(!CheckDailyLoss())    return(false);
      if(!CheckEquityStop())   return(false);

      m_lastBlock = STATUS_READY;
      return(true);
     }

   // Soft check used every tick for protective exits (does not open)
   // Returns true if equity/daily stop requires closing everything
   bool              ShouldForceCloseAll(void)
     {
      ResetDayIfNeeded();
      if(m_cfg.equityStopPercent <= 0.0 || m_dayStartEquity <= 0.0)
         return(false);

      double equity = CSymbolUtils::Equity();
      double dropPct = ((m_dayStartEquity - equity) / m_dayStartEquity) * 100.0;
      if(dropPct >= m_cfg.equityStopPercent)
        {
         if(m_log != NULL)
            m_log.Warn(StringFormat("Risk: Equity Stop force-close. Drop=%.2f%%", dropPct));
         HaltTrading("Equity stop force-close");
         return(true);
        }
      return(false);
     }

   double            DayStartEquity(void) const { return(m_dayStartEquity); }

   double            FloatingDdPercent(CTradeManager &tm) const
     {
      double equity = CSymbolUtils::Equity();
      if(equity <= 0.0) return(0.0);
      double floating = tm.GetTotalFloatingProfit();
      if(floating >= 0.0) return(0.0);
      return((-floating / equity) * 100.0);
     }
  };

#endif // ATG_RISKMANAGER_MQH
//+------------------------------------------------------------------+
