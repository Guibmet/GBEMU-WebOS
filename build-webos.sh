#!/bin/bash
# Builds the LG webOS package (dist/*.ipk).
# Needs: activated emsdk (emcmake, $EMSDK), cmake, node/npm.
set -e
cd "$(dirname "$0")"

# webOS TV 5.0 runs Chromium 68: no bulk memory, non-trapping float-to-int or BigInt in WASM.
COMPAT="-mno-bulk-memory -mno-bulk-memory-opt -mno-nontrapping-fptoint"
rm -rf build-webos dist
emcmake cmake -S . -B build-webos -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_FLAGS="$COMPAT" -DCMAKE_CXX_FLAGS="$COMPAT" \
    -DCMAKE_EXE_LINKER_FLAGS="-sWASM_BIGINT=0 $COMPAT"
cmake --build build-webos -j4

APP=build-webos/app
mkdir -p "$APP/roms"
npx --yes esbuild@0.24.0 build-webos/gb-emu.js --target=chrome68 --outfile="$APP/gb-emu.js"
OPT="$EMSDK/upstream/bin/wasm-opt"
"$OPT" build-webos/gb-emu.wasm --enable-bulk-memory --enable-bulk-memory-opt --enable-sign-ext \
    --enable-nontrapping-float-to-int --enable-mutable-globals \
    --llvm-memory-copy-fill-lowering --llvm-nontrapping-fptoint-lowering -O3 -o build-webos/lowered.wasm
"$OPT" build-webos/lowered.wasm --mvp-features --enable-sign-ext --enable-mutable-globals -o "$APP/gb-emu.wasm"

cp webos/index.html webos/appinfo.json webos/icon.png webos/largeIcon.png "$APP/"
find roms -maxdepth 1 -type f \( -iname '*.gb' -o -iname '*.gbc' \) -exec cp {} "$APP/roms/" \;
node -e 'const fs=require("fs");const d=process.argv[1];fs.writeFileSync(d+"/roms.json",JSON.stringify(fs.readdirSync(d).filter(f=>/\.gbc?$/i.test(f)).sort()))' "$APP/roms"

npx --yes -p @webos-tools/cli ares-package --no-minify "$APP" -o dist
echo "OK:" dist/*.ipk
