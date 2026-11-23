//+------------------------------------------------------------------+
//|                                       semafor-indicator-mt4.mq4  |
//|                                Copyright mt4indicators.com       |
//|                                https://mt4indicators.com         |
//+------------------------------------------------------------------+
#property copyright   "mt4indicators.com"
#property link        "https://mt4indicators.com/mt4-indicator/semafor-indicator-mt4/"
#property version     "1.00"
#property description "3-level swing point marker (semafor). A candle is a level-N swing high or"
#property description "low when its high or low is the extreme within PeriodN candles on each side."
#property description "Uses closed candles only: a mark appears once PeriodN candles have closed"
#property description "after the swing and never moves after that."
#property strict

#property indicator_chart_window
#property indicator_buffers 6

//--- inputs
input int    Period1       = 5;           // Level 1 (minor) swing: candles on each side
input int    Period2       = 13;          // Level 2 (intermediate) swing: candles on each side
input int    Period3       = 34;          // Level 3 (major) swing: candles on each side
input bool   ShowLevel1    = true;        // Show level 1 marks (small dots)
input bool   ShowLevel2    = true;        // Show level 2 marks (medium circles)
input bool   ShowLevel3    = true;        // Show level 3 marks (large circles)
input color  HighColor     = clrRed;      // Color of swing-high marks
input color  LowColor      = clrDodgerBlue; // Color of swing-low marks
input int    AlertMinLevel = 3;           // Lowest level that triggers alerts (1, 2 or 3)
input bool   AlertsOn      = false;       // Pop-up alert when a new swing is confirmed
input bool   PushOn        = false;       // Push notification to MT4 mobile
input bool   SoundOn       = false;       // Play a sound on a new swing
input string SoundFile     = "alert.wav"; // Sound file

//--- buffers: drawn largest first so the smaller marks sit on top
double L3High[];
double L3Low[];
double L2High[];
double L2Low[];
double L1High[];
double L1Low[];

#define PFX "SEMAFOR_"

int      g_p[3];
datetime g_lastAlertBar = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   g_p[0] = MathMax(1, Period1);
   g_p[1] = MathMax(1, Period2);
   g_p[2] = MathMax(1, Period3);

   // Wingdings: 161 = hollow circle, 159 = small dot
   SetIndexBuffer(0, L3High);
   SetIndexStyle(0, DRAW_ARROW, STYLE_SOLID, 4, HighColor);
   SetIndexArrow(0, 161);
   SetIndexLabel(0, "Level 3 swing high");

   SetIndexBuffer(1, L3Low);
   SetIndexStyle(1, DRAW_ARROW, STYLE_SOLID, 4, LowColor);
   SetIndexArrow(1, 161);
   SetIndexLabel(1, "Level 3 swing low");

   SetIndexBuffer(2, L2High);
   SetIndexStyle(2, DRAW_ARROW, STYLE_SOLID, 2, HighColor);
   SetIndexArrow(2, 161);
   SetIndexLabel(2, "Level 2 swing high");

   SetIndexBuffer(3, L2Low);
   SetIndexStyle(3, DRAW_ARROW, STYLE_SOLID, 2, LowColor);
   SetIndexArrow(3, 161);
   SetIndexLabel(3, "Level 2 swing low");

   SetIndexBuffer(4, L1High);
   SetIndexStyle(4, DRAW_ARROW, STYLE_SOLID, 1, HighColor);
   SetIndexArrow(4, 159);
   SetIndexLabel(4, "Level 1 swing high");

   SetIndexBuffer(5, L1Low);
   SetIndexStyle(5, DRAW_ARROW, STYLE_SOLID, 1, LowColor);
   SetIndexArrow(5, 159);
   SetIndexLabel(5, "Level 1 swing low");

   for(int b = 0; b < 6; b++)
      SetIndexEmptyValue(b, EMPTY_VALUE);

   IndicatorShortName("Semafor (" + IntegerToString(g_p[0]) + ", " +
                      IntegerToString(g_p[1]) + ", " + IntegerToString(g_p[2]) + ")");
   IndicatorDigits(_Digits);
   g_lastAlertBar = 0;
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PFX);   // the indicator draws no objects; kept for safety
  }

