//+------------------------------------------------------------------+
//| TradeManager.mqh                                                  |
//| Adaptive Trend Grid EA v2.0 — Order open/close & position queries |
//+------------------------------------------------------------------+

#ifndef ATG_TRADEMANAGER_MQH
#define ATG_TRADEMANAGER_MQH

#include <Trade\Trade.mqh>
#include "Utilities.mqh"

//====================================================================
// TRADE MANAGER
//====================================================================
class CTradeManager
  {
private:
   CTrade            m_trade;
   CEventLogger     *m_log;
   string            m_symbol;
   ulong             m_magic;
   string            m_comment;
   int               m_slippage;
   ENUM_LOT_MODE     m_lotMode;
   double            m_fixedLot;
   double            m_riskPercent;

public:
                     CTradeManager(void)
                       : m_log(NULL),
                         m_symbol(_Symbol),
                         m_magic(0),
                         m_comment("ATG_v2"),
                         m_slippage(30),
                         m_lotMode(LOT_MODE_FIXED),
                         m_fixedLot(0.01),
                         m_riskPercent(1.0) {}

   bool              Init(const string symbol,
                          const ulong magic,
                          const string comment,
                          const int slippage,
                          const ENUM_LOT_MODE lotMode,
                          const double fixedLot,
                          const double riskPercent,
                          CEventLogger *logger)
     {
      m_symbol      = symbol;
      m_magic       = magic;
      m_comment     = comment;
      m_slippage    = slippage;
      m_lotMode     = lotMode;
      m_fixedLot    = fixedLot;
      m_riskPercent = riskPercent;
      m_log         = logger;

      m_trade.SetExpertMagicNumber(m_magic);
      m_trade.SetDeviationInPoints(m_slippage);
      m_trade.SetTypeFillingBySymbol(m_symbol);
      return(true);
     }

   ulong             Magic(void)  const { return(m_magic); }
   string            Symbol(void) const { return(m_symbol); }

   //------------------------------------------------------------------
   // Position counters
   //------------------------------------------------------------------
   int               CountPositions(const ENUM_POSITION_TYPE type) const
     {
      int count = 0;
      int total = PositionsTotal();
      for(int i = 0; i < total; i++)
        {
         ulong ticket = PositionGetTicket(i);
         if(ticket == 0) continue;
         if(!PositionSelectByTicket(ticket)) continue;
         if(PositionGetString(POSITION_SYMBOL) != m_symbol) continue;
         if((ulong)PositionGetInteger(POSITION_MAGIC) != m_magic) continue;
         if((ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE) != type) continue;
         count++;
        }
      return(count);
     }

   int               CountBuys(void)  const { return(CountPositions(POSITION_TYPE_BUY)); }
   int               CountSells(void) const { return(CountPositions(POSITION_TYPE_SELL)); }
   int               CountAll(void)   const { return(CountBuys() + CountSells()); }

   //------------------------------------------------------------------
   // Latest entry price for a side
   //------------------------------------------------------------------
   double            GetLatestEntryPrice(const ENUM_POSITION_TYPE type) const
     {
      double   latestPrice = 0.0;
      datetime latestTime  = 0;
      bool     found       = false;

      int total = PositionsTotal();
      for(int i = 0; i < total; i++)
        {
         ulong ticket = PositionGetTicket(i);
         if(ticket == 0) continue;
         if(!PositionSelectByTicket(ticket)) continue;
         if(PositionGetString(POSITION_SYMBOL) != m_symbol) continue;
         if((ulong)PositionGetInteger(POSITION_MAGIC) != m_magic) continue;
         if((ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE) != type) continue;

         datetime openTime = (datetime)PositionGetInteger(POSITION_TIME);
         if(!found || openTime > latestTime)
           {
            latestTime  = openTime;
            latestPrice = PositionGetDouble(POSITION_PRICE_OPEN);
            found       = true;
           }
        }
      return(latestPrice);
     }

   //------------------------------------------------------------------
   // Floating P/L helpers (profit + swap + commission)
   //------------------------------------------------------------------
   double            GetBasketProfit(const ENUM_POSITION_TYPE type) const
     {
      double profit = 0.0;
      int total = PositionsTotal();
      for(int i = 0; i < total; i++)
        {
         ulong ticket = PositionGetTicket(i);
         if(ticket == 0) continue;
         if(!PositionSelectByTicket(ticket)) continue;
         if(PositionGetString(POSITION_SYMBOL) != m_symbol) continue;
         if((ulong)PositionGetInteger(POSITION_MAGIC) != m_magic) continue;
         if((ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE) != type) continue;

         // PROFIT includes floating P/L; SWAP covers overnight — commission
         // is reflected via deal history; avoid POSITION_COMMISSION (removed in some builds)
         profit += PositionGetDouble(POSITION_PROFIT)
                 + PositionGetDouble(POSITION_SWAP);
        }
      return(profit);
     }

   double            GetTotalFloatingProfit(void) const
     {
      return(GetBasketProfit(POSITION_TYPE_BUY) + GetBasketProfit(POSITION_TYPE_SELL));
     }

   double            GetTotalFloatingLossAbs(void) const
     {
      double p = GetTotalFloatingProfit();
      return(p < 0.0 ? -p : 0.0);
     }

   //------------------------------------------------------------------
   // Lot calculation (Fixed or Risk% — no martingale)
   //------------------------------------------------------------------
   double            CalcLot(void) const
     {
      if(m_lotMode == LOT_MODE_FIXED)
         return(CSymbolUtils::NormalizeLot(m_symbol, m_fixedLot));

      // Auto Risk % — approximate using ATR-like stop distance fallback:
      // risk money / (tick_value * distance_in_ticks)
      // For grid EA without hard SL we size from equity * risk% / (ATR proxy via 100 points)
      double equity = CSymbolUtils::Equity();
      if(equity <= 0.0)
         return(CSymbolUtils::NormalizeLot(m_symbol, m_fixedLot));

      double riskMoney = equity * (m_riskPercent / 100.0);
      double tickSize  = SymbolInfoDouble(m_symbol, SYMBOL_TRADE_TICK_SIZE);
      double tickValue = SymbolInfoDouble(m_symbol, SYMBOL_TRADE_TICK_VALUE);
      double point     = SymbolInfoDouble(m_symbol, SYMBOL_POINT);
      if(tickSize <= 0.0 || tickValue <= 0.0 || point <= 0.0)
         return(CSymbolUtils::NormalizeLot(m_symbol, m_fixedLot));

      // Use ~100 points as reference risk distance for sizing (conservative)
      double refDistance = 100.0 * point;
      double ticks = refDistance / tickSize;
      if(ticks <= 0.0)
         return(CSymbolUtils::NormalizeLot(m_symbol, m_fixedLot));

      double lots = riskMoney / (ticks * tickValue);
      return(CSymbolUtils::NormalizeLot(m_symbol, lots));
     }

   //------------------------------------------------------------------
   // Open positions
   //------------------------------------------------------------------
   bool              OpenBuy(const int orderIndex)
     {
      double ask = CSymbolUtils::Ask(m_symbol);
      if(ask <= 0.0)
        {
         if(m_log != NULL) m_log.Error("Invalid Ask — cannot open Buy #" + IntegerToString(orderIndex));
         return(false);
        }

      double lots = CalcLot();
      string cmt  = StringFormat("%s BUY#%d", m_comment, orderIndex);

      if(!m_trade.Buy(lots, m_symbol, ask, 0.0, 0.0, cmt))
        {
         if(m_log != NULL)
            m_log.Error(StringFormat("Buy #%d failed. Retcode=%u Desc=%s",
                                     orderIndex, m_trade.ResultRetcode(),
                                     m_trade.ResultRetcodeDescription()));
         return(false);
        }

      if(m_log != NULL)
         m_log.Trade(StringFormat("Opened BUY #%d lots=%.2f price=%s ticket=%I64u",
                                  orderIndex, lots,
                                  DoubleToString(ask, CSymbolUtils::Digits(m_symbol)),
                                  m_trade.ResultOrder()));
      return(true);
     }

   bool              OpenSell(const int orderIndex)
     {
      double bid = CSymbolUtils::Bid(m_symbol);
      if(bid <= 0.0)
        {
         if(m_log != NULL) m_log.Error("Invalid Bid — cannot open Sell #" + IntegerToString(orderIndex));
         return(false);
        }

      double lots = CalcLot();
      string cmt  = StringFormat("%s SELL#%d", m_comment, orderIndex);

      if(!m_trade.Sell(lots, m_symbol, bid, 0.0, 0.0, cmt))
        {
         if(m_log != NULL)
            m_log.Error(StringFormat("Sell #%d failed. Retcode=%u Desc=%s",
                                     orderIndex, m_trade.ResultRetcode(),
                                     m_trade.ResultRetcodeDescription()));
         return(false);
        }

      if(m_log != NULL)
         m_log.Trade(StringFormat("Opened SELL #%d lots=%.2f price=%s ticket=%I64u",
                                  orderIndex, lots,
                                  DoubleToString(bid, CSymbolUtils::Digits(m_symbol)),
                                  m_trade.ResultOrder()));
      return(true);
     }

   //------------------------------------------------------------------
   // Close helpers
   //------------------------------------------------------------------
   bool              ClosePosition(const ulong ticket)
     {
      if(!m_trade.PositionClose(ticket))
        {
         if(m_log != NULL)
            m_log.Error(StringFormat("Close ticket #%I64u failed. Retcode=%u Desc=%s",
                                     ticket, m_trade.ResultRetcode(),
                                     m_trade.ResultRetcodeDescription()));
         return(false);
        }
      if(m_log != NULL)
         m_log.Trade(StringFormat("Closed ticket #%I64u", ticket));
      return(true);
     }

   int               CloseAllByType(const ENUM_POSITION_TYPE type)
     {
      int closed = 0;
      // Iterate backwards — closing changes index order
      for(int i = PositionsTotal() - 1; i >= 0; i--)
        {
         ulong ticket = PositionGetTicket(i);
         if(ticket == 0) continue;
         if(!PositionSelectByTicket(ticket)) continue;
         if(PositionGetString(POSITION_SYMBOL) != m_symbol) continue;
         if((ulong)PositionGetInteger(POSITION_MAGIC) != m_magic) continue;
         if((ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE) != type) continue;

         if(ClosePosition(ticket))
            closed++;
        }
      return(closed);
     }

   int               CloseAll(void)
     {
      return(CloseAllByType(POSITION_TYPE_BUY) + CloseAllByType(POSITION_TYPE_SELL));
     }
  };

#endif // ATG_TRADEMANAGER_MQH
//+------------------------------------------------------------------+
