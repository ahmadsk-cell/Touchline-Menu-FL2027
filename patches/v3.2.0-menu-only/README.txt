Touchline Menu v3.2.0 | Menu-only badge lighting patch

For existing v3.2.0 installs of Classic Atelier and Dashboard, all languages,
SP Football Life 2026 and 2027. The refreshed full ZIPs include this fix.
If you installed without badge glow, you can skip the patch.

1. Close Football Life and Sider. Extract this entire ZIP to a new folder.
2. Run Patch.cmd. Paste the full path to the game's SiderAddons folder.
   The patch detects the game automatically. Repeat for a second installation.
3. Keep the printed backup path. Restart Sider and Football Life normally.

The patch replaces only modules\TouchlineLight.lua. The DLL, sider.ini,
language, career files, other mods and menu layout are unchanged.
Team selection and pre-match lineups keep the badge glow. During gameplay
the lighting script skips the calls that inspect and render the game image.

To undo this patch, close the game and Sider. Run Restore.cmd and provide
the SiderAddons path and the backup folder printed during installation.
Restore changes newest first. Restore this patch before uninstalling an
older full menu install. Restore.cmd only reverses this lighting update.

If the installer reports a modified or unrecognised file, preserve your
changes and use the matching full ZIP from the v3.2.0 release.
https://github.com/ahmadsk-cell/Touchline-Menu-FL2027/releases/tag/v3.2.0
