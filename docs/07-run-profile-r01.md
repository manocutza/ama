# 07 — Run Profile R01 (ล็อกแล้ว)

รอบทดสอบแรกที่เจ้าของโปรเจกต์ยืนยันแล้ว

## สเปกล็อก

| รายการ | ค่า |
|--------|-----|
| Run ID | R01 |
| EA | Rabbitturbo Ultimate Final |
| Platform | MT5 |
| Broker | PU Prime |
| Symbol | `XAUUSD.sc` |
| Timeframes | M15, M30, H1 |
| Period | ย้อนหลัง 2 ปี (From–To ระบุวันจริงตอนรัน) |
| Deposit | 10,000 USD |
| Lot mode | Percent |
| Risk | **1%** |
| Leverage | **1:500** |
| Account type | **Standard** |
| Inputs file | **ไม่มี `.set`** → ใช้ค่าเริ่มต้นของ EA + ตั้ง Risk = 1% ด้วยมือ |
| Rules | ใช้ตาม `docs/01-03` โดยไม่แก้ |

## วิธีตั้งค่าเมื่อไม่มี `.set`

1. ลาก EA ใส่ Strategy Tester (MT5)
2. เปิด Inputs
3. คงค่า default ของ EA ทุกตัว ยกเว้น:
   - โหมดเงินทุน = Percent / Risk percent (ชื่อตามที่ EA เรียก)
   - ค่า Risk = `1`
4. บันทึก Inputs จาก Tester เป็นไฟล์ `.set` หลังตั้งเสร็จ (แนะนำ)  
   ชื่อแนะนำ: `sets/r01_rabbitturbo_xauusd-sc_risk1.set`  
   เพื่อให้รันซ้ำได้ตรงกันทุก TF

## ไฟล์ EA

- Path: `eas/mt5/Rabbitturbo ultimate final.ex5`
- Size: ~84 KB

## ยังขาดก่อนกด Start

- [ ] From–To วันที่จริงของช่วง 2 ปี (ล็อกตอนเปิด Tester)
- [ ] โหลดประวัติ `XAUUSD.sc` จาก PU Prime ครบช่วง
- [ ] ยืนยันชื่ออินพุต Risk ใน EA (เพราะแต่ละ EA เรียกไม่เหมือนกัน)
