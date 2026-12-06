# Upstream Issue / Platform Report Draft — `labrouss/S0ixStandby`

- **Target Repository**: `https://github.com/labrouss/S0ixStandby/issues`

---

## Suggested Issue Title

```text
[Platform Report] Huawei MateBook 16s 2023 (i9-13900H Raptor Lake-P) — DC9 + 2s wake working on macOS 26.7.3 + HPET/SN6140 PC-Beep finding
```

---

## Suggested Issue Body (Copy & Paste)

```markdown
### Hardware & Software Environment

- **Laptop**: Huawei MateBook 16s 2023 (`CurieG`)
- **CPU**: Intel Core i9-13900H (Raptor Lake-P)
- **iGPU**: Intel Iris Xe (`8086:a7a0`), `WhateverXe 0.8.6` (`brandonedley@0995f79f` `bmac/086-s0ix`) + `WhateverXe Graphics 0.4.5`
- **Audio Codec**: Conexant / Senary SN6140 (`0x14f11f87`, `SUBSYS_19E53291`) on Intel `8086:51ca` (`VoodooHDA_BL`)
- **Wi-Fi**: Intel AX211 CNVi (`8086:51f1`, `ForbiddenItlwm 0.5.4`)
- **NVMe**: WD PC SN740 (`NVMeFix.kext`)
- **macOS**: 26.7.3 (`Build 25G342`, Tahoe)
- **S0ix Stack**:
  - `S0ixStandby.kext` `v0.6.19`
  - `SSDT-DEEPIDLE.aml` (`v0.6.19`)
  - `DeepIdleInputWake.kext` `v1.1.1`
- **SMBIOS**: `MacBookPro16,2`
- **Relevant `boot-args`**:
  `-allow3d -disablegfxfirmware -igfxdvmt ctrsmt=full -ibtcompatbeta revpatch=sbvmm -wex-s0-csb-resync -wex-d13-dc9-pwroff -s0ixnohpetfix -s0ixpwrbtnwake -s0ixecwake -s0ixwifipm -s0ixl12 -s0ixclkpm s0ixfn=0x198`

---

### Observed Behavior & Telemetry

With the configuration above, Modern Standby (`Deep Idle`) sleep and wake work reliably across Apple menu sleep, clamshell lid close/open, spacebar wake, and power-button wake:

- **Display Power Wells & DC9**:
  - Drops from `PWR_WELL_CTL1=0x5405, PWR_WELL_CTL2=0xfc0f` (without `-wex-d13-dc9-pwroff`) to **`PWR_WELL_CTL1=0x0, PWR_WELL_CTL2=0x0, DC_STATE_EN=0x8 (DC9)`**.
  - Clean eDP panel relight on resume.
- **Wake Speed & Stability**:
  - `WakeTime: 2.050 sec` (`Wake from Deep Idle [CDNVA] : due to RTC/UserActivity Assertion`)
  - `new reports this boot: none` (zero `.gpuRestart`, zero `.panic`).
  - Spacebar (`DeepIdleInputWake`), power button (`-s0ixpwrbtnwake`), and clamshell EC GPE `0x6e` (`-s0ixecwake`) all wake cleanly.
- **Sanitized `s0ix-test.sh` Snapshot**:
  ```text
  kexts: WhateverXe (0.8.6) S0ixStandby (0.6.19)
        "Wi-Fi driver" = "00:14.3 8086:51f1: IOPCIEDeviceWrapper/AirportItlwm"
        "Sleep count" = 1
        "Last SLP_S0 blockers at halt" = ("CNVI")
        "Last C-state percent" = {"PC10"=0,"PC8"=0,"PC2"=99,"PC6"=0,"PC9"=0}
        "Last LPM substates" = "S0i2.0 0.000s, S0i3.0 0.000s (LPM_EN 0x9)"
        "Last wake source" = "RTC, GPE 0x6e (EC)"
  S0ix (SLP_S0): 0.0 % (0.0 s)
  ```

---

### Two Platform-Specific Findings Worth Documenting

1. **Default HPET comparator fix triggers continuous left-speaker PC-Beep on Conexant SN6140**:
   - Without `-s0ixnohpetfix`, `S0ixStandby`'s default HPET comparator modification interacts with Huawei's audio/beep routing (`0x14f11f87`, NID 18 PC-Beep widget) and causes a persistent left-speaker tone at boot.
   - Adding **`-s0ixnohpetfix`** immediately stops the HPET-triggered PC-Beep oscillation without affecting sleep/wake stability (and disabling NID 18 in `VoodooHDA_BL` `NodesToPatch` prevents spurious HDA beep paths as well).

2. **Remaining `SLP_S0` (`PC10`) blockers on this platform**:
   - `"CNVI"` (`00:14.3 8086:51f1` using `ForbiddenItlwm 0.5.4`) and **WD PC SN740** (`00:06.0 -> 01:00.0` `CLKREQ#`) currently hold package C-state residency at `PC2=99%` (`PC10=0%`, `SLP_S0=0s`) despite `-s0ixwifipm -s0ixl12 -s0ixclkpm`.
   - Even with `PC10=0`, having Display 13 enter `DC9` + `DeepIdleInputWake` already delivers ~2s reliable sleep/wake with clean clamshell and key/power-button resume.

Happy to provide sanitized IOReg or run further diagnostic tests if helpful for tracking Raptor Lake-P / CNVi / SN740 `SLP_S0` blockers!
```
