# 08 — MT5 Runbook R01

คู่มือกดรันจริงใน MetaTrader 5 สำหรับรอบที่ล็อกแล้ว

## สเปกที่ต้องตั้งให้ตรงทุกครั้ง

```text
EA: Rabbitturbo ultimate final.ex5
Platform: MT5
Broker: PU Prime
Symbol: XAUUSD.sc
Deposit: 10000
Leverage: 1:500
Account: Standard
Lot mode: Percent
Risk: 1%
Period: ย้อนหลัง 2 ปี (From–To วันเดียวกันทุก TF)
TF order: H1 → M30 → M15
Inputs: EA default ทั้งหมด ยกเว้น Risk = 1%
```

## ขั้น A — เตรียมเทอร์มินัล

1. เปิด MT5 ที่ล็อกอิน **PU Prime**
2. คัดลอก `eas/mt5/Rabbitturbo ultimate final.ex5` ไปโฟลเดอร์ Experts ของ MT5  
   แล้วกด Refresh ใน Navigator
3. ใน Market Watch ให้มีสัญลักษณ์ `XAUUSD.sc`

## ขั้น B — ตั้ง Strategy Tester

1. เปิด Strategy Tester (`Ctrl+R`)
2. Expert: `Rabbitturbo ultimate final`
3. Symbol: `XAUUSD.sc`
4. Timeframe: เริ่มที่ **H1**
5. Date: เลือกช่วงย้อนหลัง 2 ปี → จด From/To ไว้ในรายงาน
6. Deposit: `10000`
7. Leverage: `1:500`
8. โมเดล: ใช้แบบเดียวกันทุก TF (แนะนำ Every tick based on real ticks ถ้าโหลดได้; ถ้าไม่ได้ให้ใช้ Every tick แล้วบันทึกในรายงาน)
9. เปิด Inputs → ตั้ง Risk = `1` / โหมด Percent  
   อินพุตอื่นไม่ต้องแก้
10. (แนะนำ) Save เป็น `r01_rabbitturbo_xauusd-sc_risk1.set` แล้ววางใน `sets/`

## ขั้น C — รันและเก็บผล

ทำซ้ำ 3 รอบ เปลี่ยนเฉพาะ Timeframe:

| ลำดับ | TF | โฟลเดอร์รายงาน |
|------|----|----------------|
| 1 | H1 | `reports/h1/` |
| 2 | M30 | `reports/m30/` |
| 3 | M15 | `reports/m15/` |

แต่ละรอบ:

1. กด Start
2. รอจบ
3. Export รายงาน HTML/XML ใส่โฟลเดอร์ตามตาราง
4. คัดลอก `templates/report-template.md` เป็น  
   `reports/<tf>/r01_report.md` แล้วกรอกตัวเลข

## ขั้น D — สรุปรวม

สร้าง `reports/summary-r01-2y.md` เทียบ 3 TF ตามตารางใน `docs/04-backtest-protocol.md`

## Checklist สั้น ๆ ก่อนกด Start

- [ ] Symbol = `XAUUSD.sc`
- [ ] Deposit = 10000
- [ ] Leverage = 1:500
- [ ] Risk = 1%
- [ ] Inputs อื่นเป็น default
- [ ] From–To เดียวกันทั้ง 3 TF
- [ ] โมเดลเทสเดียวกันทั้ง 3 TF
