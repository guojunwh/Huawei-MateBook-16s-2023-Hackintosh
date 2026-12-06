# Upstream PR Draft — `CloverHackyColor/VoodooHDA`

- **Target Repository**: `https://github.com/CloverHackyColor/VoodooHDA`
- **Base Tag / Branch**: `v3.7.1-alpha` / `master`
- **Patch File**: [`../Patches/VoodooHDA_BL/voodoohda-afg-reset-and-shutdown.patch`](../Patches/VoodooHDA_BL/voodoohda-afg-reset-and-shutdown.patch)

---

## Suggested PR Title

```text
Fix warm-reboot codec screech via AFG reset in powerup() and clean teardown in systemWillShutdown()/stop()
```

---

## Suggested PR Description (Copy & Paste)

```markdown
### Problem

On laptops equipped with **Conexant / Senary SN6140** (`0x14f11f87`, e.g. Huawei MateBook 16s 2023 `SUBSYS_19E53291` behind Intel `8086:51ca`), performing a **warm reboot** (`Restart` in macOS, where codec power rails are not cut) produces a loud low-frequency screech/buzz on the left speaker starting right after firmware POST / OEM logo through the OpenCore boot picker until macOS reloads the audio driver.

Cold boots (`Shut Down` -> power button) do not exhibit this issue because EC power sequencing resets the codec hardware.

### Root Cause

1. `VoodooHDADevice::powerup()` transitions the Audio Function Group (AFG) and widgets straight to `D0` without issuing an HDA Function Group Reset (`0x7FF00`), leaving stale amplifier/routing/EAPD state across warm reboots. On SN6140 (`0x14f11f87`), unused DAC `0x10` can also remain unmuted on the left speaker path.
2. `VoodooHDADevice` only called `resetController(false)` in `stop()`, and did not implement `systemWillShutdown()` or cleanly tear down active streams/widgets on reboot/shutdown (muting output widgets, clearing Pin Widget Control and EAPD, resetting AFG via `0x7FF00`, and transitioning function groups to `D3`).

### Changes

- **`tranc/Parser.cpp` (`VoodooHDADevice::powerup`)**:
  - Send standard HDA AFG Reset verb (`0x0007FF00U`) twice before setting `D0` power state.
  - Explicitly mute unused DAC `0x10` (`0x0003B080U`) on codec `0x14f11f87` (SN6140).
- **`tranc/VoodooHDADevice.h` & `tranc/VoodooHDADevice.cpp`**:
  - Add idempotent `shutdownCodecs()` guarded by `mCodecsShutDown` and `LOCK()`/`UNLOCK()`:
    - Stops running DMA channels.
    - Mutes `AUDIO_OUTPUT` / `outAmpCap` widgets (`0x0003B080U`).
    - Disables Pin Widget Control (`0x00070700U`) and EAPD (`0x00070C00U`) on `PIN_COMPLEX` widgets.
    - Sends AFG Reset (`0x0007FF00U`), transitions all function groups to `D3`, and calls `resetController(false)`.
  - Hook `systemWillShutdown(IOOptionBits specifier)` and `stop(IOService *provider)` to call `shutdownCodecs()`.

### Verification

Tested on **Huawei MateBook 16s 2023 (`CurieG`)**, Intel Core i9-13900H, Intel `8086:51ca` + Conexant SN6140 (`0x14f11f87`, `SUBSYS_19E53291`), **macOS 26.7.3 (`25G342`, Tahoe)** with `VoodooHDA_BL.kext`:

- **Cold boot**: Silent POST -> OpenCore -> clean stereo speaker playback (`Apple扬声器端口`).
- **Warm reboot (`Apple menu -> Restart`)**: 100% silent from Huawei logo through OpenCore picker to Desktop; clean stereo playback after boot.
- **`getdump` check**: Confirms `nid 16` out-amp remains muted (`[0x80 0x80]`).

#### Reference `NodesToPatch` for SN6140 (`SUBSYS_19E53291`)

```xml
<key>NodesToPatch</key>
<array>
  <dict>
    <key>Codec</key><integer>0</integer>
    <key>Enable</key><integer>0</integer>
    <key>Node</key><integer>16</integer>
  </dict>
  <dict>
    <key>Codec</key><integer>0</integer>
    <key>Config</key><string>0x91170110</string>
    <key>Control</key><integer>192</integer>
    <key>Node</key><integer>22</integer>
  </dict>
  <dict>
    <key>Codec</key><integer>0</integer>
    <key>Config</key><string>0x40f001f0</string>
    <key>Control</key><integer>64</integer>
    <key>Node</key><integer>23</integer>
  </dict>
  <dict>
    <key>Codec</key><integer>0</integer>
    <key>Enable</key><integer>0</integer>
    <key>Node</key><integer>18</integer>
  </dict>
</array>
```
```
