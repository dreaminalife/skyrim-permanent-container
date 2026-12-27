# Permanent Container

A Skyrim Special Edition mod. Choose any container in the world and make it permanent, so what you store in it is never lost when the area resets.

**Status:** early version. The basic test passed on Skyrim 1.6.640: a permanent barrel kept its contents through an area reset, after saving and restarting the game.

## Requirements

- [SKSE64](https://skse.silverlock.org/)
- [SkyUI](https://www.nexusmods.com/skyrimspecialedition/mods/12604)
- [Address Library for SKSE Plugins](https://www.nexusmods.com/skyrimspecialedition/mods/32444)

Use the versions of these that match your game.

You can add it to an existing save.

## Game versions

- **1.6.640:** tested in the game.
- **1.5.x, other 1.6 versions, 1.7.99 and 1.7.104:** expected to work, not tested in the game. Going by the Address Library, what the mod uses is there in each of them, except 1.6.678 (Epic Games Store), which couldn't be checked.
- **VR:** untested. It also needs the VR versions of the requirements, and Skyrim VR ESL Support.
- **The original 2011 Skyrim:** not supported.

## Using it

1. Set a hotkey in the Mod Configuration Menu, under **Permanent Container → Settings**. There is none at first. To remove it again, choose **Clear hotkey**.
2. Look at a container and press the hotkey. It's now permanent, and whatever was in it stays.
3. To undo it, press the hotkey on it again, or remove it on the **Containers** page, which lists all of them and where they are.

It's free, and there is no limit.

## Good to know

- **Ownership doesn't change.** In a container that belongs to someone else, taking your own things back out is still stealing.
- A permanent container doesn't refill with loot either.
- Bodies and merchants' stock chests can't be made permanent.
- The mod only stops area resets. A quest that empties or removes a container still does.
- **Before you uninstall it, take your things out.** Without the mod, your containers reset like any other.

## How it works

`PermanentContainer.dll` keeps the list of permanent containers in SKSE's part of the save. When the game wants to reset the contents of one of them, the DLL skips that. Each time it does, it writes a line to `Documents\My Games\Skyrim Special Edition\SKSE\PermanentContainer.log`.

## Building

The DLL is built by GitHub Actions on every push (`.github/workflows/build.yml`). Download it from the run's Artifacts and put it in `SKSE\Plugins`. To build it yourself you need Visual Studio 2022 with the C++ workload and [xmake](https://xmake.io) 3.0 or newer.

The scripts need the Creation Kit's Papyrus compiler, the SKSE script sources and the SkyUI SDK. This compiles them and packs everything:

```
powershell -ExecutionPolicy Bypass -File .\build.ps1 -Version 0.2.0
```

Pass `-GamePath` and `-SkyUIPath` if yours are in other folders. The zip ends up in `build`.

## License

Copyright (C) 2026 dreaminalife

Permanent Container is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.

This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.

The full license is in `LICENSE.txt`, and at <https://www.gnu.org/licenses/gpl-3.0.html>. It covers the whole mod: the DLL, the scripts and the plugin file. As additional permission under section 7 of the GPL, the exceptions of CommonLibSSE-NG apply to this mod too. They're in `THIRD-PARTY-NOTICES.txt`.

The source code is at <https://github.com/dreaminalife/skyrim-permanent-container>.

The DLL includes [CommonLibSSE-NG](https://github.com/alandtse/CommonLibSSE-NG) (`lib/commonlibsse-ng`), which is GPL-3.0-or-later with those exceptions. The notices of the other libraries in it are in `THIRD-PARTY-NOTICES.txt` too.
