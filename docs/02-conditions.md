# 02 — เงื่อนไขก่อนเริ่มแบคเทส (Conditions)

ต้องผ่านทุกข้อก่อนกด Start ใน Strategy Tester

## C1. ไฟล์ EA พร้อม

- [x] มีไฟล์ EA ใน `eas/mt5/Rabbitturbo ultimate final.ex5`
- [ ] ยืนยันว่าโหลดใน MT5 Strategy Tester ได้
- [x] ชื่อไฟล์ Exact: `Rabbitturbo ultimate final.ex5`

## C2. พารามิเตอร์ Percent พร้อม

- [x] ระบุ Risk % ชัดเจน: **1%**
- [ ] เปิดโหมด Percent / Risk percent ใน Inputs ของ EA
- [ ] Fixed lot ถูกปิด (ถ้ามีสวิตช์แยก)
- [x] ไม่มีไฟล์ `.set` — ใช้ `sets/r01-default-inputs.md` เป็นแหล่งความจริงของอินพุต
- [ ] (แนะนำ) หลังตั้งค่าครั้งแรกใน Tester ให้ Save เป็น `.set` เก็บใน `sets/`

## C3. สภาพบัญชีมาตรฐานรอบนี้

| รายการ | ค่ารอบ R01 |
|--------|------------|
| Broker | PU Prime |
| Symbol | `XAUUSD.sc` |
| Initial deposit | 10,000 |
| Currency | USD |
| Leverage | ระบุจริงจากบัญชี PU Prime ก่อนรัน |
| Account type | ระบุ (เช่น Standard / Raw / ECN) ก่อนรัน |

## C4. ช่วงเวลาและข้อมูลราคา

- [ ] ช่วงเทส = ย้อนหลัง 2 ปี (ระบุ From/To วันที่จริง)
- [ ] มีประวัติราคา `XAUUSD.sc` จาก PU Prime ครบทุก TF (M15 M30 H1)
- [ ] บันทึกคุณภาพข้อมูล (เช่น 90% / 99% modeling quality ถ้ามี)

## C5. สัญลักษณ์ตรงโบรก

- [x] ใช้ชื่อสัญลักษณ์จริง: `XAUUSD.sc` (PU Prime)
- [ ] รู้ contract size / digits / min lot / lot step
- [ ] รู้ค่าเฉลี่ย spread ช่วงที่เทส หรือใช้ค่าคงที่แล้วระบุในรายงาน

## C6. Preflight ผ่าน

- [x] กรอก `reports/preflight_r01.md` แล้ว (ส่วนที่รู้)
- [x] ไม่มีข้อแดงในข้อห้าม (`docs/03-prohibitions.md`)
- [ ] สถานะ preflight เปลี่ยนเป็น “พร้อมรัน” หลังมีไฟล์ EA
