#!/usr/bin/env python3
"""Portable build script for patched VoodooHDA_BL.kext (x86_64, macOS 10.15+ / Tahoe)."""
import argparse
import os
import shutil
import subprocess
import tempfile
from pathlib import Path


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Build VoodooHDA_BL.kext from CloverHackyColor/VoodooHDA source and MacKernelSDK."
    )
    parser.add_argument(
        "--src",
        required=True,
        type=Path,
        help="Path to VoodooHDA repository root (containing tranc/).",
    )
    parser.add_argument(
        "--sdk",
        required=True,
        type=Path,
        help="Path to MacKernelSDK root (commit 3f750085caa17ec3a7880f11c11bf4f48cd6a164).",
    )
    parser.add_argument(
        "--plist",
        required=True,
        type=Path,
        help="Path to Info.plist to copy into VoodooHDA_BL.kext/Contents/Info.plist.",
    )
    parser.add_argument(
        "--out",
        default=Path("./VoodooHDA_BL.kext"),
        type=Path,
        help="Output kext bundle path (default: ./VoodooHDA_BL.kext).",
    )
    parser.add_argument(
        "--version",
        default="3.7.1",
        help="Kext version string embedded in KMOD_EXPLICIT_DECL (default: 3.7.1).",
    )
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    tranc_dir = args.src.resolve() / "tranc"
    sdk_dir = args.sdk.resolve()
    plist_path = args.plist.resolve()
    out_kext = args.out.resolve()

    if not tranc_dir.is_dir():
        raise SystemExit(f"Invalid --src (missing tranc/): {args.src}")
    if not (sdk_dir / "Headers").is_dir() or not (sdk_dir / "Library" / "x86_64" / "libkmod.a").is_file():
        raise SystemExit(f"Invalid --sdk (missing Headers or libkmod.a): {sdk_dir}")
    if not plist_path.is_file():
        raise SystemExit(f"Missing --plist: {plist_path}")

    shutil.rmtree(out_kext, ignore_errors=True)
    (out_kext / "Contents" / "MacOS").mkdir(parents=True)

    sources = [
        ("AppleAudioClip.cpp", ["-Wno-unused-function", "-fvisibility=hidden"]),
        ("TigerAdditionals.cpp", []),
        ("PCMBlitterLib.cpp", ["-fvisibility=hidden"]),
        ("PCMBlitterLibX86.cpp", ["-fvisibility=hidden"]),
        ("IOAudioFamily/BigNum128.cpp", []),
        ("IOAudioFamily/IOAudioControl.cpp", []),
        ("IOAudioFamily/IOAudioControlUserClient.cpp", []),
        ("IOAudioFamily/IOAudioDevice.cpp", []),
        ("IOAudioFamily/IOAudioEngine.cpp", []),
        ("IOAudioFamily/IOAudioEngineMixer.cpp", []),
        ("IOAudioFamily/IOAudioEngineUserClient.cpp", []),
        ("IOAudioFamily/IOAudioLevelControl.cpp", []),
        ("IOAudioFamily/IOAudioPort.cpp", []),
        ("IOAudioFamily/IOAudioSelectorControl.cpp", []),
        ("IOAudioFamily/IOAudioStream.cpp", []),
        ("IOAudioFamily/IOAudioTimeIntervalFilter.cpp", []),
        ("IOAudioFamily/IOAudioToggleControl.cpp", []),
        ("VoodooHDAFramebufferNotifier.cpp", []),
        ("AppleALCPinConfigs.cpp", []),
        ("Parser.cpp", []),
        ("VoodooHDADevice.cpp", []),
        ("VoodooHDAEngine.cpp", []),
        ("VoodooHDAUserClient.cpp", []),
        ("Tables.c", []),
        ("NotificationExtra.cpp", []),
    ]

    with tempfile.TemporaryDirectory(prefix="voodoohda_bl_") as tmp_str:
        tmp = Path(tmp_str)
        obj_dir = tmp / "obj"
        inc_override = tmp / "include_override"
        (inc_override / "IOKit").mkdir(parents=True)
        obj_dir.mkdir(parents=True)

        # Ensure <IOKit/audio/...> resolves to bundled VoodooHDA IOAudioFamily headers
        os.symlink(tranc_dir / "IOAudioFamily", inc_override / "IOKit" / "audio")

        kmod_c = obj_dir / "VoodooHDA_BL_info.c"
        kmod_c.write_text(
            f"""#include <mach/mach_types.h>
extern kern_return_t _start(kmod_info_t *ki, void *data);
extern kern_return_t _stop(kmod_info_t *ki, void *data);
__attribute__((visibility("default"))) KMOD_EXPLICIT_DECL(org.voodoo.driver.VoodooHDA, "{args.version}", _start, _stop)
__private_extern__ kmod_start_func_t *_realmain = 0;
__private_extern__ kmod_stop_func_t *_antimain = 0;
__private_extern__ int _apple_kext_startup = 0;
""",
            encoding="utf-8",
        )

        common_flags = [
            "-arch", "x86_64",
            "-O3",
            "-mkernel",
            "-D_FORTIFY_SOURCE=0",
            "-fno-stack-protector",
            "-fno-builtin",
            "-fno-asynchronous-unwind-tables",
            "-mno-red-zone",
            "-nostdinc",
            "-DKERNEL",
            "-DKERNEL_PRIVATE",
            "-DDRIVER_PRIVATE",
            "-DAPPLE",
            "-DNeXT",
            "-D__APPLE__",
            "-D__MACH__",
            "-DMULTICHANNEL",
            "-DDP_AUDIO",
            "-msse4",
            "-mmacosx-version-min=10.15",
            f"-I{inc_override}",
            f"-I{sdk_dir / 'Headers'}",
            f"-I{tranc_dir}",
            f"-I{tranc_dir / 'IOAudioFamily'}",
            "-Wall",
            "-Wextra",
            "-Wno-unused-parameter",
            "-Wno-pointer-sign",
            "-Wno-deprecated-declarations",
        ]

        objects = []
        kmod_o = obj_dir / "VoodooHDA_BL_info.o"
        subprocess.run(["xcrun", "clang", *common_flags, "-c", str(kmod_c), "-o", str(kmod_o)], check=True)
        objects.append(kmod_o)

        for rel, extra in sources:
            src_path = tranc_dir / rel
            obj_path = obj_dir / f"{Path(rel).stem}.o"
            is_c = src_path.suffix == ".c"
            compiler = "clang" if is_c else "clang++"
            lang_flags = [] if is_c else ["-fapple-kext", "-fno-exceptions", "-fno-rtti", "-std=gnu++17"]
            cmd = ["xcrun", compiler, *common_flags, *lang_flags, *extra, "-c", str(src_path), "-o", str(obj_path)]
            subprocess.run(cmd, check=True)
            objects.append(obj_path)

        exe = out_kext / "Contents" / "MacOS" / "VoodooHDA_BL"
        ld_cmd = [
            "xcrun", "ld",
            "-arch", "x86_64",
            "-kext",
            "-undefined", "dynamic_lookup",
            "-no_fixup_chains",
            "-macos_version_min", "10.15",
            "-o", str(exe),
            *[str(o) for o in objects],
            str(sdk_dir / "Library" / "x86_64" / "libkmod.a"),
        ]
        subprocess.run(ld_cmd, check=True)
        subprocess.run(["xcrun", "strip", "-S", str(exe)], check=True)
        shutil.copy2(plist_path, out_kext / "Contents" / "Info.plist")
        print(f"Built successfully: {exe}")


if __name__ == "__main__":
    main()
