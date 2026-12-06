# Huawei MateBook 16s 2023 (`CurieG`) 黑苹果 EFI & 技术方案（macOS Tahoe）

[English](README.md) | **简体中文**

适用于 **华为 MateBook 16s 2023**（主板代号 `CurieG`，Intel Core i9-13900H）运行 **macOS 26.7.3 (Build 25G342, Tahoe)** 的完整 OpenCore EFI、自研 ACPI 补丁、S0ix 现代待机配置及热重启扬声器啸叫修复源码。

> [!IMPORTANT]
> 本仓库 [`EFI/OC/config.plist`](EFI/OC/config.plist) 中的个人三码（`MLB`、`SystemSerialNumber`、`SystemUUID`、`ROM`）已全部清空脱敏。使用前请务必用 GenSMBIOS 生成你自己的 `MacBookPro16,2` 序列号。

---

## 硬件配置

| 硬件模块 | 规格与驱动方案 |
| :--- | :--- |
| **机型 / 主板代号** | Huawei MateBook 16s 2023 (`CurieG`) |
| **处理器** | Intel Core i9-13900H（Raptor Lake-P，14 核 20 线程，`CpuTopologyRebuild` + `ctrsmt=full`） |
| **核显** | Intel Iris Xe Graphics（`8086:a7a0`，`WhateverXe 0.8.6` + `WhateverXe Graphics 0.4.5`） |
| **声卡 Codec** | Conexant / Senary SN6140（`0x14f11f87`，`SUBSYS_19E53291`），挂载于 Intel cAVS/HDA (`8086:51ca`) |
| **内置麦克风** | Intel SST DMIC（`8086:ae20`），物理直连 cAVS DSP |
| **无线网卡 / 蓝牙** | Intel Wi-Fi 6E AX211 CNVi（`8086:51f1`，`ForbiddenItlwm 0.5.4` + `IntelBluetoothFirmware`） |
| **固态硬盘** | WD PC SN740 NVMe（`NVMeFix.kext`） |
| **触控板 / 触摸屏** | 汇顶 Goodix I2C 触控板（`TPD0`, `GXTP7863`）与触摸屏（`TPL1`, `GXTP738X`） |
| **SMBIOS / OpenCore** | `MacBookPro16,2` · OpenCore `1.0.9`（`DBG-109-2026-11-08`） |
| **实测系统版本** | macOS 26.7.3（`25G342`, Tahoe） |

---

## 功能状态总览

