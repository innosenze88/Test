//+------------------------------------------------------------------+
//|                                                FairValueGap.mq5   |
//|                                  Copyright 2024, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2024, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"
#property indicator_chart_window
#property indicator_plots 0

//--- Input Parameters
input group "=== FVG Settings ==="
input color    BullishFVG_Color = clrLimeGreen;      // Bullish FVG Color
input color    BearishFVG_Color = clrCrimson;        // Bearish FVG Color
input bool     Fill_Background = true;                // Fill Rectangle Background
input bool     Extend_Right = true;                   // Extend Rectangle to Right
input int      Rectangle_Width = 1;                   // Rectangle Border Width
input ENUM_LINE_STYLE Rectangle_Style = STYLE_SOLID;  // Rectangle Border Style
input int      Max_Bars_Back = 500;                   // Maximum Bars to Check
input bool     Show_Tooltip = true;                   // Show Tooltip Information

input group "=== Display Settings ==="
input bool     Show_Bullish_FVG = true;               // Show Bullish FVG
input bool     Show_Bearish_FVG = true;               // Show Bearish FVG
input int      Transparency = 80;                     // Fill Transparency (0-255)

//--- Global Variables
string g_indicator_prefix = "FVG_";
int g_total_fvg_count = 0;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
    //--- Set indicator properties
    IndicatorSetString(INDICATOR_SHORTNAME, "Fair Value Gap (FVG)");

    //--- Delete all existing FVG objects on initialization
    DeleteAllFVGObjects();

    //--- Reset counter
    g_total_fvg_count = 0;

    return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                        |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    //--- Delete all FVG objects when indicator is removed
    DeleteAllFVGObjects();

    //--- Print deinitialization message
    Print("Fair Value Gap Indicator removed. Reason: ", reason);
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
    //--- Check if we have enough bars
    if(rates_total < 3)
    {
        Print("Not enough bars to calculate FVG. Need at least 3 bars.");
        return(0);
    }

    //--- Set array as series (most recent at index 0)
    ArraySetAsSeries(time, true);
    ArraySetAsSeries(high, true);
    ArraySetAsSeries(low, true);

    //--- Determine starting position for calculation
    int start_pos;
    if(prev_calculated == 0)
    {
        start_pos = 2;  // Need at least 3 bars (index 0, 1, 2)
        DeleteAllFVGObjects();  // Clear old objects on first run
        g_total_fvg_count = 0;
    }
    else
    {
        start_pos = 1;  // Check only new bars
    }

    //--- Calculate maximum bars to check
    int max_bars = (Max_Bars_Back > 0 && Max_Bars_Back < rates_total - 2) ?
                   Max_Bars_Back : rates_total - 2;

    //--- Main loop to detect Fair Value Gaps
    for(int i = start_pos; i < max_bars; i++)
    {
        //--- Get data for 3 consecutive candles
        // Candle 1 (oldest): i+2
        // Candle 2 (middle): i+1
        // Candle 3 (newest): i

        double candle1_high = high[i + 2];
        double candle1_low  = low[i + 2];
        datetime candle1_time = time[i + 2];

        double candle2_high = high[i + 1];
        double candle2_low  = low[i + 1];

        double candle3_high = high[i];
        double candle3_low  = low[i];
        datetime candle3_time = time[i];

        //--- Check for Bullish FVG
        // Condition: Low of candle 3 > High of candle 1
        if(Show_Bullish_FVG && candle3_low > candle1_high)
        {
            double gap_top = candle3_low;
            double gap_bottom = candle1_high;

            //--- Create unique name for this FVG
            string fvg_name = g_indicator_prefix + "Bull_" + TimeToString(candle1_time, TIME_DATE|TIME_MINUTES);

            //--- Draw Bullish FVG Rectangle
            DrawFVGRectangle(fvg_name, candle1_time, candle3_time,
                           gap_top, gap_bottom, BullishFVG_Color, true);
        }

        //--- Check for Bearish FVG
        // Condition: High of candle 3 < Low of candle 1
        if(Show_Bearish_FVG && candle3_high < candle1_low)
        {
            double gap_top = candle1_low;
            double gap_bottom = candle3_high;

            //--- Create unique name for this FVG
            string fvg_name = g_indicator_prefix + "Bear_" + TimeToString(candle1_time, TIME_DATE|TIME_MINUTES);

            //--- Draw Bearish FVG Rectangle
            DrawFVGRectangle(fvg_name, candle1_time, candle3_time,
                           gap_top, gap_bottom, BearishFVG_Color, false);
        }
    }

    //--- Return value for next call
    return(rates_total);
}

