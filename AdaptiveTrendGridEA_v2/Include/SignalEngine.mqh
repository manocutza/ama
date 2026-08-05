//+------------------------------------------------------------------+
//| SignalEngine.mqh                                                  |
//| Adaptive Trend Grid EA v2.0 — EMA Cross + mirror BUY/SELL logic   |
//+------------------------------------------------------------------+

#ifndef ATG_SIGNALENGINE_MQH
#define ATG_SIGNALENGINE_MQH

#include "Utilities.mqh"

//====================================================================
// SIGNAL CONFIG
//====================================================================
struct SSignalConfig
  {
   int               fastEmaPeriod;   // e.g. 13
   int               slowEmaPeriod;   // e.g. 33
   ENUM_MA_METHOD    maMethod;
   ENUM_APPLIED_PRICE appliedPrice;
  };

//====================================================================
// SIGNAL ENGINE
//====================================================================
class CSignalEngine
  {
private:
   CEventLogger     *m_log;
   string            m_symbol;
   ENUM_TIMEFRAMES   m_tf;
   SSignalConfig     m_cfg;

   int               m_fastHandle;
   int               m_slowHandle;

   double            m_fastCur;
   double            m_slowCur;
   bool              m_crossUp;
   bool              m_crossDown;
   ENUM_SIGNAL_DIR   m_signal;

public:
                     CSignalEngine(void)
                       : m_log(NULL),
                         m_symbol(_Symbol),
                         m_tf(PERIOD_CURRENT),
                         m_fastHandle(INVALID_HANDLE),
                         m_slowHandle(INVALID_HANDLE),
                         m_fastCur(0),
                         m_slowCur(0),
                         m_crossUp(false),
                         m_crossDown(false),
                         m_signal(SIGNAL_NONE) {}

                    ~CSignalEngine(void) { Release(); }

   void              Release(void)
     {
      if(m_fastHandle != INVALID_HANDLE) { IndicatorRelease(m_fastHandle); m_fastHandle = INVALID_HANDLE; }
      if(m_slowHandle != INVALID_HANDLE) { IndicatorRelease(m_slowHandle); m_slowHandle = INVALID_HANDLE; }
     }

   bool              Init(const string symbol,
                          const ENUM_TIMEFRAMES tf,
                          const SSignalConfig &cfg,
                          CEventLogger *logger)
     {
      Release();
      m_symbol = symbol;
      m_tf     = tf;
      m_cfg    = cfg;
      m_log    = logger;

      m_fastHandle = iMA(m_symbol, m_tf, m_cfg.fastEmaPeriod, 0, m_cfg.maMethod, m_cfg.appliedPrice);
      m_slowHandle = iMA(m_symbol, m_tf, m_cfg.slowEmaPeriod, 0, m_cfg.maMethod, m_cfg.appliedPrice);

      if(m_fastHandle == INVALID_HANDLE || m_slowHandle == INVALID_HANDLE)
        {
         if(m_log != NULL)
            m_log.Error("SignalEngine: failed to create MA handles. Err=" + IntegerToString(GetLastError()));
         return(false);
        }
      return(true);
     }

   // Evaluate on closed bars only (shift1 / shift2)
   bool              Update(void)
     {
      double fastBuf[], slowBuf[];
      ArraySetAsSeries(fastBuf, true);
      ArraySetAsSeries(slowBuf, true);

      if(CopyBuffer(m_fastHandle, 0, 0, 3, fastBuf) < 3) return(false);
      if(CopyBuffer(m_slowHandle, 0, 0, 3, slowBuf) < 3) return(false);

      double fast1 = fastBuf[1];
      double slow1 = slowBuf[1];
      double fast2 = fastBuf[2];
      double slow2 = slowBuf[2];

      m_fastCur = fast1;
      m_slowCur = slow1;

      // Cross Up: prev Fast<=Slow, last closed Fast>Slow
      m_crossUp   = (fast2 <= slow2 && fast1 > slow1);
      // Cross Down: prev Fast>=Slow, last closed Fast<Slow
      m_crossDown = (fast2 >= slow2 && fast1 < slow1);

      if(m_crossUp)
         m_signal = SIGNAL_BUY;
      else if(m_crossDown)
         m_signal = SIGNAL_SELL;
      else
         m_signal = SIGNAL_NONE;

      return(true);
     }

   bool              IsCrossUp(void)   const { return(m_crossUp); }
   bool              IsCrossDown(void) const { return(m_crossDown); }
   ENUM_SIGNAL_DIR   Signal(void)      const { return(m_signal); }
   double            FastEma(void)     const { return(m_fastCur); }
   double            SlowEma(void)     const { return(m_slowCur); }
  };

#endif // ATG_SIGNALENGINE_MQH
//+------------------------------------------------------------------+
