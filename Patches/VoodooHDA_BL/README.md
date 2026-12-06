# VoodooHDA_BL Warm-Reboot Codec Reset & SN6140 Configuration

## Why This Patch Exists

On the **Huawei MateBook 16s 2023** (`CurieG`), audio is driven by an Intel SST/HDA controller (`8086:51ca`) wired to a **Conexant / Senary SN6140** codec (`0x14f11f87`, `SUBSYS_19E53291`).

Two distinct issues occur with stock `VoodooHDA_BL` (`v3.7.1-alpha`):

1. **Warm-reboot loud speaker screeching / buzzing**:
   - During a warm reboot (macOS `Restart` without cutting EC/codec power), stock `VoodooHDA` neither resets the Audio Function Group (`0x7FF00`) on driver startup (`powerup()`) nor mutes/tears down codec widgets, EAPD, and D3 power state on `systemWillShutdown()` / `stop()`.
   - When the firmware posts the Huawei logo and transitions to OpenCore, stale amplifier/EAPD/routing state inside SN6140 drives a loud low-frequency squeal through the left speaker until macOS finishes booting.
2. **Duplicate / non-functional audio ports & HDA PC-Beep**:
   - Codec node `0x16` (NID 22) reaches the internal Class-D speaker path only via DAC `0x11` (NID 17), while DAC `0x10` (NID 16) and Pin `0x17` (NID 23) expose extra silent/garbled routes unless patched, and HDA beep widget `0x12` (NID 18) can emit continuous left-channel tone if triggered.

## Files in This Directory

- `voodoohda-afg-reset-and-shutdown.patch`: Standard `git diff` against `CloverHackyColor/VoodooHDA` tag `v3.7.1-alpha`:
  - `tranc/Parser.cpp`: Sends two HDA AFG Reset verbs (`0x0007FF00U`) before transitioning the function group and widgets to `D0` in `powerup()`, and mutes unused DAC `0x10` (`0x0003B080U`) on codec `0x14f11f87`.
  - `tranc/VoodooHDADevice.h` & `tranc/VoodooHDADevice.cpp`: Adds idempotent `shutdownCodecs()` called from both `systemWillShutdown()` and `stop()`, muting output/outAmp widgets (`0x0003B080U`), clearing Pin Control (`0x00070700U`) and EAPD (`0x00070C00U`), sending AFG Reset (`0x0007FF00U`), setting `D3`, and resetting the HDA controller.
- `build_voodoohda_bl.py`: Portable CLI build script matching CloverHackyColor CI's pinned `MacKernelSDK` ABI (`-mmacosx-version-min=10.15`, `-D_FORTIFY_SOURCE=0`, bundled `IOAudioFamily` header override).

## Reproducing the Build

```bash
git clone --branch v3.7.1-alpha --depth 1 https://github.com/CloverHackyColor/VoodooHDA.git VoodooHDA-src
git clone https://github.com/acidanthera/MacKernelSDK.git MacKernelSDK
git -C MacKernelSDK checkout 3f750085caa17ec3a7880f11c11bf4f48cd6a164

git -C VoodooHDA-src apply /path/to/Patches/VoodooHDA_BL/voodoohda-afg-reset-and-shutdown.patch

python3 /path/to/Patches/VoodooHDA_BL/build_voodoohda_bl.py \
  --src ./VoodooHDA-src \
  --sdk ./MacKernelSDK \
  --plist ../../EFI/OC/Kexts/VoodooHDA_BL.kext/Contents/Info.plist \
  --out ./VoodooHDA_BL.kext
```

Prebuilt binary included in [`EFI/OC/Kexts/VoodooHDA_BL.kext`](../../EFI/OC/Kexts/VoodooHDA_BL.kext):
- SHA256 (`Contents/MacOS/VoodooHDA_BL`): `e8046cb0e3bc39f2122a4fc680ccd4eb34e17d26cd9c69ccf918412161fcc5d`

## SN6140 `NodesToPatch` (`Info.plist`)

Already embedded in [`EFI/OC/Kexts/VoodooHDA_BL.kext/Contents/Info.plist`](../../EFI/OC/Kexts/VoodooHDA_BL.kext/Contents/Info.plist):

```xml
<key>NodesToPatch</key>
<array>
  <dict>
    <key>Codec</key><integer>0</integer>
    <key>Comment</key><string>Disable DAC 16 so NID 22 always routes via index 1 to Class-D DAC 17</string>
    <key>Enable</key><integer>0</integer>
    <key>Node</key><integer>16</integer>
  </dict>
  <dict>
    <key>Codec</key><integer>0</integer>
    <key>Comment</key><string>Expose working speaker path NID 22 as Internal Speaker while keeping Control 0xc0</string>
    <key>Config</key><string>0x91170110</string>
    <key>Control</key><integer>192</integer>
    <key>Node</key><integer>22</integer>
  </dict>
  <dict>
    <key>Codec</key><integer>0</integer>
    <key>Comment</key><string>Hide silent NID 23 PCM while keeping EAPD and Pin Control active</string>
    <key>Config</key><string>0x40f001f0</string>
    <key>Control</key><integer>64</integer>
    <key>Node</key><integer>23</integer>
  </dict>
  <dict>
    <key>Codec</key><integer>0</integer>
    <key>Comment</key><string>Disable HDA beep widget so left-channel PC-beep cannot sound</string>
    <key>Enable</key><integer>0</integer>
    <key>Node</key><integer>18</integer>
  </dict>
</array>
```

Pair with `-s0ixnohpetfix` in `boot-args` if using `S0ixStandby.kext`, because `S0ixStandby`'s default HPET comparator fix triggers an unintended PC-Beep oscillation on this codec.
