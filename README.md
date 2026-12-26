# PortraitEQ

PortraitEQ is a Rainmeter theme for Windows with four audio visualizers, a media display, and desktop widgets. The included layout stacks a dual clock, the Wave visualizer, and an app dock in a 1392-pixel-wide column. The suite also includes Weather, WeatherFX, SystemStats, PowerAudio, BibleVerse, and Kotowaza.

## Install

1. Install [Rainmeter](https://www.rainmeter.net/) 4.5.28 or newer.
2. Download [PortraitEQ_3.0.rmskin](https://github.com/Sidharth-MH1998/portraitEQ_skin/releases/download/v3.0/PortraitEQ_3.0.rmskin). Open it and click **Install**.
3. In **Manage Rainmeter → Layouts**, select **PortraitEQ** and click **Load** to apply the starter layout. Save your current layout first if you want to restore it later. To add individual widgets to your existing layout, load them from the **Skins** tab.

## Customize

- Right-click a skin and choose **Edit Settings**, or open `PortraitEQ/@Resources/Variables.inc`. Set your greeting name, theme, font preset, and audio sensitivity. Refresh the skin after editing.
- The weather widget uses Windows location when enabled and falls back to the city and coordinates in `Variables.inc`. Set `WeatherAutoLocation=0` to use your configured location. Forecast and air-quality data come from Open-Meteo. Automatic city lookup uses OpenStreetMap Nominatim.
- Edit `PortraitEQ/AppDock/AppDock.ini` to match the apps and installation paths on your PC.
- Open the **Skins** tab to load Circular, Mirrored, or Vertical in place of Wave. Move the widgets to fit your display and save the result as a layout.

## Build the installer

From the repository folder in PowerShell, run `./Build-Package.ps1`. The installer is written to `dist/PortraitEQ_3.0.rmskin`.
