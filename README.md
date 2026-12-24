# AZSRuntimeExplorer

Read-only runtime inspection AddOn prototype for Azeroth Survivors / WoW 1.12-style Lua clients.

## Status
Test build 0.1.0. The Interface AddOn layout is included. MPQ-Staging mirrors the same folder structure for packaging into a separately-created test archive. Neither startup loading nor MPQ discovery is claimed until verified on the target game build.

## Interface installation
Copy `Interface/AddOns/AZSRuntimeExplorer/` into the game's Interface AddOns directory. Start the game and check whether the console appears. If not, the client may use a different AddOn loader, manifest version, or loading phase.

## Commands
- `/azsx` — show console
- `/azsx help`
- `/azsx status`
- `/azsx scan` — bounded global scan
- `/azsx find GEAR` or `/azsx globals AZS`
- `/azsx frames` — bounded frame enumeration if API exists
- `/azsx sniff start|stop|show`
- `/azsx export`

The console input accepts the same commands. The prototype does not execute arbitrary Lua or invoke arbitrary game functions.

## MPQ staging
Create a NEW MPQ with the `Interface` folder from `MPQ-Staging/` at the archive root. Never overwrite common.MPQ or another original archive. An MPQ is only a container: the client must discover the archive and its AddOn loader must process the embedded TOC/Lua files. This is not guaranteed by the archive's presence.

## Test report
Please report whether the console appears at character select, whether `/azsx status` works there, whether it appears after entering a run, and any Lua error text.
