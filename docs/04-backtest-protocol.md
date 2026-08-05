# 04 — โปรโตคอลแบคเทสมาตรฐาน

ใช้ลำดับนี้ทุกครั้ง เพื่อให้ผลเทียบกันได้  
รอบปัจจุบัน: **R01** — ดู `docs/07-run-profile-r01.md`

## ขั้นที่ 1 — ล็อกสเปกรอบทดสอบ

คัดลอกบล็อกนี้ไปใส่รายงาน:

```text
Run ID: R01
EA: Rabbitturbo Ultimate Final
File:
Platform: MT5
Broker: PU Prime
Symbol: XAUUSD.sc
TF: M15 | M30 | H1
From:
To:
Deposit: 10000 USD
Lot mode: Percent
Risk %: 1
Leverage: 1:500
Account type: Standard
Spread model:
Commission:
Swap: yes/no
Model:
Set file: none (EA default + Risk 1%) | or saved sets/r01_*.set
```

## ขั้นที่ 2 — เตรียมไฟล์ / อินพุต

1. วาง EA ใน `eas/mt5/`
2. ตั้ง Inputs ตาม `sets/r01-default-inputs.md`
   - ไม่มี `.set` ก็ได้ในรอบแรก
   - แก้เฉพาะ Risk = 1% / โหมด Percent
   - อินพุตอื่นคง default
3. (แนะนำ) Save Inputs จาก MT5 Tester เป็น  
   `sets/r01_rabbitturbo_xauusd-sc_risk1.set`

## ขั้นที่ 3 — รันทีละ timeframe

ลำดับแนะนำ:

1. H1 (รันเร็ว ตรวจว่า EA ทำงาน)
2. M30
3. M15

แต่ละ TF:

1. โหลดอินพุตชุดเดียวกัน (`.set` ที่เซฟไว้ หรือตั้งมือให้ตรง R01)
2. Symbol = `XAUUSD.sc`
3. ตั้ง From–To เดียวกัน
4. กด Start
5. เซฟรายงาน HTML/XML ลง `reports/<tf>/`
6. กรอก `templates/report-template.md`

## ขั้นที่ 4 — สรุปข้าม TF

สร้างไฟล์สรุปรวม เช่น `reports/summary-r01-2y.md` เปรียบเทียบ:

| TF | Net Profit | Max DD % | PF | Trades | Win% | หมายเหตุ |
|----|------------|----------|----|--------|------|----------|
| H1 | | | | | | |
| M30 | | | | | | |
| M15 | | | | | | |

## ขั้นที่ 5 — ตัดสินใจขั้นถัดไป

เลือกได้เพียงอย่างใดอย่างหนึ่งต่อรอบ:

- ยอมรับชุดนี้เป็น baseline (R01)
- ปรับ Risk % แล้วเทสใหม่ทั้ง 3 TF (เปิด Run ID ใหม่ เช่น R02)
- ปรับพารามิเตอร์กลยุทธ์ (ต้องเซฟ `.set` ชื่อใหม่ ไม่ทับของเดิม)
