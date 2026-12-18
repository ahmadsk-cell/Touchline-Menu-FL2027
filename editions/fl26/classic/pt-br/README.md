# Touchline Menu 3.2.0 · Classic Atelier · Português do Brasil

The pre-match lineup uses the Floodlights stadium background. FL26 shares this background with Favourite Players. This full download includes both the stadium and menu-only lighting updates.

Badge lighting now runs on team selection and pre-match lineups. It stops before kickoff. This package includes the menu-only lighting patch.

Classic Atelier preserves native career navigation. The Side Rail follows your download. Career text follows the game. Manager’s Office includes Touchline. For Player Menu > Prologue, install Prologue.exe under SiderAddons/PrologueCompanion and restart Sider. Classic builds local text overlays from supported FL26 updates. Reinstall Classic after updating FL26. Unknown tables keep the native menu.

## Install on FL26

1. Close Football Life and Sider. Extract the entire ZIP to a new folder. Choose one edition and one language. The installer targets SP Football Life 2026 with Sider 7.3.3 or newer and LiveCPK and Lua enabled.
2. Run one of the launchers below. Paste the path to the game's SiderAddons folder containing sider.ini. Quoted paths and folders such as Program Files (x86) are supported.
3. Keep the backup folder path printed by the installer. Launch FL26 normally and use the matching game language. For Indonesian, choose English. Arabic, Russian and Turkish use the game's fonts.
4. To change options, close the game and Sider, then run the preferred launcher. Each installation creates another restore point.

| Launcher | Badge glow | Touchline UI colours |
|---|---|---|
| Install.cmd | On | On |
| Install-No-Glow.cmd | Off | On |
| Install-No-Palette.cmd | On | Off |
| Install-No-Glow-No-Palette.cmd | Off | Off |

The optional badge glow uses TouchlineLight.lua and TouchlineLight.dll with Direct3D 11 on FL26. It samples the visible crest and may differ from official club colours. No ReShade or external controller utility is required. A no-glow install skips both files and disables the Sider entry, leaving any previously installed copies inactive. Use this option first for graphics issues or crashes in team selection. If another 2D module looks oversaturated, try a no-palette option. Menu contrast may change.

Use Up and Down to browse the horizontal Kick-Off selector. The first and last entries retain native behaviour. Screen layouts use 1920 × 1080 design coordinates. UHD checks cover 16:9 geometry and simulated 3840 × 2160 graphics. Text rendering may vary with fonts, language and other mods.

Touchline.exe and Prologue.exe are separate optional applications. Their folders are SiderAddons/TouchlineCompanion and SiderAddons/PrologueCompanion. No career saves are modified.

## Restore or uninstall

Close FL26 and Sider. Run Uninstall.cmd from the extracted package. Supply the SiderAddons path and the full backup path from the installation you want to reverse. The backups are under SiderAddons/TouchlineMenu-backups. Restore in reverse order, starting with the newest backup. Restoring an upgrade returns you to your previous version. If you edited a tracked file after installation, the uninstaller stops before overwriting it. Preserve those edits before restoring.

If you need help, include the edition, language, game version, screen resolution, exact menu and a fresh sider.log with private paths removed.
