# CHXSDL3Engine test programs

Programs to test `SDL3`, `cCHXSDL3Engine` and its components.

## Layout

- `Basic/`: basic class/SDL smoke programs (`CHXSDL3Engine`, `CHXSDL3Window`,
  `CHXSDL3Renderer`, `CHXSDL3FPSManager`, `TestSDL3`, `TestSDL3Info`).
- `Components/`: visual/interactive engine component tests.
- `Primitives/`: visual/interactive renderer primitive tests.
- `Headless/`: non-interactive CHXTests suites and `uCHXTestJSON.pas`.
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

## Headless suites

`TestConfig.pas`, `TestComponentsSetup.pas`, `TestScreenshot.pas`,
`TestFontBitmap.pas` and the per-family primitive suites
`TestHeadlessLine.pas`, `TestHeadlessRect.pas`, `TestHeadlessFrame.pas`,
`TestHeadlessCircle.pas`, `TestHeadlessEllipse.pas`, `TestHeadlessTriangle.pas`,
`TestHeadlessQuad.pas`, `TestHeadlessPolygon.pas`, `TestHeadlessRegPoly.pas`,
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
- `TestPrimitivesPixels.pas` checks renderer primitives at pixel level.
