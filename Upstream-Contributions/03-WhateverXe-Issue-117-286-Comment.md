# Upstream Comment Draft — `b00t0x/WhateverXe` (Issue #117 / #286)

- **Target Issues**:
  - `https://github.com/b00t0x/WhateverXe/issues/117` (Sleep/Wake / S0ix)
  - `https://github.com/b00t0x/WhateverXe/issues/286` (Alder Lake / Raptor Lake S0ix & Display Power Wells)

---

## Suggested Comment Body (Copy & Paste)

```markdown
Confirming successful **S0ix Modern Standby + Display DC9** results on **Raptor Lake-P (`8086:a7a0`, Intel Core i9-13900H)** using **`brandonedley/WhateverXe`** branch `bmac/086-s0ix` commit **`0995f79f`** (`0.8.6`)!

### Environment
- **Laptop**: Huawei MateBook 16s 2023 (`CurieG`)
- **CPU / iGPU**: Core i9-13900H / Intel Iris Xe (`8086:a7a0`)
- **OS**: macOS 26.7.3 (`Build 25G342`, Tahoe)
- **Graphics Stack**: `WhateverXe 0.8.6` (`0995f79f`) + `WhateverXe Graphics 0.4.5` (`-allow3d`)
- **S0ix Companion**: `S0ixStandby v0.6.19` + `SSDT-DEEPIDLE` + `DeepIdleInputWake v1.1.1`
- **Relevant flags**: `-wex-s0-csb-resync -wex-d13-dc9-pwroff`

### Results
1. **Resolves CSB wake panic (`EL-null`)**: `-wex-s0-csb-resync` eliminates S0ix resume GPU hang/panic.
2. **Display 13 enters `DC9` cleanly**:
   - Before (`bmac/086-s0ix` without `-wex-d13-dc9-pwroff`): `PWR_WELL_CTL1=0x5405, PWR_WELL_CTL2=0xfc0f`
   - After (`-wex-s0-csb-resync -wex-d13-dc9-pwroff`): **`PWR_WELL_CTL1=0x0, PWR_WELL_CTL2=0x0, DC_STATE_EN=0x8 (DC9)`**
3. **Clean eDP relight & stability**:
   - Verified across `pmset sleepnow`, clamshell lid close/open, spacebar wake, and power-button wake.
   - Wake time ~**2.05s** (`Wake from Deep Idle [CDNVA]`), **zero `.gpuRestart` or `.panic` reports**.

### Minor Build/Test Note on `0995f79f`
When running `python3 tools/test.py` on `brandonedley/WhateverXe@0995f79f`, 224/225 unit tests pass (`tgl_csb` and `display13_dc9_pwroff` pass); only `tests/display13_shared_restore.py` failed in the mock because its mock `struct XE` omitted `adlnOutputWiring` (which exists in `WhateverXe/kern_xe.hpp`). `python3 tools/build.py --release` compiles cleanly and works on hardware.
```
