# Fair Value Gap (FVG) Detection - Flowchart และ Pseudo Code

## 1. Flowchart การตรวจหา Fair Value Gap

```
START
  |
  v
ตั้งค่าพารามิเตอร์
- จำนวนแท่งเทียนที่ต้องการตรวจสอบ
- สีของ Bullish FVG และ Bearish FVG
  |
  v
วนลูปตรวจสอบแท่งเทียน
(เริ่มจากแท่งที่ 2 ถึงแท่งล่าสุด)
  |
  v
ดึงข้อมูล 3 แท่งเทียนติดกัน:
- แท่งที่ 1 (i+2): เทียนก่อนหน้า
- แท่งที่ 2 (i+1): เทียนกลาง
- แท่งที่ 3 (i):   เทียนปัจจุบัน
  |
  v
ตรวจสอบเงื่อนไข Bullish FVG
  |
  +--[Low[i] > High[i+2]]---> YES --> คำนวณ Gap Zone
  |                                    - gap_top = Low[i]
  |                                    - gap_bottom = High[i+2]
  |                                    |
  |                                    v
  |                                สร้าง Rectangle Object
  |                                - กำหนดตำแหน่งและขนาด
  |                                - ตั้งค่าสี (Bullish)
  |                                - วาดบนกราฟ
  |                                    |
  NO                                   |
  |                                    |
  v                                    |
ตรวจสอบเงื่อนไข Bearish FVG           |
  |                                    |
  +--[High[i] < Low[i+2]]---> YES --> คำนวณ Gap Zone
  |                                    - gap_top = Low[i+2]
  |                                    - gap_bottom = High[i]
  |                                    |
  |                                    v
  |                                สร้าง Rectangle Object
  |                                - กำหนดตำแหน่งและขนาด
  |                                - ตั้งค่าสี (Bearish)
  |                                - วาดบนกราฟ
  |                                    |
  NO                                   |
  |                                    |
  v                                    |
ไปยังแท่งเทียนถัดไป <-----------------+
  |
  v
[มีแท่งเทียนเหลือตรวจสอบ?]
  |
  YES --> กลับไปวนลูป
  |
  NO
  |
  v
END
```

## 2. Pseudo Code

### 2.1 ส่วน Initialization

```pseudo
FUNCTION OnInit()
    SET indicator_buffers = 0
    SET indicator_plots = 0
    SET indicator_shortname = "Fair Value Gap (FVG)"
    DELETE all existing FVG rectangles from chart
    RETURN INIT_SUCCEEDED
END FUNCTION
```

### 2.2 ส่วนหลักการคำนวณ

```pseudo
FUNCTION OnCalculate(rates_total, prev_calculated)
    // กำหนดช่วงที่ต้องการคำนวณ
    IF prev_calculated == 0 THEN
        start_pos = 2  // เริ่มจากแท่งที่ 2 เพราะต้องการข้อมูล 3 แท่ง
    ELSE
        start_pos = prev_calculated - 1
    END IF

    // วนลูปตรวจสอบทุกแท่งเทียน
    FOR i FROM start_pos TO (rates_total - 1) DO
        // ดึงข้อมูล 3 แท่งเทียนติดกัน
        candle_1_high = High[i + 2]    // แท่งที่ 1 (เก่าสุด)
        candle_1_low  = Low[i + 2]

        candle_2_high = High[i + 1]    // แท่งที่ 2 (กลาง)
        candle_2_low  = Low[i + 1]

        candle_3_high = High[i]        // แท่งที่ 3 (ใหม่สุด)
        candle_3_low  = Low[i]

        candle_1_time = Time[i + 2]
        candle_3_time = Time[i]

        // ตรวจสอบ Bullish FVG
        IF candle_3_low > candle_1_high THEN
            gap_top = candle_3_low
            gap_bottom = candle_1_high

            CALL DrawFVGRectangle(
                name = "FVG_Bull_" + TimeToString(candle_1_time),
                time1 = candle_1_time,
                time2 = candle_3_time,
                price1 = gap_top,
                price2 = gap_bottom,
                color = Bullish_Color,
                isBullish = TRUE
            )
        END IF

        // ตรวจสอบ Bearish FVG
        IF candle_3_high < candle_1_low THEN
            gap_top = candle_1_low
            gap_bottom = candle_3_high

            CALL DrawFVGRectangle(
                name = "FVG_Bear_" + TimeToString(candle_1_time),
                time1 = candle_1_time,
                time2 = candle_3_time,
                price1 = gap_top,
                price2 = gap_bottom,
                color = Bearish_Color,
                isBullish = FALSE
            )
        END IF
    END FOR

    RETURN rates_total
END FUNCTION
```

### 2.3 ส่วนวาด Rectangle

