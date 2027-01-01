# Patches

Applied on top of GE-Proton 11-19, in this order. Each file starts with a short explanation.

## Wine

| Patch | Fixes | From |
|---|---|---|
| 01 dwrite glyph bitmap cache | Hangs on the splash screen and crashes when drawing text | KitsuneDev |
| 02 dwrite fonts directory | Web Render crash when a font is missing from the registry | KitsuneDev |
| 03 NVIDIA driver info | Hardware video decoding is turned off | KitsuneDev |
| 04 qcap release on stop | The webcam stays busy after Video Device In is turned off | TouchDesigner-Linux |
| 05 keyed mutex | Flex, Flow and Web Render shared textures | TouchDesigner-Linux |
| 06 device memory requirements | Engine COMP crash on AMD | TouchDesigner-Linux |
| 07 D3D12 fence from another process | Engine COMP crash on NVIDIA | new, 11-19 only |
| 08 mixed semaphores | Engine COMP crash on AMD | new, 11-19 only |
| 09 glyph bounds | Cut letters (p, g, j, y) in TouchDesigner's interface | new |
| 10 geometry outline | Text SOP is empty with extrusion or closed polygons | new |
| 11 desktop deadlock | Installer or TouchDesigner never starts, stuck before the first window | new |
| 12 shared DLL sections | Web Render uses 2 GB per web page, about half with this | new |
| 13 MIDI to software synths | MIDI Out sends nothing to synths like FluidSynth | new |
| 14 Noto CJK | One to two minutes of black screen at the first start when Noto Sans CJK is installed | new |
| 15 Wine Mono on demand | Wine downloads and installs Mono in every new prefix, now that it isn't in the build | new |
| 16 desktop file dialog | Wine's old file dialog. TouchDesigner now opens the one of your desktop. `PROTON_USE_PORTAL_FILE_DIALOG=0` goes back | new, from [wine-native-file-picker](https://github.com/Camstraps/wine-native-file-picker) |
| 17 screen capture | Screen Grab is black on Wayland. The desktop now asks which screen to share. `PROTON_USE_PORTAL_SCREENCAST=0` turns it off | new |
| 18 descriptor pools in use | "Vulkan Device Error" when a Spectrum TOP is deleted | new |
| 19 stale KWin work area | TouchDesigner opens behind the panel after the screen scale was changed on KDE | new |

07 and 08 fix the D3D12 fence code that was added in GE-Proton 11-19. Older versions don't need them.

## Proton

| Patch | Why | From |
|---|---|---|
| 01 no Mono, Gecko, Xalia | TouchDesigner doesn't use them: 500 MB less on disk. Wine offers to download Mono or Gecko if a program needs them | new |
| 02 portal-file-chooser | The part of the desktop file dialog that talks to the portal | wine-native-file-picker |

## DXVK, NVAPI, CUDA and NVENC

| Patch | Fixes | From |
|---|---|---|
| dxvk 01 keyed mutex flush | Shared textures with old content | KitsuneDev |
| dxvk 02 shared buffers | NVIDIA Flex | TouchDesigner-Linux |
| dxvk 03 NT handles | Web Render is black with Use Shared Texture | TouchDesigner-Linux |
| dxvk-nvapi 01 Flex query | NVIDIA Flex crash | TouchDesigner-Linux |
| nvcuda 01 D3DKMT | NVIDIA CUDA TOPs | TouchDesigner-Linux |
| nvenc 01 input formats | Video Stream Out can't encode | TouchDesigner-Linux |

The full story and measurements are in the [TouchDesigner-Linux patch notes](https://github.com/ismail-bahloul/TouchDesigner-Linux/blob/main/patches/README.md).
