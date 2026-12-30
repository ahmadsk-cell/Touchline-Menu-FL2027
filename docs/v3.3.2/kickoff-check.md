# Football Life closes between pre-match and kickoff

If you can open a career and select kits, but the game closes as the match starts, first check whether the failure follows the career date. Keep an untouched copy of the career. Avoid advancing time, changing teams, transferring players or overwriting the save while troubleshooting.

## Collect evidence before changing your installation

1. Close the game and Sider. Copy the current sider.log and sider.ini to a private folder before starting again. In Touchline, export the crash report and diagnostics. Record your game year, menu edition and version, club, save slot, career date, opponent and the last screen you saw.
2. Back up the save from **before the match** outside the game. Use a separate copy for any career tests, especially if autosave is enabled. If you cannot make a copy, leave the career alone.
3. With the same mods, try a friendly with the same teams and stadium if available. Report whether you reach the pitch and control a player. A friendly that works narrows the search to differences in career mode, including other fixtures being simulated. It cannot by itself rule out a mod.
4. Tell the maintainer whether other dates and other careers work. Include any recent manager changes, transfers, squad or Game Plan edits, roster packs and league changes. Share a pre-match save or a crash dump only privately if requested and you are comfortable doing so. Files may contain personal data.

## Interpreting a repeatable crash

One known pattern is a Windows Application Error for FL_2027.exe with exception `0xc0000005` at offset `0x1333485`. On the game build examined, this location is in match simulation. Previously investigated crashes here involved an empty lineup. Another fixture on the same day can be involved. A matching address alone cannot identify the team, confirm the contents of memory or establish which mod, if any, caused it. An event log is different from a crash dump.

If that pattern repeats on the same career date, prioritize the pre-match save and friendly comparison above. Avoid installing unrelated patches or resetting the career. The automatic Archive update changes how Load previews are generated. It does not repair squad or fixture data.

## Optional isolation checks

If the same friendly crashes, or the maintainer requests a comparison, change only one component at a time. Always close Football Life and Sider first. Keep a backup of your own sider.ini outside SiderAddons. Never replace it with another player's configuration.

| Test | Change in a copy of the original sider.ini | What to record |
| --- | --- | --- |
| Stadium | Put a semicolon at the start of the active `lua.module = "common\stadiums.lua"` line if present. | Check whether the venue changes and whether kickoff succeeds. |
| Dashboard | Restore the original file first. Put a semicolon at the start of the active `lua.module = "TouchlineMLDashboard.lua"` line if present. | Check whether the same career fixture starts with the Dashboard disabled. |

Restart through Sider after each change. Preserve each test log before restarting. **Restore the original sider.ini when finished**, including when a test fails. These checks isolate individual modules. They do not disable every menu resource.

## Version check

A v3.2.0 Dashboard alongside Integration modules is a mixed installation. Keep the existing setup for comparison until you have collected the evidence. For a matching Integration installation, use a full package for the correct game and language. The lightweight v3.3.2 upgrade requires Integration v3.3.1 and a compatible Companion installation.
