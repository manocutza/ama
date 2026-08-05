# AMA — EA Backtest Lab

Repo สำหรับกำหนดกฎเกณฑ์ เงื่อนไข ข้อห้าม และเก็บผลแบคเทส EA อย่างเป็นระบบ  
เป้าหมายแรก: **Rabbitturbo Ultimate Final × XAU × M15/M30/H1 × 2 ปี × Percent lot × ทุน 10,000**

## ขั้นตอนใช้งาน (ทีละขั้น)

1. อ่านกฎทั้งหมดใน [`docs/`](docs/)
2. กรอก [`templates/preflight-checklist.md`](templates/preflight-checklist.md) ให้ครบ
3. วางไฟล์ EA ใน `eas/mt4/` หรือ `eas/mt5/`
4. วางไฟล์ `.set` ใน `sets/`
5. ใส่ข้อมูลราคาใน `data/xauusd/` (หรือระบุแหล่งข้อมูล)
6. รันแบคเทสตาม [`docs/04-backtest-protocol.md`](docs/04-backtest-protocol.md)
7. บันทึกผลใน `reports/<timeframe>/` ด้วย [`templates/report-template.md`](templates/report-template.md)

## โครงสร้างโฟลเดอร์

```text
docs/                 กฎ เงื่อนไข ข้อห้าม สิ่งจำเป็น โปรโตคอลแบคเทส
templates/            แบบฟอร์ม checklist / set notes / report
eas/mt4|mt5/          ไฟล์ EA (.ex4/.mq4 หรือ .ex5/.mq5)
sets/                 ไฟล์พารามิเตอร์ .set
data/xauusd/          ข้อมูลราคาย้อนหลัง
reports/m15|m30|h1/   รายงานผลแยกตาม TF
scripts/              สคริปต์ช่วยรัน/สรุปผล (เพิ่มทีหลัง)
```

## เอกสารหลัก

| ไฟล์ | เนื้อหา |
|------|---------|
| [docs/00-overview.md](docs/00-overview.md) | ภาพรวมโปรเจกต์ |
| [docs/01-rules.md](docs/01-rules.md) | กฎเกณฑ์ที่ต้องทำตาม |
| [docs/02-conditions.md](docs/02-conditions.md) | เงื่อนไขก่อนเริ่มแบคเทส |
| [docs/03-prohibitions.md](docs/03-prohibitions.md) | ข้อห้าม |
| [docs/04-backtest-protocol.md](docs/04-backtest-protocol.md) | วิธีรันแบคเทสมาตรฐาน |
| [docs/05-required-assets.md](docs/05-required-assets.md) | สิ่งจำเป็นที่ต้องมี |

## สถานะปัจจุบัน

- [x] สร้างโครง repo + กฎเกณฑ์
- [ ] อัปโหลด EA Rabbitturbo Ultimate Final
- [ ] ระบุ Risk % / สัญลักษณ์โบรก / MT4 หรือ MT5
- [ ] รันแบคเทส XAU M15 M30 H1 (2 ปี, ทุน 10,000, Percent)
