# CHXSDL3Engine test programs

Programs to test `SDL3`, `cCHXSDL3Engine` and its components.

## Layout

- `Basic/`: basic class/SDL smoke programs (`CHXSDL3Engine`, `CHXSDL3Window`,
  `CHXSDL3Renderer`, `CHXSDL3FPSManager`, `TestSDL3`, `TestSDL3Info`).
- `Components/`: visual/interactive engine component tests.
- `Primitives/`: visual/interactive renderer primitive tests.
- `Headless/`: non-interactive CHXTests suites and `uCHXTestJSON.pas`.
- `BinData/`: tracked runtime data copied to the generated `bin/` directory by
  the build scripts (Windows x64 DLLs, licenses and fonts).
- `Headless/PrimitiveTests/`: shared `uPrimPixel*` and `uSmoke*` family units.
- `Headless/CHXTests/`: CHXTests submodule.

Each category has `build.sh`, `Build.bat`, `fpcfg.cfg` and
`buildall.sh`/`BuildAll.bat`. Binaries are written to `Tests/bin/` and
units to `Tests/lib/` (shared by all categories).

## Compiling

_SDL3-for-Pascal_ is expected at `../SDL3` (submodule). CHXTests is expected
at `Headless/CHXTests` for headless suites. If submodules are missing, run
`git submodule update --init --recursive` from the repository root.

Compile one test from its category folder:

```sh
cd Basic
./build.sh CHXSDL3Engine.pas
```

```bat
cd Basic
Build.bat CHXSDL3Engine.pas
```

Compile all tests in every category (no execution):

```sh
./buildall.sh
```

The SDL3 library must be installed or available to the executable at runtime.
Tracked runtime data in `BinData/` (Windows x64 DLLs, licenses and fonts) is
copied into the generated `Tests/bin/` directory before compiling, preserving
its subdirectory structure. Deleting `bin/` and `lib/` is safe; the next build
restores the runtime files from `BinData/`.

## Headless suites

`TestConfig.pas`, `TestComponentsSetup.pas`, `TestScreenshot.pas`,
`TestFontBitmap.pas`, `TestFontDebug.pas`, `TestFontTTF.pas`,
`TestTypeHelpers.pas`, `TestSurface.pas`, `TestTexture.pas`, `TestButton.pas`,
`TestTextEdit.pas` and the per-family primitive suites `TestHeadlessLine.pas`,
`TestHeadlessRect.pas`, `TestHeadlessFrame.pas`,
`TestHeadlessCircle.pas`, `TestHeadlessEllipse.pas`,
`TestHeadlessRing.pas`, `TestHeadlessArc.pas`,
`TestHeadlessSegment.pas`, `TestHeadlessSector.pas`,
`TestHeadlessTriangle.pas`, `TestHeadlessQuad.pas`, `TestHeadlessPolygon.pas`,
`TestHeadlessRegPoly.pas`,
`TestHeadlessRndRect.pas` and `TestHeadlessMisc.pas` are non-interactive
CHXTests suites in `Headless/`.

`SmokePrimitives.pas` and `TestPrimitivesPixels.pas` remain as manual
aggregates of the `uSmoke*` and `uPrimPixel*` family units.

Compile and run the headless suites with:

```sh
cd Headless
./run_tests.sh
```

```bat
cd Headless
RunTests.bat
```

The runners set `SDL_VIDEODRIVER=dummy` unless the caller defines it, so
they also work on headless systems. Visual programs in `Basic/`,
`Components/` and `Primitives/` need a display.

CHXTests exit codes: `0` success, `1` failed assertion, `2` unexpected error,
`3` skipped or no cases executed. A requested JSON report that cannot be
saved also uses `2` when the tests passed.

### JSON reports

Every suite writes to the console. To also get a JSON report:

```sh
cd Headless
./build.sh TestConfig.pas
../bin/TestConfig --json ../bin/TestConfig.json
```

`--json=<file>` works too. Set `CHXTESTS_JSON` to do the same for every
suite from a runner; when its value is a directory, each suite writes
`<suite>.json` there (directories are created as needed). A file path is
used as-is, so the last suite overwrites earlier reports. Command line
arguments take precedence over the variable.

## Notes

- `TestHeadless*` suites combine the pixel and smoke units of one primitive
  family; the aggregate programs run every family in a single process.
