#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

cargo build --release

OUT=dist/pose_holder
rm -rf "$OUT"
mkdir -p "$OUT/bin/linux64"
cp driver.vrdrivermanifest "$OUT/"
cp target/release/libdriver_pose_holder.so "$OUT/bin/linux64/driver_pose_holder.so"
echo "Built: $OUT"

if [[ "${1:-}" == "--no-install" ]]; then
    exit 0
fi

find_steamvr() {
    if [[ -n "${STEAMVR_DIR:-}" ]]; then
        echo "$STEAMVR_DIR"; return
    fi
    local roots=(
        "$HOME/.local/share/Steam"
        "$HOME/.steam/steam"
        "$HOME/.steam/root"
        "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"
    )
    local r lib
    for r in "${roots[@]}"; do
        [[ -d "$r/steamapps/common/SteamVR" ]] && { echo "$r/steamapps/common/SteamVR"; return; }
        if [[ -f "$r/steamapps/libraryfolders.vdf" ]]; then
            while read -r lib; do
                [[ -d "$lib/steamapps/common/SteamVR" ]] && { echo "$lib/steamapps/common/SteamVR"; return; }
            done < <(grep -oP '"path"\s+"\K[^"]+' "$r/steamapps/libraryfolders.vdf")
        fi
    done
    return 1
}

if ! STEAMVR=$(find_steamvr); then
    echo "Could not find SteamVR. Re-run with STEAMVR_DIR=/path/to/SteamVR bash build.sh" >&2
    exit 1
fi

DEST="$STEAMVR/drivers/pose_holder"
rm -rf "$DEST"
cp -r "$OUT" "$DEST"
echo "Installed to: $DEST"
echo "Restart SteamVR to load it."