//+------------------------------------------------------------------+
//| Draw Fair Value Gap Rectangle                                    |
//+------------------------------------------------------------------+
bool DrawFVGRectangle(string name, datetime time1, datetime time2,
                      double price1, double price2, color rect_color, bool is_bullish)
{
    //--- Delete old object if exists
    if(ObjectFind(0, name) >= 0)
    {
        ObjectDelete(0, name);
    }

    //--- Create rectangle object
    if(!ObjectCreate(0, name, OBJ_RECTANGLE, 0, time1, price1, time2, price2))
    {
        Print("Failed to create rectangle: ", name, ". Error: ", GetLastError());
        return false;
    }

    //--- Apply transparency to color
    color fill_color = AddTransparency(rect_color, Transparency);

    //--- Set rectangle properties
    ObjectSetInteger(0, name, OBJPROP_COLOR, rect_color);              // Border color
    ObjectSetInteger(0, name, OBJPROP_STYLE, Rectangle_Style);         // Border style
    ObjectSetInteger(0, name, OBJPROP_WIDTH, Rectangle_Width);         // Border width
    ObjectSetInteger(0, name, OBJPROP_BACK, true);                     // Draw as background
    ObjectSetInteger(0, name, OBJPROP_FILL, Fill_Background);          // Fill background
    ObjectSetInteger(0, name, OBJPROP_BGCOLOR, fill_color);            // Fill color
    ObjectSetInteger(0, name, OBJPROP_SELECTABLE, true);               // Can be selected
    ObjectSetInteger(0, name, OBJPROP_SELECTED, false);                // Not selected by default
    ObjectSetInteger(0, name, OBJPROP_HIDDEN, false);                  // Not hidden
    ObjectSetInteger(0, name, OBJPROP_ZORDER, 0);                      // Draw order

    //--- Extend rectangle to the right
    if(Extend_Right)
    {
        ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, true);
    }

    //--- Set tooltip
    if(Show_Tooltip)
    {
        string tooltip = "";
        if(is_bullish)
        {
            tooltip = StringFormat("Bullish FVG\nGap: %.5f - %.5f\nSize: %.5f pips",
                                  price2, price1, (price1 - price2) / _Point / 10);
        }
        else
        {
            tooltip = StringFormat("Bearish FVG\nGap: %.5f - %.5f\nSize: %.5f pips",
                                  price1, price2, (price1 - price2) / _Point / 10);
        }
        ObjectSetString(0, name, OBJPROP_TOOLTIP, tooltip);
    }

    //--- Increment counter
    g_total_fvg_count++;

    return true;
}

//+------------------------------------------------------------------+
//| Add transparency to color                                         |
//+------------------------------------------------------------------+
color AddTransparency(color base_color, int transparency)
{
    //--- Ensure transparency is in valid range (0-255)
    if(transparency < 0) transparency = 0;
    if(transparency > 255) transparency = 255;

    //--- Extract RGB components
    int r = (base_color & 0xFF);
    int g = (base_color >> 8) & 0xFF;
    int b = (base_color >> 16) & 0xFF;

    //--- Add alpha channel (transparency)
    color result = (color)((transparency << 24) | (b << 16) | (g << 8) | r);

    return result;
}

//+------------------------------------------------------------------+
//| Delete all FVG objects from chart                                |
//+------------------------------------------------------------------+
void DeleteAllFVGObjects()
{
    int total_objects = ObjectsTotal(0, 0, OBJ_RECTANGLE);

    //--- Loop through all rectangle objects
    for(int i = total_objects - 1; i >= 0; i--)
    {
        string obj_name = ObjectName(0, i, 0, OBJ_RECTANGLE);

        //--- Check if object name starts with our prefix
        if(StringFind(obj_name, g_indicator_prefix) == 0)
        {
            ObjectDelete(0, obj_name);
        }
    }

    //--- Redraw chart
    ChartRedraw(0);

    Print("Deleted all FVG objects from chart.");
}

//+------------------------------------------------------------------+
//| Chart Event Handler                                              |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
    //--- Handle chart events if needed
    // This can be used for interactive features in future versions

    if(id == CHARTEVENT_OBJECT_DELETE)
    {
        // FVG object was deleted manually
        if(StringFind(sparam, g_indicator_prefix) == 0)
        {
            Print("FVG object deleted: ", sparam);
        }
    }
}

//+------------------------------------------------------------------+
