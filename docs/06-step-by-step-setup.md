# 06 — สร้าง repo ทีละขั้นตอน (สำหรับเจ้าของโปรเจกต์)

## ขั้น 1 — ล็อกเป้าหมายรอบแรก ✅

```text
Run ID: R01
EA: Rabbitturbo Ultimate Final
Platform: MT5
Broker: PU Prime
Symbol: XAUUSD.sc
TF: M15, M30, H1
Period: 2 years
MM: Percent 1%
Deposit: 10000
Inputs: EA default + Risk 1% (no .set)
```

## ขั้น 2 — ตั้งกฎเกณฑ์ / เงื่อนไข / ข้อห้าม ✅

ยืนยันแล้ว: ใช้ตาม `docs/01-rules.md` / `02-conditions.md` / `03-prohibitions.md` โดยไม่แก้

## ขั้น 3 — ใส่ของจำเป็นลงโฟลเดอร์

| ลำดับ | ของที่ต้องใส่ | สถานะ |
|------|----------------|--------|
| 3.1 | ไฟล์ EA → `eas/mt5/` | ✅ `Rabbitturbo ultimate final.ex5` |
| 3.2 | ไฟล์ `.set` | ไม่บังคับ — ใช้ `sets/r01-default-inputs.md` |
| 3.3 | โน้ตพารามิเตอร์ | ✅ มีแล้ว |
| 3.4 | Preflight | ✅ `reports/preflight_r01.md` |

ข้อ 3.1 ครบแล้ว — ขั้นถัดไปคือเติม leverage แล้วไปขั้น 5

## ขั้น 4 — เติมช่องว่างที่ยังขาด

| ข้อ | สถานะ |
|-----|--------|
| MT5 | ✅ |
| Risk 1% | ✅ |
| Symbol `XAUUSD.sc` | ✅ |
| Broker PU Prime | ✅ |
| Leverage / account type | ยังไม่ระบุ |
| From–To Exact 2 ปี | ล็อกตอนรัน |

## ขั้น 5 — รันแบคเทสตามโปรโตคอล

รอไฟล์ EA ก่อน แล้วทำตาม `docs/04-backtest-protocol.md`  
ลำดับแนะนำ: H1 → M30 → M15

## ขั้น 6 — สรุปผลและตัดสินใจ

1. กรอก `templates/report-template.md` ต่อ TF
2. สร้าง `reports/summary-r01-2y.md`
3. เลือก action: baseline / ปรับ Risk / ปรับ inputs

## ของที่ควรส่งก่อนไปขั้น 5

1. Leverage ของบัญชี PU Prime (เช่น 1:100 / 1:500)
2. ประเภทบัญชี (เช่น Standard / Raw / ECN)
3. (ถ้าดูได้) ชื่ออินพุต Risk ใน EA ว่าเรียกว่าอะไร
