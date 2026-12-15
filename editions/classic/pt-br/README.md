# Touchline Menu v3.1.0 · Classic · pt-br

Classic Atelier keeps native career navigation. Manager’s Office opens Touchline. Prologue in the BAL player menu requires the companion and a supported English FL27 text table. The localized Side Rail follows your download. Career text follows the game.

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
