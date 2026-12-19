# CHXSDL3Engine

A small 2D game engine for Free Pascal / Object Pascal built on top of
[SDL3](https://www.libsdl.org/) through the
[SDL3-for-Pascal](https://github.com/PascalGameDevelopment/SDL3-for-Pascal)
bindings.

CHXSDL3Engine provides:

- A ready-to-use application/game loop (`cCHXSDL3Engine`).
- Window, renderer and logical-presentation management (`cCHXSDL3Window`).
- An extended 2D renderer with primitives: points, lines, triangles,
  rectangles, polygons, circles, ellipses, rounded rectangles, etc.
  (`cCHXSDL3Renderer`).
- A component base class with focus and event routing
  (`caCHXSDL3Component`).
- A simple FPS manager (`cCHXSDL3FPSManager`).
- A small INI-based configuration class (`cCHXSDL3Config`).
- Font abstraction (`caCHXSDL3Font`) with debug, bitmap and SDL3_ttf
  TrueType/OpenType implementations (`cCHXSDL3FontDebug`,
  `cCHXSDL3FontBitmap*`, `cCHXSDL3FontTTF`).
- An RAII surface wrapper (`cCHXSDL3Surface`) for creating, inspecting,
  transforming, blitting and saving `SDL_Surface` images (BMP/PNG loading
  uses `SDL_LoadSurface`, available since SDL 3.4).
- An RAII texture wrapper (`cCHXSDL3Texture`) over target `RGBA32` textures
  with alignment/stretch/offset drawing, rotation/flipping, tiled drawing,
  texture state, render-target push/pop, slow pixel access and offline
  preparation transforms (`Flip*`, `Rotate*`, `Scale`, `Resize`, `Cut`,
  `Crop`).

## Development

After spliting from [CHXPas](https://github.com/Chixpy/CHXPas), this project
is primarily developed with the assistance of an AI coding agent running in
[OpenCode](https://opencode.ai/). The maintainer,
[Chixpy](https://github.com/Chixpy), reviews the changes, makes the design
decisions and contributes code from time to time.

AI-assisted changes can still contain mistakes. If you find a problem,
please open an issue.

## Requirements

- Free Pascal Compiler 3.3.1 or newer.
- SDL3 runtime library (3.x) installed on the system; `cCHXSDL3Surface.CreateFromFile`
  and `cCHXSDL3Texture.CreateFromFile` require SDL 3.4 or newer
  (`SDL_LoadSurface`). Programs that use
  `cCHXSDL3FontTTF` also need the SDL3_ttf runtime library (3.x) available
  at runtime; on Windows, `SDL3_ttf.dll` must be next to the executable.
  The rest of the engine and the other font classes do not require it.
  The test programs bundle the Windows x64 runtime DLLs (SDL3, SDL3_image,
  SDL3_ttf and libpng) and the test font under `Tests/BinData/`; the test
  build scripts copy them next to the executables in `Tests/bin/`.
- [SDL3-for-Pascal](https://github.com/PascalGameDevelopment/SDL3-for-Pascal)
  units. This repository includes them as a submodule at `SDL3/`.
- [CHXTests](https://github.com/Chixpy/CHXTests) units, included as a
  submodule at `Tests/Headless/CHXTests/`. They are needed by the headless
  suites.

## Getting the source

```sh
git clone --recurse-submodules https://github.com/Chixpy/CHXSDL3Engine.git
cd CHXSDL3Engine
```

If you already cloned the repository without submodules:

```sh
git submodule update --init --recursive
```

## Building the tests

Test programs are organized by category under `Tests/`: `Basic/`,
`Components/`, `Primitives/` (visual/interactive) and `Headless/`
(CHXTests). Each category has its own `build.sh`/`Build.bat` and
`fpcfg.cfg`; all binaries go to `Tests/bin/` and units to `Tests/lib/`.

Unix-like (example):

```sh
cd Tests/Basic
./build.sh CHXSDL3Engine.pas
```

Windows:

```bat
cd Tests\Basic
Build.bat CHXSDL3Engine.pas
```

To compile every test in every category (without running them):

```sh
cd Tests
./buildall.sh
```

Add `-dRELEASE` for an optimized, stripped build:

```sh
./build.sh -dRELEASE CHXSDL3Engine.pas
```

To run the graphical tests you need a working display (X11, Wayland, etc.).
On Termux, [Termux:X11](https://github.com/termux/termux-x11) can be used.

## Running headless tests

The non-interactive suites use CHXTests: `TestConfig.pas`,
`TestComponentsSetup.pas`, `TestScreenshot.pas`, `TestFontBitmap.pas`,
`TestFontDebug.pas`, `TestFontTTF.pas`, `TestTypeHelpers.pas`,
`TestSurface.pas`, `TestTexture.pas`, `TestButton.pas`, `TestTextEdit.pas`
and the
per-family primitive suites `TestHeadlessLine.pas`, `TestHeadlessRect.pas`,
`TestHeadlessFrame.pas`, `TestHeadlessCircle.pas`, `TestHeadlessEllipse.pas`,
`TestHeadlessArc.pas`, `TestHeadlessSegment.pas`, `TestHeadlessSector.pas`,
`TestHeadlessTriangle.pas`, `TestHeadlessQuad.pas`,
`TestHeadlessPolygon.pas`,
`TestHeadlessRegPoly.pas`, `TestHeadlessRndRect.pas` and
`TestHeadlessMisc.pas`. `SmokePrimitives.pas` and
`TestPrimitivesPixels.pas` remain as manual aggregate programs.

Unix-like:

```sh
cd Tests/Headless
./run_tests.sh
```

Windows:

```bat
cd Tests\Headless
RunTests.bat
```

The runners build and run the per-family suites (and the non-primitive
suites) with `SDL_VIDEODRIVER=dummy` unless the caller defines another driver.
Exit codes are `0` success, `1` failed assertion, `2` unexpected error and `3`
skipped or no cases executed. The aggregate primitive programs can still be
built and run manually with `build.sh` or `Build.bat` from `Tests/Headless/`.

### Optional JSON reports

Each suite always writes to the console. Add `--json <file>` (or
`--json=<file>`) to also write a machine-readable CHXTests report:

```sh
./bin/TestConfig --json bin/TestConfig.json
```

`CHXTESTS_JSON` does the same for every suite, which is convenient with the
runners:

```sh
CHXTESTS_JSON=bin/jsonreports ./run_tests.sh
```

When the value is a directory (existing, ending in a path separator or with
no extension), each suite writes `<suite>.json` there. When it is a file
path, it is used as-is and the last suite overwrites previous reports.
Command line arguments take precedence over the environment variable.
Reports include `generator`, `schemaVersion`, `counts`, `cases` and nested
`groups`. If a requested report cannot be saved, the error is printed and
the exit code becomes `2` when the tests passed.

## Minimal example

```pascal
program MyGame;

{$mode ObjFPC}{$H+}

uses
  CTypes, SDL3, ucCHXSDL3Engine;

type
  cMyGame = class(cCHXSDL3Engine)
  protected
    procedure Setup; override;
    procedure Finish; override;
    procedure Compute(var ExitProg : Boolean); override;
    procedure Draw; override;
    procedure HandleEvent(const aEvent : TSDL_Event;
      var Handled : Boolean; var ExitProg : Boolean); override;
  end;

procedure cMyGame.Setup;
begin
  ShowFrameRate := True;
end;

procedure cMyGame.Finish;
begin
end;

procedure cMyGame.Compute(var ExitProg : Boolean);
begin
end;

procedure cMyGame.Draw;
begin
  Render.Clear(0.1, 0.1, 0.15);
  Render.SetDrawColor(1, 0.5, 0);
  Render.CircleBorder(100, 100, 40);
  Render.DebugText(10, 10, 'Hello, World!');
end;

procedure cMyGame.HandleEvent(const aEvent : TSDL_Event;
  var Handled : Boolean; var ExitProg : Boolean);
begin
  inherited;
end;

var
  Game : cMyGame;
begin
  Game := cMyGame.Create('My Game', 'mygame.ini');
  try
    Game.Run;
  finally
    Game.Free;
  end;
end.
```

## Configuration

`cCHXSDL3Engine` owns a `cCHXSDL3Config` instance exposed as `Game.Config`.
The configuration can be created from values, from an INI file, or from an
already opened `TCustomIniFile`:

```pascal
// Values. AutoInit defaults to False, so Config can be adjusted before Init.
Game := cMyGame.Create(False, 'My Game', 640, 480, 2);

// File. AutoInit defaults to True, so the engine is initialized automatically.
Game := cMyGame.Create('My Game', 'mygame.ini');

// File without auto initialization; Config can be adjusted before Init.
Game := cMyGame.Create('My Game', 'mygame.ini', False);

// Already opened file. The caller keeps ownership of the IniFile.
Game := cMyGame.Create('My Game', MyIniFile);
```

With `AutoInit = False`, change `Game.Config` and call `Game.Init`:

```pascal
Game := cMyGame.Create(False, 'My Game');
try
  Game.Config.Width := 1280;
  Game.Config.Height := 720;
  Game.Config.FPS := 60;
  Game.Config.LogicalPresentation := SDL_LOGICAL_PRESENTATION_LETTERBOX;
  Game.Init;
  Game.Run;
finally
  Game.Free;
end;
```

The INI file uses the `[SDL3Engine]` section with the keys `Width`, `Height`,
`Scale`, `FullScreen`, `Render`, `FPS`, `LogicalPresentation`, `ShowFrameRate`,
`VSync`, `ScreenshotDir` and `AutoSave`. `LogicalPresentation` accepts
`Disabled`, `Stretch`, `Letterbox`, `Overscan` or `IntegerScale`. Pressing
`PrintScreen` saves a BMP screenshot in `ScreenshotDir` (default `scrshots`,
created if missing). If `AutoSave` is enabled, the current configuration is
saved to its INI file when the engine is destroyed. `Game.SaveConfig` saves it
manually (to `Config.DefaultFileName`, or to an explicit filename).

### Command line

`Init` applies the command line every time it is called. Precedence, from
lowest to highest, is:

1. Defaults and constructor values.
2. INI files loaded by the constructor or by `--config`.
3. Command line options.

Because the command line is applied by `Init`, it also wins after manual
changes made with `AutoInit = False`.

Supported options:

| Option | Description |
| --- | --- |
| `--config <file>` | Load an INI file. Can be repeated. |
| `--width <pixels>` | Renderer width. |
| `--height <pixels>` | Renderer height. |
| `--scale <factor>` | Window scale. `0` maximizes the window. |
| `--fullscreen` | Enable full screen. |
| `--render <drivers>` | Comma-separated renderer drivers. |
| `--fps <value>` | Target FPS, clamped to `1..1000`. Default `30`. |
| `--logical <mode>` | `Disabled`, `Stretch`, `Letterbox`, `Overscan`, `IntegerScale` or `0..4`. |
| `--show-fps` | Show frame rate information. |
| `--vsync` | Enable vertical synchronization. |
| `--screenshot-dir <dir>` | Directory for screenshots (default `scrshots`). |
| `--autosave` | Save the configuration to its INI file when the engine is destroyed. |

Options with a value accept both `--name=value` and `--name value`. Boolean
options accept `--no-<name>` and an explicit `--name=true|false`. Arguments
are processed in order, so the last value wins. `--` stops parsing; unknown
arguments are ignored by the engine and returned by the `ApplyCommandLine`
array overload.

## Project structure

```
ucCHXSDL3Engine.pas  Main engine class (root).
Abstracts/           Component/font base classes (e.g. ucaCHXSDL3Component, ucaCHXSDL3Font).
Classes/             Window, renderer, config, FPS manager, surface/texture wrappers, components (Button, Label, TextEdit), fonts (Debug, Bitmap, TTF).
Units/               Type helpers and utility units.
Tests/               Test programs; CHXTests submodule in Tests/Headless/CHXTests/.
SDL3/                SDL3-for-Pascal submodule.
```

## Known limitations

- **Bitmap fonts map bytes to fixed glyphs.** Bitmap fonts use a fixed grid
  through `FirstChar`/`Columns`, with no variable width metadata. Bytes
  outside the atlas draw a visible fallback glyph (`'?'` when available,
  otherwise the first glyph) instead of being silently skipped. For real
  UTF-8 and variable widths use `cCHXSDL3FontTTF` (single line, no cache).
- **Clipped text is cropped visually.** `RenderDynStrClipped` aligns using the
  full measured width and crops the drawing to the clip box while preserving
  the previous renderer clip; long centered/right-aligned text is not shifted
  to the left edge.
- **FP methods don't round automatically.** Except `FPLine`, the FP family
  expects pre-rounded parameters (`RoundCFloat`/`RoundRect`). Subpixel support
  is partial: circles and ellipses use fractional radii, while polygon
  scanline fills snap to the integer grid. See `RoadMap.md` and `ToDo.md`.
- **Texture transforms are offline preparation.** `cCHXSDL3Texture.Flip*`,
  `Rotate*`, `Scale`, `Resize`, `Cut` and `Crop` allocate and render a new
  target texture, so they are intended for asset preparation, not per-frame
  use. Slow pixel access goes through `ReadSurface`/`UpdateFromSurface`/
  `UpdatePixels`; there is no streaming `Lock`/`Unlock` path.
- **Components are simple.** `cCHXSDL3Button` supports a caption, a texture
  glyph, padding/gap and hover/pressed/disabled states, but there is no widget
  layout system. `cCHXSDL3TextEdit` is single-line (no IME composition preview,
  undo or read-only mode).

## Changelog

Changes are recorded per year in `ChangeLog<YYYY>.md`; `CHANGELOG.md` is
the index. To prepare a commit:

1. Copy `LastChanges.example.md` to `LastChanges.md` (ignored by Git).
2. Write the changes for the next commit.
3. Run `./git_commit.sh`.

The script stages all changes with `git add .`, updates the yearly changelog,
regenerates the index, commits everything and clears the draft on success.

## License

CHXSDL3Engine is free software distributed under the terms of the GNU
General Public License, version 3 or later. See [LICENSE](LICENSE).
