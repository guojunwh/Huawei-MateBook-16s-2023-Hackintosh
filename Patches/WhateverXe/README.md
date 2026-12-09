# WhateverXe S0ix + External Display Build Notes (Raptor Lake-P `8086:a7a0`)

The prebuilt [`EFI/OC/Kexts/WhateverXe.kext`](../../EFI/OC/Kexts/WhateverXe.kext) (`0.8.6`) in this repository is built from **`brandonedley/WhateverXe`** branch **`bmac/086-s0ix`** at commit `0995f79f` (`S0ix CSB resync + Display 13 DC9 power-well off` fixes), with both community Display 13 external-display fixes applied on top:
1. [WhateverXe #268](https://github.com/b00t0x/WhateverXe/issues/268) (`xtadg/WhateverXe@aa9ddc2`): Native HDMI 8-bit RGB (`<= 340 MHz`) EDID sanitizer.
2. [WhateverXe #297](https://github.com/b00t0x/WhateverXe/issues/297) (`coolchenK/WhateverXe@fix/display13-external-mbus-hidpi-and-wm`): Display 13 MBUS 2x2 slice-pair power, GPU-scaled HiDPI logical buffer handling, and pipe-scaler WM / 2-PPC CDCLK fixes.

## Why This Build Is Needed

1. **S0ix Modern Standby (`8086:a7a0`)**:
   - Eliminates `EL-null` CSB pointer hang/panic on resume (`-wex-s0-csb-resync`).
   - Releases Display 13 power wells into `DC9` (`-wex-d13-dc9-pwroff`) for clean eDP relight and `PC10=99%` / `S0i3.0`.
2. **External HDMI Monitor Corruption (`#268`)**:
   - Sanitizes native HDMI (`TMDS`) EDID blocks on the fly to pure **8-bit RGB (`<= 340 MHz`)**, preventing garbled/purple screens when external monitors advertise `YCbCr 4:4:4 / 4:2:2` or Deep Color (`>8 bpc`) modes (can be bypassed anytime with `-wex-hdmi-raw-edid`).

## Reproducing the Build

```bash
git clone --branch bmac/086-s0ix https://github.com/brandonedley/WhateverXe.git
git -C WhateverXe checkout 0995f79f

# Apply #268 HDMI 8-bit RGB EDID sanitizer patch
curl -fsSL https://github.com/xtadg/WhateverXe/commit/aa9ddc2.patch -o hdmi-edid.patch
git -C WhateverXe apply --exclude=tests/fixtures/boot_argument_names.json hdmi-edid.patch

# Apply #297 Display 13 MBUS slice-pair, GPU HiDPI & pipe-scaler WM fixes
curl -fsSL https://github.com/coolchenK/WhateverXe/compare/main...coolchenK:WhateverXe:fix/display13-external-mbus-hidpi-and-wm.patch -o d13-ext.patch
git -C WhateverXe apply d13-ext.patch

git clone https://github.com/acidanthera/MacKernelSDK.git WhateverXe/MacKernelSDK
git -C WhateverXe/MacKernelSDK checkout 05094e5e

git clone --branch 1.7.2 --depth 1 https://github.com/acidanthera/Lilu.git WhateverXe/Lilu
mkdir -p WhateverXe/Lilu.kext/Contents/Resources
ln -sfn "$(pwd)/WhateverXe/Lilu/Lilu/Headers" WhateverXe/Lilu.kext/Contents/Resources/Headers
ln -sfn "$(pwd)/WhateverXe/Lilu/Lilu/Library" WhateverXe/Lilu.kext/Contents/Resources/Library

cd WhateverXe
python3 tools/build.py --release
```

## Verified Binary & Boot Arguments

- Included binary: [`EFI/OC/Kexts/WhateverXe.kext/Contents/MacOS/WhateverXe`](../../EFI/OC/Kexts/WhateverXe.kext/Contents/MacOS/WhateverXe)
- SHA256: `0f62431cc773bb7009fad3fc5019c054467c294aa13c045fbaed1f0d213e9d91`
- Required `boot-args` flags (already configured in `EFI/OC/config.plist`):
  - `-wex-s0-csb-resync`
  - `-wex-d13-dc9-pwroff`
- Companion userspace installer required inside macOS for Metal/3D acceleration: `WhateverXe Graphics` (`0.4.5`, paired with `AMFIAnchor.kext` + `AMFIAnchorInjector.kext` and `-allow3d`).