```pseudo
FUNCTION DrawFVGRectangle(name, time1, time2, price1, price2, color, isBullish)
    // ลบ Rectangle เก่าที่มีชื่อเดียวกัน (ถ้ามี)
    IF ObjectFind(0, name) >= 0 THEN
        ObjectDelete(0, name)
    END IF

    // สร้าง Rectangle Object
    IF ObjectCreate(0, name, OBJ_RECTANGLE, 0, time1, price1, time2, price2) THEN
        // ตั้งค่าคุณสมบัติของ Rectangle
        ObjectSetInteger(0, name, OBJPROP_COLOR, color)
        ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_SOLID)
        ObjectSetInteger(0, name, OBJPROP_WIDTH, 1)
        ObjectSetInteger(0, name, OBJPROP_BACK, TRUE)        // วาดเป็น background
        ObjectSetInteger(0, name, OBJPROP_FILL, TRUE)        // เติมสี
        ObjectSetInteger(0, name, OBJPROP_SELECTABLE, TRUE)
        ObjectSetInteger(0, name, OBJPROP_SELECTED, FALSE)
        ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, TRUE)   // ขยายไปทางขวา

        // เพิ่ม Tooltip
        IF isBullish THEN
            ObjectSetString(0, name, OBJPROP_TOOLTIP, "Bullish FVG")
        ELSE
            ObjectSetString(0, name, OBJPROP_TOOLTIP, "Bearish FVG")
        END IF

        RETURN TRUE
    ELSE
        RETURN FALSE
    END IF
END FUNCTION
```

### 2.4 ส่วน Cleanup

```pseudo
FUNCTION OnDeinit(reason)
    // ลบ FVG rectangles ทั้งหมดออกจากกราฟ
    CALL DeleteAllFVGObjects()
END FUNCTION

FUNCTION DeleteAllFVGObjects()
    total_objects = ObjectsTotal(0, 0, OBJ_RECTANGLE)

    FOR i FROM (total_objects - 1) DOWN TO 0 DO
        obj_name = ObjectName(0, i, 0, OBJ_RECTANGLE)

        IF StringFind(obj_name, "FVG_") == 0 THEN  // เริ่มต้นด้วย "FVG_"
            ObjectDelete(0, obj_name)
        END IF
    END FOR
END FUNCTION
```

## 3. คำอธิบาย Fair Value Gap (FVG)

### 3.1 Bullish FVG (Gap ขาขึ้น)
- เกิดเมื่อ: **Low ของแท่งที่ 3 > High ของแท่งที่ 1**
- ความหมาย: มีช่องว่างราคาระหว่างแท่งเทียน แสดงถึงแรงซื้อที่แข็งแกร่ง
- พื้นที่ Gap: จาก High ของแท่งที่ 1 ถึง Low ของแท่งที่ 3

### 3.2 Bearish FVG (Gap ขาลง)
- เกิดเมื่อ: **High ของแท่งที่ 3 < Low ของแท่งที่ 1**
- ความหมาย: มีช่องว่างราคาระหว่างแท่งเทียน แสดงถึงแรงขายที่แข็งแกร่ง
- พื้นที่ Gap: จาก High ของแท่งที่ 3 ถึง Low ของแท่งที่ 1

### 3.3 การใช้งาน
- ราคามักจะกลับมาเติมช่องว่าง (Fill the Gap)
- สามารถใช้เป็น Support/Resistance Zone
- ใช้ร่วมกับ Order Block และ Smart Money Concept

## 4. ตัวอย่างภาพประกอบ

```
Bullish FVG Example:
-----------------
แท่งที่ 3:    ┌─┐  <- Low[i] = 1.1000
              └─┘

              *** GAP ZONE *** (1.0900 - 1.1000)

แท่งที่ 2:    ─     <- อยู่ในช่วง Gap

แท่งที่ 1:  ┌─┐  <- High[i+2] = 1.0900
            └─┘


Bearish FVG Example:
-----------------
แท่งที่ 1:  ┌─┐  <- Low[i+2] = 1.1000
            └─┘

            *** GAP ZONE *** (1.0900 - 1.1000)

แท่งที่ 2:    ─     <- อยู่ในช่วง Gap

แท่งที่ 3:    ┌─┐  <- High[i] = 1.0900
              └─┘
```

## 5. พารามิเตอร์ที่ควรปรับแต่งได้

- `Bullish_Color`: สีของ Bullish FVG (ค่าเริ่มต้น: สีเขียวโปร่งแสง)
- `Bearish_Color`: สีของ Bearish FVG (ค่าเริ่มต้น: สีแดงโปร่งแสง)
- `Extend_Right`: ขยาย Rectangle ไปทางขวาหรือไม่
- `Fill_Background`: เติมสีพื้นหลังหรือไม่
- `Max_Bars_Back`: จำนวนแท่งเทียนย้อนหลังที่ต้องการตรวจสอบ

---

**หมายเหตุ**: โค้ด MQL5 จริงจะมีรายละเอียดเพิ่มเติมในการจัดการ timeframe, การอัพเดตกราฟ, และการจัดการ object บนชาร์ต
