# 04 — โปรโตคอลแบคเทสมาตรฐาน

ใช้ลำดับนี้ทุกครั้ง เพื่อให้ผลเทียบกันได้

## ขั้นที่ 1 — ล็อกสเปกรอบทดสอบ

คัดลอกบล็อกนี้ไปใส่รายงาน:

```text
EA: Rabbitturbo Ultimate Final
File:
Platform: MT4 / MT5
Symbol:
TF: M15 | M30 | H1
From:
To:
Deposit: 10000 USD
Lot mode: Percent
Risk %:
Leverage:
Spread model:
Commission:
Swap: yes/no
Model:
Set file:
```

## ขั้นที่ 2 — เตรียมไฟล์

1. วาง EA ใน `eas/mt4/` หรือ `eas/mt5/`
2. วาง `.set` ใน `sets/`
3. ตั้งชื่อไฟล์ให้ค้นง่าย เช่น  
   `rabbitturbo-ultimate-final_xau_percent-1.set`

## ขั้นที่ 3 — รันทีละ timeframe

ลำดับแนะนำ:

1. H1 (รันเร็ว ตรวจว่า EA ทำงาน)
2. M30
3. M15

แต่ละ TF:

1. โหลด `.set` ชุดเดียวกัน
2. ตั้ง From–To เดียวกัน
3. กด Start
4. เซฟรายงาน HTML/XML ลง `reports/<tf>/`
5. กรอก `templates/report-template.md`

## ขั้นที่ 4 — สรุปข้าม TF

สร้างไฟล์สรุปรวม เช่น `reports/summary-2y.md` เปรียบเทียบ:

| TF | Net Profit | Max DD % | PF | Trades | Win% | หมายเหตุ |
|----|------------|----------|----|--------|------|----------|
| H1 | | | | | | |
| M30 | | | | | | |
| M15 | | | | | | |

## ขั้นที่ 5 — ตัดสินใจขั้นถัดไป

เลือกได้เพียงอย่างใดอย่างหนึ่งต่อรอบ:

- ยอมรับชุดนี้เป็น baseline
- ปรับ Risk % แล้วเทสใหม่ทั้ง 3 TF
- ปรับพารามิเตอร์กลยุทธ์ (ต้องเปลี่ยนชื่อ `.set` ใหม่ ไม่ทับของเดิม)
