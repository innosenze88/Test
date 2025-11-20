# Fair Value Gap (FVG) Indicator for MQL5

Indicator สำหรับตรวจหาและแสดง Fair Value Gap (FVG) บนกราฟ MetaTrader 5

## 📋 รายละเอียด

Fair Value Gap (FVG) คือช่องว่างในราคาที่เกิดขึ้นเมื่อมีการเคลื่อนไหวของราคาอย่างรวดเร็ว ซึ่งเป็นหนึ่งในแนวคิดสำคัญใน Smart Money Concept (SMC)

### ประเภทของ FVG

1. **Bullish FVG (Gap ขาขึ้น)**
   - เงื่อนไข: Low ของแท่งที่ 3 > High ของแท่งที่ 1
   - แสดงด้วย: สีเขียว (ปรับแต่งได้)
   - ความหมาย: แรงซื้อที่แข็งแกร่ง

2. **Bearish FVG (Gap ขาลง)**
   - เงื่อนไข: High ของแท่งที่ 3 < Low ของแท่งที่ 1
   - แสดงด้วย: สีแดง (ปรับแต่งได้)
   - ความหมาย: แรงขายที่แข็งแกร่ง

## 📁 โครงสร้างไฟล์

```
/home/user/Test/
├── Indicators/
│   └── FairValueGap.mq5           # Indicator หลัก
├── FVG_FLOWCHART_AND_PSEUDOCODE.md # เอกสาร Flowchart และ Pseudo Code
└── README.md                       # ไฟล์นี้
```

## 🚀 การติดตั้ง

### วิธีที่ 1: ติดตั้งผ่าน MetaEditor

1. เปิด MetaTrader 5
2. กด F4 เพื่อเปิด MetaEditor
3. ไปที่เมนู File → Open Data Folder
4. คัดลอกไฟล์ `FairValueGap.mq5` ไปยังโฟลเดอร์ `MQL5/Indicators/`
5. กลับไปที่ MetaEditor และกด F7 เพื่อ Compile
6. รีสตาร์ท MetaTrader 5

### วิธีที่ 2: Compile จาก MetaEditor

1. เปิด MetaEditor (กด F4 ใน MetaTrader 5)
2. เปิดไฟล์ `FairValueGap.mq5`
3. กด F7 หรือคลิกปุ่ม Compile
4. ตรวจสอบว่าไม่มี Error ในแท็บ Errors
5. Indicator จะพร้อมใช้งานทันที

## 📊 วิธีใช้งาน

### การเพิ่ม Indicator ลงบนกราฟ

1. เปิดกราฟที่ต้องการใช้งาน
2. ไปที่เมนู Insert → Indicators → Custom → Fair Value Gap (FVG)
3. ปรับแต่งพารามิเตอร์ตามต้องการ
4. คลิก OK

### พารามิเตอร์ที่สามารถปรับแต่งได้

#### FVG Settings
- **Bullish FVG Color**: สีของ Bullish FVG (ค่าเริ่มต้น: สีเขียว Lime)
- **Bearish FVG Color**: สีของ Bearish FVG (ค่าเริ่มต้น: สีแดง Crimson)
- **Fill Background**: เติมสีพื้นหลัง (ค่าเริ่มต้น: true)
- **Extend Right**: ขยาย Rectangle ไปทางขวา (ค่าเริ่มต้น: true)
- **Rectangle Width**: ความหนาของเส้นขอบ (ค่าเริ่มต้น: 1)
- **Rectangle Style**: รูปแบบของเส้นขอบ (ค่าเริ่มต้น: SOLID)
- **Max Bars Back**: จำนวนแท่งเทียนย้อนหลังที่ตรวจสอบ (ค่าเริ่มต้น: 500)
- **Show Tooltip**: แสดงข้อมูลเมื่อเลื่อนเมาส์ (ค่าเริ่มต้น: true)

