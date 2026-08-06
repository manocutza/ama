# 05 — สิ่งจำเป็นที่ควรมี (Required Assets)

รายการขั้นต่ำก่อนเริ่มแบคเทสรอบ R01

## A. ไฟล์หลัก

| รายการ | สถานะ R01 | วางที่ |
|--------|-----------|--------|
| EA binary หรือ source (`.ex5` / `.mq5`) | ✅ `Rabbitturbo ultimate final.ex5` | `eas/mt5/` |
| ไฟล์ `.set` | ไม่บังคับรอบนี้ | ถ้าเซฟได้ → `sets/` |
| โน้ตอินพุตเมื่อไม่มี `.set` | มีแล้ว | `sets/r01-default-inputs.md` |
| Preflight ที่กรอกแล้ว | มีแล้ว (รอ EA) | `reports/preflight_r01.md` |
| Run profile | มีแล้ว | `docs/07-run-profile-r01.md` |

## B. ข้อมูลที่ล็อกแล้ว / ยังขาด

| รายการ | ค่า / สถานะ |
|--------|-------------|
| MT4 หรือ MT5 | **MT5** |
| สัญลักษณ์โบรกจริง | **`XAUUSD.sc`** |
| Broker | **PU Prime** |
| Risk % | **1%** |
| Leverage | **1:500** |
| Account type | **Standard** |
| Spread / commission | ยังไม่ระบุ |
| ช่วงวันที่ 2 ปี Exact | ล็อกตอนรัน |

## C. ข้อมูลราคา (ต้องมีอย่างน้อยแบบใดแบบหนึ่ง)

1. ประวัติจาก Strategy Tester ของ **PU Prime** สำหรับ `XAUUSD.sc`
2. หรือไฟล์ข้อมูลใน `data/xauusd/` พร้อมวิธีนำเข้า
3. หรือบัญชี demo PU Prime สำหรับดึงประวัติ

## D. สิ่งที่ควรมีเพิ่ม (แนะนำ)

- รูปภาพ equity curve แต่ละ TF
- บันทึกเวอร์ชัน EA / วันที่ได้ไฟล์มา
- ชื่ออินพุต Risk จริงใน EA (เพราะแต่ละตัวเรียกไม่เหมือนกัน)
- บันทึก account type + leverage ของ PU Prime

## E. สิ่งที่ไม่จำเป็นตอนนี้

- ไฟล์ `.set` จากผู้พัฒนา (รอบนี้ไม่มี ใช้ default ได้)
- ระบบ CI อัตโนมัติ
- Dashboard เว็บ
- Optimization หลายพันรอบ
- Live trading / VPS

ขั้นถัดไป: รันแบคเทสใน MT5 ตาม `docs/04-backtest-protocol.md` และ `docs/08-mt5-runbook-r01.md`
