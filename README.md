# Huawei MateBook 16s 2023 (`CurieG`) Hackintosh — macOS Tahoe

**English** | [简体中文](README_CN.md)

OpenCore EFI, custom ACPI patches, S0ix Modern Standby configuration, and warm-reboot speaker screech fix for **Huawei MateBook 16s 2023** (`i9-13900H`, `CurieG`) running **macOS 26.7.3 (Build 25G342, Tahoe)**.

> [!IMPORTANT]
> SMBIOS identifiers (`MLB`, `SystemSerialNumber`, `SystemUUID`, `ROM`) have been stripped from [`EFI/OC/config.plist`](EFI/OC/config.plist). Generate your own `MacBookPro16,2` identity before booting.

---

## Hardware Specifications

| Component | Details |
| :--- | :--- |
| **Model / Board** | Huawei MateBook 16s 2023 (`CurieG`) |
| **CPU** | Intel Core i9-13900H (Raptor Lake-P, 14C / 20T, `CpuTopologyRebuild` + `ctrsmt=full`) |
| **iGPU** | Intel Iris Xe Graphics (`8086:a7a0`, `WhateverXe 0.8.6` + `WhateverXe Graphics 0.4.5`) |
| **Audio Codec** | Conexant / Senary SN6140 (`0x14f11f87`, `SUBSYS_19E53291`) on Intel cAVS/HDA (`8086:51ca`) |
| **Built-in Mic** | Intel SST DMIC (`8086:ae20`) wired to cAVS DSP |
| **Wi-Fi / Bluetooth** | Intel Wi-Fi 6E AX211 CNVi (`8086:51f1`, `ForbiddenItlwm 0.5.4` + `IntelBluetoothFirmware`) |
| **NVMe SSD** | WD PC SN740 (`NVMeFix.kext`) |
| **Touchpad / Touchscreen** | Goodix I2C Trackpad (`TPD0`, `GXTP7863`) & Touchscreen (`TPL1`, `GXTP738X`) |
| **SMBIOS / OpenCore** | `MacBookPro16,2` · OpenCore `1.0.9` (`DBG-109-2026-11-08`) |
| **Tested OS** | macOS 26.7.3 (`25G342`, Tahoe) |

---

## Hardware Status Matrix

