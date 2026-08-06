# R01 — Default Inputs (ไม่มีไฟล์ .set)

## สถานะ

- ไม่มีไฟล์ `.set` จากผู้พัฒนา
- รอบ R01 ใช้ **ค่าเริ่มต้นของ EA** + **Risk 1%**

## ค่าที่ล็อกแล้ว

| Parameter | Value | หมายเหตุ |
|-----------|-------|----------|
| Lot / MM mode | Percent | ต้องเปิดใน Inputs ของ EA |
| Risk % | 1 | ค่าเดียวที่บังคับแก้จาก default |
| Symbol | XAUUSD.sc | PU Prime |
| Platform | MT5 | |
| Leverage | 1:500 | ตั้งใน Tester / บัญชี |
| Account type | Standard | PU Prime |
| อินพุตอื่นทั้งหมด | EA default | ห้ามสุ่มแก้ตอนเทียบ M15/M30/H1 |

## สิ่งที่ห้ามแก้ตอนเทียบ TF

- Risk %
- ทุน 10,000
- ช่วงวันที่
- โมเดลเทส
- อินพุตกลยุทธ์อื่นนอกจากที่ระบุข้างบน

## หลังตั้งค่าใน MT5 ครั้งแรก

ให้ Save เป็น `.set` แล้ววางไว้ที่:

`sets/r01_rabbitturbo_xauusd-sc_risk1.set`

แล้วอัปเดตตารางด้านล่าง:

| รายการ | ค่า |
|--------|-----|
| Saved set file | (ยังไม่มี) |
| วันที่เซฟ | |
| ชื่ออินพุต Risk ใน EA | |
