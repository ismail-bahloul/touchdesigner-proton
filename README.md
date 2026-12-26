# touchdesigner-proton

A Proton build to run [TouchDesigner](https://derivative.ca) on Linux.

It is [GE-Proton](https://github.com/GloriousEggroll/proton-ge-custom) 11-19 plus 24 small patches for what TouchDesigner needs: shared textures, NVIDIA TOPs, Engine COMP, webcam, fonts. No DLL to swap by hand, everything is built together. Wine Mono and Gecko are left out, Wine offers to download them if a plugin needs .NET or HTML.

> It was only tested on one PC so far. If you just want to use TouchDesigner, start with [TouchDesigner-Linux](https://github.com/ismail-bahloul/TouchDesigner-Linux).

## What was tested

TouchDesigner 2025.33230 and 2025.33500 on CachyOS, on a hybrid laptop.

| | NVIDIA RTX 3070 Laptop | AMD iGPU (RADV) |
|---|---|---|
| Python, Constant, Text | OK | OK |
| Web Render, with and without shared texture | OK | OK |
| Engine COMP | OK | OK |
| CUDA TOPs, Flex, Flow | OK | needs NVIDIA |
| Video Stream Out and In (NVENC, NVDEC) | OK | needs NVIDIA |
| Webcam | OK | not tested |

Also tested, 3 hours of a busy project on each GPU, and on NVIDIA only: audio, MIDI, VST3, Touch In and Out, a second screen.

Not tested: Intel GPUs, desktop AMD cards, other distros.

## Use it

[TouchDesigner-Linux](https://github.com/ismail-bahloul/TouchDesigner-Linux) 2.0 installs this build for you. There is nothing to set up by hand.

## Report a problem

Open an issue with your GPU, driver, distro, TouchDesigner version and the output of `selftest --full --json`. Please don't report bugs of this build to GE-Proton or Valve.

## Build it

You need podman, git, curl, autoconf, perl, python and about 25 GB of free space.

```bash
./prepare.sh   # get the sources and apply the patches
./build.sh     # build the archive
```

The result is in `/var/tmp/touchdesigner-proton/out`. Set `WORK` to use another folder. What each patch does is in [patches](patches/README.md).

## Credits

- [GloriousEggroll](https://github.com/GloriousEggroll/proton-ge-custom) for GE-Proton, and Valve, Wine, DXVK and everyone behind Proton.
- [KitsuneDev](https://github.com/KitsuneDev/daw-proton-ge) for DAW-GE-Proton, the Proton that TouchDesigner-Linux 1.x uses with `--runner proton11`. Four of the patches come from there.
- [SveSop](https://github.com/SveSop) for nvcuda and nvenc.
- [Camstraps](https://github.com/Camstraps/wine-native-file-picker) for the desktop file dialogs.

Not affiliated with Derivative, Valve or GE-Proton.

## License

The scripts are MIT. Each patch has the license of the project it changes: LGPL 2.1 or later for Wine, nvcuda and nvenc, zlib for DXVK, MIT for dxvk-nvapi. The source of a release is the GE-Proton tag and commits set in `config.sh`, plus the patches and scripts of the matching tag here.