//+------------------------------------------------------------------+
//| Swing tests (series indexing). Newer candles must be strictly    |
//| beyond bar i; older candles may equal it, so a flat top or bottom |
//| is marked once, on its newest candle. Bar 0 is never used.        |
//+------------------------------------------------------------------+
bool IsSwingHigh(const int i, const int p, const double &high[], const int total)
  {
   if(i - p < 1 || i + p > total - 1)
      return(false);
   for(int k = 1; k <= p; k++)
     {
      if(high[i - k] >= high[i]) return(false);
      if(high[i + k] >  high[i]) return(false);
     }
   return(true);
  }

bool IsSwingLow(const int i, const int p, const double &low[], const int total)
  {
   if(i - p < 1 || i + p > total - 1)
      return(false);
   for(int k = 1; k <= p; k++)
     {
      if(low[i - k] <= low[i]) return(false);
      if(low[i + k] <  low[i]) return(false);
     }
   return(true);
  }

//+------------------------------------------------------------------+
void ClearBar(const int i)
  {
   L1High[i] = EMPTY_VALUE;
   L1Low[i]  = EMPTY_VALUE;
   L2High[i] = EMPTY_VALUE;
   L2Low[i]  = EMPTY_VALUE;
   L3High[i] = EMPTY_VALUE;
   L3Low[i]  = EMPTY_VALUE;
  }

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
   int pMin = MathMin(g_p[0], MathMin(g_p[1], g_p[2]));
   int pMax = MathMax(g_p[0], MathMax(g_p[1], g_p[2]));
   if(rates_total < 2 * pMin + 3)
      return(0);

   ArraySetAsSeries(time, true);
   ArraySetAsSeries(high, true);
   ArraySetAsSeries(low, true);

   //--- bars to (re)evaluate. A swing at bar i is confirmed only when bars
   //    i-1 ... i-PeriodN have all closed, so the newest testable bar is PeriodN+1.
   int start;
   if(prev_calculated <= 0)
     {
      ArrayInitialize(L1High, EMPTY_VALUE);
      ArrayInitialize(L1Low,  EMPTY_VALUE);
      ArrayInitialize(L2High, EMPTY_VALUE);
      ArrayInitialize(L2Low,  EMPTY_VALUE);
      ArrayInitialize(L3High, EMPTY_VALUE);
      ArrayInitialize(L3Low,  EMPTY_VALUE);
      start = rates_total - 1 - pMin;
      g_lastAlertBar = time[0];              // no alerts for swings that existed before loading
     }
   else
      start = (rates_total - prev_calculated) + pMax + 1;
   if(start > rates_total - 1 - pMin)
      start = rates_total - 1 - pMin;

   for(int i = start; i >= 0; i--)
      ClearBar(i);

   int newLevel = 0;      // highest level confirmed by the candle that just closed
   string newSide = "";

   for(int i = start; i >= pMin + 1; i--)
     {
      for(int lv = 0; lv < 3; lv++)
        {
         int p = g_p[lv];
         bool sh = IsSwingHigh(i, p, high, rates_total);
         bool sl = IsSwingLow(i, p, low, rates_total);

         if(sh)
           {
            if(lv == 0 && ShowLevel1) L1High[i] = high[i];
            if(lv == 1 && ShowLevel2) L2High[i] = high[i];
            if(lv == 2 && ShowLevel3) L3High[i] = high[i];
           }
         if(sl)
           {
            if(lv == 0 && ShowLevel1) L1Low[i] = low[i];
            if(lv == 1 && ShowLevel2) L2Low[i] = low[i];
            if(lv == 2 && ShowLevel3) L3Low[i] = low[i];
           }

         // confirmed by the candle that just closed (bar 1)?
         if((sh || sl) && i == p + 1 && lv + 1 > newLevel)
           {
            newLevel = lv + 1;
            newSide  = sh ? (sl ? "high and low" : "high") : "low";
           }
        }
     }

   //--- alerts, once per bar
   if(newLevel > 0 && newLevel >= AlertMinLevel && prev_calculated > 0 && time[0] != g_lastAlertBar)
     {
      g_lastAlertBar = time[0];
      string text = "Semafor level " + IntegerToString(newLevel) + " swing " + newSide +
                    " confirmed on " + Symbol() + " " + IntegerToString(Period()) + "m";
      if(AlertsOn)
         Alert(text);
      if(PushOn)
         SendNotification(text);
      if(SoundOn)
         PlaySound(SoundFile);
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+
