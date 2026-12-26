# SafeDiscLoader2-Linux

Play your old SafeDisc protected PC games without the CD/DVD, on Linux with Wine or Proton.

SafeDisc is the copy protection many games from about 2000 to 2008 came with. It does not work on modern systems, so those games refuse to start even if you own the disc. SafeDiscLoader2 gets them running again. You copy **one file** into the game's folder. The game itself is not modified.

This is a fork of [nckstwrt/SafeDiscLoader2](https://github.com/nckstwrt/SafeDiscLoader2) that adds support for Wine and Proton. It supports SafeDisc 2.05 up to 4.9.

## Download

| File | What it is | Do I need it? |
| --- | --- | --- |
| [**SafeDiscLoader2.zip**](https://github.com/D3jwis/SafeDiscLoader2-Linux/releases/latest/download/SafeDiscLoader2.zip) | The loader, the same for every game | Yes |
| [**Configs.zip**](https://github.com/D3jwis/SafeDiscLoader2-Linux/releases/latest/download/Configs.zip) | Settings for games that have their own disc check | Only if the game still asks for its disc |

## Quick start

**1. Copy `version.dll` into the game's folder**, next to the game's `.exe`.

**2. Tell Wine to use it** by setting this environment variable for the game:

```
WINEDLLOVERRIDES="version=n,b"
```

| Where you start the game | Where to put it |
| --- | --- |
| Steam | Properties → Launch options: `WINEDLLOVERRIDES="version=n,b" %command%` |
| Heroic, Lutris and other launchers | The game's environment variables. Name: `WINEDLLOVERRIDES`, value: `version=n,b` |
| Terminal | `WINEDLLOVERRIDES="version=n,b" wine Game.exe` |

**3. Start the game** as usual.

> [!IMPORTANT]
> Do not skip step 2. Without it Wine ignores the file, and the game just closes without any message.

## The game still asks for its disc

Some games have a second disc check of their own, on top of SafeDisc. They need a small settings file:

1. Open [Configs.zip](https://github.com/D3jwis/SafeDiscLoader2-Linux/releases/latest/download/Configs.zip) and find the folder of your game. You can also browse the [configs here](Example%20Config%20Files).
2. Copy the `version.json` from it into the game's folder, next to `version.dll`.
3. Start the game again.

Your game is not in there? You can often [make a config yourself](Example%20Config%20Files/README.md) in a few minutes.

## Troubleshooting

| Problem | What to do |
| --- | --- |
| The game closes right away, without any message | Check step 2. This is nearly always the reason. |
| It still closes | Try [VersionInjector](#versioninjector-plan-b). |
| The game starts, but then stops at an error or a black window | Set the working directory (also called "Start in") to the game's folder in your launcher. Many games only find their files from there. |
| "version.json could not be read" | There is a typo in the file. Look for a missing comma or quote, and write `\\` instead of `\` in paths. |
| "This game uses SafeDisc 2.xx, which SafeDiscLoader2 does not support yet" | SafeDiscLoader2 cannot handle this version yet, so the game still needs its disc. |
| Something else | [Turn on logging](Example%20Config%20Files/README.md#logging) and [open an issue](https://github.com/D3jwis/SafeDiscLoader2-Linux/issues) with the log, the name of the game and your Wine or Proton version. |

## Tested games

Most games only need `version.dll`. A link in the **Config** column means that the game also needs that settings file.

**On Linux, only No One Lives Forever has been tested by this project so far**, up to its main menu. The other games were tested by the original project on Windows. They may well work on Linux too, so please [report](https://github.com/D3jwis/SafeDiscLoader2-Linux/issues) how it went.

| Game | SafeDisc | Config | Linux | Notes |
| --- | --- | --- | --- | --- |
| Battlefield 1942 | 2.60.52 | [Yes](Example%20Config%20Files/Battlefield%201942/version.json) | | |
| Battlefield 2 | 4.00.01 | | | |
| Call of Duty | 3.10.20 | | | |
| Call of Duty (patch 1.4) | 3.15.11 | | | |
| Call of Duty: United Offensive | 3.20.22 | | | |
| Call of Duty 4: Modern Warfare | 4.81.00 | | | |
| Call of Duty: World at War | 4.90.10 | | | |
| Command & Conquer: Renegade | 2.51.21 | | | Still crashes on modern systems. That is a problem of the game itself |
| Delta Force: Land Warrior | 2.05.30 | [Yes](Example%20Config%20Files/Delta%20Force%20Land%20Warrior/version.json) | | |
| Doom 3 | 3.20.22 | | | |
| Eurofighter Typhoon | 2.10.30 | | | |
| Far Cry | 3.15.10 | | | |
| Football Manager 2005 (5.0) | 3.20.22 | | | |
| Football Manager 2005 (5.0.5) | 4.00.02 | | | |
| Football Manager 2006 (6.0.2 and 6.2.3) | 4.60.00 | | | |
| Football Manager 2007 (7.0.2) | 4.60.00 | | | |
| Harry Potter and the Chamber of Secrets | 2.80.10 | | | |
| Harry Potter and the Prisoner of Azkaban | 3.20.22 | | | |
| Harry Potter: Quidditch World Cup | 2.90.40 | | | |
| Kohan: Immortal Sovereigns | 2.60.52 | [Yes](Example%20Config%20Files/Kohan/version.json) | | |
| Mafia | 2.70.30 | [Yes](Example%20Config%20Files/Mafia/version.json) | | |
| Max Payne (1.0) | 2.30.33 | | | |
| Need for Speed: Underground | 2.90.40 | | | |
| Need for Speed: Underground 2 | 3.05.10 | | | Still needs disc 2, it looks for `bin.dat` on it |
| No One Lives Forever | 2.05.30 | [Yes](Example%20Config%20Files/No%20One%20Lives%20Forever/version.json) | Main menu | |
| Operation Flashpoint: Cold War Crisis | 2.40.10 | | | Its patches are protected as well, start them with VersionInjector |
| Operation Flashpoint: Cold War Crisis (1.46) | 2.50.20 | | | |
| The Battle for Middle-earth | 4.00.01 | | | Use VersionInjector on the launcher. Needs a special `Options.ini` on Windows 11 |
| The Battle for Middle-earth II | 4.60.00 | | | Use VersionInjector on the launcher |
| The Settlers IV | 2.10.30 | | | |
| The Sims 2 | 3.20.20 | | | |
| Vampire: The Masquerade – Bloodlines | | [Yes](Example%20Config%20Files/Vampire%20The%20Masquerade%20-%20Bloodlines/version.json) | [Reported](https://github.com/nckstwrt/SafeDiscLoader2/pull/9) | Fix by its reporter, not tested again in this version |

SafeDisc 1.x is not supported.

## Windows

The same files work on Windows, just skip step 2. This fork has not been tested on Windows yet. If you run into problems there, use the [original version](https://github.com/nckstwrt/SafeDiscLoader2/releases).

If a game with SafeDisc 2 does not start, use VersionInjector.

## VersionInjector (plan B)

Games with SafeDisc 2 load `version.dll` too late. SafeDiscLoader2 notices that and starts the game again by itself. If that does not work for your game, `VersionInjector.exe` can load it in time:

1. Copy `VersionInjector.exe` into the game's folder, next to `version.dll`.
2. Start `VersionInjector.exe` instead of the game, with the same environment variable as above, and select the game's `.exe`.

To skip the question every time, do one of these:

* Pass the game as an argument: `VersionInjector.exe Game.exe`. Anything after it is passed on to the game, for example `VersionInjector.exe Sims2.exe -w`.
* Put `"exeFile": "Game.exe"` in `version.json`.
* On Windows, drag the game's `.exe` onto `VersionInjector.exe`.

## Building on Linux

```bash
sudo apt install clang lld g++-mingw-w64-i686-posix
./build-linux.sh
```

This puts `version.dll` and `VersionInjector.exe` in `bin/`. The package names are for Debian and Ubuntu based distros. `./package.sh` then makes the two zips for a release in `dist/`.

On Windows, open `version-proxy.sln` in Visual Studio.

## Contributing

* **Got a game running?** Open an issue or a pull request with the name of the game, its version and your Wine or Proton version, so that it can be added to the list.
* **Made a config?** Add it as `Example Config Files/<Game>/version.json`. No code has to be changed for it.

## Credits

* [nckstwrt](https://github.com/nckstwrt/SafeDiscLoader2) for SafeDiscLoader2 itself, including the SafeDisc 2.7 and 2.8 code
* Reloaded for their Universal SafeDisc Loader, whose logging helped to reverse engineer what it was doing
* SafeDiscCleaner (bOOls eYe, r!sc, etc) for nice clean assembly that shows how to patch SafeDisc 2.0 to 2.6
* [RibShark](https://twitter.com/RibShark) for the secdrv.sys emulation code from [SafeDiscShim](https://github.com/RibShark/SafeDiscShim)
* [version-proxy](https://github.com/BitCrackers/version-proxy) from BitCrackers for the approach of proxying version.dll
* [MinHook](https://github.com/TsudaKageyu/minhook) for API hooking
* [tiny-json](https://github.com/rafagafe/tiny-json) for reading the configs

The [first version](https://github.com/nckstwrt/SafeDiscLoader) of the original project used Reloaded's SDLoader.dll, which many virus scanners found suspicious because its code is so obfuscated. SafeDiscLoader2 is a fully reverse engineered version of SDLoader.dll and SafeDiscCleaner instead.

## Notices

> [!IMPORTANT]
> This is not intended for piracy. It is for people who want to exercise their fair use rights for games they own and can no longer play because of unsupported copy protection.

> [!CAUTION]
> Antivirus software may block this, because it loads code into another program. If that happens, add an exception for `version.dll` and `VersionInjector.exe`.

Licensed under the [GPL-3.0](LICENSE).
