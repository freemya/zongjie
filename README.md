# AZSRuntimeExplorer 0.2.0

Automatic, read-only runtime inspector for Azeroth Survivors. It does not require a chat box or slash-command entry.

## What changed in 0.2.0
- Replaced the chat-command-first workflow with an automatically displayed inspection window.
- Runs bounded scans on AddOn load, player login, and entering the world; includes a Rescan button.
- Reads the runtime `AZS_GEAR` table without calling game functions.
- Inspects the `AZSInspect`, `AZSInspectGear`, `AZSInspectGearScroll`, and `AZSInspectStats` globals when present.
- Searches a bounded set of global names for gear/inspect objects.
- Saves the latest report to `AZSRuntimeExplorerDB.lastReport` in SavedVariables.

## Install
1. Close the game.
2. Run PowerShell as the current Windows user (administrator rights are normally not required).
3. Run `Install-AZSRuntimeExplorer.ps1` from this repository ZIP, or copy `Interface/AddOns/AZSRuntimeExplorer` into the game's `Interface/AddOns` directory.
4. Start the game. The window should appear automatically if the client discovers and enables the AddOn.

The installer backs up every existing character-level `AddOns.txt` it changes, then adds `AZSRuntimeExplorer: enabled` if missing. It does not modify MPQ files or existing AddOn Lua files.

## Reports
The report is stored in the account's SavedVariables as `AZSRuntimeExplorerDB.lastReport` after the client saves variables (usually on normal exit). It is safe to copy that file for diagnosis.

## Important limitations
- This is an AddOn, not an injected DLL or external process reader.
- The 0.1.0 prototype did not show because AddOn discovery/enabling was not established. 0.2.0 includes an installer for the character-level AddOns.txt format seen in this game.
- Successful loading on the user's exact 0.8.28 build still needs a runtime test.
- If the game ignores the Interface AddOns directory entirely, an AddOns.txt entry alone cannot force Lua execution.
- No arbitrary Lua is executed, and game functions such as AZSInspect.RefreshGear are never called.

## Files
- `Interface/AddOns/AZSRuntimeExplorer/`: AddOn source.
- `MPQ-Staging/Interface/AddOns/AZSRuntimeExplorer/`: identical packaging mirror for a separately created test MPQ.
- `Install-AZSRuntimeExplorer.ps1`: backs up and enables the AddOn in existing character AddOns.txt files.