- `SmokePrimitives.pas` checks renderer error handling/safety limits.
- `TestConfig.pas` checks defaults, INI serialization and CLI precedence.
- `TestComponentsSetup.pas` checks component setup/finish ownership.
- `TestScreenshot.pas` checks BMP screenshot capture to a temporary dir.
- `TestFontBitmap.pas` checks bitmap font rendering at pixel level.
- `TestFontDebug.pas` checks debug font measurement, alignment and clipping.
- `TestFontTTF.pas` checks TTF loading, UTF-8 measurement, color, alignment,
  clipping, lifecycle and error cases. It uses the bundled font in
  `BinData/Fonts/` (copied to `bin/Fonts/` with its license) and requires the
  SDL3_ttf runtime.
- `TestSurface.pas` checks `cCHXSDL3Surface`: creation and ownership, pixel
  access, surface state, copies/transforms, blits, BMP save/load and unloaded
  object safety, using a temporary directory next to the executable.
- `TestTexture.pas` checks `cCHXSDL3Texture`: creation and validation, SDL
  wrapping with/without conversion and ownership, surfaces and files, texture
  state, render-target stack and renderer state restoration, `TargetRect`,
  drawing modes (`Draw`, `DrawRect`, `DrawEx`, `DrawPartEx`, `DrawTiled`),
  slow pixel access, offline transforms with pixel checks and unloaded-object
  safety, using a temporary directory next to the executable.
- `TestButton.pas` checks `cCHXSDL3Button`: creation and minimum size,
  `AutoSize`, hover/pressed states from synthetic mouse and keyboard events,
  click/release/cancel semantics, disabled behavior, drawing into a target
  texture (background, border, glyph and caption) and font color restoration.
- `TestTypeHelpers.pas` checks `uCHXSDL3TypeHelpers`: float/byte colors and
  hue helpers, point operations, geometry and conversions, rect/vertex/segment
  helpers, implicit conversions, operators, serialization, specialized lists
  and their batch operations.
- `TestTextEdit.pas` checks `cCHXSDL3TextEdit`: creation, UTF-8 helpers,
  keyboard and mouse selection, editing and selection replacement, clipboard
  shortcuts, text-key capture, cursor visibility with long text, selection
  drawing and editing without a font.
- `Components/TestFontTTFVisual.pas` is an interactive visual test for
  `cCHXSDL3FontTTF` and `cCHXSDL3Label` (sizes, UTF-8, variable widths, RGBA
  colors, alpha, alignment, clipping and label components). It uses the
  bundled font copied to `bin/Fonts/`, requires SDL3_ttf and a display, and
  supports `--snapshot` (with `--screenshot-dir`/`--render software`) for a
  one-frame BMP capture.
- `Components/TestTextureVisual.pas` is an interactive visual test for
  `cCHXSDL3Texture` (stretch modes and alignment, color/alpha modulation,
  `DrawEx` rotation/flipping, `DrawTiled`, `DrawRect` and offline transforms).
  It supports `--snapshot` (with `--screenshot-dir`/`--render software`) for a
  one-frame BMP capture.
- `Components/TestButtonVisual.pas` is an interactive visual test for
  `cCHXSDL3Button` (all visual states, caption alignment, glyph/caption
  combinations, custom styles, padding/gap and `AutoSize`). It supports the
  same `--snapshot` options.
- `Components/TestTextEditVisual.pas` is an interactive visual test for
  `cCHXSDL3TextEdit` (basic editing, long text scrolling with the cursor
  visible, selection highlighting, focus borders and an empty field). It
  supports the same `--snapshot` options.
- `Components/TestFontDebugVisual.pas` and
  `Components/TestFontBitmapVisual.pas` are the visual tests for
  `cCHXSDL3FontDebug` and `cCHXSDL3FontBitmapGray`/`cCHXSDL3FontBitmapColor`
  (colors, alpha, measurement, fallback glyphs, alignment, clipping and
  label components). They use the bitmap atlases copied to `bin/Fonts/` and
  support the same `--snapshot` options; the bitmap test also shows the
  color-key behavior of `cCHXSDL3FontBitmapColor`.
- `TestPrimitivesPixels.pas` checks renderer primitives at pixel level.
