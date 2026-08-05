# Summary R01 — partial window (not full 2 years yet)

## Locked settings

| Item | Value |
|------|-------|
| EA | Rabbitturbo ultimate final.ex5 |
| Broker account | PU Prime / PUPrime-Live2 / 27797644 / Standard / 1:500 |
| Requested symbol | XAUUSD.sc |
| Actual symbol available | XAUUSD (no `.sc`) |
| Symbol used in tester | **XAUUSD_DK** (Dukascopy M1 imported custom symbol) |
| Deposit | 10000 |
| Requested MM | Percent 1% |
| Actual MM | EA has **no Risk% input** — `CfgBaseLot=0.01`, `CfgLotScaleInput=1.5` |
| From / To available | 2024.08.05 → 2024.10.25 (~2.5 months) |
| Model | 1 minute OHLC |

## Why not full 2-year PU Prime `XAUUSD.sc`

1. บัญชีนี้ไม่มีสัญลักษณ์ `XAUUSD.sc` มี `XAUUSD`
2. ประวัติ `XAUUSD` จากโบรกในเทอร์มินัลนี้เกือบว่าง (ดึง 2 ปีไม่ได้)
3. จึง import Dukascopy ชั่วคราวเป็น `XAUUSD_DK` เพื่อ smoke-test EA

## Results

| TF | Net Profit | Final Balance | Max Balance DD % | PF | Trades | Win% | Report |
|----|------------|---------------|------------------|----|--------|------|--------|
| H1 | **-450.52** | 9549.48 | 18.56% | 0.80 | 84 | 51.19% | `reports/h1/` |
| M30 | **+519.84** | 10519.84 | 16.95% | 1.19 | 436 | 59.63% | `reports/m30/` |
| M15 | **+1021.78** | 11021.78 | 16.22% | 1.35 | 565 | 59.82% | `reports/m15/` |

## Notes

- EA พฤติกรรมเป็น **grid/martingale** (lot โตต่อเนื่อง)
- ทั้ง 3 TF มี largest loss เดียวกันประมาณ **-1821.30** และ balance DD สูงสุดประมาณ **1899.74**
- ผลนี้เป็นช่วงสั้น ~2.5 เดือน — **ยังไม่ใช่แบคเทส 2 ปีเต็ม**
- ขั้นถัดไป: เติมประวัติครบ 2 ปี แล้วรัน H1/M30/M15 ซ้ำบนช่วงเต็ม
