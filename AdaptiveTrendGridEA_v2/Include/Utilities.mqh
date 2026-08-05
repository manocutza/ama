//+------------------------------------------------------------------+
//| Utilities.mqh                                                     |
//| Adaptive Trend Grid EA v2.0 — Shared enums, logging, helpers      |
//+------------------------------------------------------------------+

#ifndef ATG_UTILITIES_MQH
#define ATG_UTILITIES_MQH

//====================================================================
// ENUMS
//====================================================================
enum ENUM_TRADE_MODE
  {
   TRADE_MODE_BUY_ONLY  = 0,  // BUY_ONLY
   TRADE_MODE_SELL_ONLY = 1,  // SELL_ONLY
   TRADE_MODE_BUY_SELL  = 2   // BUY_SELL
  };

enum ENUM_LOT_MODE
  {
   LOT_MODE_FIXED     = 0,  // Fixed Lot
   LOT_MODE_AUTO_RISK = 1   // Auto Risk %
  };

enum ENUM_TREND_DIR
  {
   TREND_NONE = 0,
   TREND_UP   = 1,
   TREND_DOWN = 2
  };

enum ENUM_SIGNAL_DIR
  {
   SIGNAL_NONE = 0,
   SIGNAL_BUY  = 1,
   SIGNAL_SELL = 2
  };

enum ENUM_MARKET_REGIME
  {
   REGIME_TREND          = 0,
   REGIME_RANGE          = 1,
   REGIME_HIGH_VOLATILITY = 2,
   REGIME_LOW_VOLATILITY  = 3
  };

enum ENUM_EA_STATUS
  {
   STATUS_READY          = 0,
   STATUS_WAIT_SIGNAL    = 1,
   STATUS_BLOCKED_SPREAD = 2,
   STATUS_BLOCKED_DD     = 3,
   STATUS_BLOCKED_RISK   = 4,
   STATUS_BLOCKED_TREND  = 5,
   STATUS_MAX_ORDERS     = 6,
   STATUS_COOLDOWN       = 7,
   STATUS_RECOVERY       = 8,
   STATUS_NO_TRADE       = 9
  };

//====================================================================
// EVENT LOGGER
//====================================================================
class CEventLogger
  {
private:
   bool m_enabled;

public:
                     CEventLogger(void): m_enabled(true) {}
   void              Enable(const bool on) { m_enabled = on; }

   void              Info(const string msg) const
     {
      if(!m_enabled) return;
      Print("[ATG][INFO] ", msg);
     }

   void              Warn(const string msg) const
     {
      if(!m_enabled) return;
      Print("[ATG][WARN] ", msg);
     }

   void              Error(const string msg) const
     {
      Print("[ATG][ERROR] ", msg);
     }

   void              Trade(const string msg) const
     {
      if(!m_enabled) return;
      Print("[ATG][TRADE] ", msg);
     }

   void              Filter(const string reason) const
     {
      if(!m_enabled) return;
      Print("[ATG][FILTER] ", reason);
     }
  };

//====================================================================
// NEW BAR DETECTOR (closed-bar only — no repaint / no look-ahead)
//====================================================================
class CNewBarDetector
  {
private:
   string            m_symbol;
   ENUM_TIMEFRAMES   m_tf;
   datetime          m_lastBarTime;

public:
                     CNewBarDetector(void)
                       : m_symbol(_Symbol), m_tf(PERIOD_CURRENT), m_lastBarTime(0) {}

   void              Init(const string symbol, const ENUM_TIMEFRAMES tf)
     {
      m_symbol      = symbol;
      m_tf          = tf;
      m_lastBarTime = 0;
     }

   bool              IsNewBar(void)
     {
      datetime cur = iTime(m_symbol, m_tf, 0);
      if(cur == 0)
         return(false);
      if(cur != m_lastBarTime)
        {
         m_lastBarTime = cur;
         return(true);
        }
      return(false);
     }

   datetime          LastBarTime(void) const { return(m_lastBarTime); }
  };