| 功能项 | 状态 | 说明 |
| :--- | :--- | :--- |
| **CPU 变频与大小核调度** | 正常 | `SSDT-PLUG-ALT.aml`、`CpuTopologyRebuild.kext`、`ctrsmt=full`、超线程内核补丁 |
| **核显硬件加速与亮度调节** | 正常 | `WhateverXe 0.8.6`（`brandonedley@0995f79f`）+ `WhateverXe Graphics 0.4.5` + `-allow3d` |
| **快速启动（约 7–12 秒）** | 正常 | 消除 `HWEC` EC 风暴（`SSDT-HWEC-QUIET.aml`）与电池锁竞争（`SSDT-BAT0.aml`） |
| **电池电量与充电状态** | 正常 | `SSDT-BAT0.aml` 8-bit EC 拆域 + `SMCBatteryManager.kext`（无需 `ECEnabler`） |
| **内置双扬声器** | 正常 | 自编译补丁版 [`VoodooHDA_BL.kext`](Patches/VoodooHDA_BL/README.md)（`NodesToPatch` + AFG Reset 与 D3 关断）—— **冷开机与热重启全程零啸叫、零杂音** |
| **屏幕亮度快捷键与光感** | 正常 | `SSDT-PNLF.aml` + `BrightnessKeys.kext` + `SSDT-ALSD.aml` + `SMCLightSensor.kext` |
| **I2C 触控板与触摸屏** | 正常 | `SSDT-TPD0.aml` + `SSDT-TPL1.aml` + `SSDT-GPI0.aml` + `VoodooI2CHID.kext` |
| **内置键盘与 Fn 热键** | 正常 | `VoodooPS2Keyboard.kext` + `BrightnessKeys.kext` |
| **Wi-Fi 与蓝牙** | 正常 | `ForbiddenItlwm.kext` (`0.5.4`)、`IntelBluetoothFirmware`、`IntelBTPatcher`、`BlueToolFixup` |
| **USB 接口** | 正常 | `SSDT-USBX.aml`、`SSDT-USB-Reset.aml`、`USBToolBox.kext` + `UTBDefault.kext` |
| **S0ix 现代待机（睡眠/唤醒）** | 正常 | **完整进入 `PC10=99%` 与 `S0i3.0 ~98%`（`50.16s / 51.24s SLP_S0`），显示引擎 `DC9`（`PWR_WELL_CTL1/2 = 0x0/0x0`），唤醒约 2 秒，零 `.panic`/`.gpuRestart`**；支持合盖、空格键与电源键唤醒（Ice Lake `0x706E5` CPUID + `S0ixStandby v0.6.19` + `DeepIdleInputWake v1.1.1`）。 |
| **内置 DMIC 麦克风** | 不可用 | 物理上为 Intel SST `8086:ae20`（走 cAVS DSP，不走传统 HDA），目前缺少 Raptor Lake + Tahoe 开源驱动。建议使用 USB / 蓝牙 / 3.5mm 耳机麦；可关注 [`itsyvintsyspider/OhMyDSP`](https://github.com/itsyvintsyspider/OhMyDSP)。 |
| **指纹识别** | 不可用 | macOS 无第三方 PC 指纹传感器驱动支持。 |

---

## 快速上手指南

### 1. 写入你自己的 SMBIOS 三码
使用 [CorpNewt/GenSMBIOS](https://github.com/CorpNewt/GenSMBIOS) 生成一组 **`MacBookPro16,2`** 信息，填入 `EFI/OC/config.plist` 的 `PlatformInfo -> Generic` 中：
- `MLB`（替换 `YOUR_MLB_HERE`）
- `SystemSerialNumber`（替换 `YOUR_SERIAL_HERE`）
- `SystemUUID`（替换 `YOUR_SMUUID_HERE`）
- `ROM`（建议填写本机网卡 MAC 地址，当前为占位符 `112233445566`）

### 2. 安装 `WhateverXe Graphics` 用户态组件
配置启用了 `-allow3d`（搭配 `AMFIAnchor.kext` + `AMFIAnchorInjector.kext`）。进入系统后需安装对应版本的 **`WhateverXe Graphics 0.4.5`** 安装包以获得完整的 Metal / 3D 图形加速。

### 3. 推荐的 `pmset` 电源配置（S0ix 睡眠必须）
```bash
sudo pmset -a hibernatemode 0 standby 0 autopoweroff 0 powernap 0 tcpkeepalive 0 proximitywake 0 ttyskeepawake 0
```

### 4. 顶排快捷键与 `F9` Wi-Fi / `F7` 麦克风配置（`Fn` 灯切换双模式）
建议在系统设置中开启 **“将 F1、F2 等键用作标准功能键”**（或终端运行 `defaults write -g com.apple.keyboard.fnState -bool true`）：
- **`Fn` 灯亮**：整排直接作为标准 `F1–F12` 功能键使用。
- **`Fn` 灯灭**：作为华为物理图标热键使用，已通过 [`Patches/ACPI/SSDT-FNKEYS.dsl`](Patches/ACPI/SSDT-FNKEYS.dsl) 与 `VoodooPS2Keyboard` `Macro Inversion` 完成映射：

| 按键 | 键盘物理图标 | macOS 实际功能（`Fn` 灯灭） |
| :--- | :--- | :--- |
| **F1 / F2** | 亮度- / 亮度+ | 降低 / 提高屏幕亮度（`SSDT-FNKEYS` `_Q0A`/`_Q0B` -> `0x0405`/`0x0406`） |
| **F3** | 键盘背光 | EC 硬件控制键盘背光 |
| **F4 / F5 / F6** | 静音 / 音量- / 音量+ | 静音（`_Q0D` -> `0x0420`）/ 减小音量 / 增大音量 |
| **F7** | 麦克风 | `F17`（`_Q10` -> `0x0368`，预留给麦克风静音 / 快捷指令） |
| **F8** | `|□|` 投影/切桌面 | **`F18`**（拦截 `Left Win + P` 宏 -> `0x0169`，可在系统快捷键绑定调度中心） |
| **F9** | Wi-Fi | `F16`（`_Q12` -> `0x0367`，按下文在 **快捷指令** 绑定开关 Wi-Fi） |
| **F10** | `|M|` | `F19`（`_Q13` -> `0x036A`，可在系统快捷键/快捷指令绑定启动台） |
| **F11** | `PrtSc` | `F13`（`0xe037` -> ADB `0x69`，可绑定截屏） |
| **F12** | `Ins` | 已屏蔽误触发弹出光驱（`e052=0`） |

**10 秒给 `F9` 绑定 Wi-Fi 开关**：打开 macOS **「快捷指令 (Shortcuts)」** -> 新建快捷指令 -> 搜索添加 **「设定无线局域网」** -> 把「打开」改为 **「切换 (Toggle)」** -> 点击右上角 **`ⓘ` 详情** -> **添加键盘快捷键** -> 在 **`Fn` 灯熄灭** 状态下按下 **`F9`**（系统识别为 `F16`）即可一键开关 Wi-Fi。

---

## 核心技术难点与修复思路

### 1. 解决 ~14 分钟开机卡死与华为 EC 查询风暴
- **根因**：华为 `CurieG` BIOS 在 macOS 下会触发高频 `HWEC` `BPNT` / `_QB1` / `_QA0–_QA3` 查询（引发大量 `AE_NO_MEMORY` 日志），同时使用 `ECEnabler` 在该机型上极易产生 EC 锁竞争。
- **方案**：
  - [`Patches/ACPI/SSDT-HWEC-QUIET.dsl`](Patches/ACPI/SSDT-HWEC-QUIET.dsl)：仅在 `Darwin`（macOS）环境下屏蔽喧闹的 `_QB1`、`_QA0–_QA3` 与 `BPNT`。
  - [`Patches/ACPI/SSDT-BAT0.dsl`](Patches/ACPI/SSDT-BAT0.dsl)：采用标准 `NoLock` + 8-bit EC 拆域方案原生支持 `SMCBatteryManager.kext`，彻底移除 `ECEnabler.kext`。
  - 配合 `NVMeFix.kext`（WD SN740 TRIM/电源优化），启动时间从约 14 分钟缩短至 **7–12 秒**。

### 2. 彻底解决 SN6140 热重启左喇叭啸叫
- **根因**：
  1. 从 macOS 点击“重新启动”进行热重启时，主板不会对声卡断电。原版 `VoodooHDA_BL` 既未在 `powerup()` 前发送标准 HDA AFG Reset（`0x7FF00`），也未实现 `systemWillShutdown()` / 完整 `D3` 关断流程，导致 Conexant SN6140 (`0x14f11f87`) 的残余功放/EAPD 状态带入固件与引导阶段，引发开机持续低频啸叫。
  2. `S0ixStandby` 默认的 HPET comparator 修复会误触发 SN6140 的 PC-Beep 节点（`NID 18`）。
- **方案**：
  - 编译并打包了补丁版 [`VoodooHDA_BL.kext`](Patches/VoodooHDA_BL/README.md)（补丁见 [`voodoohda-afg-reset-and-shutdown.patch`](Patches/VoodooHDA_BL/voodoohda-afg-reset-and-shutdown.patch)）：在 `powerup()` 发送两次 AFG Reset（`0x7FF00`）并对 SN6140 强制静音闲置 DAC `0x10`；新增幂等 `shutdownCodecs()` 挂载于 `systemWillShutdown()` 与 `stop()`，静音全部输出节点、关闭 Pin Control/EAPD、复位 AFG 并切入 `D3`。
  - `Info.plist` 内 `NodesToPatch` 禁用 DAC `16` 与蜂鸣器 `NID 18`，将工作正常的扬声器路径 `NID 22` 映射为单个干净的 `Apple扬声器端口`（`Control=192`），屏蔽无声的 `NID 23`。
  - 在完成 `NID 18` 禁用与 D3 关断补丁后，**无需 `-s0ixnohpetfix`**，可安全启用 `S0ixStandby` 默认的 HPET 比较器清理以解锁最深层 `S0i3.0`。

### 3. Raptor Lake-P 平台 S0ix 现代待机（`PC10=99%`、`S0i3.0 ~98%`、`DC9`）
- **Ice Lake CPUID 仿冒（`0x706E5`）**：将 `Cpuid1Data` 从 Comet Lake（`0xA0655`，会导致 XCPM 卡在 `CC6=99% / PC2=99%`）切换为 Ice Lake（`E5060700 00000000 00000000 00000000`）后，直接解锁 **`CC7=99%`** 与 **`PC10=99%`**。
- **显示引擎 `DC9` 与消除唤醒卡死**：基于 `brandonedley/WhateverXe`（`bmac/086-s0ix` @ `0995f79f`）编译 [`WhateverXe.kext`](Patches/WhateverXe/README.md)（`0.8.6`），启用 `-wex-s0-csb-resync -wex-d13-dc9-pwroff`，睡眠时 Display 13 电源域降至 `0x0/0x0`（`DC_STATE_EN = 0x8`）。
- **完整 `S0i3.0` 深度休眠**：搭配 `SSDT-DEEPIDLE.aml` + `S0ixStandby.kext v0.6.19`（默认开启 HPET 比较器清理）+ `DeepIdleInputWake.kext v1.1.1`（`-s0ixpwrbtnwake -s0ixecwake -s0ixwifipm -s0ixl12 -s0ixclkpm`），实测 **`S0i2.0 1.060s` + `S0i3.0 50.160s`（`51.24s SLP_S0`）**，合盖、空格键与电源键约 2 秒快速唤醒。

### 4. 顶排快捷键（`F1–F12`）与双模切换适配
- 华为固件在热键模式下 `F5` / `F6` 原生可用，但 `F1`（`_Q0A`）、`F2`（`_Q0B`）、`F4`（`_Q0D`）、`F7`（`_Q10`）、`F9`（`_Q12`）、`F10`（`_Q13`）只发送私有 WMI EC 查询，而 `F8` 发送 `Left Win + P` PS/2 宏组合键。
- 通过 [`Patches/ACPI/SSDT-FNKEYS.dsl`](Patches/ACPI/SSDT-FNKEYS.dsl) 在 `Darwin` 下将上述 EC 事件转发至 `\_SB.PC00.LPCB.PS2K`（`0x0405/0x0406` 亮度、`0x0420` 静音、`F17/F16/F19`），配合 `VoodooPS2Keyboard` `Macro Inversion` 将 `F8` 转为可在 Tahoe 绑定调度中心的 `F18` 并禁用 `F12` (`e052=0`) 弹出动作，同时配合系统 `fnState = true` 实现 `Fn` 灯亮/灭双模式切换。

---

## 仓库目录结构

```text
.
├── EFI/                              # 已精简与脱敏的 OpenCore EFI（替换三码后可直接测试）
│   ├── BOOT/
│   └── OC/
├── Patches/
│   ├── ACPI/                         # 自研定制 SSDT 的可读 .dsl 源码
│   ├── VoodooHDA_BL/                 # 热重启 AFG 复位/关断源码补丁与可移植构建脚本
│   └── WhateverXe/                   # S0ix DC9 / CSB 修复版 WhateverXe 0.8.6 编译复现说明
├── Upstream-Contributions/           # 面向 VoodooHDA / S0ixStandby / WhateverXe 上游的 PR/Issue 英文草稿
├── README.md
├── README_CN.md
├── LICENSE
└── .gitignore
```

---

## 致谢与上游项目

- [Acidanthera](https://github.com/acidanthera)：OpenCore, Lilu, VirtualSMC, NVMeFix, RestrictEvents, BrightnessKeys, BrcmPatchRAM
- [b00t0x](https://github.com/b00t0x/WhateverXe) & [brandonedley](https://github.com/brandonedley/WhateverXe)：WhateverXe（`bmac/086-s0ix` DC9 与 CSB 同步修复）
- [labrouss](https://github.com/labrouss/S0ixStandby)：S0ixStandby、`SSDT-DEEPIDLE` 与 DeepIdleInputWake
- [CloverHackyColor](https://github.com/CloverHackyColor/VoodooHDA)：VoodooHDA (`VoodooHDA_BL`)
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C)：VoodooI2C & VoodooI2CHID
- [OpenIntelWireless](https://github.com/OpenIntelWireless) & ForbiddenItlwm：Intel 无线网卡与蓝牙驱动
- [USBToolBox](https://github.com/USBToolBox)：USBToolBox & UTBDefault
- [Dortania](https://dortania.github.io/OpenCore-Install-Guide/)：OpenCore 与 ACPI 配置指南
