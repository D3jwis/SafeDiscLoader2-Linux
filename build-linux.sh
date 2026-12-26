#!/bin/bash
# Builds version.dll and VersionInjector.exe on Linux.
#
# Needs clang (the code uses MSVC style inline assembly, which GCC cannot compile) and the i686 mingw-w64 headers, libraries
# and binutils. Those come from .toolchain/ (Debian packages unpacked with "dpkg-deb -x") if it exists, otherwise from /usr:
#   sudo apt install clang lld g++-mingw-w64-i686-posix
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

ROOT=$PWD
TRIPLE=i686-w64-mingw32
SYS=/usr
[ -d "$ROOT/.toolchain/usr/$TRIPLE" ] && SYS=$ROOT/.toolchain/usr
GCC=$(ls -d "$SYS"/lib/gcc/$TRIPLE/*-posix 2>/dev/null | sort -V | tail -1)
[ -n "$GCC" ] || { echo "mingw-w64 (i686, posix) not found, see the top of this script" >&2; exit 1; }

OUT=$ROOT/bin
OBJ=$ROOT/obj/linux
rm -rf "$OBJ"
mkdir -p "$OUT" "$OBJ/shim" "$OBJ/dll" "$OBJ/exe"

# The sources include a few headers with a different case than the file on disk
echo '#include <windows.h>' > "$OBJ/shim/Windows.h"
echo "#include \"$ROOT/src/Utils.h\"" > "$OBJ/shim/utils.h"
echo "#include \"$ROOT/src/Config.h\"" > "$OBJ/shim/config.h"

# MSVC converts function pointers to void* by itself, clang wants a cast. Do it here instead of at every hook in version.cpp
cat > "$OBJ/shim/hookcast.h" <<'EOF'
#include "minhook/MinHook.h"
template <class R, class... A> MH_STATUS MH_CreateHookApi(LPCWSTR module, LPCSTR name, R(WINAPI* detour)(A...), LPVOID* original)
{
	return MH_CreateHookApi(module, name, (LPVOID)detour, original);
}
template <class T, class R, class... A> MH_STATUS MH_CreateHook(T target, R(WINAPI* detour)(A...), LPVOID* original)
{
	return MH_CreateHook((LPVOID)target, (LPVOID)detour, original);
}
EOF

INC=(-isystem "$SYS/$TRIPLE/include" -idirafter "$OBJ/shim")
CXXINC=(-nostdinc++ -isystem "$GCC/include/c++" -isystem "$GCC/include/c++/$TRIPLE" -isystem "$GCC/include/c++/backward")
# -fno-omit-frame-pointer: the inline assembly pushes to the stack while it uses local variables
# -fno-strict-aliasing, -fwrapv, -fno-delete-null-pointer-checks: MSVC never makes these assumptions and the code relies on that
COMMON=(--target=$TRIPLE -O2 -fno-omit-frame-pointer -fno-strict-aliasing -fwrapv -fno-delete-null-pointer-checks -DWIN32 -DNDEBUG -D_WINDOWS -D__kernel_entry= -w -Wno-invalid-token-paste -Winline-asm)
CXXFLAGS=("${COMMON[@]}" -std=c++17 -fms-extensions -fasm-blocks "${CXXINC[@]}" "${INC[@]}")

pids=()
cxx() { clang++ "${CXXFLAGS[@]}" "${@:3}" -c "$1" -o "$2" & pids+=($!); }
cxx src/version.cpp "$OBJ/dll/version.o" -I src -include "$OBJ/shim/hookcast.h"
for f in src/[!v]*.cpp src/minhook/*.cpp src/minhook/hde/*.cpp; do cxx "$f" "$OBJ/dll/$(basename "$f" .cpp).o"; done
for f in src/Config.cpp src/Utils.cpp; do cxx "$f" "$OBJ/exe/$(basename "$f" .cpp).o"; done
# It has a main() and a WinMain(). MSVC starts at WinMain, mingw would start at main and skip loading version.json
cxx VersionInjector/VersionInjector.cpp "$OBJ/exe/VersionInjector.o" -Dmain=InjectorMain
clang "${COMMON[@]}" "${INC[@]}" -c src/tiny-json.c -o "$OBJ/tiny-json.o" & pids+=($!)
for p in "${pids[@]}"; do wait "$p"; done

# version.def names the plain functions, mingw needs the C++ mangled ones
sed -E 's/^([A-Za-z]+)[[:space:]]*=[[:space:]]*(_[A-Za-z]+)[[:space:]]*$/\1 \2/' src/version.def | tr -d '\r' |
	awk 'NF==2 && $1 != "LIBRARY" {printf "%s = _Z%d%sv\n", $1, length($2), $2; next} {print}' > "$OBJ/version.def"

LINK=(clang++ --target=$TRIPLE -fuse-ld="$(command -v ld.lld)" -nostdlib -static -s -L"$GCC" -L"$SYS/$TRIPLE/lib")
LIBS=(-lstdc++ -lmingw32 -lgcc -lgcc_eh -lmoldname -lmingwex -lmsvcrt -lwinpthread -lcomdlg32 -lpsapi -luser32 -ladvapi32 -lshell32 -lkernel32)
CRT=$SYS/$TRIPLE/lib

"${LINK[@]}" -shared -Wl,-e,_DllMainCRTStartup@12 "$CRT/dllcrt2.o" "$OBJ"/dll/*.o "$OBJ/tiny-json.o" "$OBJ/version.def" \
	-Wl,--start-group "${LIBS[@]}" -Wl,--end-group -o "$OUT/version.dll"
"${LINK[@]}" -Wl,--subsystem,windows "$CRT/crt2.o" "$OBJ"/exe/*.o "$OBJ/tiny-json.o" \
	-Wl,--start-group "${LIBS[@]}" -Wl,--end-group -o "$OUT/VersionInjector.exe"

ls -l "$OUT/version.dll" "$OUT/VersionInjector.exe"
