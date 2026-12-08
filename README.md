# SteamVR Pose Holder Driver

A small SteamVR driver that freezes your controllers at their last valid pose when tracking is lost, instead of letting SteamVR treat them as idle.

Only tested on a Quest 3 with Steam Link.

Example: https://x.com/z3y00/status/2121384801005674828

## Why this exists

Quest currently has a bug where the controllers go idle too fast. They report lost tracking and fall asleep much sooner than they should, SteamVR marks them as sleeping, and games respond by moving your  hands down or away. On top of that the next pose reported to be valid is still invalid, which results in hands snapping weirdly back in place once they gain back tracking.

The goal of this driver is to work around that bug. When a controller reports lost tracking, the driver keeps feeding SteamVR the last good pose, so your hands stay where they were until tracking comes back.

## Installing

- Unzip the folder from releases into `C:\Program Files (x86)\Steam\steamapps\common\SteamVR\drivers\`.
- Make sure the folder has this layout:
```
drivers/
  pose_holder/
    driver.vrdrivermanifest
    bin/
      win64/
        driver_pose_holder.dll
```
- Restart SteamVR

### Linux (e.g. Arch)

**Prebuilt:** unzip `pose_holder-linux64.zip` into SteamVR's `drivers` folder, usually
`~/.local/share/Steam/steamapps/common/SteamVR/drivers/` (also reachable as `~/.steam/steam/...`).
The layout is:
```
drivers/
  pose_holder/
    driver.vrdrivermanifest
    bin/
      linux64/
        driver_pose_holder.so
```
Then restart SteamVR.

**From source:** install Rust (`sudo pacman -S rustup && rustup default stable`), then run
```
bash build.sh
```
It builds the driver and copies it into the SteamVR install it finds (including other Steam
library folders and Flatpak Steam). Use `STEAMVR_DIR=/path/to/SteamVR bash build.sh` to point it
somewhere specific, or `bash build.sh --no-install` to only build into `dist/pose_holder`.

To check it loaded, open `~/.local/share/Steam/logs/vrserver.txt` and look for
a line containing `hooked TrackedDevicePoseUpdated`.

To uninstall, delete the `drivers/pose_holder` folder.

Make sure to disable hand tracking on the Quest itself for this to apply.
This driver will not work correctly with multiple controllers.
