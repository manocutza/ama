# สถานะแบคเทส EMA50_PriceAction_EA_v1.46 — ยังรันไม่ได้

## คำขอ

| รายการ | ค่า |
|--------|-----|
| EA | EMA50_PriceAction_EA_v1.46 |
| Symbol | GOLD.c |
| TF | M30, H1 |
| Deposit | 10000 เซนต์ |
| Leverage | 1:2000 |
| Period | 2 ปี ย้อนหลัง |

## บล็อกเกอร์

1. **ไม่มีไฟล์ EA** — ใน repo มีแค่ `Rebalance_Final_V6.ex5` ไม่พบ `EMA50_PriceAction_EA_v1.46.ex5` / `.mq5`
2. **ไม่มีล็อกอินโบรกที่มี GOLD.c** — snapshot นี้มีแค่ประวัติ Default FX (EURUSD/GBPUSD/USDCHF/USDJPY) ไม่มีทองคำ

## สิ่งที่พร้อมแล้ว

- MT5 ภายใต้ Wine (`~/.mt5`) พร้อม `terminal64.exe` / `metatester64.exe`
- สคริปต์ `scripts/run_backtest.sh`
- โปรไฟล์รัน `docs/10-run-profile-ema50-pa-v146.md`
- โฟลเดอร์ `eas/mt5/`, `reports/m30/`, `reports/h1/`

## ขั้นถัดไปเมื่อได้ไฟล์ + secrets

1. วาง EA ที่ `eas/mt5/EMA50_PriceAction_EA_v1.46.ex5` แล้วคัดลอกไป `MQL5/Experts/`
2. ล็อกอินโบรกที่มี `GOLD.c` (ผ่าน secrets `BROKER_LOGIN` / `BROKER_PASSWORD` / `BROKER_SERVER`)
3. ดาวน์โหลดประวัติ 2 ปี
4. รัน H1 แล้ว M30 ตามโปรไฟล์
5. สรุปผลลง `reports/summary-ema50-pa-v146-2y.md`
