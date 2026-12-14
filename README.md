# Touchline Menu for FL 2027 · v3.0.1

Master League's Play Match button now checks Transfer Deadline Day, Go to Next Season, Play Match and Advance in that order. This handles a season transition even when the game also offers a match. Skip Match and Coach Mode keep their own actions.

The two career menus use the game's own club tint for accents. Dark panels keep white and gold labels readable even with pale team colors. The right-hand buttons open Touchline and Prologue respectively when those apps are installed. The rest of the game uses the v2.2.5 theme.

The game supplies its own version label and native text table. This also preserves updated game text. The career dashboards passed simulated navigation checks. Play Match priority was tested offline. Live save testing is pending. FL27 and localized rendering were checked offline only.

[Download v3.0.1](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/tag/v3.0.1) | [Classic Midnight 2.2.5](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v2.2.5/Touchline-Menu-FL2027-v2.2.5-classic-midnight-preview.zip) | [Credits](CREDITS.md)

Choose one package. The unsuffixed ZIP is English. Localized previews cover Spanish, French, Arabic, Italian, Brazilian Portuguese, Russian, Indonesian and Turkish.

## Dashboard previews

These previews use sample career data. Club colors change with your team.

![Master League](docs/images/v3-master.png)

![Become a Legend](docs/images/v3-legend.png)

## Requirements

- Windows with **SP Football Life 2027** and **Sider 7.3.3 or newer**, with LiveCPK and Lua enabled.
- Select the matching game text language (English for Indonesian). Football Life supplies the text table, including the installed update label.

All required theme files, fonts, secondary menu assets and the color component are included. Football Life and Sider themselves are not bundled. This build targets FL 2027. The installer checks for a 64-bit `FL_2027.exe` and a unique supported UI palette before changing files. PES 2021, VirtuaRed/UML and other Football Life versions are outside this release's compatibility scope.

Touchline and Prologue gameplay and story systems are separate projects. No external menu pack or separate UIColors install is required.

## Installation

1. Close Football Life and Sider.
2. Extract the complete v3.0.1 ZIP for your language. For a localized preview, select the matching in-game text language. For **Bahasa Indonesia**, select **English**. That preview translates the Touchline screens and selected stock menu labels. Other game text remains English. The Arabic, Russian, and Turkish previews use the game's original text fonts.
3. Double-click **Install.cmd** and enter the full path to your **SiderAddons** folder, the folder containing `sider.ini`.
4. Start Sider and Football Life again.

Alternatively, from PowerShell in the extracted package:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1 -SiderDir 'D:\SP Football Life 2027\SiderAddons'
```

Replace the example path with your installation. Administrator privileges are normally unnecessary if you can write to that folder.

The installer verifies the package, backs up affected files and enables the `TouchlinePrologue2` LiveCPK root, the dashboard and the color module. It enables Sider's LuaJIT extensions and replaces any active dashboard preview or `MLMenuLayoutTrial.lua` entry. Uninstall restores the previous configuration.

The installer creates its backup under `SiderAddons\TouchlineMenu-backups` before writing menu files or Sider settings. If backup creation fails, check that `SiderAddons` is writable and that `TouchlineMenu-backups` is a folder if it already exists. For an FL 2027 installation on Desktop or in OneDrive, check **Windows Security → Protection history** for a blocked write. If Windows blocked the write, use an FL 2027 installation in a writable games folder outside Desktop and OneDrive.

To use the theme with the stock career layout, close Sider and the game, then comment out `lua.module = "TouchlineMLDashboard.lua"` in `sider.ini`.

In Become a Legend, open **Team Info → Player Menu** for the original training, messages and player requests, or **System → Forward Time** for the original time controls.

When upgrading an existing setup, the installer comments out the old MenuC1987, UIColors and TouchlinePrologue roots and the separate `UIColors.lua` module to avoid duplicate menu/palette loading. Their files remain on disk, and uninstall restores the original settings. The stock `switcher\SPcolor.lua` module is also commented out because it overwrites four entries of the theme palette. Its file stays installed, and uninstall restores the original configuration. Other Sider settings, mods and saves are preserved.

Earlier development versions used the same `TouchlinePrologue2` folder. The installer backs them up and removes the obsolete `teamPower.bin` override only when its hash matches a known development copy. An independently edited copy is left for you to resolve.

## Restore the previous setup

Each installation prints its backup directory under `SiderAddons\TouchlineMenu-backups`. Close the game and Sider, then run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Uninstall.ps1 -SiderDir 'D:\SP Football Life 2027\SiderAddons' -BackupDirectory 'D:\SP Football Life 2027\SiderAddons\TouchlineMenu-backups\YOUR-BACKUP-FOLDER'
```

This restores overwritten files and settings and removes files created by that installation. It stops if a file has changed since installation, so later edits are not silently lost. Keep the extracted package and backup until you no longer need to restore them.

## Compatibility and troubleshooting

- **No visual changes:** restart both Sider and the game; confirm `TouchlinePrologue2` and `TouchlineMenuColors.lua` are enabled, with LiveCPK and Lua enabled.
- **Master League uses the stock layout:** check `sider.log` for `MLLAYOUT` entries. The dashboard checks executable signatures at runtime and falls back on unsupported builds. Include those log lines and your FL 2027 version when reporting an issue.
- **Schedule or a text-entry screen is blank:** use this complete release, not an older development ZIP. If another mod overrides the same files, check LiveCPK priority. Report the game version and active menu mods with a screenshot.
- **Different icons during a licensed competition:** the premium Game Plan set targets the default menu. Competitions can provide their own menu layouts and icons.
- **Other menu mods:** they can override the same files or runtime colors. Use one default menu theme at a time. The installer backs up existing theme files and settings; it does not merge other menu layouts.
- The intro overrides `movie/intro/FL2027.usm`. Competition-specific intro movies remain controlled by the existing setup.

Compatibility checks use the supplied FL 2027 executable (file version 27.0.0.0, installed game version 27.1.0). They verify the unique palette signature, the `FL2027.usm` startup movie reference, and the unchanged title-screen layout. Installer/restore tests and a LuaJIT palette initialization/reload test are included. The aligned title screen, portrait main menu, career load list, dark information background and Game Plan screen were also observed in a live session. Known older Touchline text tables are backed up and retired during upgrade. Intro playback has not been fully observed. See `VERIFICATION.json` for the precise scope. Competition-specific themes and additional menu servers can override the default theme.

