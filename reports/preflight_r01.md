# Preflight Checklist — R01

คัดลอกจาก `templates/preflight-checklist.md` แล้วกรอกตามที่ยืนยันแล้ว

## 1) ตัวตนรอบทดสอบ

- EA name: Rabbitturbo Ultimate Final
- EA file name: `Rabbitturbo ultimate final.ex5`
- Platform: [x] MT5
- Symbol: `XAUUSD.sc`
- Broker: PU Prime
- Timeframes ที่จะเทส: [x] M15  [x] M30  [x] H1
- From: _(ล็อกตอนรัน — ย้อนหลัง 2 ปี)_
- To: _(ล็อกตอนรัน)_
- Deposit: 10000
- Lot mode: Percent
- Risk %: **1**
- Leverage: **1:500**
- Broker / account type: PU Prime / **Standard**

## 2) ไฟล์ใน repo

- [x] EA อยู่ใน `eas/mt5/Rabbitturbo ultimate final.ex5`
- [x] ไม่มี `.set` — ใช้ `sets/r01-default-inputs.md` แทน
- [x] อ่าน `docs/01-rules.md` แล้ว (ยอมรับตามนั้น)
- [x] อ่าน `docs/03-prohibitions.md` แล้ว (ยอมรับตามนั้น)

## 3) เงื่อนไขเทคนิค

- [ ] ประวัติราคาโหลดครบช่วง 2 ปี จาก PU Prime สำหรับ `XAUUSD.sc`
- [ ] Modeling / tick model ระบุแล้ว:
- [ ] Spread model ระบุแล้ว:
- [ ] Commission / swap ระบุแล้ว:

## 4) ข้อห้าม (ยืนยันว่าไม่ทำ)

- [x] ไม่มีตัวเลขสมมติ
- [x] ไม่เทียบผลคนละเงื่อนไข
- [x] ไม่ใส่รหัสผ่านโบรกใน repo

## 5) อนุมัติเริ่มรัน

- ผู้เตรียม: Forex Hunter2018
- วันที่: 2026-08-05
- สถานะ: [x] พร้อมตั้งค่าใน MT5  [ ] ยังไม่พร้อม
- เหตุผลที่ยังไม่จบรัน: ต้องเปิด MT5 Strategy Tester โหลดประวัติ `XAUUSD.sc` ช่วง 2 ปี แล้วกด Start
