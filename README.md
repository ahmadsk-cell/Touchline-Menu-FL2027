# Touchline Menu 3.1.0 for SP Football Life 2027

Choose **one** ZIP. **Classic Atelier** keeps the original career menus and navigation. **Dashboard** adds career cards and direct shortcuts, including Play Match routing for deadline day, the next season, match day and advancing time.

Both editions include The Gaffer title screen, cinematic Side Rail, club accents, translucent menus, a short highlight sweep on career selections and a single BootShapes credit. Kick Off uses a steady selection with matching dark rows.

| Language | Classic Atelier | Dashboard |
|---|---|---|
| English | [Download Classic](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Classic-en.zip) | [Download Dashboard](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Dashboard-en.zip) |
| Español | [Download Classic](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Classic-es.zip) | [Download Dashboard](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Dashboard-es.zip) |
| Français | [Download Classic](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Classic-fr.zip) | [Download Dashboard](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Dashboard-fr.zip) |
| Italiano | [Download Classic](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Classic-it.zip) | [Download Dashboard](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Dashboard-it.zip) |
| Português do Brasil | [Download Classic](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Classic-pt-br.zip) | [Download Dashboard](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Dashboard-pt-br.zip) |
| العربية | [Download Classic](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Classic-ar.zip) | [Download Dashboard](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Dashboard-ar.zip) |
| Русский | [Download Classic](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Classic-ru.zip) | [Download Dashboard](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Dashboard-ru.zip) |
| Bahasa Indonesia | [Download Classic](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Classic-id.zip) | [Download Dashboard](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Dashboard-id.zip) |
| Türkçe | [Download Classic](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Classic-tr.zip) | [Download Dashboard](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/Touchline-Menu-FL2027-v3.1.0-Dashboard-tr.zip) |

[SHA-256 checksums](https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/download/v3.1.0/SHA256SUMS.txt)

## Classic Atelier in game

Captured in FL27 at 1920 × 1080. Select a screenshot to see it at full size.

### Master League · Palermo FC

[![Palermo FC’s pink and black Master League menu with news, standings and four fixtures](docs/images/v310-classic-master-league.png)](docs/images/v310-classic-master-league.png)

### Become a Legend · CE Sabadell FC

[![CE Sabadell FC career news, standings, fixtures and followers in Become a Legend](docs/images/v310-classic-become-a-legend.png)](docs/images/v310-classic-become-a-legend.png)

## Dashboard layouts

The Real Betis screenshot shows Dashboard v3.1.0 running in FL26. The Dijon image is an earlier preview of the Become a Legend layout.

### Master League · Real Betis

[![Master League Dashboard showing match controls, schedule, standings, top scorers and the Touchline shortcut](docs/images/v310-dashboard-master-league.png)](docs/images/v310-dashboard-master-league.png)

### Become a Legend · Dijon FCO (preview)

[![Become a Legend Dashboard showing player information, standings, schedule and the Prologue shortcut](docs/images/dashboard-dijon-preview.png)](docs/images/dashboard-dijon-preview.png)

## Shared artwork

| The Gaffer · Title screen | Side Rail · Main menu |
| --- | --- |
| [![The Gaffer](docs/images/v310-title.png)](docs/images/v310-title.png) | [![Side Rail](docs/images/v310-rail.jpg)](docs/images/v310-rail.jpg) |

### Installation

Close the game and Sider, extract the complete ZIP, run **Install.cmd** and enter your SiderAddons folder. Keep the printed backup path. The README inside each ZIP explains how to uninstall.

If other 2D overlays look oversaturated, try **Install-No-Palette.cmd** instead. This skips Touchline’s shared color changes and may change text contrast. The original third-party report remains unconfirmed.

### Known issue with Kick Off

We saw intermittent crashes while scrolling through teams and leagues in FL27 Classic. One repeat test ended cleanly with Sider’s JIT compiler disabled. The cause is still under investigation. Both installers preserve your existing JIT setting.

If you encounter this crash, close the game and Sider, back up `SiderAddons\sider.ini`, and set `jit.enabled = 0` under `[sider]`. Replace the existing line if present. Keep `lua.enabled = 1` and `luajit.ext.enabled = 1`. Restart and repeat the same steps. This affects all Sider Lua modules and may reduce performance. Restore your backup with the game and Sider closed to undo the change.

If the crash continues, please report the FL version, whether you opened a career first, and the last league or team selected. Include the relevant lines from `sider.log` with personal paths removed.

### Language and compatibility

Select your matching in-game language. Indonesian uses English as its base. Classic translates the Side Rail and retains native career text. Dashboard also localizes its custom career labels. Arabic, Russian and Turkish use native fonts. Localizations are previews.

Touchline and Prologue apps are separate. Classic’s BAL Prologue shortcut uses the supported English text table on recognized FL27 builds. The title screen leaves the update label to the game.

Dashboard routing passed offline checks with and without Mod Studio 0.5.0 capacity changes. The final sweep, localized screens and full season transitions still need live verification. These installers target FL27 only.

## English Dashboard package


Dashboard includes the redesigned career cards, Touchline and Prologue shortcuts, and deadline day, next season, match and advance routing. The Side Rail and authored career labels follow your download.

## Installation

1. Close SP Football Life 2027 and Sider. Extract this ZIP completely. Install one edition and language at a time. Use Sider 7.3.3 or later with Lua and LiveCPK enabled.
2. Run Install.cmd. Enter the path to the SiderAddons folder containing sider.ini. Save the backup path printed at the end.
3. Launch FL27 normally. Choose the matching game language. For Indonesian, select English. Native text follows the installed game. Arabic, Russian and Turkish use native fonts.
4. Touchline.exe and Prologue.exe are optional separate apps. Keep them in SiderAddons/TouchlineCompanion and SiderAddons/PrologueCompanion respectively.

## Third-party colors

If another 2D overlay looks oversaturated, use Install-No-Palette.cmd instead of Install.cmd and restart. This skips the shared Touchline color module. Menu contrast may change. The reported third-party issue remains unconfirmed. Restore the previous installation first if you want to recover its original palette settings.

## Uninstall

Close FL27 and Sider. Open PowerShell in this extracted folder, substitute your paths and run

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Uninstall.ps1 -SiderDir 'D:\SP Football Life 2027\SiderAddons' -BackupDirectory 'D:\SP Football Life 2027\SiderAddons\TouchlineMenu-backups\YOUR-BACKUP-FOLDER'
```

Restore upgrades newest first. The uninstaller stops if it detects later edits. Preserve those edits before restoring. No career saves are included or changed by this installer.


## Troubleshooting

- **No visual changes:** restart both Sider and the game. For the default palette, confirm `TouchlinePrologue2` and `TouchlineMenuColors.lua` are enabled, with LiveCPK and Lua enabled.
- **Master League uses the stock layout:** check `sider.log` for `MLLAYOUT` entries. The dashboard checks executable signatures at runtime and falls back on unsupported builds. Include those log lines and your FL 2027 version when reporting an issue.
- **Schedule or a text-entry screen is blank:** use this complete release, not an older development ZIP. If another mod overrides the same files, check LiveCPK priority. Report the game version and active menu mods with a screenshot.
- **Different icons during a licensed competition:** the premium Game Plan set targets the default menu. Competitions can provide their own menu layouts and icons.
- **Other menu mods:** they can override the same files or runtime colors. Use one default menu theme at a time. The installer backs up existing theme files and settings; it does not merge other menu layouts.
- The intro overrides `movie/intro/FL2027.usm`. Competition-specific intro movies remain controlled by the existing setup.
