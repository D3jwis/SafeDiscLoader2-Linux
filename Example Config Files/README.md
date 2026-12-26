# Configs

Most games do not need a config. You only need one if the game **still asks for its disc** after you set up `version.dll`, because it has a second disc check of its own.

## Using a config

1. Find the folder of your game here.
2. Copy the `version.json` from it into the game's folder, next to `version.dll`.
3. Start the game.

The file always has to be called `version.json`. Copy only the file, not the folder it is in.

## Making a config for your game

Games usually check one or both of these things:

**The name of the disc.** Put this in a new text file called `version.json`, next to `version.dll`, and replace `GAME_CD1` with the name of your disc:

```json
{
	"CDROMDriveLetter": "N",
	"CDROMVolumeName": "GAME_CD1"
}
```

The name is what a file manager shows when the disc or its image is open. This makes the game believe that the disc is in drive `N:`. Any letter that is not in use will do.

**A file on the disc.** If the name alone is not enough, find out which file the game looks for:

1. Turn on [logging](#logging) and add `"HookOpenFile": true`.
2. Start the game until it asks for the disc.
3. Look in the log for the letter you chose, for example `N:\DATA\GAME.DAT`.

Then redirect that file. If the installed game has the file too, point to it. If not, copy it from the disc into the game's folder first:

```json
{
	"CDROMDriveLetter": "N",
	"CDROMVolumeName": "GAME_CD1",
	"fileMappings": [
		{ "source": "N:\\DATA\\GAME.DAT", "target": ".\\GAME.DAT" }
	]
}
```

* Write every `\` in a path as `\\`.
* `.\\` at the start of a target is the folder of the game.
* Use `"target": "NUL"` if the game only wants to know that the file exists.
* `*` at the end of a source stands for everything in that folder: `"source": "N:\\MOVIES\\*", "target": ".\\MOVIES\\"`

Did it work? Please share it by opening a pull request or an issue.

## Logging

```json
{
	"logging": true,
	"logCreateFile": true,
	"logFile": "log-ProcessID.txt"
}
```

This opens a window with messages and writes them to `log-….txt` in the game's folder. `ProcessID` gives every program that the game starts its own log. Add these lines to the settings that you already have, and take them out again when you are done.

## All settings

| Setting | What it does |
| --- | --- |
| `CDROMDriveLetter` | This drive letter looks like a CD-ROM drive to the game |
| `CDROMVolumeName` | Name of the disc in that drive |
| `fileMappings` | Opens the `target` when the game asks for the `source` |
| `HookOpenFile` | `true`: use `fileMappings` for games that open files in a very old way too (No One Lives Forever) |
| `HookEverySecServ` | `true`: for games where a DLL is protected as well as the `.exe` (Vampire: The Masquerade – Bloodlines) |
| `hideWarnings` | `true`: no message if the SafeDisc version of the game is not supported |
| `exeFile` | The program that `VersionInjector.exe` starts |
| `logging` | `true`: turns on the log |
| `logFile` | Also write the log to this file |
| `logCreateFile` | `true`: log every file that the game opens |
| `logSCSIPassThrough` | `true`: log commands sent to the disc drive |
| `injectorLogFile` | Log file of `VersionInjector.exe` |

For debugging SafeDisc itself there are also `HookOEP`, `HookLoadLibrary`, `ejectDebugger` and `hookMemoryReadWrites`.