#### Display Settings
- **Show Bullish FVG**: แสดง Bullish FVG (ค่าเริ่มต้น: true)
- **Show Bearish FVG**: แสดง Bearish FVG (ค่าเริ่มต้น: true)
- **Transparency**: ความโปร่งใสของสีเติม 0-255 (ค่าเริ่มต้น: 80)

## 💡 ตัวอย่างการใช้งาน

### การเทรดด้วย FVG

1. **Entry Setup**
   - รอให้ราคากลับมาเติม FVG Zone
   - ใช้ร่วมกับ Order Block เพื่อยืนยัน
   - รอ Confirmation จาก Price Action

2. **Stop Loss**
   - วางไว้เหนือ/ใต้ FVG Zone
   - ใช้ร่วมกับ ATR เพื่อกำหนดระยะที่เหมาะสม

3. **Take Profit**
   - FVG Zone ถัดไป
   - Support/Resistance ที่สำคัญ
   - ใช้ Risk:Reward Ratio 1:2 ขึ้นไป

## 🔍 ข้อมูลเทคนิค

### อัลกอริทึม

```
FOR แต่ละแท่งเทียน (i):
    ดึงข้อมูล 3 แท่งติดกัน:
    - แท่งที่ 1: i+2 (เก่าสุด)
    - แท่งที่ 2: i+1 (กลาง)
    - แท่งที่ 3: i (ใหม่สุด)

    IF Low[i] > High[i+2] THEN
        → Bullish FVG พบ
        → วาด Rectangle สีเขียว

    IF High[i] < Low[i+2] THEN
        → Bearish FVG พบ
        → วาด Rectangle สีแดง
```

### ฟีเจอร์หลัก

- ✅ ตรวจหา Bullish และ Bearish FVG อัตโนมัติ
- ✅ วาด Rectangle Zone ที่สามารถปรับแต่งได้
- ✅ ขยาย Zone ไปทางขวา (Ray Right)
- ✅ แสดง Tooltip พร้อมข้อมูลรายละเอียด
- ✅ ปรับสีและความโปร่งใสได้
- ✅ จัดการ Object อัตโนมัติเมื่อลบ Indicator

## 📚 เอกสารเพิ่มเติม

- [FVG_FLOWCHART_AND_PSEUDOCODE.md](FVG_FLOWCHART_AND_PSEUDOCODE.md) - Flowchart และ Pseudo Code

## ⚠️ ข้อควรระวัง

1. FVG ไม่ใช่สัญญาณซื้อขายโดยตรง ควรใช้ร่วมกับเครื่องมืออื่นๆ
2. ไม่ใช่ทุก FVG ที่ราคาจะกลับมาเติม
3. ควรทดสอบบน Demo Account ก่อนใช้งานจริง
4. FVG ใช้ได้ดีกับ Timeframe สูง (H1, H4, D1)

## 🔄 Version History

### Version 1.00 (2024-11-20)
- เปิดตัวครั้งแรก
- ตรวจหา Bullish/Bearish FVG
- วาด Rectangle Zone บนกราฟ
- รองรับการปรับแต่งพารามิเตอร์

## 📄 License

Copyright 2024, MetaQuotes Ltd.

## 👨‍💻 การพัฒนาเพิ่มเติม

### ฟีเจอร์ที่วางแพนไว้

- [ ] FVG Mitigation Detection (ตรวจจับเมื่อราคากลับมาเติม Gap)
- [ ] Alert เมื่อราคาเข้าใกล้ FVG Zone
- [ ] กรอง FVG ตามขนาดของ Gap
- [ ] แสดงสถิติ FVG ที่ถูกเติม vs ไม่ถูกเติม
- [ ] รองรับ Multi-Timeframe Analysis

## 🤝 การสนับสนุน

หากพบปัญหาหรือมีข้อเสนอแนะ:
1. เปิด Issue บน GitHub
2. อธิบายปัญหาพร้อมภาพหน้าจอ
3. ระบุ MT5 Build Version

---

**Happy Trading! 📈**