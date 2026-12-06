# WhateverXe S0ix Build Notes (Raptor Lake-P `8086:a7a0`)

The prebuilt [`EFI/OC/Kexts/WhateverXe.kext`](../../EFI/OC/Kexts/WhateverXe.kext) (`0.8.6`) in this repository is built from **`brandonedley/WhateverXe`** branch **`bmac/086-s0ix`** at commit `0995f79f` (`S0ix CSB resync + Display 13 DC9 power-well off` fixes).

## Why This Build Is Needed

Upstream `b00t0x/WhateverXe` experiences two blockers during Modern Standby (`S0ix`) on Alder Lake / Raptor Lake (`8086:a7a0`):
1. `EL-null` CSB pointer hang/panic on resume without `-wex-s0-csb-resync`.
2. Display 13 power wells (`PWR_WELL_CTL1/2`) remaining powered on instead of entering `DC9` (`DC_STATE_EN = 0x8`), which blocks panel power-down and clean eDP relight without `-wex-d13-dc9-pwroff`.

## Reproducing the Build

```bash
git clone --branch bmac/086-s0ix https://github.com/brandonedley/WhateverXe.git
git -C WhateverXe checkout 0995f79f

git clone https://github.com/acidanthera/MacKernelSDK.git WhateverXe/MacKernelSDK
git -C WhateverXe/MacKernelSDK checkout 05094e5e

git clone --branch 1.7.2 --depth 1 https://github.com/acidanthera/Lilu.git WhateverXe/Lilu

cd WhateverXe
python3 tools/build.py --release
```

Note: In `brandonedley/WhateverXe@0995f79f`, `tools/test.py` passes 224/225 unit tests; the mock `struct XE` in `tests/display13_shared_restore.py` omits `adlnOutputWiring` (which is present in `WhateverXe/kern_xe.hpp`), while `tgl_csb` and `display13_dc9_pwroff` pass and `tools/build.py --release` compiles cleanly.

## Verified Binary & Boot Arguments

- Included binary: [`EFI/OC/Kexts/WhateverXe.kext/Contents/MacOS/WhateverXe`](../../EFI/OC/Kexts/WhateverXe.kext/Contents/MacOS/WhateverXe)
- SHA256: `982a41cd98ee82a36131dec66b024ac120cd22536f2285e5b92d55ba815bf78b`
- Required `boot-args` flags (already configured in `EFI/OC/config.plist`):
  - `-wex-s0-csb-resync`
  - `-wex-d13-dc9-pwroff`
- Companion userspace installer required inside macOS for Metal/3D acceleration: `WhateverXe Graphics` (`0.4.5`, paired with `AMFIAnchor.kext` + `AMFIAnchorInjector.kext` and `-allow3d`).
