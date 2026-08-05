# R01 H1 Report — partial (smoke)

## Meta

| รายการ | ค่า |
|--------|-----|
| Run ID | R01-partial-H1 |
| EA | Rabbitturbo ultimate final.ex5 |
| Platform | MT5 |
| Broker account | PU Prime Live2 `27797644` |
| Symbol tested | `XAUUSD_DK` (custom; Dukascopy M1 import) |
| Requested symbol | `XAUUSD.sc` — **ไม่มีบนบัญชีนี้** มีแค่ `XAUUSD` และประวัติโบรกเกือบว่าง |
| Timeframe | H1 |
| From | 2024.08.05 |
| To | 2024.10.25 |
| Deposit | 10000 USD |
| Leverage | 1:500 |
| Account type | Standard |
| Lot mode requested | Percent 1% |
| Lot mode actual | **EA ไม่มี Risk%** — ใช้ default `CfgBaseLot=0.01`, `CfgLotScaleInput=1.5` |
| Model | 1 minute OHLC |
| Quality | 88% (จากรายงาน) |
| Bars / Ticks | 752 / 180393 |
| Artifact | `r01_h1_xauusd_dk_partial.htm` |

## Results (Fact)

| Metric | Value |
|--------|-------|
| Final balance | 9549.48 |
| Net profit | **-450.52** |
| Gross profit | 1815.83 |
| Gross loss | -2266.35 |
| Profit factor | 0.80 |
| Expected payoff | -5.36 |
| Total trades | 84 |
| Profit trades | 43 (51.19%) |
| Loss trades | 41 (48.81%) |
| Short won% | 40.43% |
| Long won% | 64.86% |
| Balance DD max | 1899.74 (**18.56%**) |
| Equity DD max | 651.57 (6.42%) |
| Largest win | 606.84 |
| Largest loss | -1821.30 |
| Recovery factor | -0.69 |
| Sharpe | -4.62 |

## Assumptions

- ใช้ประวัติ Dukascopy แปลงเป็น custom symbol เพราะ `XAUUSD` ของ PU Prime ดึงย้อนหลัง 2 ปีไม่ได้ในเทอร์มินัลนี้
- ช่วงทดสอบจริงแค่ ~2.5 เดือน ไม่ใช่ 2 ปีเต็ม
- ไม่ใช่ tick จริงของ PU Prime / ไม่ใช่ `XAUUSD.sc`

## Observations

- EA เป็นแนว **grid/martingale** (lot โต 0.01 → 0.02 → 0.04 → 0.08 … ถึง 1.28)
- มีอินพุตแค่ Starting lot + Lot multiplier ไม่มี Percent risk
- ช่วงนี้ผลติดลบ และ DD balance ~18.6%

## Conclusion

H1 ช่วง 2024.08.05–2024.10.25 ด้วย lot default = **ขาดทุน** และยังไม่ใช่แบคเทส 2 ปีตามสเปกเต็ม
