# Test runtime data

Runtime files needed by the test programs live here. The test build scripts
copy this directory into the generated, ignored `Tests/bin/` directory
preserving its structure, so the executable can find DLLs and fonts next to
itself even after `Tests/bin/` has been deleted.

- Windows x64 runtime DLLs (extracted from the official releases):
  - `SDL3.dll` from SDL3 3.4.22 (`SDL3-3.4.22-win32-x64.zip`).
  - `SDL3_image.dll` from SDL_image 3.4.10
    (`SDL3_image-3.4.10-win32-x64.zip`).
  - `SDL3_ttf.dll` from SDL_ttf 3.2.2 (`SDL3_ttf-3.2.2-win32-x64.zip`).
  - `libpng16-16.dll` from the SDL_image optional dependencies, needed by
    `SDL3_image.dll` for PNG support.
- `Licenses/`: license texts for the DLLs above.
- `Fonts/`: bundled DejaVu TTF test font with its license and the 8x8
  bitmap test atlases (`font8x8.bmp`, `font8x8_color.bmp`).

On Linux/Android, runtimes are normally provided by the system; the Windows
DLLs are copied there too but are harmless.
