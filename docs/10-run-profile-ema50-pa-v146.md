# Run Profile — EMA50_PriceAction_EA_v1.46 (GOLD.c)

รอบแบคเทสตามคำขอเจ้าของโปรเจกต์

## สเปกล็อก

| รายการ | ค่า |
|--------|-----|
| Run ID | EMA50_PA_v1.46 |
| EA | `EMA50_PriceAction_EA_v1.46` (`.ex5` / `.mq5`) |
| Platform | MT5 |
| Broker | โบรกที่มีสัญลักษณ์ `GOLD.c` (ระบุชื่อโบรกตอนล็อกอิน) |
| Symbol | `GOLD.c` |
| Timeframes | **M30**, **H1** |
| Period | ย้อนหลัง 2 ปี (From–To ล็อกตอนรัน) |
| Deposit | **10000 เซนต์** (บัญชี cent) |
| Leverage | **1:2000** |
| Inputs | default ของ EA ยกเว้นถ้ามี `.set` แนบมา |

## หมายเหตุบัญชีเซนต์ใน Strategy Tester

MT5 Tester มักไม่รับ `Currency=USC` โดยตรง (ต้องการ conversion feed)

แนวทางที่ใช้ได้:

- `Currency=USD`
- `Deposit=100` (= 10,000 USC / เซนต์)
- รายงานผลเป็นหน่วยเซนต์โดยคูณเงินด้วย 100 เมื่อสรุปให้ผู้ใช้

หรือถ้า Tester รับ `USC` ได้จริงบนบัญชีนี้ ให้ใช้ `Deposit=10000` + `Currency=USC` แล้วบันทึกในรายงานว่าใช้แบบไหน

ถ้าต้องการลอง `Deposit=10000` + `Currency=USD` โดยตรง (ตีความว่า 10,000 หน่วยบัญชี) ให้บันทึกในรายงานว่าใช้แบบไหน และอย่าเทียบกับรอบที่ map เป็นเซนต์โดยไม่แปลงหน่วย

## ไฟล์ที่ต้องมีก่อนรัน

- [ ] `eas/mt5/EMA50_PriceAction_EA_v1.46.ex5` (หรือ `.mq5` + compile)
- [ ] (ถ้ามี) `sets/ema50_pa_v146_*.set`
- [ ] ล็อกอินโบรกที่มี `GOLD.c`
- [ ] ประวัติราคาครบช่วง 2 ปี (M30 / H1)

## ลำดับรัน

1. H1 (ตรวจว่า EA ทำงาน)
2. M30

แต่ละ TF เซฟรายงานลง `reports/h1/` และ `reports/m30/` แล้วสรุปใน `reports/summary-ema50-pa-v146-2y.md`

## คำสั่งที่เตรียมไว้ (เมื่อได้ EA + ประวัติแล้ว)

```bash
export WINEPREFIX="$HOME/.mt5" DISPLAY=:99
export EXPERT=EMA50_PriceAction_EA_v1.46.ex5
export SYMBOL=GOLD.c
export DEPOSIT=100
export CURRENCY=USD
export LEVERAGE=2000
# From/To = วันนี้ย้อนหลัง ~2 ปี
./scripts/run_backtest.sh 16385 2024.08.12 2026.08.12 ema50_v146_h1
./scripts/run_backtest.sh 30     2024.08.12 2026.08.12 ema50_v146_m30
```
