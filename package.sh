#!/bin/bash
# Makes the two downloads for a release in dist/. Run ./build-linux.sh first.
#   SafeDiscLoader2.zip  version.dll and VersionInjector.exe
#   Configs.zip          every config from "Example Config Files", one folder per game
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
mkdir -p dist
python3 -I - <<'PY'
import json, sys, zipfile
from pathlib import Path

def make(name, files):
    with zipfile.ZipFile(f"dist/{name}", "w", zipfile.ZIP_DEFLATED) as z:
        for target, content in files:
            z.writestr(target, content)
    print(f"dist/{name}")
    for target, content in files:
        print(f"  {target} ({len(content)} bytes)")

quick_start = """SafeDiscLoader2 - quick start

1. Copy version.dll into the folder of the game, next to its .exe
2. Linux only: set this environment variable for the game
       WINEDLLOVERRIDES="version=n,b"
   In Steam, use this as the launch options instead:
       WINEDLLOVERRIDES="version=n,b" %command%
3. Start the game as usual

The game still asks for its disc?
   Get Configs.zip and copy the version.json from the folder of your game next to version.dll

The game does not start at all?
   Copy VersionInjector.exe next to version.dll and start the game with it:
       VersionInjector.exe Game.exe

More help: https://github.com/D3jwis/SafeDiscLoader2-Linux
"""

licenses = "SafeDiscLoader2 is licensed under the GPL-3.0. Source code: https://github.com/D3jwis/SafeDiscLoader2-Linux\n"
tiny_json = Path("src/tiny-json.h").read_text(encoding="latin1")
for title, text in (("SafeDiscLoader2 (GPL-3.0)", Path("LICENSE").read_text(encoding="utf-8")),
                    ("MinHook", Path("src/minhook/LICENSE.txt").read_text(encoding="latin1")),
                    ("tiny-json (MIT)", tiny_json[tiny_json.index("<https"):tiny_json.index("*/")])):
    licenses += f"\n{'=' * 79}\n{title}\n{'=' * 79}\n\n{text.strip()}\n"

# These get extracted into game folders, so do not use names like README.txt that the game may have as well
crlf = lambda text: text.replace("\r\n", "\n").replace("\n", "\r\n").encode("utf-8")
make("SafeDiscLoader2.zip", [
    ("version.dll", Path("bin/version.dll").read_bytes()),
    ("VersionInjector.exe", Path("bin/VersionInjector.exe").read_bytes()),
    ("SafeDiscLoader2-README.txt", crlf(quick_start)),
    ("SafeDiscLoader2-LICENSES.txt", crlf(licenses)),
])

configs = Path("Example Config Files")
files = [("README.md", (configs / "README.md").read_bytes())]
for config in sorted(configs.glob("*/version.json")):
    try:
        json.loads(config.read_text(encoding="utf-8"))
    except ValueError as error:
        sys.exit(f"{config}: {error}")
    files.append((f"{config.parent.name}/version.json", config.read_bytes()))
make("Configs.zip", files)
PY
