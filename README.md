# Semafor Indicator MT4 (3-Level Swing Points)

3-level swing point marker (semafor). A candle is a level-N swing high or low when its high or low is the extreme within PeriodN candles on each side. Uses closed candles only: a mark appears once PeriodN candles have closed after the swing and never moves after that.

![Semafor Indicator MT4 (3-Level Swing Points) on an EURUSD chart](screenshot.webp)

**Full guide, settings explained and strategy examples:** [Semafor Indicator MT4 (3-Level Swing Points) on mt4indicators.com](https://mt4indicators.com/mt4-indicator/semafor-indicator-mt4/)

## Features
- Free and open source (MIT licence), MQL4 source included
- Non-repainting with a delay: a swing is confirmed only after PeriodN more candles close (5, 13 and 34 by default), and it does not move after that.
- Works on any symbol and timeframe in MetaTrader 4 (build 600 or later)

## Inputs
| Input | Default | What it does |
|---|---|---|
| `Period1` | `5` | Level 1 (minor) swing: candles on each side |
| `Period2` | `13` | Level 2 (intermediate) swing: candles on each side |
| `Period3` | `34` | Level 3 (major) swing: candles on each side |
| `ShowLevel1` | `true` | Show level 1 marks (small dots) |
| `ShowLevel2` | `true` | Show level 2 marks (medium circles) |
| `ShowLevel3` | `true` | Show level 3 marks (large circles) |
| `HighColor` | `clrRed` | Color of swing-high marks |
| `LowColor` | `clrDodgerBlue` | Color of swing-low marks |
| `AlertMinLevel` | `3` | Lowest level that triggers alerts (1, 2 or 3) |
| `AlertsOn` | `false` | Pop-up alert when a new swing is confirmed |
| `PushOn` | `false` | Push notification to MT4 mobile |
| `SoundOn` | `false` | Play a sound on a new swing |
| `SoundFile` | `alert.wav` | Sound file |

## Installation
1. Download `semafor-indicator-mt4.mq4` from this repository.
2. In MetaTrader 4 open **File → Open Data Folder → MQL4 → Indicators** and copy the file there.
3. Right-click **Indicators** in the Navigator and choose **Refresh** (or restart MT4).
4. Drag the indicator onto a chart.

Step-by-step screenshots: [How to install indicators in MT4](https://mt4indicators.com/how-to-install-indicators-mt4/).

## More free indicators
Browse 70+ free MetaTrader indicators, each checked for repainting, at [mt4indicators.com](https://mt4indicators.com/mt4-indicators/).

## Disclaimer
Trading foreign exchange on margin carries a high level of risk. This indicator is a charting tool, not trading advice. Test it on a demo account first.