| Feature | Status | Notes |
| :--- | :--- | :--- |
| **CPU Power & Hybrid Cores** | Working | `SSDT-PLUG-ALT.aml`, `CpuTopologyRebuild.kext`, `ctrsmt=full`, Hyper-Threading patches |
| **iGPU & Metal Acceleration** | Working | `WhateverXe 0.8.6` (`brandonedley@0995f79f`) + `WhateverXe Graphics 0.4.5` + `-allow3d` |
| **Fast Boot (~7–12s)** | Working | Silenced `HWEC` EC storm (`SSDT-HWEC-QUIET.aml`) & `NoLock` battery (`SSDT-BAT0.aml`) |
| **Battery & Charging Status** | Working | 8-bit split `HWEC.BAT0` (`SSDT-BAT0.aml`) + `SMCBatteryManager.kext` (no `ECEnabler`) |
| **Built-in Stereo Speakers** | Working | Patched [`VoodooHDA_BL.kext`](Patches/VoodooHDA_BL/README.md) (`NodesToPatch` + AFG reset & D3 shutdown) — **zero screech** on both cold boot and warm reboot |
| **Display Brightness & ALS** | Working | `SSDT-PNLF.aml` + `BrightnessKeys.kext` + `SSDT-ALSD.aml` + `SMCLightSensor.kext` |
| **I2C Trackpad & Touchscreen** | Working | `SSDT-TPD0.aml` + `SSDT-TPL1.aml` + `SSDT-GPI0.aml` + `VoodooI2CHID.kext` |
| **Keyboard & Hotkeys** | Working | `VoodooPS2Keyboard.kext` + `BrightnessKeys.kext` |
| **Wi-Fi & Bluetooth** | Working | `ForbiddenItlwm.kext` (`0.5.4`), `IntelBluetoothFirmware`, `IntelBTPatcher`, `BlueToolFixup` |
| **USB Ports** | Working | `SSDT-USBX.aml`, `SSDT-USB-Reset.aml`, `USBToolBox.kext` + `UTBDefault.kext` |
| **Modern Standby (S0ix Sleep/Wake)** | Working | **Full `PC10=99%` & `S0i3.0 ~98%` (`50.16s / 51.24s SLP_S0`), Display `DC9` (`PWR_WELL_CTL1/2 = 0x0/0x0`), ~2s wake, 0 panics/GPU restarts**, clamshell/power-button/keyboard wake (`Ice Lake 0x706E5` CPUID + `S0ixStandby v0.10.5` + `DeepIdleInputWake v1.1.1`). |
| **Built-in DMIC Microphone** | Not Working | Intel SST `8086:ae20` is wired to cAVS DSP (not HDA). Use USB/Bluetooth/3.5mm headset mic. Keep an eye on [`itsyvintsyspider/OhMyDSP`](https://github.com/itsyvintsyspider/OhMyDSP). |
| **Fingerprint Reader** | Not Working | Unsupported in macOS (standard Hackintosh limitation). |

---

## Quick Start & Post-Install

### 1. Generate Unique SMBIOS
Download [CorpNewt/GenSMBIOS](https://github.com/CorpNewt/GenSMBIOS), generate a **`MacBookPro16,2`** identity, and replace the placeholders in `EFI/OC/config.plist` (`PlatformInfo -> Generic`):
- `MLB` (`YOUR_MLB_HERE`)
- `SystemSerialNumber` (`YOUR_SERIAL_HERE`)
- `SystemUUID` (`YOUR_SMUUID_HERE`)
- `ROM` (set to your primary NIC MAC bytes, default placeholder `112233445566`)

### 2. Install `WhateverXe Graphics` (for Metal/3D)
Booting with `-allow3d` enables the companion Metal driver stack. Install the matching **`WhateverXe Graphics 0.4.5`** package inside macOS alongside [`WhateverXe.kext`](Patches/WhateverXe/README.md) (`0.8.6`) + `AMFIAnchor.kext` + `AMFIAnchorInjector.kext`.

### 3. Recommended `pmset` Configuration (for S0ix Standby)
```bash
sudo pmset -a hibernatemode 0 standby 0 autopoweroff 0 powernap 0 tcpkeepalive 0 proximitywake 0 ttyskeepawake 0
```

### 4. Top-Row Hotkeys & Wi-Fi / Mic Mute Shortcuts (`Fn` LED OFF vs ON)
Enable **Use F1, F2, etc. keys as standard function keys** (or run `defaults write -g com.apple.keyboard.fnState -bool true`):
- **`Fn` LED ON**: Hardware sends standard `F1–F12` function keys.
- **`Fn` LED OFF**: Hardware triggers Huawei hotkey icons mapped via [`Patches/ACPI/SSDT-FNKEYS.dsl`](Patches/ACPI/SSDT-FNKEYS.dsl) and `VoodooPS2Keyboard` `Macro Inversion`:

| Key | Physical Icon | macOS Action (`Fn` LED OFF) |
| :--- | :--- | :--- |
| **F1 / F2** | Brightness - / + | Screen Brightness - / + (`_Q0A`/`_Q0B` -> `0x0405`/`0x0406` via `SSDT-FNKEYS`) |
| **F3** | Keyboard Backlight | Hardware EC Keyboard Backlight |
| **F4 / F5 / F6** | Mute / Vol- / Vol+ | Mute (`_Q0D` -> `0x0420`) / Vol- / Vol+ |
| **F7** | Mic Mute | `F17` (`_Q10` -> `0x0368`, reserved for Mic Mute / Shortcuts) |
| **F8** | Project / Desktop | `F18` (`Left Win + P` macro -> `0x0169`, bindable to **Mission Control**) |
| **F9** | Wi-Fi | `F16` (`_Q12` -> `0x0367`, bind in **Shortcuts.app** below) |
| **F10** | `|M|` | `F19` (`_Q13` -> `0x036A`, bindable to Launchpad / Shortcuts) |
| **F11** | `PrtSc` | `F13` (`0xe037` -> ADB `0x69`, bindable to Screenshot) |
| **F12** | `Ins` | Eject mapping disabled (`e052=0`) |

**10-Second Wi-Fi Toggle Setup for `F9`**: Open **Shortcuts.app** -> New Shortcut -> add **Set Wi-Fi** -> change *Turn On* to **Toggle** -> click Info (`ⓘ`) -> **Add Keyboard Shortcut** -> make sure **`Fn` LED is OFF** and press **`F9`** (registers as `F16`).

---

## Key Technical Fixes

### 1. Eliminating the ~14-Minute Boot Stall & EC AE_NO_MEMORY Storm
- **Root Cause**: Huawei `CurieG` ACPI firmware emits high-frequency `HWEC` `BPNT` / `_QB1` / `_QA0–_QA3` queries (`AE_NO_MEMORY`) and `ECEnabler` triggers lock contention under macOS on this EC.
- **Solution**:
  - [`Patches/ACPI/SSDT-HWEC-QUIET.dsl`](Patches/ACPI/SSDT-HWEC-QUIET.dsl) stubs noisy `_QB1`, `_QA0–_QA3`, and `BPNT` methods cleanly under `macOS` (`Darwin`).
  - [`Patches/ACPI/SSDT-BAT0.dsl`](Patches/ACPI/SSDT-BAT0.dsl) splits 16-bit/32-bit `HWEC` EC fields into standard 8-bit `NoLock` registers so `SMCBatteryManager.kext` works natively without `ECEnabler.kext`.
  - Combined with `NVMeFix.kext` on WD PC SN740, boot time dropped from ~14 minutes to **~7–12 seconds**.

### 2. Fixing SN6140 Warm-Reboot Left-Speaker Screech
- **Root Cause**:
  1. On macOS `Restart` (warm reboot), stock `VoodooHDA_BL` did not issue HDA AFG Reset (`0x7FF00`) during `powerup()` and lacked `systemWillShutdown()` / codec D3 teardown (`mute` + `Pin Control 0` + `EAPD 0` + `AFG Reset` + `D3`), leaving Conexant SN6140 (`0x14f11f87`) amplifiers active across BIOS reboot.
  2. Default `S0ixStandby` HPET comparator fixes triggered SN6140's HDA PC-Beep widget (`NID 18`).
- **Solution**:
  - Custom-patched [`VoodooHDA_BL.kext`](Patches/VoodooHDA_BL/README.md) ([`voodoohda-afg-reset-and-shutdown.patch`](Patches/VoodooHDA_BL/voodoohda-afg-reset-and-shutdown.patch)) adds AFG Reset on `powerup()`, explicit `0x10` DAC mute for `0x14f11f87`, and full `shutdownCodecs()` teardown in `systemWillShutdown()` / `stop()`.
  - `NodesToPatch` in `VoodooHDA_BL.kext/Contents/Info.plist` disables unused DAC `16` and beep `NID 18`, exposes `NID 22` as `Internal Speaker` (`Control=192`), and hides silent `NID 23`.
  - With `NID 18` disabled and the codec teardown patch in place, `S0ixStandby`'s default HPET comparator fix runs **silently** without `-s0ixnohpetfix`, unlocking full `SLP_S0` / `S0i3.0`.

### 3. S0ix Modern Standby (`PC10=99%`, `S0i3.0 ~98%`, `DC9`) on Raptor Lake-P
- **Ice Lake CPUID Spoof (`0x706E5`)**: Switching `Cpuid1Data` from Comet Lake (`0xA0655`, which capped XCPM at `CC6=99%` / `PC2=99%`) to Ice Lake (`E5060700 00000000 00000000 00000000`) immediately unlocked **`CC7=99%`** and **`PC10=99%`**.
- **Display `DC9` + No CSB Hang**: Built [`WhateverXe.kext`](Patches/WhateverXe/README.md) (`0.8.6`) from `brandonedley/WhateverXe` (`bmac/086-s0ix` @ `0995f79f`) with `-wex-s0-csb-resync -wex-d13-dc9-pwroff`, dropping Display 13 power wells to `0x0/0x0` (`DC_STATE_EN = 0x8`).
- **Full `S0i3.0` Deep Sleep**: Paired `SSDT-DEEPIDLE.aml` + `S0ixStandby.kext v0.10.5` (with default HPET comparator clearing active) + `DeepIdleInputWake.kext v1.1.1` (`-s0ixpwrbtnwake -s0ixecwake -s0ixwifipm -s0ixl12 -s0ixclkpm -s0ixacnortc`), achieving **`S0i2.0 1.060s` + `S0i3.0 50.160s` (`51.24s SLP_S0`)** and ~2s reliable clamshell/key/power-button wake (with `-s0ixacnortc` blocking AC RTC dark wakes and `debug=0x100` removed for daily stability).

### 4. MateBook Top-Row Hotkeys (`F1–F12`)
- While `F5` / `F6` work natively in hotkey mode, Huawei firmware emits WMI-only EC events for `F1` (`_Q0A`), `F2` (`_Q0B`), `F4` (`_Q0D`), `F7` (`_Q10`), `F9` (`_Q12`), and `F10` (`_Q13`), and sends a `Left Win + P` PS/2 macro for `F8`.
- [`Patches/ACPI/SSDT-FNKEYS.dsl`](Patches/ACPI/SSDT-FNKEYS.dsl) redirects `_Q0A/_Q0B/_Q0D/_Q10/_Q12/_Q13` under macOS to `\_SB.PC00.LPCB.PS2K` notifications (`0x0405/0x0406` Brightness, `0x0420` Mute, `F17/F16/F19`), while `VoodooPS2Keyboard`'s `Macro Inversion` maps `F8` to `F18` (bindable to Mission Control in Tahoe) and `e052=0` disables accidental Eject on `F12`.

---

## Repository Structure

```text
.
├── EFI/                              # Sanitized, pruned OpenCore EFI ready for GenSMBIOS
│   ├── BOOT/
│   └── OC/
├── Patches/
│   ├── ACPI/                         # Readable .dsl sources for custom SSDTs
│   ├── VoodooHDA_BL/                 # Warm-reboot AFG reset/shutdown patch & portable builder
│   └── WhateverXe/                   # Reproducible S0ix DC9/CSB build instructions
├── Upstream-Contributions/           # Ready-to-submit upstream PR / Issue / feedback drafts
├── README.md
├── README_CN.md
├── LICENSE
└── .gitignore
```

---

## Credits & Upstream Projects

- [Acidanthera](https://github.com/acidanthera): OpenCore, Lilu, VirtualSMC, NVMeFix, RestrictEvents, BrightnessKeys, BrcmPatchRAM
- [b00t0x](https://github.com/b00t0x/WhateverXe) & [brandonedley](https://github.com/brandonedley/WhateverXe): WhateverXe (`bmac/086-s0ix` DC9 & CSB resync fixes)
- [labrouss](https://github.com/labrouss/S0ixStandby): S0ixStandby, `SSDT-DEEPIDLE`, and DeepIdleInputWake
- [CloverHackyColor](https://github.com/CloverHackyColor/VoodooHDA): VoodooHDA (`VoodooHDA_BL`)
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C): VoodooI2C & VoodooI2CHID
- [OpenIntelWireless](https://github.com/OpenIntelWireless) & ForbiddenItlwm: Intel Wi-Fi & Bluetooth support
- [USBToolBox](https://github.com/USBToolBox): USBToolBox & UTBDefault
- [Dortania](https://dortania.github.io/OpenCore-Install-Guide/): OpenCore Install & ACPI Guides
