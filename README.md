# AMA — EA Backtest Lab

Repo สำหรับกำหนดกฎเกณฑ์ เงื่อนไข ข้อห้าม และเก็บผลแบคเทส EA อย่างเป็นระบบ

## Run Profile R01 (ล็อกแล้ว)

| รายการ | ค่า |
|--------|-----|
| EA | Rabbitturbo Ultimate Final |
| Platform | MT5 |
| Broker | PU Prime |
| Symbol | `XAUUSD.sc` |
| TF | M15 / M30 / H1 |
| Period | 2 ปี |
| Deposit | 10,000 USD |
| Lot | Percent **1%** |
| Leverage | **1:500** |
| Account type | **Standard** |
| Inputs | ไม่มี `.set` → EA default + Risk 1% |
| Profile doc | [docs/07-run-profile-r01.md](docs/07-run-profile-r01.md) |
| Runbook | [docs/08-mt5-runbook-r01.md](docs/08-mt5-runbook-r01.md) |

## ขั้นตอนใช้งาน (ทีละขั้น)

1. อ่านกฎทั้งหมดใน [`docs/`](docs/) — **ยืนยันใช้ตามนั้นแล้ว**
2. กรอก preflight — ดู [`reports/preflight_r01.md`](reports/preflight_r01.md)
3. วางไฟล์ EA ใน `eas/mt5/`
4. ตั้ง Inputs ตาม [`sets/r01-default-inputs.md`](sets/r01-default-inputs.md) (ไม่มี `.set` ก็ได้ แต่แนะนำเซฟ `.set` หลังตั้งครั้งแรก)
5. โหลดประวัติ `XAUUSD.sc` จาก PU Prime ช่วง 2 ปี
6. รันแบคเทสตาม [`docs/08-mt5-runbook-r01.md`](docs/08-mt5-runbook-r01.md)
7. บันทึกผลใน `reports/<timeframe>/` ด้วย [`templates/report-template.md`](templates/report-template.md)

## โครงสร้างโฟลเดอร์

```text
docs/                 กฎ เงื่อนไข ข้อห้าม สิ่งจำเป็น โปรโตคอล / run profile
templates/            แบบฟอร์ม checklist / set notes / report
eas/mt5/              ไฟล์ EA MT5 (.ex5/.mq5)
sets/                 โน้ตอินพุต หรือไฟล์ .set (ถ้าเซฟได้ทีหลัง)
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
| [docs/06-step-by-step-setup.md](docs/06-step-by-step-setup.md) | สร้างและใช้งานทีละขั้น |
| [docs/07-run-profile-r01.md](docs/07-run-profile-r01.md) | สเปกรอบ R01 ที่ล็อกแล้ว |
| [docs/08-mt5-runbook-r01.md](docs/08-mt5-runbook-r01.md) | คู่มือกดรันใน MT5 |

## สถานะปัจจุบัน

- [x] สร้างโครง repo + กฎเกณฑ์
- [x] ยืนยันกฎตาม docs โดยไม่แก้
- [x] ล็อกสเปก: MT5 / Risk 1% / `XAUUSD.sc` / PU Prime
- [x] ยืนยันว่าไม่มีไฟล์ `.set` (ใช้ default + Risk 1%)
- [x] อัปโหลด EA → `eas/mt5/Rabbitturbo ultimate final.ex5`
- [x] ระบุ leverage / account type: **1:500 / Standard**
- [x] Smoke backtest H1/M30/M15 บน `XAUUSD_DK` ช่วง 2024.08.05–2024.10.25
- [ ] แบคเทสครบ 2 ปีบนประวัติที่เพียงพอ (และ/หรือสัญลักษณ์โบรกจริง)