//====================================================================
// PRICE / LOT HELPERS
//====================================================================
class CSymbolUtils
  {
public:
   static double     Bid(const string symbol)
     {
      return(SymbolInfoDouble(symbol, SYMBOL_BID));
     }

   static double     Ask(const string symbol)
     {
      return(SymbolInfoDouble(symbol, SYMBOL_ASK));
     }

   // Spread in points (price / point)
   static double     SpreadPoints(const string symbol)
     {
      double ask = Ask(symbol);
      double bid = Bid(symbol);
      double point = SymbolInfoDouble(symbol, SYMBOL_POINT);
      if(point <= 0.0 || ask <= 0.0 || bid <= 0.0)
         return(999999.0);
      return((ask - bid) / point);
     }

   static int        Digits(const string symbol)
     {
      return((int)SymbolInfoInteger(symbol, SYMBOL_DIGITS));
     }

   static double     Point(const string symbol)
     {
      return(SymbolInfoDouble(symbol, SYMBOL_POINT));
     }

   static double     NormalizeLot(const string symbol, double lots)
     {
      double minLot  = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
      double maxLot  = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);
      double stepLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);
      if(stepLot <= 0.0)
         stepLot = 0.01;
      if(minLot  <= 0.0)
         minLot  = 0.01;

      lots = MathFloor(lots / stepLot + 1e-12) * stepLot;
      if(lots < minLot) lots = minLot;
      if(lots > maxLot) lots = maxLot;

      int lotDigits = 2;
      if(stepLot >= 1.0)        lotDigits = 0;
      else if(stepLot >= 0.1)   lotDigits = 1;
      else if(stepLot >= 0.01)  lotDigits = 2;
      else                      lotDigits = 3;

      return(NormalizeDouble(lots, lotDigits));
     }

   static double     NormalizePrice(const string symbol, const double price)
     {
      return(NormalizeDouble(price, Digits(symbol)));
     }

   // Account equity helpers (Cent + Standard safe — works on account currency)
   static double     Equity(void)
     {
      return(AccountInfoDouble(ACCOUNT_EQUITY));
     }

   static double     Balance(void)
     {
      return(AccountInfoDouble(ACCOUNT_BALANCE));
     }

   static string     StatusToString(const ENUM_EA_STATUS st)
     {
      switch(st)
        {
         case STATUS_READY:          return("READY");
         case STATUS_WAIT_SIGNAL:    return("WAIT_SIGNAL");
         case STATUS_BLOCKED_SPREAD: return("BLOCKED_SPREAD");
         case STATUS_BLOCKED_DD:     return("BLOCKED_DD");
         case STATUS_BLOCKED_RISK:   return("BLOCKED_RISK");
         case STATUS_BLOCKED_TREND:  return("BLOCKED_TREND");
         case STATUS_MAX_ORDERS:     return("MAX_ORDERS");
         case STATUS_COOLDOWN:       return("COOLDOWN");
         case STATUS_RECOVERY:       return("RECOVERY");
         case STATUS_NO_TRADE:       return("NO_TRADE");
         default:                    return("UNKNOWN");
        }
     }

   static string     TrendToString(const ENUM_TREND_DIR t)
     {
      switch(t)
        {
         case TREND_UP:   return("UP");
         case TREND_DOWN: return("DOWN");
         default:         return("FLAT");
        }
     }

   static string     SignalToString(const ENUM_SIGNAL_DIR s)
     {
      switch(s)
        {
         case SIGNAL_BUY:  return("BUY");
         case SIGNAL_SELL: return("SELL");
         default:          return("NONE");
        }
     }

   static string     RegimeToString(const ENUM_MARKET_REGIME r)
     {
      switch(r)
        {
         case REGIME_TREND:           return("TREND");
         case REGIME_RANGE:           return("RANGE");
         case REGIME_HIGH_VOLATILITY: return("HIGH_VOL");
         case REGIME_LOW_VOLATILITY:  return("LOW_VOL");
         default:                     return("UNKNOWN");
        }
     }
  };

#endif // ATG_UTILITIES_MQH
//+------------------------------------------------------------------+
