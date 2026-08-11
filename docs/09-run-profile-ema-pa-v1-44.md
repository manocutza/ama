# Run Profile — EMA_PA_V_1-44 (XAUUSD.sc)

รอบแบคเทสตามคำขอเจ้าของโปรเจกต์

## สเปกล็อก

| รายการ | ค่า |
|--------|-----|
| Run ID | EMA_PA_V_1-44 |
| EA | `EMA_PA_V_1-44` (`.ex5` / `.mq5`) |
| Platform | MT5 |
| Broker | PU Prime |
| Symbol | `XAUUSD.sc` |
| Timeframes | **M30**, **H1** |
| Period | ย้อนหลัง 2 ปี (From–To ล็อกตอนรัน) |
| Deposit | **10000 เซนต์** (บัญชี cent) |
| Leverage | 1:500 (ค่าเริ่มต้นตามโบรก ถ้าต่างให้บันทึกในรายงาน) |
| Inputs | default ของ EA ยกเว้นถ้ามี `.set` แนบมา |

## หมายเหตุบัญชีเซนต์ใน Strategy Tester

MT5 Tester มักไม่รับ `Currency=USC` โดยตรง (ต้องการ conversion feed)

แนวทางที่ใช้ได้:

- `Currency=USD`
- `Deposit=100` (= 10,000 USC / เซนต์)
- รายงานผลเป็นหน่วยเซนต์โดยคูณเงินด้วย 100 เมื่อสรุปให้ผู้ใช้

หรือถ้า Tester รับ `USC` ได้จริงบนบัญชีนี้ ให้ใช้ `Deposit=10000` + `Currency=USC` แล้วบันทึกในรายงานว่าใช้แบบไหน

## ไฟล์ที่ต้องมีก่อนรัน

- [ ] `eas/mt5/EMA_PA_V_1-44.ex5` (หรือ `.mq5` + compile)
- [ ] (ถ้ามี) `sets/ema_pa_v1-44_*.set`
- [ ] ล็อกอิน PU Prime ที่ดึง `XAUUSD.sc` ได้
- [ ] ประวัติราคาครบช่วง 2 ปี

## ลำดับรัน

1. H1 (ตรวจว่า EA ทำงาน)
2. M30

แต่ละ TF เซฟรายงานลง `reports/h1/` และ `reports/m30/` แล้วสรุปใน `reports/summary-ema-pa-v1-44-2y.md`
