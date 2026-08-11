# สถานะแบคเทส EMA_PA_V_1-44 — ยังรันไม่ได้

## คำขอ

| รายการ | ค่า |
|--------|-----|
| EA | EMA_PA_V_1-44 |
| Symbol | XAUUSD.sc |
| TF | M30, H1 |
| Deposit | 10000 เซนต์ |
| Period | 2 ปี ย้อนหลัง |

## บล็อกเกอร์

1. **ไม่มีไฟล์ EA** — ใน repo มีแค่ `Rebalance_Final_V6.ex5` ไม่พบ `EMA_PA_V_1-44.ex5` / `.mq5`
2. **ไม่มีล็อกอิน PU Prime** — snapshot นี้ยังไม่มีบัญชี/ประวัติ `XAUUSD.sc` ใน MT5

## สิ่งที่พร้อมแล้ว

- MT5 ภายใต้ Wine staging (`~/.mt5`)
- สคริปต์ `scripts/run_backtest.sh`
- โปรไฟล์รัน `docs/09-run-profile-ema-pa-v1-44.md`
- โฟลเดอร์ `reports/m30/`, `reports/h1/`

## ขั้นถัดไปเมื่อได้ไฟล์ + secrets

1. วาง EA ที่ `eas/mt5/EMA_PA_V_1-44.ex5`
2. ล็อกอิน PU Prime (ผ่าน GUI Save password หรือ secrets)
3. รัน H1 แล้ว M30 ช่วง 2 ปี
4. สรุปผลลง `reports/summary-ema-pa-v1-44-2y.md`
