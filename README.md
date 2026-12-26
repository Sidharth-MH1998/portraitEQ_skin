# PortraitEQ

PortraitEQ is a Rainmeter theme for Windows with audio visualizers, a now-playing display, and desktop widgets. The included layout stacks a dual clock, the Wave visualizer, and an app dock in a 1392-pixel-wide column.

**[Download the Rainmeter installer](https://github.com/Sidharth-MH1998/portraitEQ_skin/releases/download/v3.0/PortraitEQ_3.0.rmskin)** · [All releases](https://github.com/Sidharth-MH1998/portraitEQ_skin/releases)

## Screenshots

**Starter layout in Aurora** with DualClock, the Wave visualizer, and AppDock.

![PortraitEQ starter layout with a dual clock, a purple and blue Wave visualizer, and seven app shortcuts](docs/screenshots/starter-layout.png)

**Circular and Mirrored in Mint** with a radial spectrum and mirrored frequency bars.

![PortraitEQ Circular visualizer above the Mirrored visualizer, both in the green and blue Mint theme](docs/screenshots/circular-and-mirrored.png)

### Desktop cards

**AppDock, BibleVerse, and SystemStats in Obsidian.** AppDock provides seven app shortcuts, BibleVerse displays the daily scripture, and SystemStats shows CPU, GPU, memory, and storage usage.

![PortraitEQ in Obsidian showing the AppDock shortcut card, the BibleVerse card, and the SystemStats card](docs/screenshots/desktop-cards.png)

Captured in Rainmeter with card mode enabled. The visualizers and SystemStats use sample data.

## Installation

1. Install [Rainmeter](https://www.rainmeter.net/) 4.5.28 or newer.
2. Double-click the downloaded `PortraitEQ_3.0.rmskin` and click **Install** in Rainmeter Skin Installer.
3. Right-click the Rainmeter icon in the Windows notification area and select **Manage**.
4. Open **Layouts**, save your current desktop layout if you want to restore it later, then select **PortraitEQ** and click **Load**. Loading the layout replaces the active arrangement. To add individual widgets to your current layout, open **Skins → PortraitEQ**, select a skin’s `.ini` file, and click **Load**.

### Install from source

1. Clone this repository or extract its source ZIP.
2. Copy the inner `PortraitEQ` folder, which contains `@Resources`, into Rainmeter’s `Skins` directory. On a standard installation it is under `Documents\Rainmeter\Skins`.
3. To add the starter layout on a standard installation, copy `Layouts/PortraitEQ` from the repository into `%APPDATA%\Rainmeter\Layouts`.
4. In **Manage Rainmeter**, click **Refresh all** and load the layout or individual skins.

## Included skins

| Skins | Purpose |
| --- | --- |
| Circular, Mirrored, Vertical, Wave | Four ways to visualize audio playing on your PC |
| DualClock, AppDock | Local time, a second time zone, a greeting, and app shortcuts |
| Weather, WeatherFX | Forecast, air quality, and an optional animated weather overlay |
| SystemStats, PowerAudio | System telemetry, volume controls, and power actions |
| BibleVerse, Kotowaza | A daily Bible verse and a Japanese proverb with kanji |

## Customize

- **Appearance and audio.** Right-click DualClock and choose **Edit Settings (Variables.inc)**, or open `PortraitEQ/@Resources/Variables.inc` in your installed Skins directory. Change `ActiveTheme`, `ActiveFont`, `UserName`, `ShowCard`, or `Sensitivity`. For available theme and font names, see the `Theme_*.inc` and `Font_*.inc` files in `@Resources`. In Rainmeter, click **Refresh all** after editing shared settings.
- **Visualizer.** Use **Manage → Skins** to unload Wave and load Circular, Mirrored, or Vertical. Drag the skins into position and save your arrangement in **Layouts**.
- **App shortcuts.** Update the `LeftMouseUpAction` paths in `PortraitEQ/AppDock/AppDock.ini` to match your installed apps. Each shortcut has actions for its tile, icon, and label. Refresh AppDock once you’ve changed all three.
- **Weather.** Set `WeatherAutoLocation=0` and enter your `WeatherCity`, `WeatherLat`, and `WeatherLon` to use a fixed location. Automatic location uses Windows location when available. Weather and air-quality data come from Open-Meteo, and automatic city lookup uses OpenStreetMap Nominatim.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| The installer opens in another app | Confirm Rainmeter is installed and the file ends in `.rmskin`. If necessary, open it with `SkinInstaller.exe` in the Rainmeter installation folder. |
| Widgets extend past the edge of the screen | The starter layout is 1392 pixels wide. Use **Manage → Skins** to select a widget, adjust its coordinates, or unload it. Save the layout after arranging the remaining widgets. |
| The audio bars stay flat | Play audio through the active Windows output device, then refresh the visualizer. For a quiet source, raise `Sensitivity` in `Variables.inc` and refresh again. |
| The track title or cover art is missing | Start playback in an app that exposes track information to Windows media controls, then refresh the visualizer. |
| The weather shows the wrong city | Set a fixed location using the settings above and refresh the Weather skin. |

## Contributing and support

For bug reports, feature requests, and pull requests, see the [contribution guidelines](CONTRIBUTING.md). Use [GitHub Issues](https://github.com/Sidharth-MH1998/portraitEQ_skin/issues) to report a problem.

## Build the installer

Open PowerShell in the repository folder and run:

```powershell
.\Build-Package.ps1
```

The build writes `dist/PortraitEQ_3.0.rmskin`.
