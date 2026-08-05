# 02 — เงื่อนไขก่อนเริ่มแบคเทส (Conditions)

ต้องผ่านทุกข้อก่อนกด Start ใน Strategy Tester

## C1. ไฟล์ EA พร้อม

- [ ] มีไฟล์ EA ใน `eas/mt4/` หรือ `eas/mt5/`
- [ ] รู้ว่า compile แล้วใช้ได้บนแพลตฟอร์มเป้าหมาย
- [ ] รู้ชื่อ Exact ของ EA ใน Navigator

## C2. พารามิเตอร์ Percent พร้อม

- [ ] ระบุ Risk % ชัดเจน (เช่น 1.0%)
- [ ] ใน `.set` เปิดโหมด Percent / Auto lot ตามที่ EA รองรับ
- [ ] Fixed lot ถูกปิด (ถ้ามีสวิตช์แยก)

## C3. สภาพบัญชีมาตรฐานรอบนี้

| รายการ | ค่าดีฟอลต์รอบแรก |
|--------|------------------|
| Initial deposit | 10,000 |
| Currency | USD |
| Leverage | ระบุจริงจากโบรก (แนะนำบันทึก เช่น 1:100 / 1:500) |
| Account type | ระบุ (Standard / Raw / ECN) |

## C4. ช่วงเวลาและข้อมูลราคา

- [ ] ช่วงเทส = ย้อนหลัง 2 ปี (ระบุ From/To วันที่จริง)
- [ ] มีประวัติราคาครบทุก TF ที่จะเทส (M15 M30 H1)
- [ ] บันทึกคุณภาพข้อมูล (เช่น 90% / 99% modeling quality ถ้ามี)

## C5. สัญลักษณ์ตรงโบรก

- [ ] ใช้ชื่อสัญลักษณ์จริงของโบรก (XAUUSD / XAUUSDm / GOLD ฯลฯ)
- [ ] รู้ contract size / digits / min lot / lot step
- [ ] รู้ค่าเฉลี่ย spread ช่วงที่เทส หรือใช้ค่าคงที่แล้วระบุในรายงาน

## C6. Preflight ผ่าน

- [ ] กรอก `templates/preflight-checklist.md` ครบ
- [ ] ไม่มีข้อแดงในข้อห้าม (`docs/03-prohibitions.md`)
