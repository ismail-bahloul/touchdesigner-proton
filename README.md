# touchdesigner-proton

A Proton build to run [TouchDesigner](https://derivative.ca) on Linux.

It is [GE-Proton](https://github.com/GloriousEggroll/proton-ge-custom) 11-19 plus 19 small patches for what TouchDesigner needs: shared textures, NVIDIA TOPs, Engine COMP, webcam, fonts. No DLL to swap by hand, everything is built together.

> **This is a beta.** It was only tested on one PC. If you just want to use TouchDesigner, start with [TouchDesigner-Linux](https://github.com/ismail-bahloul/TouchDesigner-Linux).

## What was tested

TouchDesigner 2025.33500 on CachyOS, on a hybrid laptop.

| | NVIDIA RTX 3070 Laptop | AMD iGPU (RADV) |
|---|---|---|
| Python, Constant, Text | OK | OK |
| Web Render, with and without shared texture | OK | OK |
| Engine COMP | OK | OK |
| CUDA TOPs, Flex, Flow | OK | needs NVIDIA |
| Video Stream Out and In (NVENC, NVDEC) | OK | needs NVIDIA |
| Webcam | OK | not tested |

Not tested: Intel GPUs, desktop AMD cards, other distros, other TouchDesigner versions, long sessions.

## Try it

The easy way is the [v2.0 beta of TouchDesigner-Linux](https://github.com/ismail-bahloul/TouchDesigner-Linux/issues/59), it installs this build for you.

If you already have an install made with `--runner proton11` (TouchDesigner-Linux 1.11 or newer), you can also try the archive by hand. These steps work on a copy, your current install is not touched.

Download the archive and its checksum from the [releases](https://github.com/ismail-bahloul/touchdesigner-proton/releases), then from that folder:

```bash
sha256sum -c TD-Proton11-19-beta3.sha256

BETA=~/.local/share/touchdesigner-beta
cp -a --reflink=auto ~/.local/share/touchdesigner-linux "$BETA"
mv "$BETA/runner" "$BETA/runner-old"
mkdir "$BETA/runner"
tar xzf TD-Proton11-19-beta3.tar.gz -C "$BETA/runner" --strip-components=1
cp -a "$BETA/runner-old/bin" "$BETA/runner/"

TD_BASE_DIR="$BETA" touchdesigner
```

Check that it renders:

```bash
TD_BASE_DIR="$BETA" touchdesigner selftest --full
```

Don't run `touchdesigner update` on the copy, it would install files made for another Proton. To go back, delete `~/.local/share/touchdesigner-beta`.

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

Not affiliated with Derivative, Valve or GE-Proton.

## License

The scripts are MIT. Each patch has the license of the project it changes: LGPL 2.1 or later for Wine, nvcuda and nvenc, zlib for DXVK, MIT for dxvk-nvapi. The source of a release is the GE-Proton tag and commits set in `config.sh`, plus the patches and scripts of the matching tag here.
