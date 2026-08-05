# Preflight Checklist — ก่อนเริ่มแบคเทส

คัดลอกไฟล์นี้ไปเก็บใน `reports/` แล้วเปลี่ยนชื่อ เช่น  
`preflight_rabbitturbo_xau_2026-08-05.md`

## 1) ตัวตนรอบทดสอบ

- EA name:
- EA file name:
- Platform: [ ] MT4  [ ] MT5
- Symbol:
- Timeframes ที่จะเทส: [ ] M15  [ ] M30  [ ] H1
- From:
- To:
- Deposit: 10000
- Lot mode: Percent
- Risk %:
- Leverage:
- Broker / account type:

## 2) ไฟล์ใน repo

- [ ] EA อยู่ใน `eas/mt4/` หรือ `eas/mt5/`
- [ ] `.set` อยู่ใน `sets/`
- [ ] อ่าน `docs/01-rules.md` แล้ว
- [ ] อ่าน `docs/03-prohibitions.md` แล้ว

## 3) เงื่อนไขเทคนิค

- [ ] ประวัติราคาโหลดครบช่วง 2 ปี
- [ ] Modeling / tick model ระบุแล้ว:
- [ ] Spread model ระบุแล้ว:
- [ ] Commission / swap ระบุแล้ว:

## 4) ข้อห้าม (ยืนยันว่าไม่ทำ)

- [ ] ไม่มีตัวเลขสมมติ
- [ ] ไม่เทียบผลคนละเงื่อนไข
- [ ] ไม่ใส่รหัสผ่านโบรกใน repo

## 5) อนุมัติเริ่มรัน

- ผู้เตรียม:
- วันที่:
- สถานะ: [ ] พร้อมรัน  [ ] ยังไม่พร้อม — เหตุผล:
